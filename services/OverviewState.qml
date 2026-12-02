pragma Singleton
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

/**
 * OverviewState — Enyxma Mission Control & Canlı Pencere Yöneticisi.
 *
 * Gerçek işlevsellik:
 *   - Canlı pencere önizleme kaynağı: `waylandHandleFor(addr)` → `ScreencopyView`
 *   - Adres normalizasyonu (`0x` öneki): `focuswindow`, `killwindow`, `movetoworkspacesilent`
 *   - Qt 6.12 güvenliği: JS model dizilerinde ham C++ `QObject*` tutulmaz
 *   - Anlık arama/filtreleme, uygulama ikonu çözümleme ve sürükle-bırak taşıma
 */
Singleton {
    id: root

    property bool isOpen: false
    property int activeWorkspaceId: 1
    property int viewedWorkspaceId: 1
    property int selectedIndex: 0
    property string searchQuery: ""
    property string draggedAddress: ""

    property var _iconCache: ({})

    function normalizeAddress(addr) {
        if (!addr) return ""
        const s = String(addr).trim()
        if (!s) return ""
        return s.indexOf("0x") === 0 ? s : ("0x" + s)
    }

    function findToplevel(addr) {
        const norm = normalizeAddress(addr)
        if (!norm) return null
        const tl = Hyprland.toplevels ? Hyprland.toplevels.values : []
        for (let i = 0; i < tl.length; i++) {
            const t = tl[i]
            if (!t) continue
            if (normalizeAddress(t.address) === norm) return t
        }
        return null
    }

    function waylandHandleFor(addr) {
        if (!root.isOpen) return null
        const t = findToplevel(addr)
        return (t && t.wayland) ? t.wayland : null
    }

    function resolveAppIcon(appClass) {
        const raw = String(appClass || "").trim()
        if (!raw) return ""
        const key = raw.toLowerCase()
        if (root._iconCache[key] !== undefined) return root._iconCache[key]

        let resolved = ""
        const apps = DesktopEntries.applications ? DesktopEntries.applications.values : []
        for (let i = 0; i < apps.length; i++) {
            const a = apps[i]
            if (!a) continue
            const id = String(a.id || "").toLowerCase()
            const wm = String(a.startupClass || "").toLowerCase()
            const nm = String(a.name || "").toLowerCase()
            if (id === key || wm === key || nm === key || id.indexOf(key) !== -1 || key.indexOf(id) !== -1) {
                if (a.icon) {
                    resolved = Quickshell.iconPath(a.icon, true) || Quickshell.iconPath(a.icon) || ""
                    if (resolved) break
                }
            }
        }
        if (!resolved) {
            resolved = Quickshell.iconPath(key, true) || Quickshell.iconPath(raw, true) || ""
        }
        root._iconCache[key] = resolved
        return resolved
    }

    // Düz JS istemci listesi (ham C++ QObject referansı yok — Qt 6.12 güvenli)
    readonly property var clients: {
        const out = []
        const tl = Hyprland.toplevels ? Hyprland.toplevels.values : []
        for (let i = 0; i < tl.length; i++) {
            const t = tl[i]
            if (!t) continue
            const wsId = t.workspace ? t.workspace.id : 0
            if (wsId <= 0) continue
            const cls = t.wayland ? (t.wayland.appId || "") : ""
            out.push({
                address: normalizeAddress(t.address),
                title: t.title || cls || "Window",
                "class": cls,
                icon: resolveAppIcon(cls),
                workspace: { id: wsId },
                focused: Boolean(t.activated)
            })
        }
        out.sort((a, b) => {
            if (a.workspace.id !== b.workspace.id) return a.workspace.id - b.workspace.id
            return String(a["class"]).localeCompare(String(b["class"]))
        })
        return out
    }

    readonly property var filteredClients: {
        const q = String(root.searchQuery || "").trim().toLowerCase()
        if (!q) return root.clients
        return root.clients.filter(c => {
            const title = String(c.title || "").toLowerCase()
            const cls = String(c["class"] || "").toLowerCase()
            const ws = String(c.workspace ? c.workspace.id : "")
            return title.indexOf(q) !== -1 || cls.indexOf(q) !== -1 || ws === q
        })
    }

    readonly property var workspaces: {
        const out = []
        const ws = Hyprland.workspaces ? Hyprland.workspaces.values : []
        for (let i = 0; i < ws.length; i++) {
            if (ws[i] && ws[i].id > 0) {
                out.push({ id: ws[i].id, name: ws[i].name || String(ws[i].id) })
            }
        }
        out.sort((a, b) => a.id - b.id)
        return out
    }

    readonly property int nextFreeWorkspaceId: {
        let nextId = 1
        for (let i = 0; i < root.workspaces.length; i++) {
            if (root.workspaces[i].id >= nextId) nextId = root.workspaces[i].id + 1
        }
        return nextId
    }

    onFilteredClientsChanged: {
        if (root.filteredClients.length === 0) {
            root.selectedIndex = 0
        } else if (root.selectedIndex >= root.filteredClients.length) {
            root.selectedIndex = root.filteredClients.length - 1
        }
    }

    onIsOpenChanged: {
        if (root.isOpen) {
            root.searchQuery = ""
            root.draggedAddress = ""
            root.selectedIndex = 0
            if (Hyprland.focusedWorkspace) root.activeWorkspaceId = Hyprland.focusedWorkspace.id
            root.viewedWorkspaceId = root.activeWorkspaceId
            Hyprland.refreshToplevels()
            Hyprland.refreshWorkspaces()
        } else {
            root.draggedAddress = ""
        }
    }

    function toggle(): void { root.isOpen ? root.close() : root.open() }

    function open(): void {
        root.searchQuery = ""
        root.draggedAddress = ""
        root.selectedIndex = 0
        if (Hyprland.focusedWorkspace) {
            root.activeWorkspaceId = Hyprland.focusedWorkspace.id
            root.viewedWorkspaceId = root.activeWorkspaceId
        }
        Hyprland.refreshToplevels()
        Hyprland.refreshWorkspaces()
        root.isOpen = true
    }

    function close(): void {
        root.isOpen = false
        root.draggedAddress = ""
    }

    function next(): void {
        if (!root.isOpen) { root.open(); return }
        if (root.filteredClients.length > 0) {
            root.selectedIndex = (root.selectedIndex + 1) % root.filteredClients.length
            const sel = root.filteredClients[root.selectedIndex]
            if (sel && sel.workspace) root.viewedWorkspaceId = sel.workspace.id
        }
    }

    function prev(): void {
        if (!root.isOpen) { root.open(); return }
        if (root.filteredClients.length > 0) {
            root.selectedIndex = (root.selectedIndex - 1 + root.filteredClients.length) % root.filteredClients.length
            const sel = root.filteredClients[root.selectedIndex]
            if (sel && sel.workspace) root.viewedWorkspaceId = sel.workspace.id
        }
    }

    function activateSelected(): void {
        if (root.filteredClients.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.filteredClients.length) {
            root.focusClient(root.filteredClients[root.selectedIndex].address)
        } else {
            root.switchWorkspace(root.viewedWorkspaceId)
        }
    }

    function closeSelected(): void {
        if (root.filteredClients.length > 0 && root.selectedIndex >= 0 && root.selectedIndex < root.filteredClients.length) {
            root.closeClient(root.filteredClients[root.selectedIndex].address)
        }
    }

    // ── Gerçek Hyprland + Wayland Eylemleri ──────────────────────────
    function focusClient(addr): void {
        const norm = normalizeAddress(addr)
        if (!norm) return
        const t = findToplevel(norm)
        root.close()
        if (t && t.workspace && t.workspace.id > 0) {
            Hyprland.dispatch("workspace " + t.workspace.id)
        }
        Hyprland.dispatch("focuswindow address:" + norm)
        if (t && t.wayland) {
            t.wayland.activate()
        }
    }

    function closeClient(addr): void {
        const norm = normalizeAddress(addr)
        if (!norm) return
        const t = findToplevel(norm)
        if (t && t.wayland) {
            t.wayland.close()
        } else {
            Hyprland.dispatch("killwindow address:" + norm)
        }
        refreshTimer.restart()
    }

    function moveClientToWorkspace(addr, targetWsId): void {
        const norm = normalizeAddress(addr)
        if (!norm || !(targetWsId > 0)) return
        Hyprland.dispatch("movetoworkspacesilent " + targetWsId + ",address:" + norm)
        root.viewedWorkspaceId = targetWsId
        root.draggedAddress = ""
        refreshTimer.restart()
    }

    function moveClientToNewWorkspace(addr): void {
        moveClientToWorkspace(addr, root.nextFreeWorkspaceId)
    }

    function switchWorkspace(id): void {
        if (!(id > 0)) return
        root.close()
        Hyprland.dispatch("workspace " + id)
    }

    function createWorkspace(): void {
        root.switchWorkspace(root.nextFreeWorkspaceId)
    }

    function cycleWorkspace(delta): void {
        if (root.workspaces.length === 0) return
        let curIdx = 0
        for (let i = 0; i < root.workspaces.length; i++) {
            if (root.workspaces[i].id === root.viewedWorkspaceId) { curIdx = i; break }
        }
        const nextIdx = ((curIdx + delta) % root.workspaces.length + root.workspaces.length) % root.workspaces.length
        root.viewedWorkspaceId = root.workspaces[nextIdx].id
    }

    function clientsForWorkspace(wsId) {
        return root.filteredClients.filter(c => c.workspace && c.workspace.id === wsId)
    }

    Timer {
        id: refreshTimer
        interval: 120
        repeat: false
        onTriggered: {
            Hyprland.refreshToplevels()
            Hyprland.refreshWorkspaces()
        }
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
        function next(): void { root.next() }
        function prev(): void { root.prev() }
        function activate(): void { root.activateSelected() }
    }

    IpcHandler {
        target: "enyxma-overview"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
        function next(): void { root.next() }
        function prev(): void { root.prev() }
        function activate(): void { root.activateSelected() }
    }
}
