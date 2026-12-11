import QtQuick
import QtQuick.Layouts
import "../../services"
import "."

Item {
    id: root

    Rectangle {
        id: dockCard
        anchors {
            top: parent.top
            topMargin: AIState.isOpen ? Theme.panelTopMargin : Math.max(0, Theme.panelTopMargin - 16)
            right: parent.right
            rightMargin: Theme.panelRightMargin
        }
        implicitWidth: AIState.expanded ? 680 : 460
        implicitHeight: AIState.expanded ? 660 : 560
        color: Theme.bgPanel
        radius: 0
        border.color: Theme.borderFocus
        border.width: 1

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

        // Üst 2px keskin Gotham vurgu hattı
        Rectangle {
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 2
            color: Theme.accent
        }

        MouseArea {
            anchors.fill: parent
            preventStealing: true
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 1
            anchors.topMargin: 2
            spacing: 0

            // Taktiksel Üst Başlık
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 40
                color: Theme.bgDark

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰧑  THORNHILL"
                        color: Theme.accent
                        font.family: Theme.fontDisplay
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.8
                        Layout.fillWidth: true
                    }

                    Text {
                        text: AIState.isStreaming
                            ? I18n.t("AKIŞTA", "STREAMING")
                            : (AIState.effectiveBackend !== "none" ? I18n.t("HAZIR", "READY") : I18n.t("ÇEVRİMDIŞI", "OFFLINE"))
                        color: AIState.isStreaming ? Theme.accent : (AIState.effectiveBackend !== "none" ? Theme.success : Theme.textMuted)
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    // Genişlet / Daralt
                    Rectangle {
                        width: 24; height: 24; radius: 0
                        color: expMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: AIState.expanded ? "󰁌" : "󰁃"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: expMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.expanded = !AIState.expanded }
                    }

                    // Servisleri Yenile
                    Rectangle {
                        width: 24; height: 24; radius: 0
                        color: refMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "󰑐"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: refMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.refreshServices() }
                    }

                    // Yeni Sohbet
                    Rectangle {
                        visible: AIState.messages.length > 0
                        width: 24; height: 24; radius: 0
                        color: newMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "󰆴"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 12 }
                        MouseArea { id: newMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: AIState.newChat() }
                    }

                    // Kapat
                    Rectangle {
                        width: 24; height: 24; radius: 0
                        color: clsMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "✕"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 11 }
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
