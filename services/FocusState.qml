pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * FocusState — Odak Zamanlayici / Pomodoro servisi.
 *
 * Yalnizca SettingsState.enableFocusTimer acikken ve zamanlayici calisirken
 * saniyelik sayac calistirir; kapaliyken sifir kaynak tuketir.
 */
Singleton {
    id: root

    property string mode: "work" // work | short | long
    property int totalSeconds: 25 * 60
    property int remainingSeconds: 25 * 60
    property bool running: false
    property int completedSessions: 0

    // Kronometre (Stopwatch) durumu — yalnizca calisirken sayar
    property bool stopwatchRunning: false
    property int stopwatchSeconds: 0

    readonly property bool anyActive: running || stopwatchRunning
    readonly property string shortTag: {
        var _l = I18n.lang
        if (mode === "short" || mode === "long") return I18n.t("MOLA", "BRK")
        return I18n.t("ODAK", "FOC")
    }
    readonly property string liveBadgeText: {
        var parts = []
        if (running) parts.push(shortTag + " " + displayText)
        if (stopwatchRunning) parts.push(I18n.t("KRON", "SW") + " " + stopwatchDisplay)
        return parts.join(" · ")
    }
    readonly property string liveBadgeIcon: running ? "󰔟" : "󱎫"

    readonly property string stopwatchDisplay: {
        var hrs = Math.floor(stopwatchSeconds / 3600)
        var m = Math.floor((stopwatchSeconds % 3600) / 60)
        var s = stopwatchSeconds % 60
        var mm = (m < 10 ? "0" : "") + m
        var ss = (s < 10 ? "0" : "") + s
        if (hrs > 0) return hrs + ":" + mm + ":" + ss
        return mm + ":" + ss
    }

    function toggleStopwatch() {
        stopwatchRunning = !stopwatchRunning
    }

    function resetStopwatch() {
        stopwatchRunning = false
        stopwatchSeconds = 0
    }

    readonly property real progress: totalSeconds > 0 ? Math.max(0, Math.min(1, remainingSeconds / totalSeconds)) : 0

    readonly property string modeLabel: {
        var _l = I18n.lang
        if (mode === "short") return I18n.t("KISA MOLA", "SHORT BREAK")
        if (mode === "long") return I18n.t("UZUN MOLA", "LONG BREAK")
        return I18n.t("ODAK", "FOCUS")
    }

    readonly property string displayText: {
        var m = Math.floor(remainingSeconds / 60)
        var s = remainingSeconds % 60
        return (m < 10 ? "0" + m : String(m)) + ":" + (s < 10 ? "0" + s : String(s))
    }

    function durationFor(m) {
        if (m === "short") return 5 * 60
        if (m === "long") return 15 * 60
        return 25 * 60
    }

    function toggle() {
        running = !running
    }

    function reset() {
        running = false
        totalSeconds = durationFor(mode)
        remainingSeconds = totalSeconds
    }

    function setMode(m) {
        running = false
        mode = (m === "short" || m === "long") ? m : "work"
        totalSeconds = durationFor(mode)
        remainingSeconds = totalSeconds
    }

    function setPresetMinutes(mins) {
        var sec = Math.max(60, Math.min(180 * 60, Math.round(mins) * 60))
        running = false
        mode = "work"
        totalSeconds = sec
        remainingSeconds = sec
    }

    function addMinutes(delta) {
        var next = Math.max(60, Math.min(180 * 60, remainingSeconds + Math.round(delta) * 60))
        remainingSeconds = next
        if (next > totalSeconds) totalSeconds = next
    }

    function cycleMode() {
        running = false
        if (mode === "work") mode = "short"
        else if (mode === "short") mode = "long"
        else mode = "work"
        totalSeconds = durationFor(mode)
        remainingSeconds = totalSeconds
    }

    Timer {
        interval: 1000
        running: root.running
        repeat: true
        onTriggered: {
            if (root.remainingSeconds > 1) {
                root.remainingSeconds--
            } else {
                root.running = false
                if (root.mode === "work") {
                    root.completedSessions++
                    Quickshell.execDetached(["notify-send", I18n.t("Enyxma Odak", "Enyxma Focus"), I18n.t("Odak oturumu tamamlandı. Mola zamanı!", "Focus session completed. Break time!")])
                    root.mode = (root.completedSessions % 4 === 0) ? "long" : "short"
                } else {
                    Quickshell.execDetached(["notify-send", I18n.t("Enyxma Odak", "Enyxma Focus"), I18n.t("Mola bitti. Yeni odak oturumuna hazır!", "Break is over. Ready for a new focus session!")])
                    root.mode = "work"
                }
                root.totalSeconds = root.durationFor(root.mode)
                root.remainingSeconds = root.totalSeconds
            }
        }
    }

    Timer {
        interval: 1000
        running: root.stopwatchRunning
        repeat: true
        onTriggered: root.stopwatchSeconds += 1
    }

    IpcHandler {
        target: "focus"
        function toggle(): void { root.toggle() }
        function reset(): void { root.reset() }
        function cycle(): void { root.cycleMode() }
    }
}
