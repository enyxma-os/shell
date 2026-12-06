import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell.Services.SystemTray
import "../../services"

/**
 * Tray — Çift temalı StatusNotifierItem sistem tepsisi.
 *
 * - `hasItems` doğrudan `SystemTray.items.values.length` üzerinden okunur;
 *   `implicitWidth > 0` kilitlenmesinden kaynaklanan kaybolma hatasını giderir.
 * - Gotham 2.0: Tam boy kokpit hücresi + tek renk/kehribar hover uyumu.
 * - Dynamic: Tüm tepsi ikonları tek birleşik hap içinde, Matugen uyumlu yumuşak ton.
 */
Item {
    id: root

    readonly property int itemCount: (SystemTray.items && SystemTray.items.values)
        ? SystemTray.items.values.length
        : 0
    readonly property bool hasItems: itemCount > 0

    implicitWidth: hasItems ? trayContainer.implicitWidth : 0
    implicitHeight: Theme.isGotham ? (parent ? parent.height : (Theme.barHeight - 1)) : Math.max(24, Theme.barHeight - 8)

    Rectangle {
        id: trayContainer
        anchors.fill: parent
        implicitWidth: trayRow.implicitWidth + (Theme.isGotham ? 12 : 16)
        implicitHeight: root.implicitHeight
        radius: Theme.isGotham ? 0 : (height / 2)
        color: Theme.isGotham ? "transparent" : Theme.surface1
        border.color: Theme.isGotham ? "transparent" : Theme.borderSubtle
        border.width: Theme.isGotham ? 0 : Theme.borderWidth

        RowLayout {
            id: trayRow
            anchors.centerIn: parent
            spacing: Theme.isGotham ? 4 : 6

            Repeater {
                model: SystemTray.items

                delegate: Rectangle {
                    id: trayCell
                    required property var modelData

                    readonly property bool hovered: cellMa.containsMouse

                    Layout.preferredWidth: Theme.isGotham ? 28 : 22
                    Layout.fillHeight: Theme.isGotham
                    Layout.preferredHeight: Theme.isGotham ? -1 : 22
                    radius: Theme.isGotham ? 0 : 11
                    color: trayCell.hovered ? Theme.surfaceHover : "transparent"
                    visible: !!trayCell.modelData

                    Behavior on color {
                        enabled: !Theme.reduceMotion
                        ColorAnimation { duration: Theme.animFast }
                    }

                    // Gotham 2.0 aktif hover alt vurgu çizgisi
                    Rectangle {
                        visible: Theme.isGotham && trayCell.hovered
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 2
                        color: Theme.accent
                    }

                    Image {
                        id: trayIcon
                        anchors.centerIn: parent
                        width: 15
                        height: 15
                        sourceSize.width: 30
                        sourceSize.height: 30
                        source: trayCell.modelData?.icon ?? ""
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        visible: false
                    }

                    MultiEffect {
                        anchors.fill: trayIcon
                        source: trayIcon
                        visible: trayIcon.status === Image.Ready
                        saturation: Theme.isGotham ? -1.0 : (trayCell.hovered ? 0.0 : -0.65)
                        brightness: Theme.isGotham ? (trayCell.hovered ? 0.12 : 0.0) : 0.0
                        colorization: Theme.isGotham ? (trayCell.hovered ? 0.65 : 0.20) : 0.0
                        colorizationColor: trayCell.hovered ? Theme.accent : Theme.textPrimary
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !!(trayCell.modelData && trayIcon.status !== Image.Ready)
                        text: "•"
                        color: trayCell.hovered ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    MouseArea {
                        id: cellMa
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: (mouse) => {
                            if (!trayCell.modelData) return
                            if (mouse.button === Qt.RightButton) {
                                trayCell.modelData.display(trayCell, 0, trayCell.height)
                            } else if (mouse.button === Qt.MiddleButton) {
                                trayCell.modelData.secondaryActivate()
                            } else {
                                trayCell.modelData.activate()
                            }
                        }
                    }
                }
            }
        }
    }
}
