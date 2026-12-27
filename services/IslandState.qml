pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * IslandState — Enyxma Island (Notchy Kokpit) merkezi durum ve IPC yonetimi.
 */
Singleton {
    id: root

    property bool expanded: false
    property bool pinned: false
    property string activeTab: "home" // home | media | timer | clipboard | calendar

    readonly property var validTabs: ["home", "media", "timer", "clipboard", "calendar"]

    function normalizeTab(tab) {
        var t = String(tab || "").trim().toLowerCase()
        return root.validTabs.indexOf(t) >= 0 ? t : "home"
    }

    function open(tab) {
        if (tab && String(tab).length > 0) {
            root.activeTab = root.normalizeTab(tab)
        } else if (MediaState.hasMedia && MediaState.isPlaying) {
            root.activeTab = "media"
        } else {
            root.activeTab = "home"
        }
        root.expanded = true
        PerformanceState.refreshHeavy()
        SystemState.refreshPowerProfile()
        if (SettingsState.nixosGeneration === "—" || SettingsState.nixosGeneration === "") {
            SettingsState.refreshNixosInfo()
        }
    }

    function close() {
        root.expanded = false
        root.pinned = false
    }

    function toggle(tab) {
        if (root.expanded) {
            if (tab && String(tab).length > 0 && root.normalizeTab(tab) !== root.activeTab) {
                root.activeTab = root.normalizeTab(tab)
            } else {
                root.close()
            }
        } else {
            root.open(tab || "")
        }
    }

    function setTab(tab) {
        root.activeTab = root.normalizeTab(tab)
        if (root.activeTab === "home") {
            PerformanceState.refreshHeavy()
            SystemState.refreshPowerProfile()
        }
    }

    function togglePin() {
        root.pinned = !root.pinned
        if (root.pinned) root.expanded = true
    }

    IpcHandler {
        target: "island"
        function toggle(): void { root.toggle("") }
        function open(): void { root.open("") }
        function close(): void { root.close() }
        function home(): void { root.open("home") }
        function media(): void { root.open("media") }
        function timer(): void { root.open("timer") }
        function clipboard(): void { root.open("clipboard") }
        function calendar(): void { root.open("calendar") }
    }
}
