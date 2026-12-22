pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * WelcomeState — Enyxma OS 4 adımlı İlk Açılış ve Kurulum Sihirbazı servisi.
 *
 * - Yalnızca yeni kurulumda (~/.config/enyxma/settings.json yokken) bir kez otomatik açılır.
 * - Mevcut kurulu sistemlerde rahatsız etmez; Ayarlar -> Sistem, OmniLauncher veya
 *   `enyxma-shell-ipc welcome open` ile istendiği zaman tekrar açılabilir.
 * - Kapalıyken 0 MB bellek ve 0 arka plan süreci tüketir.
 */
Singleton {
    id: root

    property bool isOpen: false
    property int stepIndex: 0
    readonly property int stepCount: 4

    function open() {
        ScreenState.closeOverlays()
        root.stepIndex = 0
        SettingsState.refreshMonitors()
        if (!MaintenanceState.doctorLoaded) {
            MaintenanceState.refreshDoctor()
        }
        root.isOpen = true
    }

    function close() {
        root.isOpen = false
    }

    function toggle() {
        if (root.isOpen) root.close()
        else root.open()
    }

    function finish() {
        SettingsState.markWelcomeCompleted()
        root.isOpen = false
    }

    function goToStep(idx) {
        var n = Math.max(0, Math.min(root.stepCount - 1, parseInt(idx, 10) || 0))
        root.stepIndex = n
    }

    function nextStep() {
        if (root.stepIndex < root.stepCount - 1) {
            root.stepIndex += 1
        } else {
            root.finish()
        }
    }

    function prevStep() {
        if (root.stepIndex > 0) {
            root.stepIndex -= 1
        }
    }

    Timer {
        id: firstBootTimer
        interval: 900
        repeat: false
        onTriggered: {
            if (!SettingsState.welcomeCompleted && !root.isOpen) {
                root.open()
            }
        }
    }

    Connections {
        target: SettingsState
        function onFirstBootWelcomeNeeded() {
            firstBootTimer.restart()
        }
    }

    IpcHandler {
        target: "welcome"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }

    IpcHandler {
        target: "enyxma-welcome"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
    }
}
