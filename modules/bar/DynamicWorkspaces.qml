import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../../services"

RowLayout {
    id: root
    spacing: Theme.spacingXS

    Repeater {
        model: HyprlandState.workspaceSlots

        Rectangle {
            id: wsItem
            required property var modelData
            readonly property int wsId: modelData ? modelData.id : 0
            readonly property bool isFocused: wsId === HyprlandState.focusedWorkspaceId

            implicitWidth: isFocused ? 28 : 10
            implicitHeight: 10
            radius: height / 2

            color: isFocused ? Theme.accent : (wsMouse.containsMouse ? Theme.surfaceHover : Theme.surface1)
            border.color: isFocused ? Theme.accent : Theme.borderSubtle
            border.width: Theme.borderWidth

            Behavior on implicitWidth {
                enabled: !Theme.reduceMotion
                NumberAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutQuint
                }
            }

            Behavior on color {
                enabled: !Theme.reduceMotion
                ColorAnimation {
                    duration: Theme.animNormal
                    easing.type: Easing.OutQuint
                }
            }

            MouseArea {
                id: wsMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (wsItem.wsId > 0) {
                        HyprlandState.switchWorkspace(wsItem.wsId)
                    }
                }
            }
        }
    }

    // Ozel calisma alani (SUPER + M / magic) kapsulu — yalnizca dolu veya aktifken gorunur
    Rectangle {
        id: magicPill
        visible: HyprlandState.magicWindowCount > 0 || HyprlandState.magicActive
        implicitWidth: dynMagicRow.implicitWidth + 12
        implicitHeight: 18
        radius: height / 2
        color: HyprlandState.magicActive
            ? Theme.accent
            : (dynMagicMouse.containsMouse ? Theme.surfaceHover : Theme.surface1)
        border.color: Theme.accent
        border.width: Theme.borderWidth

        Row {
            id: dynMagicRow
            anchors.centerIn: parent
            spacing: 3
            Text {
                text: "✦"
                color: HyprlandState.magicActive ? Theme.textOnAccent : Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 9
            }
            Text {
                text: String(HyprlandState.magicWindowCount)
                color: HyprlandState.magicActive ? Theme.textOnAccent : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
            }
        }

        MouseArea {
            id: dynMagicMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: HyprlandState.toggleMagic()
        }
    }
}
