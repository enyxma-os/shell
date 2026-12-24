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

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    readonly property var builtinModules: {
        var _l = I18n.lang
        return [
            { prop: "enableIsland",           icon: "󱂬", label: I18n.t("Enyxma Island Kokpit", "Enyxma Island Cockpit"), desc: I18n.t("Üst ortadan aşağı açılan dinamik kokpit — saat, medya, CAVA, sistem ve bildirimler", "Morphing top-center cockpit — clock, media, CAVA, system, and alerts") },
            { prop: "showScreenTime",         icon: "󰔟", label: I18n.t("Ekran Süresi", "Screen Time"),               desc: I18n.t("Uygulama kullanım istatistikleri ve üst çubuk sayacı", "Application usage statistics and top bar counter") },
            { prop: "enableAudioMixer",       icon: "󰓃", label: I18n.t("Ses Karıştırıcı", "Audio Mixer"),           desc: I18n.t("Uygulama bazlı ses düzeyi kontrolü", "Per-application volume control") },
            { prop: "enableBluetoothPanel",   icon: "󰂯", label: I18n.t("Bluetooth Yöneticisi", "Bluetooth Manager"), desc: I18n.t("Cihaz eşleştirme ve pil takibi", "Device pairing and battery tracking") },
            { prop: "enableWifiQr",           icon: "󰐲", label: I18n.t("Wi-Fi QR Paylaşımı", "Wi-Fi QR Sharing"),   desc: I18n.t("Aktif ağ için hızlı QR kodu üretimi", "Instant QR code generation for active Wi-Fi") },
            { prop: "enableFocusTimer",       icon: "󱎫", label: I18n.t("Odak Zamanlayıcı", "Focus Timer"),         desc: I18n.t("Üst çubuk Pomodoro çalışma ve mola sayacı", "Top bar Pomodoro work and break timer") },
            { prop: "enableContainerMonitor", icon: "󰡨", label: I18n.t("Konteyner İzleyici", "Container Monitor"),  desc: I18n.t("Docker ve Podman servis durumu", "Docker and Podman container status") }
        ]
    }

    SettingsGrid {
        id: grid

        // Kart 1: Yerlesik Moduller
        SettingsCard {
            title: I18n.t("Yerleşik Modüller", "Built-in Modules")
            subtitle: I18n.t("Enyxma masaüstü eklenti ve yardımcı modülleri", "Enyxma desktop plugins and utility modules")

            Repeater {
                model: root.builtinModules
                delegate: SettingsSwitchRow {
                    required property var modelData
                    required property int index
                    width: parent.width
                    showDivider: index < root.builtinModules.length - 1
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
                    implicitWidth: 84; implicitHeight: 22; radius: StyleTokens.isSolid ? 0 : 6
                    color: plOpenMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: plOpenMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("KLASÖRÜ AÇ", "OPEN FOLDER"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                    MouseArea { id: plOpenMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: PluginState.openPluginsDir() }
                }
                Rectangle {
                    implicitWidth: 58; implicitHeight: 22; radius: StyleTokens.isSolid ? 0 : 6
                    color: plRefMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                    border.color: plRefMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("YENİLE", "REFRESH"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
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
                    color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS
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
