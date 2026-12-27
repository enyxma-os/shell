import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * OSD — Tek Dosyalı Ses ve Parlaklık Göstergesi.
 * Solid profilde 16 segmentli blok metre, Glass profilde akıcı ilerleme çubuğu çizer.
 */
PanelWindow {
    id: root
    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore

    anchors {
        bottom: true
    }
    margins {
        bottom: StyleTokens.isSolid ? 48 : 60
    }

    implicitWidth: StyleTokens.isSolid ? 320 : 268
    implicitHeight: StyleTokens.isSolid ? 58 : 52
    color: "transparent"
    visible: root.shown || root.osdOpacity > 0.0

    property bool isReady: false
    property bool shown: false
    property string osdMode: "audio" // "audio" | "brightness"

    readonly property bool isMutedAudio: root.osdMode === "audio" && AudioState.muted
    readonly property real levelRatio: root.osdMode === "brightness"
        ? Math.max(0.0, Math.min(1.0, BrightnessState.level))
        : (AudioState.muted ? 0.0 : Math.max(0.0, Math.min(1.0, AudioState.volume)))
    readonly property int filledSegments: Math.round(root.levelRatio * 16)

    property real osdOpacity: root.shown ? 1.0 : 0.0
    Behavior on osdOpacity {
        enabled: !Theme.reduceMotion
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutQuint
        }
    }

    Timer {
        id: initTimer
        interval: 300
        running: true
        onTriggered: root.isReady = true
    }

    Timer {
        id: hideTimer
        interval: 2000
        onTriggered: root.shown = false
    }

    readonly property bool handledByIsland: SettingsState.enableIsland
        && SettingsState.barVisible
        && SystemState.isBarVisible
        && !HyprlandState.isFullscreen

    function show() {
        if (!isReady || root.handledByIsland) return
        root.shown = true
        hideTimer.restart()
    }

    Connections {
        target: AudioState
        function onVolumeChanged() { root.osdMode = "audio"; root.show() }
        function onMutedChanged() { root.osdMode = "audio"; root.show() }
    }

    Connections {
        target: BrightnessState
        function onLevelChanged() {
            if (BrightnessState.syncing) return
            root.osdMode = "brightness"
            root.show()
        }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        opacity: root.osdOpacity
        color: StyleTokens.isSolid ? Theme.bgPanel : Theme.bgGlass
        radius: Theme.radiusPanel
        border.color: Theme.panelBorder
        border.width: Theme.borderWidth
        clip: true

        Rectangle {
            visible: Theme.hasTopAccentBar
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 2
            color: root.isMutedAudio ? Theme.danger : Theme.accent
        }

        // Solid: 2 satırlı 16 segmentli blok metre
        ColumnLayout {
            visible: StyleTokens.osdSegmented
            anchors.fill: parent
            anchors.leftMargin: Theme.spacingMedium
            anchors.rightMargin: Theme.spacingMedium
            anchors.topMargin: 8
            anchors.bottomMargin: 8
            spacing: 6

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: root.osdMode === "brightness"
                        ? I18n.t("󰃠 PARLAKLIK", "󰃠 BRIGHTNESS")
                        : (root.isMutedAudio ? I18n.t("󰝟 SESSİZ", "󰝟 MUTED") : I18n.t("󰕾 SES", "󰕾 AUDIO"))
                    color: root.isMutedAudio ? Theme.danger : Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeXS + 1
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.osdMode === "brightness"
                        ? (Math.round(BrightnessState.level * 100) + "%")
                        : (AudioState.muted ? I18n.t("SESSİZ", "MUTED") : (Math.round(AudioState.volume * 100) + "%"))
                    color: root.isMutedAudio ? Theme.danger : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 3

                Repeater {
                    model: 16

                    delegate: Rectangle {
                        required property int index
                        Layout.fillWidth: true
                        implicitHeight: 9
                        radius: 0
                        color: index < root.filledSegments
                            ? (root.isMutedAudio ? Theme.danger : Theme.accent)
                            : Theme.surfaceActive
                    }
                }
            }
        }

        // Glass: tek satırlı akıcı çubuk
        RowLayout {
            visible: !StyleTokens.osdSegmented
            anchors.fill: parent
            anchors.leftMargin: Theme.spacingMedium
            anchors.rightMargin: Theme.spacingMedium
            spacing: Theme.spacingSmall

            Text {
                text: root.osdMode === "brightness"
                    ? I18n.t("󰃠 Parlaklık", "󰃠 Bright")
                    : (root.isMutedAudio ? I18n.t("󰝟 Sessiz", "󰝟 Muted") : I18n.t("󰕾 Ses", "󰕾 Vol"))
                color: root.isMutedAudio ? Theme.danger : Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 6
                radius: 3
                color: Theme.surface2

                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    radius: parent.radius
                    color: root.isMutedAudio ? Theme.danger : Theme.accent
                    width: parent.width * root.levelRatio

                    Behavior on width {
                        enabled: !Theme.reduceMotion
                        NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
                    }
                }
            }

            Text {
                text: Math.round(root.levelRatio * 100) + "%"
                color: Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                Layout.preferredWidth: 36
                horizontalAlignment: Text.AlignRight
            }
        }
    }
}
