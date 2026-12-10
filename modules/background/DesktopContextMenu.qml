import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * DesktopContextMenu — Bos masaustune sag tiklaninca acilan Enyxma hizli menusu.
 *
 * Gotham 2.0 ve Dynamic 2.0 tokenlarina tam uyumlu, ekran kenarindan tasmayan,
 * kapaliyken sifir yuk tuketen overlay baglam menusu.
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-desktop-menu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (SystemState.desktopMenuVisible && visible)
        ? WlrKeyboardFocus.OnDemand
        : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: SystemState.desktopMenuVisible || menuHost.opacity > 0.01

    FocusScope {
        id: menuHost
        anchors.fill: parent
        focus: SystemState.desktopMenuVisible
        opacity: SystemState.desktopMenuVisible ? 1.0 : 0.0

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }

        Keys.onEscapePressed: (event) => {
            SystemState.closeDesktopMenu()
            event.accepted = true
        }

        // Disariya sol veya sag tiklayinca kapat
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: (mouse) => {
                if (mouse.button === Qt.RightButton) {
                    SystemState.openDesktopMenu(mouse.x, mouse.y)
                } else {
                    SystemState.closeDesktopMenu()
                }
            }
        }

        Rectangle {
            id: card
            readonly property real cardW: 248
            readonly property real cardH: contentCol.implicitHeight + 24

            width: cardW
            height: cardH
            x: Math.max(12, Math.min(SystemState.desktopMenuX, root.width - cardW - 12))
            y: Math.max(Theme.panelTopMargin, Math.min(SystemState.desktopMenuY, root.height - cardH - 12))
            radius: Theme.radiusPanel
            color: Theme.bgPanel
            border.width: Theme.borderWidth
            border.color: Theme.isGotham ? Theme.accent : Theme.borderSubtle
            clip: true

            scale: SystemState.desktopMenuVisible ? 1.0 : 0.96
            transformOrigin: Item.TopLeft
            Behavior on scale {
                enabled: !Theme.reduceMotion
                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
            }

            // Kart ici tiklamalar menuyu kapatmasin
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: {}
            }

            // Gotham ust vurgu cizgisi
            Rectangle {
                visible: Theme.isGotham
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 2
                color: Theme.accent
            }

            ColumnLayout {
                id: contentCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                spacing: 6

                // Ust baslik
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: Theme.isGotham
                            ? I18n.t("ENYXMA // MASAÜSTÜ", "ENYXMA // DESKTOP")
                            : I18n.t("✦ Masaüstü", "✦ Desktop")
                        color: Theme.accent
                        font.family: Theme.fontDisplay
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: Theme.isGotham ? 1.4 : 0.4
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: Theme.borderSubtle
                    }
                }

                // 2 Hizli Kart: Duvar Kagidi | Baslatici
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 2
                    spacing: 6

                    Repeater {
                        model: {
                            var _l = I18n.lang
                            return [
                                { id: "wallpaper", icon: "󰸉", label: I18n.t("Duvar Kağıdı", "Wallpaper") },
                                { id: "launcher",  icon: "󰍉", label: I18n.t("Başlatıcı", "Launcher") }
                            ]
                        }
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            height: 46
                            radius: Theme.radiusSmall
                            color: topTileMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.width: 1
                            border.color: topTileMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle

                            Column {
                                anchors.centerIn: parent
                                spacing: 2
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData.icon
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: 14
                                }
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData.label
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }

                            MouseArea {
                                id: topTileMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeDesktopMenu()
                                    if (modelData.id === "wallpaper") WallpaperState.openPicker()
                                    else LauncherState.open("apps")
                                }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                // Ana Eylem Listesi
                Repeater {
                    model: {
                        var _l = I18n.lang
                        return [
                            { id: "terminal", icon: "󰆍", label: I18n.t("Terminal Aç", "Open Terminal"),           hint: "SUPER+↵" },
                            { id: "cc",       icon: "󰕮", label: I18n.t("Kontrol Merkezi", "Control Center"),    hint: "SUPER+D" },
                            { id: "kit",      icon: "󰘳", label: I18n.t("Enyxma Kit", "Enyxma Kit"),             hint: "SUPER+K" },
                            { id: "settings", icon: "󰒓", label: I18n.t("Ayarlar", "Settings"),                  hint: "SUPER+I" },
                            { id: "record",   icon: "󰻃", label: I18n.t("Ekran Kaydı Stüdyosu", "Record Studio"), hint: "SUPER+ALT+R" },
                            { id: "reload",   icon: "󰑓", label: I18n.t("Hyprland Yenile", "Reload Hyprland"),   hint: "" }
                        ]
                    }
                    delegate: Rectangle {
                        required property var modelData
                        Layout.fillWidth: true
                        height: 30
                        radius: Theme.radiusSmall
                        color: rowMa.containsMouse ? Theme.surfaceHover : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: modelData.icon
                                color: rowMa.containsMouse ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 13
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData.label
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                elide: Text.ElideRight
                            }

                            Text {
                                visible: modelData.hint !== ""
                                text: modelData.hint
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                            }
                        }

                        MouseArea {
                            id: rowMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                SystemState.closeDesktopMenu()
                                if (modelData.id === "terminal") {
                                    var pref = (SettingsState && SettingsState.defaultTerminal === "foot") ? "foot" : "kitty"
                                    Quickshell.execDetached(["sh", "-c", "for t in \"$1\" kitty foot alacritty wezterm ghostty; do command -v \"$t\" >/dev/null 2>&1 && exec \"$t\"; done", "_", pref])
                                } else if (modelData.id === "cc") {
                                    SystemState.openControlCenter()
                                } else if (modelData.id === "kit") {
                                    KitState.open("keys")
                                } else if (modelData.id === "settings") {
                                    SettingsState.open("")
                                } else if (modelData.id === "record") {
                                    Quickshell.execDetached(["sh", "-c", "command -v enyxma-record >/dev/null 2>&1 && enyxma-record panel toggle || true"])
                                } else if (modelData.id === "reload") {
                                    Quickshell.execDetached(["hyprctl", "reload"])
                                }
                            }
                        }
                    }
                }

                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                // Alt Guc & Oturum Seridi
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: {
                            var _l = I18n.lang
                            return [
                                { id: "lock",    icon: "󰌾", label: I18n.t("Kilitle", "Lock") },
                                { id: "session", icon: "󰐥", label: I18n.t("Oturum", "Power") }
                            ]
                        }
                        delegate: Rectangle {
                            required property var modelData
                            Layout.fillWidth: true
                            height: 28
                            radius: Theme.radiusSmall
                            color: pwrMa.containsMouse ? (modelData.id === "session" ? Theme.danger : Theme.surfaceHover) : Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            Row {
                                anchors.centerIn: parent
                                spacing: 5
                                Text {
                                    text: modelData.icon
                                    color: (pwrMa.containsMouse && modelData.id === "session") ? "#ffffff" : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 11
                                }
                                Text {
                                    text: modelData.label
                                    color: (pwrMa.containsMouse && modelData.id === "session") ? "#ffffff" : Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }

                            MouseArea {
                                id: pwrMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeDesktopMenu()
                                    if (modelData.id === "lock") {
                                        Quickshell.execDetached(["hyprlock"])
                                    } else {
                                        SystemState.openSessionMenu()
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
