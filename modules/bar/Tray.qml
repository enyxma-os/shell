import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import "../../services"

/**
 * Tray — Evrensel StatusNotifierItem (SNI) sistem tepsisi.
 *
 * - İkonları özgün durum renkleriyle çizer; aktif/pasif/dikkat durumlarını
 *   (örn. Bluetooth açık/kapalı, okunmamış rozet) bozmaz.
 * - SNI standardına uygun sol tık (onlyMenu desteği), sağ tık menü,
 *   orta tık ikincil eylem ve fare tekerleği (scroll) desteği sunar.
 * - Üzerine gelindiğinde hafif tek paylaşımlı PopupWindow ile uygulama ipucu gösterir.
 */
Item {
    id: root

    readonly property int itemCount: (SystemTray.items && SystemTray.items.values)
        ? SystemTray.items.values.length
        : 0
    readonly property bool hasItems: itemCount > 0

    property Item hoveredCell: null
    property var hoveredItem: null

    readonly property string tooltipHeading: {
        if (!hoveredItem) return ""
        var t = String(hoveredItem.tooltipTitle || "").trim()
        if (t.length > 0) return t
        var title = String(hoveredItem.title || "").trim()
        if (title.length > 0) return title
        return String(hoveredItem.id || "").trim()
    }

    readonly property string tooltipBody: {
        if (!hoveredItem) return ""
        var desc = String(hoveredItem.tooltipDescription || "").trim()
        if (desc.length === 0 || desc === tooltipHeading) return ""
        return desc
    }

    implicitWidth: hasItems ? trayContainer.implicitWidth : 0
    implicitHeight: StyleTokens.isSolid ? (parent ? parent.height : (Theme.barHeight - 1)) : Math.max(24, Theme.barHeight - 8)

    Rectangle {
        id: trayContainer
        anchors.fill: parent
        implicitWidth: trayRow.implicitWidth + (StyleTokens.isSolid ? 12 : 16)
        implicitHeight: root.implicitHeight
        radius: StyleTokens.isSolid ? 0 : (height / 2)
        color: StyleTokens.isSolid ? "transparent" : Theme.surface1
        border.color: StyleTokens.isSolid ? "transparent" : Theme.borderSubtle
        border.width: StyleTokens.isSolid ? 0 : Theme.borderWidth

        RowLayout {
            id: trayRow
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: StyleTokens.isSolid ? 2 : 6

            Repeater {
                model: SystemTray.items

                delegate: Rectangle {
                    id: trayCell
                    required property var modelData

                    readonly property bool hovered: cellMa.containsMouse
                    readonly property bool isPassive: !!(trayCell.modelData && trayCell.modelData.status === Status.Passive)
                    readonly property bool needsAttention: !!(trayCell.modelData && trayCell.modelData.status === Status.NeedsAttention)

                    Layout.preferredWidth: StyleTokens.isSolid ? 28 : 22
                    Layout.fillHeight: StyleTokens.isSolid
                    Layout.preferredHeight: StyleTokens.isSolid ? -1 : 22
                    radius: StyleTokens.isSolid ? 0 : 11
                    color: trayCell.hovered ? Theme.surfaceHover : "transparent"
                    visible: !!trayCell.modelData

                    Behavior on color {
                        enabled: !Theme.reduceMotion
                        ColorAnimation { duration: Theme.animFast }
                    }

                    // Solid profil aktif hover alt vurgu çizgisi
                    Rectangle {
                        visible: StyleTokens.isSolid && trayCell.hovered
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 2
                        color: Theme.accent
                    }

                    // Özgün renkli SNI ikonu (durum renklerini korur)
                    Image {
                        id: trayIcon
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        sourceSize.width: 32
                        sourceSize.height: 32
                        source: trayCell.modelData?.icon ?? ""
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        visible: status === Image.Ready
                        opacity: (trayCell.isPassive && !trayCell.hovered) ? 0.55 : 1.0

                        Behavior on opacity {
                            enabled: !Theme.reduceMotion
                            NumberAnimation { duration: Theme.animFast }
                        }
                    }

                    // Yedek gösterge (ikon yüklenemezse)
                    Text {
                        anchors.centerIn: parent
                        visible: !!(trayCell.modelData && trayIcon.status !== Image.Ready)
                        text: "•"
                        color: trayCell.hovered ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    // SNI NeedsAttention rozeti
                    Rectangle {
                        visible: trayCell.needsAttention
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: StyleTokens.isSolid ? 6 : 2
                        anchors.rightMargin: StyleTokens.isSolid ? 5 : 2
                        width: 5
                        height: 5
                        radius: StyleTokens.isSolid ? 0 : 3
                        color: Theme.accent
                    }

                    QsMenuAnchor {
                        id: menuAnchor
                        menu: trayCell.modelData ? trayCell.modelData.menu : null
                        anchor.window: trayCell.QsWindow.window
                        anchor.item: trayCell
                        anchor.edges: Edges.Bottom
                        anchor.gravity: Edges.Bottom
                    }

                    MouseArea {
                        id: cellMa
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor

                        onEntered: {
                            root.hoveredCell = trayCell
                            root.hoveredItem = trayCell.modelData
                        }

                        onExited: {
                            if (root.hoveredCell === trayCell) {
                                root.hoveredCell = null
                                root.hoveredItem = null
                            }
                        }

                        onClicked: (mouse) => {
                            if (!trayCell.modelData) return
                            root.hoveredCell = null
                            root.hoveredItem = null
                            if (mouse.button === Qt.RightButton) {
                                if (trayCell.modelData.hasMenu) {
                                    menuAnchor.open()
                                } else {
                                    trayCell.modelData.activate()
                                }
                            } else if (mouse.button === Qt.MiddleButton) {
                                trayCell.modelData.secondaryActivate()
                            } else {
                                if (trayCell.modelData.onlyMenu && trayCell.modelData.hasMenu) {
                                    menuAnchor.open()
                                } else {
                                    trayCell.modelData.activate()
                                }
                            }
                        }

                        onWheel: (wheel) => {
                            if (!trayCell.modelData) return
                            var delta = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x
                            var horizontal = wheel.angleDelta.y === 0
                            if (delta !== 0) trayCell.modelData.scroll(delta, horizontal)
                        }
                    }

                    Component.onDestruction: {
                        if (root.hoveredCell === trayCell) {
                            root.hoveredCell = null
                            root.hoveredItem = null
                        }
                    }
                }
            }
        }
    }

    // Paylaşımlı hafif SNI ipucu penceresi
    PopupWindow {
        id: trayTooltip
        visible: root.hoveredCell !== null && root.tooltipHeading.length > 0
        color: "transparent"

        anchor.window: root.QsWindow.window
        anchor.item: root.hoveredCell
        anchor.edges: Edges.Bottom
        anchor.gravity: Edges.Bottom

        implicitWidth: Math.min(260, tipCol.implicitWidth + 20)
        implicitHeight: tipCol.implicitHeight + 12

        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 4
            color: Theme.bgGlass
            radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
            border.color: Theme.borderSubtle
            border.width: 1

            ColumnLayout {
                id: tipCol
                anchors.centerIn: parent
                spacing: 2

                Text {
                    text: root.tooltipHeading
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.maximumWidth: 236
                }

                Text {
                    visible: root.tooltipBody.length > 0
                    text: root.tooltipBody
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    elide: Text.ElideRight
                    Layout.maximumWidth: 236
                }
            }
        }
    }
}
