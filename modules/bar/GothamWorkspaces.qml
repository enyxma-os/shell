import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../../services"

RowLayout {
    id: root
    spacing: 3

    Repeater {
        model: HyprlandState.workspaceSlots

        Rectangle {
            id: wsCell
            required property var modelData
            readonly property int wsId: modelData ? modelData.id : 0
            readonly property bool isFocused: wsId === HyprlandState.focusedWorkspaceId
            readonly property bool isOccupied: HyprlandState.isOccupied(wsId)

            implicitWidth: 26
            implicitHeight: 20
            radius: 0

            // Zemin: Odakliysa kehribar dolgu, doluysa grafit zemin, bossa seffaf
            color: isFocused
                ? Theme.accent
                : (isOccupied
                    ? (cellMouse.containsMouse ? Theme.surfaceActive : Theme.surface1)
                    : (cellMouse.containsMouse ? Theme.surfaceHover : "transparent"))

            // Cerceve: Odakliysa kehribar, doluysa belirgin grafit, bossa soluk grafit
            border.color: isFocused
                ? Theme.accent
                : (isOccupied ? Theme.borderSubtle : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35))
            border.width: 1

            // Sayisal hucre metni: 01, 02 ve benzeri
            Text {
                anchors.centerIn: parent
                text: wsCell.wsId < 10 ? ("0" + wsCell.wsId) : ("" + wsCell.wsId)
                color: wsCell.isFocused
                    ? Theme.accentOn
                    : (wsCell.isOccupied ? Theme.textPrimary : Theme.textMuted)
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: wsCell.isFocused || wsCell.isOccupied
            }

            // Dolu calisma alani durum isareti: sag ustte 3x3 piksel kehribar ledi
            Rectangle {
                visible: wsCell.isOccupied && !wsCell.isFocused
                anchors {
                    top: parent.top
                    right: parent.right
                    margins: 2
                }
                width: 3
                height: 3
                radius: 0
                color: Theme.accent
            }

            MouseArea {
                id: cellMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (wsCell.wsId > 0) {
                        HyprlandState.switchWorkspace(wsCell.wsId)
                    }
                }
            }
        }
    }

    // Ozel calisma alani (SUPER + M / magic) rozeti — yalnizca dolu veya aktifken gorunur
    Rectangle {
        id: magicCell
        visible: HyprlandState.magicWindowCount > 0 || HyprlandState.magicActive
        implicitWidth: magicRow.implicitWidth + 10
        implicitHeight: 20
        radius: 0
        color: HyprlandState.magicActive
            ? Theme.accent
            : (magicMouse.containsMouse ? Theme.surfaceActive : Theme.surface1)
        border.color: Theme.accent
        border.width: 1

        Row {
            id: magicRow
            anchors.centerIn: parent
            spacing: 4
            Text {
                text: "✦"
                color: HyprlandState.magicActive ? Theme.accentOn : Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: 9
            }
            Text {
                text: String(HyprlandState.magicWindowCount)
                color: HyprlandState.magicActive ? Theme.accentOn : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
            }
        }

        MouseArea {
            id: magicMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: HyprlandState.toggleMagic()
        }
    }
}
