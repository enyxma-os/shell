import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import "../../services"

/**
 * Workspaces — Tek Dosyalı Çalışma Alanı ve Özel Alan (Magic) Göstergesi.
 * Hem Solid numaralı hücre hem Glass genişleyen hap stilinde dolu alanları gösterir.
 */
RowLayout {
    id: root
    spacing: StyleTokens.workspaceStyle === "cells" ? 3 : Theme.spacingXS

    readonly property bool cellMode: StyleTokens.workspaceStyle === "cells"

    Repeater {
        model: HyprlandState.workspaceSlots

        Rectangle {
            id: wsItem
            required property var modelData
            readonly property int wsId: modelData ? modelData.id : 0
            readonly property bool isFocused: wsId === HyprlandState.focusedWorkspaceId
            readonly property bool isOccupied: HyprlandState.isOccupied(wsId)

            implicitWidth: root.cellMode ? Theme.scaled(28) : (isFocused ? Theme.scaled(28) : (isOccupied ? Theme.scaled(14) : Theme.scaled(10)))
            implicitHeight: root.cellMode ? Theme.scaled(22) : Theme.scaled(10)
            radius: root.cellMode ? 0 : (height / 2)

            color: isFocused
                ? Theme.accent
                : (isOccupied
                    ? (wsMouse.containsMouse ? Theme.surfaceActive : (root.cellMode ? Theme.surface1 : Theme.textSecondary))
                    : (wsMouse.containsMouse ? Theme.surfaceHover : (root.cellMode ? "transparent" : Theme.surface1)))

            border.color: isFocused
                ? Theme.accent
                : (isOccupied ? Theme.borderSubtle : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35))
            border.width: 1

            Behavior on implicitWidth {
                enabled: !root.cellMode && !Theme.reduceMotion
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
            }

            Behavior on color {
                enabled: !root.cellMode && !Theme.reduceMotion
                ColorAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
            }

            Text {
                visible: root.cellMode
                anchors.centerIn: parent
                text: wsItem.wsId < 10 ? ("0" + wsItem.wsId) : ("" + wsItem.wsId)
                color: wsItem.isFocused
                    ? Theme.accentOn
                    : (wsItem.isOccupied ? Theme.textPrimary : Theme.textMuted)
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: wsItem.isFocused || wsItem.isOccupied
            }

            Rectangle {
                visible: root.cellMode && wsItem.isOccupied && !wsItem.isFocused
                anchors { top: parent.top; right: parent.right; margins: 2 }
                width: 3
                height: 3
                radius: 0
                color: Theme.accent
            }

            MouseArea {
                id: wsMouse
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: (m) => {
                    if (m.button === Qt.RightButton) {
                        OverviewState.toggle()
                    } else if (wsItem.wsId > 0) {
                        HyprlandState.switchWorkspace(wsItem.wsId)
                    }
                }
            }
        }
    }

    // Özel çalışma alanı (SUPER + M / magic) rozeti
    Rectangle {
        id: magicBadge
        visible: HyprlandState.magicWindowCount > 0 || HyprlandState.magicActive
        implicitWidth: magicRow.implicitWidth + (root.cellMode ? 12 : 14)
        implicitHeight: root.cellMode ? Theme.scaled(22) : Theme.scaled(20)
        radius: root.cellMode ? 0 : (height / 2)
        color: HyprlandState.magicActive
            ? Theme.accent
            : (magicMouse.containsMouse ? Theme.surfaceActive : Theme.surface1)
        border.color: Theme.accent
        border.width: Theme.borderWidth

        Row {
            id: magicRow
            anchors.centerIn: parent
            spacing: root.cellMode ? 4 : 3

            Text {
                text: "✦"
                color: HyprlandState.magicActive ? Theme.accentOn : Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
            }
            Text {
                text: String(HyprlandState.magicWindowCount)
                color: HyprlandState.magicActive ? Theme.accentOn : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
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
