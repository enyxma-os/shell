import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * NotificationPopup — Tek Dosyalı Anlık Bildirim Kartı.
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-notify"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        right: true
    }

    readonly property bool showPopupCard: NotificationState.hasActivePopup && !NotificationState.routePopupToIsland

    margins {
        top: root.showPopupCard ? Theme.panelTopMargin : Math.max(0, Theme.panelTopMargin - 16)
        right: Theme.panelRightMargin
    }

    implicitWidth: StyleTokens.panelWidthCompact
    implicitHeight: card.implicitHeight
    color: "transparent"

    property real popupOpacity: root.showPopupCard ? 1.0 : 0.0
    Behavior on popupOpacity {
        enabled: !Theme.reduceMotion
        NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
    }

    Behavior on margins.top {
        enabled: !Theme.reduceMotion
        NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
    }

    visible: root.showPopupCard || root.popupOpacity > 0.0

    readonly property var popup: NotificationState.activePopup
    property var _lastPopup: null
    onPopupChanged: {
        if (popup) _lastPopup = popup
    }
    readonly property var displayPopup: popup || _lastPopup
    readonly property bool isCritical: !!displayPopup && displayPopup.urgency === NotificationUrgency.Critical

    Rectangle {
        id: card
        width: root.implicitWidth
        implicitHeight: contentCol.implicitHeight + Theme.spacingMedium * 2
        opacity: root.popupOpacity
        color: StyleTokens.isSolid ? Theme.bgPanel : Theme.bgGlass
        radius: Theme.radiusPanel
        border.color: root.isCritical ? Theme.danger : Theme.panelBorder
        border.width: root.isCritical ? 2 : Theme.borderWidth
        clip: true

        Rectangle {
            visible: Theme.hasLeftAccentBar
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: 3
            color: root.isCritical ? Theme.danger : Theme.accent
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: NotificationState.pauseAutoDismiss()
            onExited: NotificationState.resumeAutoDismiss()
        }

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: Theme.spacingMedium
                rightMargin: Theme.spacingMedium
                bottomMargin: Theme.spacingMedium
                leftMargin: Theme.hasLeftAccentBar ? (Theme.spacingMedium + 4) : Theme.spacingMedium
            }
            spacing: Theme.spacingSmall

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall

                Image {
                    Layout.alignment: Qt.AlignVCenter
                    visible: !!root.displayPopup && (root.displayPopup.appIcon || "").length > 0
                    source: root.displayPopup ? (root.displayPopup.appIcon || "") : ""
                    sourceSize.width: 16
                    sourceSize.height: 16
                    fillMode: Image.PreserveAspectFit
                }

                Text {
                    visible: !root.displayPopup || (root.displayPopup.appIcon || "").length === 0
                    text: root.isCritical ? "󰀨" : "󰂚"
                    color: root.isCritical ? Theme.danger : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                }

                Text {
                    text: {
                        var nm = root.displayPopup ? (root.displayPopup.appName || "") : ""
                        return Theme.uppercaseLabels ? I18n.upper(nm) : nm
                    }
                    color: Theme.textSecondary
                    font.family: Theme.fontPanelBody
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: root.displayPopup ? (root.displayPopup.time || "") : ""
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Rectangle {
                    implicitWidth: 22
                    implicitHeight: 22
                    radius: Theme.radiusSmall
                    color: dismissMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: dismissMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: Theme.borderWidth

                    Text {
                        anchors.centerIn: parent
                        text: Theme.closeGlyph
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }

                    MouseArea {
                        id: dismissMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: NotificationState.dismissPopup()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                text: root.displayPopup ? (root.displayPopup.summary || "") : ""
                color: Theme.textPrimary
                textFormat: Text.PlainText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeNormal
                font.bold: true
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                visible: text.length > 0
            }

            Text {
                Layout.fillWidth: true
                text: root.displayPopup ? (root.displayPopup.body || "") : ""
                color: Theme.textSecondary
                textFormat: Text.PlainText
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                visible: text.length > 0
            }

            Image {
                Layout.fillWidth: true
                Layout.preferredHeight: 120
                visible: !!root.displayPopup && (root.displayPopup.image || "").length > 0
                source: root.displayPopup ? (root.displayPopup.image || "") : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall
                visible: !!root.displayPopup && root.displayPopup.actions && root.displayPopup.actions.length > 0

                Repeater {
                    model: root.displayPopup ? root.displayPopup.actions : []
                    delegate: Rectangle {
                        id: popAct
                        required property var modelData
                        implicitHeight: 24
                        implicitWidth: popActTxt.implicitWidth + 16
                        radius: Theme.radiusSmall
                        color: popActMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                        border.color: popActMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Text {
                            id: popActTxt
                            anchors.centerIn: parent
                            text: popAct.modelData.text || popAct.modelData.identifier
                            color: Theme.textPrimary
                            font.family: Theme.fontPanelBody
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        MouseArea {
                            id: popActMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (root.displayPopup) {
                                    NotificationState.invokeAction(root.displayPopup.id, popAct.modelData.identifier)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
