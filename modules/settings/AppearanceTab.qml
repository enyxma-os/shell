import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * AppearanceTab — Tema, Hyprland pencere geometrisi ve efektler (alt sekmeli).
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: [I18n.t("Tema", "Theme"), I18n.t("Pencere", "Windows"), I18n.t("Efektler", "Effects")]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // Alt sekme 0: Tasarim Kimligi ve Duvar Kagidi
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Tasarım Kimliği", "Design Identity")
            subtitle: I18n.t("Tema modu ve duvar kağıdı renk paleti", "Theme preset and wallpaper color palette")

            RowLayout {
                width: parent.width
                spacing: 10

                Repeater {
                    model: [
                        { key: "gotham",  title: "GOTHAM 2.0",                                    desc: I18n.t("Keskin köşeler, koyu yüzey ve teknik vurgu", "Sharp corners, dark surfaces, technical accent") },
                        { key: "dynamic", title: I18n.t("DİNAMİK · MATUGEN", "DYNAMIC · MATUGEN"), desc: I18n.t("Duvar kağıdından türetilen yumuşak renkler", "Adaptive colors extracted from wallpaper") }
                    ]
                    delegate: Rectangle {
                        id: themeCard
                        required property var modelData
                        readonly property bool active: (modelData.key === "gotham") ? Theme.isGotham : !Theme.isGotham
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.minimumWidth: 0
                        implicitHeight: 68
                        clip: true
                        radius: root.r
                        color: active ? Theme.surfaceActive : (themeMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5)
                        border.width: 1

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12
                            spacing: 4

                            RowLayout {
                                width: parent.width; spacing: 6
                                Text {
                                    text: themeCard.modelData.title
                                    color: themeCard.active ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontMono; font.pixelSize: 12; font.bold: true
                                    Layout.fillWidth: true; elide: Text.ElideRight
                                }
                                Rectangle {
                                    visible: themeCard.active
                                    implicitWidth: activeLbl.implicitWidth + 10; implicitHeight: 18; radius: Theme.isGotham ? 0 : 4; color: Theme.accent
                                    Text { id: activeLbl; anchors.centerIn: parent; text: I18n.t("AKTİF", "ACTIVE"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                                }
                            }
                            Text { width: parent.width; text: themeCard.modelData.desc; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                        }

                        MouseArea { id: themeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: WallpaperState.setThemePreset(themeCard.modelData.key) }
                    }
                }
            }

            Rectangle {
                width: parent.width; height: 50; radius: root.r
                color: wpMa.containsMouse ? Theme.surfaceHover : "transparent"

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; spacing: 10
                    Text { text: "󰸉"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 17 }
                    Column {
                        Layout.fillWidth: true; spacing: 2
                        Text { text: I18n.t("Duvar Kağıdı Galerisi", "Wallpaper Gallery"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                        Text { text: I18n.t("Arka plan görselini değiştir ve renk paletini yenile", "Change wallpaper and refresh color palette"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight; width: parent.width }
                    }
                    Rectangle {
                        implicitWidth: 64; implicitHeight: 26; radius: Theme.isGotham ? 0 : 6
                        color: Theme.surface2; border.color: wpMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5); border.width: 1
                        Text { anchors.centerIn: parent; text: I18n.t("AÇ →", "OPEN →"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                    }
                }

                MouseArea { id: wpMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { SettingsState.close(); WallpaperState.openPicker() } }
            }
        }

        // Alt sekme 1: Hyprland Pencere Geometrisi
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Hyprland Pencere Geometrisi", "Hyprland Window Geometry")
            subtitle: I18n.t("Köşe, boşluk, kenarlık ve opaklık değerleri", "Rounding, gaps, border width, and opacity")

            headerRight: Rectangle {
                visible: SettingsState.customHyprStyle
                implicitWidth: 112; implicitHeight: 22; radius: Theme.isGotham ? 0 : 6
                color: rstHyprMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.color: rstHyprMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                Text { anchors.centerIn: parent; text: I18n.t("TEMA VARSAYILANI", "THEME DEFAULT"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                MouseArea { id: rstHyprMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetHyprStyle() }
            }

            EnyxmaStepperRow {
                flat: true; gotham: Theme.isGotham
                title: I18n.t("Köşe Yuvarlaklığı", "Corner Radius")
                subtitle: I18n.t("Pencere köşe yumuşaklığı", "Window corner rounding")
                valueText: SettingsState.hyprRounding + " px"
                onDecrement: SettingsState.setHyprSetting("hyprRounding", Math.max(0, SettingsState.hyprRounding - 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
                onIncrement: SettingsState.setHyprSetting("hyprRounding", Math.min(24, SettingsState.hyprRounding + 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
            }

            EnyxmaStepperRow {
                flat: true; gotham: Theme.isGotham
                title: I18n.t("İç Pencere Boşluğu", "Inner Gaps")
                subtitle: I18n.t("Yan yana pencereler arası mesafe", "Spacing between tiled windows")
                valueText: SettingsState.hyprGapsIn + " px"
                onDecrement: SettingsState.setHyprSetting("hyprGapsIn", Math.max(0, SettingsState.hyprGapsIn - 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
                onIncrement: SettingsState.setHyprSetting("hyprGapsIn", Math.min(24, SettingsState.hyprGapsIn + 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
            }

            EnyxmaStepperRow {
                flat: true; gotham: Theme.isGotham
                title: I18n.t("Dış Kenar Boşluğu", "Outer Gaps")
                subtitle: I18n.t("Pencereler ile ekran kenarı arası", "Spacing from screen edge")
                valueText: SettingsState.hyprGapsOut + " px"
                onDecrement: SettingsState.setHyprSetting("hyprGapsOut", Math.max(0, SettingsState.hyprGapsOut - 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
                onIncrement: SettingsState.setHyprSetting("hyprGapsOut", Math.min(32, SettingsState.hyprGapsOut + 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
            }

            EnyxmaStepperRow {
                flat: true; gotham: Theme.isGotham
                title: I18n.t("Kenarlık Kalınlığı", "Border Width")
                subtitle: I18n.t("Aktif ve pasif pencere çerçevesi", "Active and inactive border size")
                valueText: SettingsState.hyprBorderSize + " px"
                onDecrement: SettingsState.setHyprSetting("hyprBorderSize", Math.max(0, SettingsState.hyprBorderSize - 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
                onIncrement: SettingsState.setHyprSetting("hyprBorderSize", Math.min(6, SettingsState.hyprBorderSize + 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
            }

            EnyxmaStepperRow {
                flat: true; gotham: Theme.isGotham
                title: I18n.t("Aktif Pencere Opaklığı", "Active Opacity")
                subtitle: I18n.t("Odaktaki pencere saydamlığı", "Focused window opacity")
                valueText: Math.round(SettingsState.hyprActiveOpacity * 100) + "%"
                onDecrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.max(0.75, Math.round((SettingsState.hyprActiveOpacity - 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
                onIncrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprActiveOpacity + 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
            }

            EnyxmaStepperRow {
                flat: true; showDivider: false; gotham: Theme.isGotham
                title: I18n.t("Pasif Pencere Opaklığı", "Inactive Opacity")
                subtitle: I18n.t("Arka plan pencere saydamlığı", "Unfocused window opacity")
                valueText: Math.round(SettingsState.hyprInactiveOpacity * 100) + "%"
                onDecrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.max(0.70, Math.round((SettingsState.hyprInactiveOpacity - 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
                onIncrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprInactiveOpacity + 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
            }
        }

        // Alt sekme 2: Efektler ve Performans
        SettingsCard {
            visible: root.subTab === 2
            title: I18n.t("Efektler ve Performans", "Effects & Performance")
            subtitle: I18n.t("Bulanıklık, gölge, animasyon ve düşük güç modu", "Blur, shadows, animations, and low power mode")

            SettingsSwitchRow {
                title: I18n.t("Pencere Bulanıklığı", "Window Blur")
                subtitle: I18n.t("Saydam pencerelerin arkasında bulanıklık uygular", "Background blur behind translucent windows")
                checked: SettingsState.hyprBlur
                onToggled: SettingsState.setHyprSetting("hyprBlur", !SettingsState.hyprBlur, I18n.t("Bulanıklık güncellendi", "Blur updated"))
            }

            SettingsSwitchRow {
                title: I18n.t("Pencere Gölgesi", "Window Shadow")
                subtitle: I18n.t("Pencerelerin altında derinlik gölgesi çizer", "Drop shadows beneath windows")
                checked: SettingsState.hyprShadow
                onToggled: SettingsState.setHyprSetting("hyprShadow", !SettingsState.hyprShadow, I18n.t("Pencere gölgesi güncellendi", "Window shadow updated"))
            }

            SettingsSwitchRow {
                title: I18n.t("Hyprland Animasyonları", "Hyprland Animations")
                subtitle: I18n.t("Pencere ve çalışma alanı geçiş efektleri", "Window and workspace transition animations")
                checked: SettingsState.hyprAnimations
                onToggled: SettingsState.setHyprSetting("hyprAnimations", !SettingsState.hyprAnimations, I18n.t("Hyprland animasyonları güncellendi", "Hyprland animations updated"))
            }

            SettingsSwitchRow {
                title: I18n.t("Düşük Güç / Performans Modu", "Low Power / Performance Mode")
                subtitle: I18n.t("Bulanıklık, gölge ve animasyonları tek tıkla kapatır", "Disables blur, shadows, and animations at once")
                checked: SettingsState.lowPowerMode
                accentBorder: true
                onToggled: SettingsState.toggleLowPowerMode()
            }

            SettingsSwitchRow {
                showDivider: false
                title: I18n.t("Hareket ve Animasyonları Azalt", "Reduce Motion")
                subtitle: I18n.t("Panel geçişlerini anlık hale getirir", "Make panel transitions instant")
                checked: SettingsState.reduceMotion
                onToggled: SettingsState.toggleBoolSetting("reduceMotion", I18n.t("Hareket tercihi güncellendi", "Motion preference updated"))
            }
        }
    }
}
