pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * UpdateState — Pasif Flake güncellik özeti ve girdi tablosu okuyucusu.
 *
 * ~/.cache/enyxma/update-status.json dosyasını izler; enyxma-update status --quiet
 * komutuyla istendiği anda yeniler.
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
    property string flakeDir: ""
    property string summaryTr: ""
    property string summaryEn: ""
    property string staleNames: ""
    property var inputs: []
    property bool refreshing: false
    property bool justChecked: false
    property bool toolMissing: false

    function _parseStatus(raw) {
        try {
            var s = String(raw || "").trim()
            if (!s) {
                root.hasData = false
                root.inputs = []
                return
            }
            var d = JSON.parse(s)
            if (!d || typeof d !== "object") return
            root.staleCount = typeof d.staleCount === "number" ? d.staleCount : 0
            root.totalInputs = typeof d.totalInputs === "number" ? d.totalInputs : 0
            root.oldestDays = typeof d.oldestDays === "number" ? d.oldestDays : 0
            root.checkedAt = typeof d.checkedAt === "string" ? d.checkedAt : ""
            root.flakeDir = typeof d.flakeDir === "string" ? d.flakeDir : ""
            root.summaryTr = typeof d.summaryTr === "string" ? d.summaryTr : ""
            root.summaryEn = typeof d.summaryEn === "string" ? d.summaryEn : ""
            var names = []
            var parsedInputs = []
            if (Array.isArray(d.inputs)) {
                for (var i = 0; i < d.inputs.length; i++) {
                    var item = d.inputs[i]
                    if (!item || !item.name) continue
                    var nm = String(item.name)
                    if (item.stale) names.push(nm)
                    parsedInputs.push({
                        name: nm,
                        date: String(item.date || "?"),
                        ageDays: typeof item.ageDays === "number" ? item.ageDays : 0,
                        ref: String(item.ref || "-"),
                        rev: String(item.rev || ""),
                        pinned: item.pinned === true,
                        stale: item.stale === true
                    })
                }
            }
            root.inputs = parsedInputs
            root.staleNames = names.slice(0, 3).join(", ")
            root.hasData = root.summaryTr !== "" || root.summaryEn !== ""
        } catch (e) {
            root.hasData = false
            root.inputs = []
        }
    }

    function refresh() {
        if (root.refreshing) return
        root.refreshing = true
        root.justChecked = false
        root.toolMissing = false
        refreshProc.running = true
    }

    function launchGroupUpdate(group) {
        var g = String(group || "enyxma")
        if (g !== "enyxma" && g !== "unstable" && g !== "stable" && g !== "all") g = "enyxma"
        Quickshell.execDetached(["enyxma-launch", SettingsState.resolvedTerminal, "-e", "enyxma", "apply", g])
    }

    Timer {
        id: checkedFeedbackTimer
        interval: 2600
        onTriggered: root.justChecked = false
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
        onRunningChanged: {
            if (!running && root.refreshing) {
                root.refreshing = false
                root.toolMissing = true
            }
        }
        onExited: (code) => {
            root.refreshing = false
            if (code === 127) {
                root.toolMissing = true
                return
            }
            statusFile.reload()
            root.justChecked = true
            checkedFeedbackTimer.restart()
        }
    }
}
