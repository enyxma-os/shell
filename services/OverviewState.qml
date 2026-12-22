pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import "."

/**
 * OverviewState — Çalışma alanı ve pencere kuşbakışı (SUPER + Tab) servisi.
 *
 * Kapalıyken sıfır arka plan işlevi çalıştırır:
 *   - `rawEvent` dinleyicisi yalnızca `isOpen === true` iken etkindir.
 *   - Açıldığında `Hyprland.refresh*()` ile pencere geometrisini tazeler.
 *   - Odağı değiştiren komutları (pencere/çalışma alanı geçişi) katman
 *     kapandıktan 70 ms sonra gönderir; böylece özel klavye odağının
 *     bırakılması seçilen pencereyi geri almaz.
 */
Singleton {
    id: root

    property bool isOpen: false
    property int revision: 0

    // Güvenli adres normalizasyonu: "5d06..." -> "0x5d06..."
    function normalizeAddress(addr) {
        var s = String(addr || "").trim()
        if (!s) return ""
        return s.indexOf("0x") === 0 ? s : ("0x" + s)
    }

    // IPC ve Hyprland Lua için hex adres güvenlik filtresi
    function isSafeAddress(addr) {
        return /^0x[0-9a-fA-F]+$/.test(addr)
    }

    function refreshAll() {
        try {
            Hyprland.refreshMonitors()
            Hyprland.refreshWorkspaces()
            Hyprland.refreshToplevels()
        } catch (e) {
            console.warn("OverviewState: refreshAll başarısız:", e)
        }
        root.revision += 1
    }

    function open() {
        if (root.isOpen) return
        ScreenState.closeOverlays()
        root.refreshAll()
        root.isOpen = true
        postOpenRefreshTimer.restart()
    }

    function close() {
        root.isOpen = false
    }

    function toggle() {
        if (root.isOpen) root.close()
        else root.open()
    }

    // Açılışta IPC tazelemesi asenkron geldiği için kısa bir ikinci senkron turu
    Timer {
        id: postOpenRefreshTimer
        interval: 90
        repeat: false
        onTriggered: {
            if (root.isOpen) root.revision += 1
        }
    }

    // Açıkken gelen pencere/çalışma alanı olaylarını 60 ms birleştirerek tazele
    Timer {
        id: eventRefreshTimer
        interval: 60
        repeat: false
        onTriggered: {
            if (root.isOpen) root.refreshAll()
        }
    }

    Connections {
        target: Hyprland
        enabled: root.isOpen
        function onRawEvent(ev) {
            var n = ev ? String(ev.name || "") : ""
            if (n === "openwindow" || n === "closewindow" || n === "movewindow"
                || n === "movewindowv2" || n === "workspace" || n === "workspacev2"
                || n === "createworkspace" || n === "destroyworkspace"
                || n === "changefloatingmode" || n === "fullscreen"
                || n === "windowtitle" || n === "windowtitlev2"
                || n === "activewindow" || n === "activewindowv2") {
                eventRefreshTimer.restart()
            }
        }
    }

    // Özel klavye odağı bırakıldıktan sonra çalıştırılacak ertelenmiş eylem
    property var _pendingAction: null

    Timer {
        id: commitTimer
        interval: 75
        repeat: false
        onTriggered: {
            var fn = root._pendingAction
            root._pendingAction = null
            if (fn) fn()
        }
    }

    function _commitAfterClose(fn) {
        root._pendingAction = fn
        root.close()
        commitTimer.restart()
    }

    function switchWorkspace(wsId) {
        var id = parseInt(wsId, 10)
        if (!(id > 0)) return
        root._commitAfterClose(function () {
            Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })")
        })
    }

    function focusWindow(rawAddr) {
        var addr = root.normalizeAddress(rawAddr)
        if (!root.isSafeAddress(addr)) return
        root._commitAfterClose(function () {
            Hyprland.dispatch('hl.dsp.focus({ window = "address:' + addr + '" })')
        })
    }

    function moveWindowToWorkspace(rawAddr, wsId) {
        var addr = root.normalizeAddress(rawAddr)
        var id = parseInt(wsId, 10)
        if (!root.isSafeAddress(addr) || !(id > 0)) return
        Hyprland.dispatch('hl.dsp.window.move({ workspace = ' + id + ', silent = true, window = "address:' + addr + '" })')
        eventRefreshTimer.restart()
    }

    function closeWindow(rawAddr) {
        var addr = root.normalizeAddress(rawAddr)
        if (!root.isSafeAddress(addr)) return
        Hyprland.dispatch('hl.dsp.window.close({ window = "address:' + addr + '" })')
        eventRefreshTimer.restart()
    }

    function toggleMagic() {
        root._commitAfterClose(function () {
            Hyprland.dispatch('hl.dsp.workspace.toggle_special("magic")')
        })
    }

    // Tek bir HyprlandToplevel için (kalıcı Repeater delegate'i) normalize geometri döndürür.
    // Pencere bu çalışma alanına ait değilse veya gizliyse null döner.
    function tileGeometry(tl, wsId, fallbackW, fallbackH) {
        var _rev = root.revision
        if (!tl || !tl.workspace || tl.workspace.id !== wsId) return null

        var ipc = tl.lastIpcObject || ({})
        if (ipc.hidden === true) return null

        var addr = root.normalizeAddress(ipc.address || tl.address)
        if (!addr) return null

        var cls = String(ipc["class"] || ipc.initialClass || "").trim()
        var title = String(tl.title || ipc.title || cls || "").trim()
        var appInfo = ScreenTimeState.lookupApp(cls)

        var defW = fallbackW > 0 ? fallbackW : 1920
        var defH = fallbackH > 0 ? fallbackH : 1080

        var mon = tl.monitor
        var monScale = (mon && mon.scale > 0) ? mon.scale : 1.0
        var monX = mon ? (mon.x || 0) : 0
        var monY = mon ? (mon.y || 0) : 0
        var monLW = (mon && mon.width > 0) ? (mon.width / monScale) : defW
        var monLH = (mon && mon.height > 0) ? (mon.height / monScale) : defH

        var at = (ipc.at && ipc.at.length >= 2) ? ipc.at : [monX, monY]
        var sz = (ipc.size && ipc.size.length >= 2) ? ipc.size : [monLW, monLH]
        var aw = sz[0] > 0 ? sz[0] : monLW
        var ah = sz[1] > 0 ? sz[1] : monLH

        var fx = Math.max(0.0, Math.min(0.92, (at[0] - monX) / monLW))
        var fy = Math.max(0.0, Math.min(0.90, (at[1] - monY) / monLH))
        var fw = Math.max(0.08, Math.min(1.0 - fx, aw / monLW))
        var fh = Math.max(0.10, Math.min(1.0 - fy, ah / monLH))

        return {
            address: addr,
            cls: cls,
            appName: appInfo.name || cls,
            icon: appInfo.icon || "",
            title: title,
            floating: ipc.floating === true,
            fullscreen: (ipc.fullscreen || 0) > 0,
            aw: Math.round(aw),
            ah: Math.round(ah),
            fx: fx,
            fy: fy,
            fw: fw,
            fh: fh,
            focusOrder: typeof ipc.focusHistoryID === "number" ? ipc.focusHistoryID : 999
        }
    }

    // Belirli bir çalışma alanındaki pencere sayısı ve benzersiz simge listesi
    function workspaceSummary(wsId) {
        var _rev = root.revision
        var list = Hyprland.toplevels ? Hyprland.toplevels.values : []
        var count = 0
        var seen = ({})
        var icons = []
        for (var i = 0; i < list.length; i++) {
            var tl = list[i]
            if (!tl || !tl.workspace || tl.workspace.id !== wsId) continue
            var ipc = tl.lastIpcObject || ({})
            if (ipc.hidden === true) continue
            count++
            if (icons.length < 5) {
                var cls = String(ipc["class"] || ipc.initialClass || "").trim()
                var appInfo = ScreenTimeState.lookupApp(cls)
                if (appInfo.icon && !seen[appInfo.icon]) {
                    seen[appInfo.icon] = true
                    icons.push(appInfo.icon)
                }
            }
        }
        return { count: count, icons: icons }
    }

    function totalNormalWindows() {
        var _rev = root.revision
        var list = Hyprland.toplevels ? Hyprland.toplevels.values : []
        var count = 0
        for (var i = 0; i < list.length; i++) {
            var tl = list[i]
            if (tl && tl.workspace && tl.workspace.id > 0) count++
        }
        return count
    }

    function nextFreeWorkspaceId() {
        var used = ({})
        var slots = HyprlandState.workspaceSlots || []
        for (var i = 0; i < slots.length; i++) {
            var id = slots[i] ? slots[i].id : 0
            if (id > 0 && (HyprlandState.isOccupied(id) || id === HyprlandState.focusedWorkspaceId)) {
                used[id] = true
            }
        }
        for (var cand = 1; cand <= 10; cand++) {
            if (!used[cand]) return cand
        }
        return 11
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }

    IpcHandler {
        target: "enyxma-overview"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }
}
