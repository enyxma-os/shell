pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick
import "."

/**
 * SystemState — kontrol merkezi görünürlüğü, pil, ağ özeti, uptime.
 *
 * P1 DÜZELTMESİ:
 *   Uptime için her 60 sn'de bir `bash -c awk /proc/uptime` çalışıyordu
 *   (günde 1.440 process). Artık `/proc/uptime` doğrudan FileView ile
 *   okunuyor ve hesaplama JS'te yapılıyor → fork yok.
 *
 *   Ayrıca `wifiSSID` bağlantı yokken "Ethernet" döndürüyordu (R1/B28);
 *   artık boş bağlantıda boş dize döner.
 */
Singleton {
    id: root

    property bool isControlCenterOpen: false
    property bool isSessionMenuOpen: false
    property bool isBarVisible: true

    function toggleBar() { isBarVisible = !isBarVisible }

    function toggleControlCenter() { isControlCenterOpen = !isControlCenterOpen }
    function openControlCenter() { isControlCenterOpen = true }
    function closeControlCenter() { isControlCenterOpen = false }
    onIsControlCenterOpenChanged: {
        if (isControlCenterOpen) refreshPowerProfile()
    }

    function toggleSessionMenu() { isSessionMenuOpen = !isSessionMenuOpen }
    function openSessionMenu() { isSessionMenuOpen = true }
    function closeSessionMenu() { isSessionMenuOpen = false }

    // ── Pil / güç ───────────────────────────────────────────────────
    readonly property bool isBatteryPresent: UPower.displayDevice?.isPresent ?? false
    readonly property int batteryPercent: isBatteryPresent ? Math.round(UPower.displayDevice?.percentage ?? 100) : 100
    readonly property bool isCharging: isBatteryPresent
        ? (UPower.displayDevice?.state === UPowerDeviceState.Charging ||
           UPower.displayDevice?.state === UPowerDeviceState.FullyCharged)
        : true

    // ── Ağ özeti ────────────────────────────────────────────────────
    readonly property bool isConnected: NetworkState.isConnected
    readonly property string wifiSSID: {
        if (!root.isConnected || !NetworkState.connectionName) return ""
        return NetworkState.connectionName
    }

    // ── Uptime (fork yok) ───────────────────────────────────────────
    property int uptimeSeconds: 0
    readonly property string uptime: {
        const s = root.uptimeSeconds
        if (s <= 0) return ""
        const d = Math.floor(s / 86400)
        const h = Math.floor((s % 86400) / 3600)
        const m = Math.floor((s % 3600) / 60)
        if (I18n.isEn) {
            if (d > 0) return d + "d " + h + "h"
            if (h > 0) return h + "h " + m + "m"
            return m + "m"
        }
        if (d > 0) return d + "g " + h + "s"
        if (h > 0) return h + "s " + m + "d"
        return m + "d"
    }

    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
        onLoaded: root.parseUptime(uptimeFile.text())
    }

    function parseUptime(text) {
        const s = Math.floor(parseFloat(String(text || "").trim()) || 0)
        if (s > 0) root.uptimeSeconds = s
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: uptimeFile.reload()
    }

    IpcHandler {
        target: "system"
        function toggle(): void { root.toggleControlCenter() }
        function open(): void { root.openControlCenter() }
        function close(): void { root.closeControlCenter() }
    }

    // Eski IPC adları (geriye dönük uyumluluk — R1'de "şişkin" bulundu ama
    // kullanıcı anahtarları yeniden bağlamak zorunda kalmasın diye tutuluyor).
    IpcHandler {
        target: "dashboard"
        function toggle(): void { root.toggleControlCenter() }
        function open(): void { root.openControlCenter() }
        function close(): void { root.closeControlCenter() }
    }

    IpcHandler {
        target: "enyxma-dashboard"
        function toggle(): void { root.toggleControlCenter() }
        function open(): void { root.openControlCenter() }
        function close(): void { root.closeControlCenter() }
    }

    IpcHandler {
        target: "bar"
        function toggle(): void { root.toggleBar() }
        function show(): void { root.isBarVisible = true }
        function hide(): void { root.isBarVisible = false }
    }

    IpcHandler {
        target: "enyxma-bar"
        function toggle(): void { root.toggleBar() }
        function show(): void { root.isBarVisible = true }
        function hide(): void { root.isBarVisible = false }
    }

    IpcHandler {
        target: "session"
        function toggle(): void { root.toggleSessionMenu() }
        function open(): void { root.openSessionMenu() }
        function close(): void { root.closeSessionMenu() }
    }

    // ── Masaüstü Sağ Tık Menüsü ─────────────────────────────────────
    property bool desktopMenuVisible: false
    property real desktopMenuX: 0
    property real desktopMenuY: 0

    function openDesktopMenu(x, y) {
        ScreenState.closeOverlays()
        root.desktopMenuX = x
        root.desktopMenuY = y
        root.desktopMenuVisible = true
    }

    function closeDesktopMenu() {
        root.desktopMenuVisible = false
    }

    // ── Güç Profili (power-profiles-daemon) ────────────────────────
    property string powerProfile: "balanced"
    property bool powerProfileAvailable: false

    function refreshPowerProfile() {
        if (!powerReadProc.running) powerReadProc.running = true
    }

    function setPowerProfile(profile) {
        var p = String(profile || "").trim()
        if (p !== "power-saver" && p !== "balanced" && p !== "performance") return
        root.powerProfile = p
        powerSetProc.command = ["powerprofilesctl", "set", p]
        powerSetProc.running = true
    }

    Process {
        id: powerReadProc
        running: true
        command: ["powerprofilesctl", "get"]
        stdout: SplitParser {
            onRead: (data) => {
                var val = String(data || "").trim()
                if (val === "power-saver" || val === "balanced" || val === "performance") {
                    root.powerProfile = val
                    root.powerProfileAvailable = true
                }
            }
        }
        onExited: (code) => {
            if (code !== 0) root.powerProfileAvailable = false
        }
    }

    Process {
        id: powerSetProc
        running: false
        onExited: root.refreshPowerProfile()
    }

    IpcHandler {
        target: "power"
        function toggle(): void { root.toggleSessionMenu() }
        function open(): void { root.openSessionMenu() }
        function close(): void { root.closeSessionMenu() }
    }
}
