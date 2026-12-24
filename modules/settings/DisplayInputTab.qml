import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * DisplayInputTab — Monitorler, VRR/Gece Isigi ve Klavye/Fare (alt sekmeli).
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: [I18n.t("Monitörler", "Monitors"), I18n.t("Renk ve VRR", "Color & VRR"), I18n.t("Klavye ve Fare", "Input")]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // Alt sekme 0: Bagli Monitorler
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Bağlı Monitörler", "Connected Monitors")
            subtitle: I18n.t("Çözünürlük, yenileme hızı ve görüntü ölçeği", "Resolution, refresh rate, and display scale")

            headerRight: Rectangle {
                implicitWidth: 64; implicitHeight: 22; radius: StyleTokens.isSolid ? 0 : 6
                color: refMonMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.color: refMonMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                Text { anchors.centerIn: parent; text: I18n.t("YENİLE", "REFRESH"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                MouseArea { id: refMonMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.refreshMonitors() }
            }

            Repeater {
                model: SettingsState.monitors
                delegate: Item {
                    id: monCard
                    required property var modelData
                    width: parent.width
                    height: monCol.implicitHeight + 16

                    Column {
                        id: monCol
                        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                        anchors.topMargin: 6; anchors.leftMargin: 6; anchors.rightMargin: 6
                        spacing: 10

                        RowLayout {
                            width: parent.width
                            Text { text: monCard.modelData.name + " · " + monCard.modelData.model; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                            Text { text: monCard.modelData.width + "×" + monCard.modelData.height + " @ " + Math.round(monCard.modelData.refreshRate) + "Hz"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                        }

                        Text { text: I18n.t("ÇÖZÜNÜRLÜK VE YENİLEME HIZI", "RESOLUTION & REFRESH RATE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }

                        Flow {
                            width: parent.width; spacing: 6
                            Repeater {
                                model: monCard.modelData.modes
                                delegate: Rectangle {
                                    id: modeChip
                                    required property var modelData
                                    readonly property bool isCur: (monCard.modelData.width + "x" + monCard.modelData.height + "@" + Math.round(monCard.modelData.refreshRate)) === modelData.spec
                                    implicitWidth: modeLbl.implicitWidth + 14; implicitHeight: 26; radius: root.r
                                    color: isCur ? Theme.surfaceActive : (modeMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                    border.color: isCur ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                                    Text { id: modeLbl; anchors.centerIn: parent; text: modeChip.modelData.label; color: modeChip.isCur ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                    MouseArea {
                                        id: modeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: SettingsState.applyMonitorMode(monCard.modelData.name, modeChip.modelData.spec, monCard.modelData.x, monCard.modelData.y, monCard.modelData.scale)
                                    }
                                }
                            }
                        }

                        Text { text: I18n.t("GÖRÜNTÜ ÖLÇEĞİ", "DISPLAY SCALE"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }

                        RowLayout {
                            width: parent.width; spacing: 6
                            Repeater {
                                model: [ 1.0, 1.25, 1.5, 2.0 ]
                                delegate: Rectangle {
                                    id: scaleChip
                                    required property real modelData
                                    readonly property bool isCur: Math.abs(monCard.modelData.scale - modelData) < 0.05
                                    Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                                    color: isCur ? Theme.surfaceActive : (scaleMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                    border.color: isCur ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                                    Text { anchors.centerIn: parent; text: Number(scaleChip.modelData).toFixed(2) + "x"; color: scaleChip.isCur ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: scaleChip.isCur }
                                    MouseArea {
                                        id: scaleMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: SettingsState.setMonitorScale(monCard.modelData.name, monCard.modelData.width, monCard.modelData.height, monCard.modelData.refreshRate, monCard.modelData.x, monCard.modelData.y, scaleChip.modelData)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Alt sekme 1: Renk ve VRR
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Adaptif Yenileme ve Gece Işığı", "Adaptive Sync & Night Light")
            subtitle: I18n.t("VRR, tam ekran Auto-HDR ve renk sıcaklığı", "VRR, fullscreen Auto-HDR, and color temperature")

            RowLayout {
                width: parent.width; spacing: 6
                Repeater {
                    model: [
                        { mode: 0, label: I18n.t("VRR KAPALI", "VRR OFF") },
                        { mode: 1, label: I18n.t("HER ZAMAN", "ALWAYS") },
                        { mode: 2, label: I18n.t("TAM EKRAN", "FULLSCREEN") }
                    ]
                    delegate: Rectangle {
                        id: vrrChip
                        required property var modelData
                        readonly property bool active: SettingsState.hyprVrr === modelData.mode
                        Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                        color: active ? Theme.surfaceActive : (vrrMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                        Text { anchors.centerIn: parent; text: vrrChip.modelData.label; color: vrrChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: vrrChip.active }
                        MouseArea { id: vrrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.applyVrr(vrrChip.modelData.mode) }
                    }
                }
            }

            SettingsSwitchRow {
                title: I18n.t("Tam Ekran Otomatik HDR", "Fullscreen Auto HDR")
                subtitle: I18n.t("Tam ekran videoda siyah ekran oluyorsa kapalı bırakın", "Keep off if fullscreen video flickers")
                checked: SettingsState.hyprAutoHdr
                onToggled: SettingsState.applyAutoHdr(!SettingsState.hyprAutoHdr)
            }

            SettingsSwitchRow {
                title: I18n.t("Gece Işığı Filtresi", "Night Light Filter")
                subtitle: I18n.t("Mavi ışığı azaltarak göz yorgunluğunu düşürür", "Reduces blue light to ease eye strain")
                checked: SettingsState.nightLightEnabled
                onToggled: SettingsState.toggleNightLight()
            }

            EnyxmaStepperRow {
                flat: true; showDivider: false
                title: I18n.t("Renk Sıcaklığı", "Color Temperature")
                subtitle: I18n.t("Düşük Kelvin daha sıcak ton verir", "Lower Kelvin gives warmer tones")
                valueText: SettingsState.nightLightTemp + " K"
                onDecrement: SettingsState.setNightLightTemp(SettingsState.nightLightTemp - 250)
                onIncrement: SettingsState.setNightLightTemp(SettingsState.nightLightTemp + 250)
            }

            RowLayout {
                width: parent.width; spacing: 6
                Repeater {
                    model: [
                        { temp: 3500, label: I18n.t("3500K · SICAK", "3500K · WARM") },
                        { temp: 4500, label: I18n.t("4500K · DENGELİ", "4500K · BALANCED") },
                        { temp: 5500, label: I18n.t("5500K · HAFİF", "5500K · MILD") }
                    ]
                    delegate: Rectangle {
                        id: nlPreset
                        required property var modelData
                        readonly property bool active: SettingsState.nightLightTemp === modelData.temp
                        Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                        color: active ? Theme.surfaceActive : (nlPMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                        Text { anchors.centerIn: parent; text: nlPreset.modelData.label; color: nlPreset.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: nlPreset.active }
                        MouseArea { id: nlPMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setNightLightTemp(nlPreset.modelData.temp) }
                    }
                }
            }
        }

        // Alt sekme 2: Klavye ve Fare
        SettingsCard {
            visible: root.subTab === 2
            title: I18n.t("Klavye ve İşaretçi", "Keyboard & Pointer")
            subtitle: I18n.t("Klavye düzeni, tekrar hızı ve fare ayarları", "Keyboard layout, repeat rate, and pointer settings")

            RowLayout {
                width: parent.width; spacing: 6
                Repeater {
                    model: [
                        { code: "tr",    label: "TR · Q" },
                        { code: "us",    label: "US · EN" },
                        { code: "tr,us", label: "TR + US" },
                        { code: "de",    label: "DE" }
                    ]
                    delegate: Rectangle {
                        id: kbChip
                        required property var modelData
                        readonly property bool active: SettingsState.kbLayout === modelData.code
                        Layout.fillWidth: true; implicitHeight: 30; radius: root.r
                        color: active ? Theme.surfaceActive : (kbMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                        Text { anchors.centerIn: parent; text: kbChip.modelData.label; color: kbChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: kbChip.active }
                        MouseArea { id: kbMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setInputSetting("kbLayout", kbChip.modelData.code, I18n.t("Klavye düzeni değişti", "Keyboard layout changed")) }
                    }
                }
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Tuş Tekrar Hızı", "Repeat Rate")
                subtitle: I18n.t("Saniyedeki tuş tekrar sayısı", "Key repeats per second")
                valueText: SettingsState.kbRepeatRate + " /sn"
                onDecrement: SettingsState.setInputSetting("kbRepeatRate", Math.max(15, SettingsState.kbRepeatRate - 5), I18n.t("Tekrar hızı güncellendi", "Repeat rate updated"))
                onIncrement: SettingsState.setInputSetting("kbRepeatRate", Math.min(80, SettingsState.kbRepeatRate + 5), I18n.t("Tekrar hızı güncellendi", "Repeat rate updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Tuş Tekrar Gecikmesi", "Repeat Delay")
                subtitle: I18n.t("Tekrar başlamadan önce bekleme", "Delay before key repeat starts")
                valueText: SettingsState.kbRepeatDelay + " ms"
                onDecrement: SettingsState.setInputSetting("kbRepeatDelay", Math.max(150, SettingsState.kbRepeatDelay - 50), I18n.t("Tekrar gecikmesi güncellendi", "Repeat delay updated"))
                onIncrement: SettingsState.setInputSetting("kbRepeatDelay", Math.min(600, SettingsState.kbRepeatDelay + 50), I18n.t("Tekrar gecikmesi güncellendi", "Repeat delay updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Fare Hassasiyeti", "Pointer Sensitivity")
                subtitle: I18n.t("Hyprland işaretçi hız çarpanı", "Hyprland pointer speed multiplier")
                valueText: SettingsState.mouseSensitivity.toFixed(1)
                onDecrement: SettingsState.setInputSetting("mouseSensitivity", Math.max(-0.8, Math.round((SettingsState.mouseSensitivity - 0.1) * 10) / 10), I18n.t("Fare hassasiyeti güncellendi", "Pointer sensitivity updated"))
                onIncrement: SettingsState.setInputSetting("mouseSensitivity", Math.min(0.8, Math.round((SettingsState.mouseSensitivity + 0.1) * 10) / 10), I18n.t("Fare hassasiyeti güncellendi", "Pointer sensitivity updated"))
            }

            SettingsSwitchRow {
                showDivider: false
                title: I18n.t("Doğal Kaydırma", "Natural Scrolling")
                subtitle: I18n.t("Dokunmatik yüzey yönünü parmakla eşler", "Reverses scroll direction on touchpads")
                checked: SettingsState.naturalScroll
                onToggled: SettingsState.setInputSetting("naturalScroll", !SettingsState.naturalScroll, I18n.t("Doğal kaydırma güncellendi", "Natural scrolling updated"))
            }
        }
    }
}
