pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * CavaState — 24 bantli PipeWire canli ses spektrumu servisi.
 *
 * Sifir bosta yuk politikasi:
 *  - Yalnizca Enyxma Island + Canli Ses Spektrumu acikken ve medya oynatilirken
 *    veya Ada Medya sekmesi acikken calisir.
 *  - Durdugunda surec kapanir (%0 CPU / 0 MB RAM).
 */
Singleton {
    id: root

    readonly property int barCount: 24
    readonly property string configPath: (Quickshell.env("ENYXMA_SHELL_DIR") || Quickshell.shellDir) + "/assets/cava-island.conf"

    property var bars: [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
    property real energy: 0.0
    property int _failCount: 0
    property bool _backoff: false

    readonly property bool shouldRun: SettingsState.enableIsland
        && SettingsState.enableAudioSpectrum
        && !Theme.reduceMotion
        && SettingsState.barVisible
        && SystemState.isBarVisible
        && !HyprlandState.isFullscreen
        && (MediaState.isPlaying || (IslandState.expanded && IslandState.activeTab === "media"))

    readonly property bool active: shouldRun && cavaProc.running

    function _resetBars() {
        root.bars = [0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]
        root.energy = 0.0
    }

    onShouldRunChanged: {
        if (!shouldRun) {
            retryTimer.stop()
            root._backoff = false
            root._failCount = 0
            root._resetBars()
        } else {
            root._failCount = 0
            root._backoff = false
        }
    }

    function levelAt(idx) {
        if (!root.bars || idx < 0 || idx >= root.bars.length) return 0
        return Number(root.bars[idx]) || 0
    }

    Timer {
        id: retryTimer
        interval: 3000
        repeat: false
        onTriggered: root._backoff = false
    }

    Process {
        id: cavaProc
        running: root.shouldRun && !root._backoff && root._failCount < 3
        command: ["cava", "-p", root.configPath]

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: (data) => {
                var line = String(data || "").trim()
                if (!line.length) return
                var parts = line.split(";")
                var next = []
                var sum = 0
                for (var i = 0; i < root.barCount; i++) {
                    var v = i < parts.length ? parseInt(parts[i], 10) : 0
                    if (isNaN(v)) v = 0
                    v = Math.max(0, Math.min(100, v))
                    next.push(v)
                    sum += v
                }
                root._failCount = 0
                root.bars = next
                root.energy = sum / (root.barCount * 100.0)
            }
        }

        onExited: (code) => {
            root._resetBars()
            if (root.shouldRun) {
                root._failCount += 1
                if (root._failCount < 3) {
                    root._backoff = true
                    retryTimer.restart()
                }
            }
        }
    }
}
