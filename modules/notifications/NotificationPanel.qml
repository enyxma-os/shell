import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * NotificationPanel — Tek Dosyalı Token Tabanlı Bildirim Merkezi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-notifications"
    isOpen: NotificationState.isPanelOpen
    onCloseRequested: NotificationState.close()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                isOpen: NotificationState.isPanelOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthCompact
                contentHeight: contentCol.implicitHeight
                maxCardHeight: Math.max(240, parent.height - Theme.barHeight - 28)

                ColumnLayout {
                    id: contentCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰂚"
                        title: I18n.t("Bildirimler", "Notifications")
                        subtitle: NotificationState.notifications.length > 0
                            ? (NotificationState.notifications.length + " " + I18n.t("kayıt", "items"))
                            : ""
                        onCloseClicked: NotificationState.close()

                        Rectangle {
                            visible: NotificationState.notifications.length > 0
                            implicitWidth: clearTxt.implicitWidth + 14
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: clearMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                            border.color: clearMa.containsMouse ? Theme.danger : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                id: clearTxt
                                anchors.centerIn: parent
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Temizle", "Clear")) : I18n.t("Temizle", "Clear")
                                color: clearMa.containsMouse ? Theme.danger : Theme.textSecondary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            MouseArea {
                                id: clearMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationState.clearAll()
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        implicitHeight: 74
                        visible: NotificationState.notifications.length === 0
                        spacing: 6

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: "󰂚"
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontPx(22)
                        }

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: I18n.t("Yeni bildirim yok", "No notifications")
                            color: Theme.textMuted
                            font.family: Theme.fontPanelBody
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    Flickable {
                        Layout.fillWidth: true
                        implicitHeight: Math.min(380, listCol.implicitHeight)
                        contentHeight: listCol.implicitHeight
                        clip: true
                        interactive: listCol.implicitHeight > 380
                        boundsBehavior: Flickable.StopAtBounds
                        visible: NotificationState.notifications.length > 0

                        ColumnLayout {
                            id: listCol
                            width: parent.width
                            spacing: Theme.spacingXS

                            Repeater {
                                model: NotificationState.notifications

                                delegate: Rectangle {
                                    id: notifDelegate
                                    required property var modelData
                                    required property int index

                                    Layout.fillWidth: true
                                    implicitHeight: notifCardCol.implicitHeight + Theme.spacingSmall * 2
                                    radius: Theme.radiusWidget
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth
                                    clip: true

                                    Rectangle {
                                        visible: Theme.hasLeftAccentBar
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        width: 3
                                        color: Theme.accent
                                    }

                                    ColumnLayout {
                                        id: notifCardCol
                                        anchors {
                                            top: parent.top
                                            left: parent.left
                                            right: parent.right
                                            topMargin: Theme.spacingSmall
                                            rightMargin: Theme.spacingSmall
                                            bottomMargin: Theme.spacingSmall
                                            leftMargin: Theme.hasLeftAccentBar ? (Theme.spacingSmall + 4) : Theme.spacingSmall
                                        }
                                        spacing: 2

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: Theme.spacingSmall

                                            Text {
                                                text: Theme.uppercaseLabels
                                                    ? I18n.upper(notifDelegate.modelData.appName || "")
                                                    : (notifDelegate.modelData.appName || "")
                                                color: Theme.accent
                                                font.family: Theme.fontPanelBody
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: true
                                                Layout.fillWidth: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                text: notifDelegate.modelData.time || ""
                                                color: Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }

                                            Rectangle {
                                                implicitHeight: Theme.scaled(20)
                                                implicitWidth: Theme.scaled(20)
                                                radius: Math.min(9, Theme.radiusPill)
                                                color: itemCloseMa.containsMouse ? Theme.surfaceHover : "transparent"

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: Theme.closeGlyph
                                                    color: itemCloseMa.containsMouse ? Theme.danger : Theme.textMuted
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: Theme.fontSizeXS
                                                }

                                                MouseArea {
                                                    id: itemCloseMa
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: NotificationState.dismissNotification(notifDelegate.modelData.id)
                                                }
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: notifDelegate.modelData.summary || ""
                                            color: Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                            elide: Text.ElideRight
                                            visible: text.length > 0
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: notifDelegate.modelData.body || ""
                                            color: Theme.textSecondary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            elide: Text.ElideRight
                                            maximumLineCount: 2
                                            wrapMode: Text.Wrap
                                            visible: text.length > 0
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            visible: notifDelegate.modelData.actions && notifDelegate.modelData.actions.length > 0

                                            Repeater {
                                                model: notifDelegate.modelData.actions || []

                                                delegate: Rectangle {
                                                    id: actionDelegate
                                                    required property var modelData
                                                    implicitHeight: 22
                                                    implicitWidth: actLabel.implicitWidth + 14
                                                    radius: Theme.radiusSmall
                                                    color: actBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                                    border.color: actBtnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                                    border.width: Theme.borderWidth

                                                    Text {
                                                        id: actLabel
                                                        anchors.centerIn: parent
                                                        text: actionDelegate.modelData.text || actionDelegate.modelData.identifier
                                                        color: Theme.accent
                                                        font.family: Theme.fontPanelBody
                                                        font.pixelSize: Theme.fontSizeXS
                                                        font.bold: true
                                                    }

                                                    MouseArea {
                                                        id: actBtnMa
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: NotificationState.invokeAction(notifDelegate.modelData.id, actionDelegate.modelData.identifier)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
