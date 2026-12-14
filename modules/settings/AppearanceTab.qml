import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * AppearanceTab — Tasarim kimligi, duvar kagidi ve Hyprland pencere geometrisi.
 */
Flickable {
    id: root
    contentHeight: col.height + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    Column {
        id: col
        width: parent.width
        spacing: 12

        Text {
            text: I18n.t("TASARIM KİMLİĞİ", "DESIGN IDENTITY")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        RowLayout {
            width: parent.width
            spacing: 10

            Repeater {
                model: [
                    { key: "gotham",  title: "GOTHAM 2.0",                               desc: I18n.t("Keskin köşeler, koyu yüzey ve teknik vurgu", "Sharp corners, dark obsidian surfaces, and technical accent") },
                    { key: "dynamic", title: I18n.t("DİNAMİK · MATUGEN", "DYNAMIC · MATUGEN"), desc: I18n.t("Duvar kağıdından türetilen yumuşak renkler", "Adaptive colors extracted from your wallpaper") }
                ]
                delegate: Rectangle {
                    id: themeCard
                    required property var modelData
                    readonly property bool active: (modelData.key === "gotham") ? Theme.isGotham : !Theme.isGotham
                    Layout.fillWidth: true
                    implicitHeight: 68
                    radius: root.r
                    color: active ? Theme.surfaceActive : (themeMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.color: active ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Column {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 5

                        RowLayout {
                            width: parent.width
                            spacing: 6

                            Text {
                                text: themeCard.modelData.title
                                color: themeCard.active ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                font.bold: true
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Rectangle {
                                visible: themeCard.active
                                implicitWidth: activeLbl.implicitWidth + 10
                                implicitHeight: 18
                                radius: Theme.isGotham ? 0 : 4
                                color: Theme.accent

                                Text {
                                    id: activeLbl
                                    anchors.centerIn: parent
                                    text: I18n.t("AKTİF", "ACTIVE")
                                    color: Theme.accentOn
                                    font.family: Theme.fontMono
                                    font.pixelSize: 9
                                    font.bold: true
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: themeCard.modelData.desc
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: themeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: WallpaperState.setThemePreset(themeCard.modelData.key)
                    }
                }
            }
        }

        // Duvar kagidi galerisi
        Rectangle {
            width: parent.width
            height: 50
            radius: root.r
            color: wpMa.containsMouse ? Theme.surfaceHover : Theme.surface1
            border.color: wpMa.containsMouse ? Theme.accent : Theme.borderSubtle
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12

                Text { text: "󰸉"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 17 }

                Column {
                    Layout.fillWidth: true
                    spacing: 2
                    Text {
                        text: Theme.isGotham ? I18n.t("DUVAR KAĞIDI GALERİSİ", "WALLPAPER GALLERY") : I18n.t("Duvar Kağıdı Galerisi", "Wallpaper Gallery")
                        color: Theme.textPrimary
                        font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily
                        font.pixelSize: Theme.isGotham ? 11 : 12
                        font.bold: true
                    }
                    Text {
                        text: I18n.t("Arka plan görselini değiştirin ve renk paletini yenileyin", "Change wallpaper and refresh theme palette")
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    implicitWidth: 64
                    implicitHeight: 26
                    radius: Theme.isGotham ? 0 : 6
                    color: Theme.surface2
                    border.color: wpMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: 1
                    Text { anchors.centerIn: parent; text: I18n.t("AÇ →", "OPEN →"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                }
            }

            MouseArea {
                id: wpMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { SettingsState.close(); WallpaperState.openPicker() }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

        RowLayout {
            width: parent.width
            Text {
                text: I18n.t("HYPRLAND PENCERE GEOMETRİSİ", "HYPRLAND WINDOW GEOMETRY")
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 0.8
                Layout.fillWidth: true
            }
            Rectangle {
                visible: SettingsState.customHyprStyle
                implicitWidth: 118
                implicitHeight: 22
                radius: Theme.isGotham ? 0 : 6
                color: rstHyprMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.color: rstHyprMa.containsMouse ? Theme.accent : Theme.borderSubtle
                border.width: 1
                Text { anchors.centerIn: parent; text: I18n.t("TEMA VARSAYILANI", "THEME DEFAULT"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                MouseArea { id: rstHyprMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetHyprStyle() }
            }
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("KÖŞE YUVARLAKLIĞI", "CORNER RADIUS")
            subtitle: I18n.t("Pencere köşelerinin piksel cinsinden yumuşaklığı", "Window corner rounding in pixels")
            valueText: SettingsState.hyprRounding + " px"
            onDecrement: SettingsState.setHyprSetting("hyprRounding", Math.max(0, SettingsState.hyprRounding - 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
            onIncrement: SettingsState.setHyprSetting("hyprRounding", Math.min(24, SettingsState.hyprRounding + 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("İÇ PENCERE BOŞLUĞU", "INNER GAPS")
            subtitle: I18n.t("Yan yana pencereler arasındaki mesafe", "Spacing between tiled windows")
            valueText: SettingsState.hyprGapsIn + " px"
            onDecrement: SettingsState.setHyprSetting("hyprGapsIn", Math.max(0, SettingsState.hyprGapsIn - 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
            onIncrement: SettingsState.setHyprSetting("hyprGapsIn", Math.min(24, SettingsState.hyprGapsIn + 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("DIŞ KENAR BOŞLUĞU", "OUTER GAPS")
            subtitle: I18n.t("Pencereler ile ekran kenarı arasındaki mesafe", "Spacing between windows and screen edge")
            valueText: SettingsState.hyprGapsOut + " px"
            onDecrement: SettingsState.setHyprSetting("hyprGapsOut", Math.max(0, SettingsState.hyprGapsOut - 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
            onIncrement: SettingsState.setHyprSetting("hyprGapsOut", Math.min(32, SettingsState.hyprGapsOut + 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("KENARLIK KALINLIĞI", "BORDER WIDTH")
            subtitle: I18n.t("Aktif ve pasif pencere çerçeve kalınlığı", "Active and inactive window border thickness")
            valueText: SettingsState.hyprBorderSize + " px"
            onDecrement: SettingsState.setHyprSetting("hyprBorderSize", Math.max(0, SettingsState.hyprBorderSize - 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
            onIncrement: SettingsState.setHyprSetting("hyprBorderSize", Math.min(6, SettingsState.hyprBorderSize + 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("AKTİF PENCERE OPAKLIĞI", "ACTIVE OPACITY")
            subtitle: I18n.t("Odaktaki pencerenin saydamlık oranı", "Opacity of the focused window")
            valueText: Math.round(SettingsState.hyprActiveOpacity * 100) + "%"
            onDecrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.max(0.75, Math.round((SettingsState.hyprActiveOpacity - 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
            onIncrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprActiveOpacity + 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("PASİF PENCERE OPAKLIĞI", "INACTIVE OPACITY")
            subtitle: I18n.t("Arka plandaki pencerelerin saydamlık oranı", "Opacity of unfocused windows")
            valueText: Math.round(SettingsState.hyprInactiveOpacity * 100) + "%"
            onDecrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.max(0.70, Math.round((SettingsState.hyprInactiveOpacity - 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
            onIncrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprInactiveOpacity + 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
        }

        SettingsSwitchRow {
            title: I18n.t("Pencere Bulanıklığı", "Window Blur")
            subtitle: I18n.t("Saydam pencerelerin arkasındaki bulanıklık efektini açar", "Enable background blur behind translucent windows")
            checked: SettingsState.hyprBlur
            onToggled: SettingsState.setHyprSetting("hyprBlur", !SettingsState.hyprBlur, I18n.t("Bulanıklık güncellendi", "Blur updated"))
        }

        SettingsSwitchRow {
            title: I18n.t("Pencere Gölgesi", "Window Shadow")
            subtitle: I18n.t("Pencerelerin altında derinlik gölgesi oluşturur", "Render drop shadows beneath windows")
            checked: SettingsState.hyprShadow
            onToggled: SettingsState.setHyprSetting("hyprShadow", !SettingsState.hyprShadow, I18n.t("Pencere gölgesi güncellendi", "Window shadow updated"))
        }

        SettingsSwitchRow {
            title: I18n.t("Hyprland Animasyonları", "Hyprland Animations")
            subtitle: I18n.t("Pencere açılış ve çalışma alanı geçiş efektlerini kontrol eder", "Toggle window and workspace transition animations")
            checked: SettingsState.hyprAnimations
            onToggled: SettingsState.setHyprSetting("hyprAnimations", !SettingsState.hyprAnimations, I18n.t("Hyprland animasyonları güncellendi", "Hyprland animations updated"))
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

        Text {
            text: I18n.t("PERFORMANS VE HAREKET", "PERFORMANCE & MOTION")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        SettingsSwitchRow {
            title: I18n.t("Düşük Güç / Performans Modu", "Low Power / Performance Mode")
            subtitle: I18n.t("Bulanıklık, gölge ve animasyonları tek tıkla kapatır", "Disables blur, shadows, and animations at once")
            checked: SettingsState.lowPowerMode
            accentBorder: true
            onToggled: SettingsState.toggleLowPowerMode()
        }

        SettingsSwitchRow {
            title: I18n.t("Hareket ve Animasyonları Azalt", "Reduce Motion")
            subtitle: I18n.t("Panel geçişleri ve açılış animasyonlarını anlık hale getirir", "Make panel transitions instant")
            checked: SettingsState.reduceMotion
            onToggled: SettingsState.toggleBoolSetting("reduceMotion", I18n.t("Hareket tercihi güncellendi", "Motion preference updated"))
        }
    }
}
