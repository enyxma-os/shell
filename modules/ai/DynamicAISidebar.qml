import QtQuick
import QtQuick.Layouts
import "../../services"
import "."

Item {
    id: root

    Rectangle {
        id: mainCard
        anchors {
            top: parent.top
            topMargin: AIState.isOpen ? Theme.panelTopMargin : Math.max(0, Theme.panelTopMargin - 16)
            right: parent.right
            rightMargin: Theme.panelRightMargin
        }
        implicitWidth: AIState.expanded ? 672 : 452
        implicitHeight: AIState.expanded ? 652 : 552
        color: Theme.bgPanel
        radius: Theme.radiusPanel
        border.color: Theme.borderSubtle
        border.width: Theme.borderWidth
        clip: true

        Behavior on implicitWidth {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
        }

        Behavior on implicitHeight {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
        }

        Behavior on anchors.topMargin {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
        }

        MouseArea {
            anchors.fill: parent
            preventStealing: true
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 0

            // Dinamik Başlık Şeridi
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 44
                color: Theme.surface1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰧑  Thornhill"
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: 13
                        font.bold: true
                        Layout.fillWidth: true
                    }

                    Text {
                        text: AIState.isStreaming
                            ? I18n.t("Akışta", "Streaming")
                            : (AIState.effectiveBackend !== "none" ? I18n.t("Hazır", "Ready") : I18n.t("Çevrimdışı", "Offline"))
                        color: AIState.isStreaming ? Theme.accent : (AIState.effectiveBackend !== "none" ? Theme.success : Theme.textMuted)
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Rectangle {
                        width: 26; height: 26; radius: 13
                        color: expMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: AIState.expanded ? "󰁌" : "󰁃"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: expMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.expanded = !AIState.expanded }
                    }

                    Rectangle {
                        width: 26; height: 26; radius: 13
                        color: refMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "󰑐"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: refMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.refreshServices() }
                    }

                    Rectangle {
                        visible: AIState.messages.length > 0
                        width: 26; height: 26; radius: 13
                        color: newMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "󰆴"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: newMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.newChat() }
                    }

                    Rectangle {
                        width: 26; height: 26; radius: 13
                        color: clsMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "✕"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                        MouseArea { id: clsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.close() }
                    }
                }

                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 1
                    color: Theme.borderSubtle
                }
            }

            ChatTab {
                Layout.fillWidth: true
                Layout.fillHeight: true
            }
        }
    }
}
