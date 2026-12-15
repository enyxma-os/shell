import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * PluginsTab — Yerlesik Enyxma modulleri, Enyxma Time ve yerel eklenti yuvasi.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    readonly property var builtinModules: {
        var _l = I18n.lang
        return [
            { prop: "enableAudioMixer",       icon: "󰓃", label: I18n.t("Ses Karıştırıcı", "Audio Mixer"),           desc: I18n.t("Uygulama bazlı ses düzeyi kontrolü", "Per-application volume control") },
            { prop: "enableBluetoothPanel",   icon: "󰂯", label: I18n.t("Bluetooth Yöneticisi", "Bluetooth Manager"), desc: I18n.t("Cihaz eşleştirme ve pil takibi", "Device pairing and battery tracking") },
            { prop: "enableWifiQr",           icon: "󰐲", label: I18n.t("Wi-Fi QR Paylaşımı", "Wi-Fi QR Sharing"),   desc: I18n.t("Aktif ağ için hızlı QR kodu üretimi", "Instant QR code generation for active Wi-Fi") },
            { prop: "enableFocusTimer",       icon: "󰔟", label: I18n.t("Odak Zamanlayıcı", "Focus Timer"),         desc: I18n.t("Üst çubuk Pomodoro çalışma ve mola sayacı", "Top bar Pomodoro work and break timer") },
            { prop: "enableContainerMonitor", icon: "󰡨", label: I18n.t("Konteyner İzleyici", "Container Monitor"),  desc: I18n.t("Docker ve Podman servis durumu", "Docker and Podman container status") }
        ]
    }

    SettingsGrid {
        id: grid

        // Kart 1: Yerlesik Moduller ve Enyxma Time
        SettingsCard {
            title: I18n.t("Yerleşik Eklenti Modülleri", "Built-in Module Toggles")
            subtitle: I18n.t("Enyxma Time ve yerleşik masaüstü modülleri", "Enyxma Time and built-in desktop modules")

            Rectangle {
                width: parent.width
                height: 54
                radius: root.r
                color: stOpenMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.color: stOpenMa.containsMouse ? Theme.accent : Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                    Text { text: "󰔟"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 18 }
                    Column {
                        Layout.fillWidth: true; spacing: 2
                        Text {
                            text: Theme.isGotham ? I18n.t("ENYXMA TIME · EKRAN SÜRESİ", "ENYXMA TIME · SCREEN TIME") : I18n.t("Enyxma Time · Ekran Süresi", "Enyxma Time · Screen Time")
                            color: Theme.textPrimary; font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily; font.pixelSize: 12; font.bold: true
                        }
                        Text {
                            text: I18n.t("Bugün aktif: ", "Active today: ") + ScreenTimeState.fmtCompact(ScreenTimeState.activeToday) + I18n.t(" · Halka grafik ve trend", " · Donut chart & trend")
                            color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight; width: parent.width
                        }
                    }
                    Rectangle {
                        implicitWidth: 58; implicitHeight: 26; radius: Theme.isGotham ? 0 : 6
                        color: Theme.surface1; border.color: stOpenMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                        Text { anchors.centerIn: parent; text: I18n.t("AÇ →", "OPEN →"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                    }
                }

                MouseArea {
                    id: stOpenMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: { SettingsState.close(); ScreenTimeState.open() }
                }
            }

            Repeater {
                model: root.builtinModules
                delegate: SettingsSwitchRow {
                    required property var modelData
                    width: parent.width
                    icon: modelData.icon
                    title: modelData.label
                    subtitle: modelData.desc
                    checked: !!SettingsState[modelData.prop]
                    onToggled: SettingsState.toggleBoolSetting(modelData.prop, modelData.label + I18n.t(" güncellendi", " updated"))
                }
            }
        }

        // Kart 2: Yerel Eklenti Yuvasi
        SettingsCard {
            title: I18n.t("Yerel Eklenti Yuvası", "Local Plugin Slot")
            subtitle: PluginState.pluginsDir

            headerRight: Row {
                spacing: 6
                Rectangle {
                    implicitWidth: 84; implicitHeight: 22; radius: Theme.isGotham ? 0 : 6
                    color: plOpenMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: plOpenMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("KLASÖRÜ AÇ", "OPEN FOLDER"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                    MouseArea { id: plOpenMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: PluginState.openPluginsDir() }
                }
                Rectangle {
                    implicitWidth: 58; implicitHeight: 22; radius: Theme.isGotham ? 0 : 6
                    color: plRefMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: plRefMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("YENİLE", "REFRESH"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                    MouseArea { id: plRefMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: PluginState.refresh() }
                }
            }

            Rectangle {
                width: parent.width; height: 48; radius: root.r
                visible: PluginState.plugins.length === 0
                color: Theme.surface2; border.color: Theme.borderSubtle; border.width: 1
                Text {
                    anchors.centerIn: parent
                    text: I18n.t("Özel eklenti bulunamadı", "No local plugins found")
                    color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 11
                }
            }

            Repeater {
                model: PluginState.plugins
                delegate: SettingsSwitchRow {
                    required property var modelData
                    width: parent.width
                    icon: "󰏗"
                    title: modelData.name
                    subtitle: (I18n.isEn && modelData.descriptionEn) ? modelData.descriptionEn : modelData.description
                    checked: SettingsState.isPluginEnabled(modelData.id)
                    onToggled: SettingsState.togglePluginEnabled(modelData.id, modelData.name)
                }
            }
        }
    }
}
