import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * BarTab — Ust cubuk govdesi, sol/orta bilesenler ve sag kume siralamasi.
 */
Flickable {
    id: root
    contentHeight: col.height + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    readonly property var leftCenterModules: {
        var _l = I18n.lang
        return [
            { prop: "showWorkspaces",   icon: "󰍹", label: I18n.t("Çalışma Alanları", "Workspaces"),         desc: I18n.t("Aktif ve dolu masaüstü numaraları", "Active and occupied workspace indicators") },
            { prop: "showWindowTitle",  icon: "󰖯", label: I18n.t("Aktif Pencere Adı", "Active Window Title"), desc: I18n.t("Odaktaki pencere başlığını üst çubukta gösterir", "Shows the focused window title in the top bar") },
            { prop: "showClock",        icon: "󰥔", label: I18n.t("Saat ve Hava Durumu", "Clock & Weather"),  desc: I18n.t("Tarih, saat ve canlı sıcaklık bilgisi", "Date, time, and live weather status") },
            { prop: "showClockSeconds", icon: "󱎫", label: I18n.t("Saniye Göster", "Show Seconds"),           desc: I18n.t("Üst çubuk saatinde saniye bilgisini gösterir", "Display seconds on the top bar clock") },
            { prop: "clock24h",         icon: "󰥔", label: I18n.t("24 Saat Biçimi", "24-Hour Clock"),         desc: I18n.t("Kapalıysa 12 saatlik AM/PM biçimi kullanılır", "Uses 12-hour AM/PM format when disabled") },
            { prop: "centerQuickShelf", icon: "󰅶", label: I18n.t("Merkez Hızlı Raf", "Center Quick Shelf"),  desc: I18n.t("Saat üzerine gelince hızlı araç rafını açar", "Reveal quick tools shelf on clock hover") }
        ]
    }

    readonly property var rightModules: {
        var _l = I18n.lang
        var list = [
            { prop: "showSystemStats",   orderKey: "systemStats",   icon: "󰍛", label: I18n.t("Sistem Telemetri", "System Telemetry"),         desc: I18n.t("CPU, bellek ve disk kullanım özeti", "CPU, memory, and disk usage summary") },
            { prop: "showScreenTime",    orderKey: "screenTime",    icon: "󰔟", label: I18n.t("Enyxma Time · Ekran Süresi", "Enyxma Time"),    desc: I18n.t("Halka grafikli canlı ekran süresi paneli", "Live screen time donut chart panel") },
            { prop: "showPower",         orderKey: "power",         icon: "󰐥", label: I18n.t("Kontrol Merkezi ve Güç", "Control & Power"),    desc: I18n.t("Kontrol merkezi ve oturum eylemleri", "Control center and session actions") },
            { prop: "showTray",          orderKey: "tray",          icon: "󰀻", label: I18n.t("Sistem Tepsisi", "System Tray"),                desc: I18n.t("Arka plan uygulama simgeleri", "Background application icons") },
            { prop: "showNotifications", orderKey: "notifications", icon: "󰂚", label: I18n.t("Bildirimler", "Notifications"),                 desc: I18n.t("Okunmamış uyarı sayacı ve geçmişi", "Unread alert counter and history") }
        ]
        if (!SettingsState.unifiedSystemCapsule) {
            list.push({ prop: "showNetwork", orderKey: "network", icon: "󰖩", label: I18n.t("Ağ ve Wi-Fi", "Network & Wi-Fi"), desc: I18n.t("Bağlantı durumu ve hız göstergesi", "Connection status and speed indicator") })
            list.push({ prop: "showVolume",  orderKey: "volume",  icon: "󰕾", label: I18n.t("Ses Düzeyi", "Volume"),          desc: I18n.t("Ses karıştırıcı ve hızlı susturma", "Audio mixer and quick mute") })
        }
        list.sort((a, b) => SettingsState.barOrderIndex(a.orderKey) - SettingsState.barOrderIndex(b.orderKey))
        return list
    }

    Column {
        id: col
        width: parent.width
        spacing: 12

        // 1. Cubuk Govdesi
        Text {
            text: I18n.t("ÇUBUK GÖVDESİ", "BAR GEOMETRY")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        SettingsSwitchRow {
            icon: "󰕮"
            title: I18n.t("Üst Çubuk Görünür", "Top Bar Visible")
            subtitle: I18n.t("Ekranın üstündeki Enyxma durum çubuğunu gösterir veya gizler", "Show or hide the Enyxma top status bar")
            checked: SettingsState.barVisible
            onToggled: SettingsState.toggleBoolSetting("barVisible", I18n.t("Üst çubuk görünürlüğü güncellendi", "Top bar visibility updated"))
        }

        EnyxmaStepperRow {
            gotham: Theme.isGotham
            title: I18n.t("ÜST ÇUBUK YÜKSEKLİĞİ", "TOP BAR HEIGHT")
            subtitle: I18n.t("Üst panelin piksel cinsinden dikey kalınlığı", "Vertical height offset of the top bar")
            valueText: Theme.barHeight + " px"
            onDecrement: SettingsState.adjustBarHeight(-1)
            onIncrement: SettingsState.adjustBarHeight(1)
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

        // 2. Sol ve Orta Bilesenler
        Text {
            text: I18n.t("SOL VE ORTA BİLEŞENLER", "LEFT & CENTER MODULES")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        Repeater {
            model: root.leftCenterModules
            delegate: SettingsSwitchRow {
                required property var modelData
                width: col.width
                icon: modelData.icon
                title: modelData.label
                subtitle: modelData.desc
                checked: !!SettingsState[modelData.prop]
                onToggled: SettingsState.toggleBoolSetting(modelData.prop, modelData.label + I18n.t(" güncellendi", " updated"))
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

        // 3. Sag Kume ve Siralama
        RowLayout {
            width: parent.width
            spacing: 8

            Text {
                text: I18n.t("SAĞ KÜME VE SIRALAMA", "RIGHT CLUSTER & ORDER")
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 0.8
                Layout.fillWidth: true
            }

            Rectangle {
                implicitWidth: resetBarTxt.implicitWidth + 16
                height: 24
                radius: Theme.isGotham ? 0 : 6
                color: resetBarMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.color: resetBarMa.containsMouse ? Theme.accent : Theme.borderSubtle
                border.width: 1

                Text {
                    id: resetBarTxt
                    anchors.centerIn: parent
                    text: I18n.t("SIRAYI SIFIRLA", "RESET ORDER")
                    color: resetBarMa.containsMouse ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.bold: true
                }

                MouseArea {
                    id: resetBarMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsState.resetBarOrder()
                }
            }
        }

        SettingsSwitchRow {
            icon: "󰒓"
            title: I18n.t("Birleşik Sistem Kapsülü", "Unified System Capsule")
            subtitle: I18n.t("Ağ, ses ve güç göstergelerini tek Kontrol Merkezi hücresinde toplar", "Combines network, audio, and power into one Control Center cell")
            checked: SettingsState.unifiedSystemCapsule
            accentBorder: true
            onToggled: SettingsState.toggleBoolSetting("unifiedSystemCapsule", I18n.t("Birleşik sistem kapsülü güncellendi", "Unified system capsule updated"))
        }

        Repeater {
            model: root.rightModules
            delegate: Rectangle {
                id: barRow
                required property var modelData
                readonly property bool isOn: !!SettingsState[modelData.prop]
                width: col.width
                height: 48
                radius: root.r
                color: barRowMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.color: Theme.borderSubtle
                border.width: 1

                MouseArea {
                    id: barRowMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SettingsState.toggleBoolSetting(barRow.modelData.prop, barRow.modelData.label + I18n.t(" güncellendi", " updated"))
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 14
                    anchors.rightMargin: 14
                    spacing: 10

                    Text {
                        text: barRow.modelData.icon
                        color: barRow.isOn ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                    }

                    Column {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            width: parent.width
                            text: Theme.isGotham ? barRow.modelData.label.toUpperCase() : barRow.modelData.label
                            color: Theme.textPrimary
                            font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily
                            font.pixelSize: Theme.isGotham ? 11 : 12
                            font.bold: true
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: barRow.modelData.desc
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    Row {
                        spacing: 4
                        Rectangle {
                            width: 24; height: 24; radius: Theme.isGotham ? 0 : 6
                            color: upMa.containsMouse ? Theme.surfaceActive : Theme.surface2
                            border.color: upMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: 1
                            Text { anchors.centerIn: parent; text: "↑"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                id: upMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: (mouse) => { mouse.accepted = true; SettingsState.moveBarModule(barRow.modelData.orderKey, -1) }
                            }
                        }
                        Rectangle {
                            width: 24; height: 24; radius: Theme.isGotham ? 0 : 6
                            color: dnMa.containsMouse ? Theme.surfaceActive : Theme.surface2
                            border.color: dnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: 1
                            Text { anchors.centerIn: parent; text: "↓"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                id: dnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: (mouse) => { mouse.accepted = true; SettingsState.moveBarModule(barRow.modelData.orderKey, 1) }
                            }
                        }
                    }

                    EnyxmaSwitch {
                        gotham: Theme.isGotham
                        checked: barRow.isOn
                    }
                }
            }
        }
    }
}
