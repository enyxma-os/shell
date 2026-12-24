import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * SessionPanel — Enyxma OS Oturum & Güç Menüsü.
 *
 * - Tembel yükleme (EnyxmaOverlayWindow): kapalıyken 0 MB RAM
 * - Solid ve Glass yüzey profili uyumu
 * - Klavye gezintisi: ←/→/Tab, Enter, 1-5 hızlı tuşlar, Esc
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-session"
    isOpen: SystemState.isSessionMenuOpen
    exclusiveFocus: true
    scrimOpacity: 0.68
    onCloseRequested: SystemState.closeSessionMenu()

    contentComponent: sessionModalComponent

    Component {
        id: sessionModalComponent

        Item {
            id: modalRoot
            anchors.fill: parent
            focus: true

            property int selectedIndex: 0

            readonly property var actions: [
                { id: "lock",     key: "1", icon: "󰌾", label: I18n.t("KİLİTLE", "LOCK"),          danger: false },
                { id: "suspend",  key: "2", icon: "󰤄", label: I18n.t("ASKIYA AL", "SUSPEND"),     danger: false },
                { id: "logout",   key: "3", icon: "󰍃", label: I18n.t("OTURUMU KAPAT", "LOGOUT"), danger: false },
                { id: "reboot",   key: "4", icon: "󰜉", label: I18n.t("YENİDEN BAŞLAT", "REBOOT"),danger: true  },
                { id: "shutdown", key: "5", icon: "󰐥", label: I18n.t("KAPAT", "SHUTDOWN"),        danger: true  }
            ]

            function runAction(actionId) {
                SystemState.closeSessionMenu()
                switch (actionId) {
                case "lock":
                    Quickshell.execDetached(["enyxma-lock"])
                    break
                case "suspend":
                    Quickshell.execDetached(["systemctl", "suspend"])
                    break
                case "logout":
                    Quickshell.execDetached(["enyxma-logout"])
                    break
                case "reboot":
                    Quickshell.execDetached(["systemctl", "reboot"])
                    break
                case "shutdown":
                    Quickshell.execDetached(["systemctl", "poweroff"])
                    break
                }
            }

            Component.onCompleted: modalRoot.forceActiveFocus()

            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Escape) {
                    SystemState.closeSessionMenu()
                    event.accepted = true
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab
                           || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) {
                    modalRoot.selectedIndex = (modalRoot.selectedIndex - 1 + modalRoot.actions.length) % modalRoot.actions.length
                    event.accepted = true
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab) {
                    modalRoot.selectedIndex = (modalRoot.selectedIndex + 1) % modalRoot.actions.length
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                    modalRoot.runAction(modalRoot.actions[modalRoot.selectedIndex].id)
                    event.accepted = true
                } else if (event.key >= Qt.Key_1 && event.key <= Qt.Key_5) {
                    var idx = event.key - Qt.Key_1
                    modalRoot.runAction(modalRoot.actions[idx].id)
                    event.accepted = true
                }
            }

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: Math.min(parent.width - 64, Theme.scaled(780))
                implicitHeight: mainCol.implicitHeight + 36
                radius: StyleTokens.isSolid ? 0 : Theme.radiusPanel
                color: Theme.bgPanel
                border.color: Theme.panelBorder
                border.width: 1
                clip: true

                // Solid üst 2px vurgu çizgisi
                Rectangle {
                    visible: StyleTokens.isSolid
                    anchors { top: parent.top; left: parent.left; right: parent.right }
                    height: 2
                    color: Theme.accent
                }

                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: mainCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                        margins: 20
                    }
                    spacing: 16

                    // Üst Başlık
                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: StyleTokens.isSolid ? I18n.t("ENYXMA // OTURUM", "ENYXMA // SESSION") : I18n.t("Oturum ve Güç", "Session & Power")
                            color: StyleTokens.isSolid ? Theme.accent : Theme.textPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: Theme.fontSizeNormal
                            font.bold: true
                            font.letterSpacing: StyleTokens.isSolid ? 1.5 : 0.4
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            visible: SystemState.uptime.length > 0
                            text: I18n.t("ÇALIŞMA: ", "UPTIME: ") + SystemState.uptime
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }
                    }

                    // 5 Oturum Kartı
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: StyleTokens.isSolid ? 8 : 10

                        Repeater {
                            model: modalRoot.actions

                            delegate: Rectangle {
                                id: actionCard
                                required property var modelData
                                required property int index

                                readonly property bool active: modalRoot.selectedIndex === actionCard.index || cardMa.containsMouse
                                readonly property color accentTone: modelData.danger ? Theme.danger : Theme.accent

                                Layout.fillWidth: true
                                Layout.preferredHeight: Theme.scaled(120)
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusWidget
                                color: actionCard.active ? Theme.surfaceActive : Theme.surface1
                                border.width: 1
                                border.color: (actionCard.active && !StyleTokens.isSolid) ? actionCard.accentTone : Theme.borderSubtle

                                Rectangle {
                                    visible: actionCard.active && StyleTokens.isSolid
                                    anchors {
                                        left: parent.left
                                        right: parent.right
                                        top: parent.top
                                    }
                                    height: 2
                                    color: actionCard.accentTone
                                }

                                scale: (actionCard.active && !StyleTokens.isSolid) ? 1.03 : 1.0

                                Behavior on scale {
                                    enabled: !Theme.reduceMotion
                                    NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
                                }

                                Behavior on border.color {
                                    enabled: !Theme.reduceMotion
                                    ColorAnimation { duration: Theme.animFast }
                                }

                                // Kısayol Numarası [1..5]
                                Text {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 8
                                    text: actionCard.modelData.key
                                    color: actionCard.active ? actionCard.accentTone : Theme.textMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 10

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: actionCard.modelData.icon
                                        color: actionCard.active ? actionCard.accentTone : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontPx(28)
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: actionCard.modelData.label
                                        color: actionCard.active ? actionCard.accentTone : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                        font.letterSpacing: 0.8
                                    }
                                }

                                MouseArea {
                                    id: cardMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: modalRoot.selectedIndex = actionCard.index
                                    onClicked: modalRoot.runAction(actionCard.modelData.id)
                                }
                            }
                        }
                    }

                    // Alt İpucu
                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: I18n.t("1-5 HIZLI SEÇİM   ·   ← → GEZİN   ·   ENTER ONAYLA   ·   ESC KAPAT", "1-5 QUICK SELECT   ·   ← → NAVIGATE   ·   ENTER CONFIRM   ·   ESC CLOSE")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.letterSpacing: 1
                    }
                }
            }
        }
    }
}
