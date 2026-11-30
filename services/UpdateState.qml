pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * UpdateState — Pasif Flake guncellik ozeti okuyucusu.
 *
 * ~/.cache/enyxma/update-status.json dosyasini izler; enyxma-update status --quiet
 * komutuyla istendigi anda yeniler.
 */
Singleton {
    id: root

    readonly property string _xdgCache: Quickshell.env("XDG_CACHE_HOME") || ((Quickshell.env("HOME") || "") + "/.cache")
    readonly property string statusPath: _xdgCache + "/enyxma/update-status.json"

    property bool hasData: false
    property int staleCount: 0
    property int totalInputs: 0
    property int oldestDays: 0
    property string checkedAt: ""
    property string summaryTr: ""
    property string summaryEn: ""
    property bool refreshing: false

    function _parseStatus(raw) {
        try {
            var s = String(raw || "").trim()
            if (!s) {
                root.hasData = false
                return
            }
            var d = JSON.parse(s)
            if (!d || typeof d !== "object") return
            root.staleCount = typeof d.staleCount === "number" ? d.staleCount : 0
            root.totalInputs = typeof d.totalInputs === "number" ? d.totalInputs : 0
            root.oldestDays = typeof d.oldestDays === "number" ? d.oldestDays : 0
            root.checkedAt = typeof d.checkedAt === "string" ? d.checkedAt : ""
            root.summaryTr = typeof d.summaryTr === "string" ? d.summaryTr : ""
            root.summaryEn = typeof d.summaryEn === "string" ? d.summaryEn : ""
            root.hasData = root.summaryTr !== "" || root.summaryEn !== ""
        } catch (e) {
            root.hasData = false
        }
    }

    function refresh() {
        if (root.refreshing) return
        root.refreshing = true
        refreshProc.running = true
    }

    Connections {
        target: SettingsState
        function onIsOpenChanged() {
            if (SettingsState.isOpen && !root.hasData) {
                root.refresh()
            }
        }
    }

    FileView {
        id: statusFile
        path: root.statusPath
        printErrors: false
        blockLoading: false
        watchChanges: true
        onFileChanged: statusFile.reload()
        onLoaded: root._parseStatus(statusFile.text())
    }

    Process {
        id: refreshProc
        running: false
        command: ["enyxma-update", "status", "--quiet"]
        onExited: {
            root.refreshing = false
            statusFile.reload()
        }
    }
}
