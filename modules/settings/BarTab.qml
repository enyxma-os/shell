import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * BarTab — Ust cubuk govdesi, sol/orta bilesenler ve sag kume siralamasi.
 */
Flickable {
    id: root
    contentWidth: width
    contentHeight: grid.implicitHeight + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    property int subTab: 0
    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    readonly property var leftCenterModules: {
        var _l = I18n.lang
        return [
            { prop: "showWorkspaces",   icon: "󰍹", label: I18n.t("Çalışma Alanları", "Workspaces"),          desc: I18n.t("Aktif ve dolu masaüstü numaraları", "Active and occupied workspace indicators") },
            { prop: "showWindowTitle",  icon: "󰖯", label: I18n.t("Aktif Pencere Adı", "Active Window Title"), desc: I18n.t("Odaktaki pencere başlığını gösterir", "Shows the focused window title") },
            { prop: "showClock",           icon: "󰥔", label: I18n.t("Saat ve Hava Durumu", "Clock & Weather"),      desc: I18n.t("Tarih, saat ve canlı sıcaklık bilgisi", "Date, time, and live weather") },
            { prop: "centerQuickShelf",    icon: "󰅶", label: I18n.t("Merkez Hızlı Raf", "Center Quick Shelf"),      desc: I18n.t("Klasik saat modunda hızlı araç rafını açar", "Reveal quick tools on classic clock hover") },
            { prop: "enableIsland",        icon: "󱂬", label: I18n.t("Enyxma Island Kokpit", "Enyxma Island Cockpit"), desc: I18n.t("Klasik saat paneli yerine üst ortadan açılan canlı kokpit adası", "Replace classic clock panel with morphing top-center cockpit") },
            { prop: "enableAudioSpectrum", icon: "󰐰", label: I18n.t("Canlı Ses Spektrumu", "Live Audio Spectrum"),  desc: I18n.t("Ada içinde 24 bantlı gerçek zamanlı PipeWire CAVA dalgaları", "24-band real-time PipeWire CAVA spectrum inside the Island") },
            { prop: "islandNotifications", icon: "󰂚", label: I18n.t("Ada Bildirimleri", "Island Notifications"),    desc: I18n.t("Normal bildirimleri sağ üst panellere binmeden Ada'dan indirir", "Drop standard alerts from the Island without overlapping right panels") }
        ]
    }

    readonly property var rightModules: {
        var _l = I18n.lang
        var list = [
            { prop: "showSystemStats",   orderKey: "systemStats",   icon: "󰍛", label: I18n.t("Sistem Göstergesi", "System Monitor"),     desc: I18n.t("CPU, bellek ve disk özeti", "CPU, memory, and disk summary") },
            { prop: "showScreenTime",    orderKey: "screenTime",    icon: "󰔟", label: I18n.t("Ekran Süresi", "Screen Time"),             desc: I18n.t("Günlük aktif ekran süresi sayacı", "Daily active screen time counter") },
            { prop: "showPower",         orderKey: "power",         icon: "󰐥", label: I18n.t("Kontrol Merkezi ve Güç", "Control & Power"), desc: I18n.t("Kontrol merkezi ve oturum eylemleri", "Control center and session") },
            { prop: "showTray",          orderKey: "tray",          icon: "󰀻", label: I18n.t("Sistem Tepsisi", "System Tray"),             desc: I18n.t("Arka plan uygulama simgeleri", "Background application icons") },
            { prop: "showNotifications", orderKey: "notifications", icon: "󰂚", label: I18n.t("Bildirimler", "Notifications"),              desc: I18n.t("Okunmamış uyarı sayacı ve geçmişi", "Unread alert counter and history") }
        ]
        if (!SettingsState.unifiedSystemCapsule) {
            list.push({ prop: "showNetwork", orderKey: "network", icon: "󰖩", label: I18n.t("Ağ ve Wi-Fi", "Network & Wi-Fi"), desc: I18n.t("Bağlantı durumu ve hız göstergesi", "Connection status and speed") })
            list.push({ prop: "showVolume",  orderKey: "volume",  icon: "󰕾", label: I18n.t("Ses Düzeyi", "Volume"),          desc: I18n.t("Ses karıştırıcı ve hızlı susturma", "Audio mixer and quick mute") })
        }
        list.sort((a, b) => SettingsState.barOrderIndex(a.orderKey) - SettingsState.barOrderIndex(b.orderKey))
        return list
    }

    SettingsGrid {
        id: grid

        SettingsSubTabs {
            width: grid.colWidth
            tabs: [I18n.t("Genel", "General"), I18n.t("Modüller ve Sıra", "Modules & Order")]
            currentIndex: root.subTab
            onCurrentIndexChanged: root.subTab = currentIndex
        }

        // Alt sekme 0: Genel Ust Cubuk Ayarlari
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Üst Çubuk Ayarları", "Top Bar Settings")
            subtitle: I18n.t("Görünürlük, yükseklik, saat biçimi ve kapsül düzeni", "Visibility, height, clock format, and capsule layout")

            SettingsSwitchRow {
                icon: "󰕮"
                title: I18n.t("Üst Çubuk Görünür", "Top Bar Visible")
                subtitle: I18n.t("Enyxma durum çubuğunu gösterir veya gizler", "Show or hide the Enyxma top status bar")
                checked: SettingsState.barVisible
                onToggled: SettingsState.toggleBoolSetting("barVisible", I18n.t("Üst çubuk görünürlüğü güncellendi", "Top bar visibility updated"))
            }

            EnyxmaStepperRow {
                flat: true
                title: I18n.t("Üst Çubuk Yüksekliği", "Top Bar Height")
                subtitle: I18n.t("Üst panelin dikey kalınlığı", "Vertical height offset")
                valueText: Theme.barHeight + " px"
                onDecrement: SettingsState.adjustBarHeight(-1)
                onIncrement: SettingsState.adjustBarHeight(1)
            }

            SettingsSwitchRow {
                icon: "󰥔"
                title: I18n.t("24 Saat Biçimi", "24-Hour Clock")
                subtitle: I18n.t("Kapalıysa 12 saatlik AM/PM kullanılır", "Uses 12-hour AM/PM when disabled")
                checked: SettingsState.clock24h
                onToggled: SettingsState.toggleBoolSetting("clock24h", I18n.t("Saat biçimi güncellendi", "Clock format updated"))
            }

            SettingsSwitchRow {
                icon: "󱎫"
                title: I18n.t("Saatte Saniye Göster", "Show Seconds on Clock")
                subtitle: I18n.t("Üst çubuk saatinde saniyeyi gösterir", "Display seconds on the top bar clock")
                checked: SettingsState.showClockSeconds
                onToggled: SettingsState.toggleBoolSetting("showClockSeconds", I18n.t("Saniye görünümü güncellendi", "Clock seconds updated"))
            }

            SettingsSwitchRow {
                showDivider: false
                icon: "󰒓"
                title: I18n.t("Birleşik Sistem Kapsülü", "Unified System Capsule")
                subtitle: I18n.t("Ağ, ses ve güç göstergelerini tek hücrede toplar", "Combines network, audio, and power into one cell")
                checked: SettingsState.unifiedSystemCapsule
                accentBorder: true
                onToggled: SettingsState.toggleBoolSetting("unifiedSystemCapsule", I18n.t("Birleşik sistem kapsülü güncellendi", "Unified system capsule updated"))
            }
        }

        // Alt sekme 0: Marka Damgasi ve Calisma Alani Simgeleri
        SettingsCard {
            visible: root.subTab === 0
            title: I18n.t("Marka ve Çalışma Alanı Simgeleri", "Brand & Workspace Glyphs")
            subtitle: I18n.t("Üst çubuk marka damgası ve Göktürk / rakam / nokta çalışma alanı stili", "Top bar brand mark and Orkhon / numeric / dot workspace indicators")

            // 1. Marka Damgasi Secici
            Column {
                width: parent.width
                spacing: 8

                Text {
                    text: StyleTokens.isSolid
                        ? I18n.upper(I18n.t("Marka Damgası", "Brand Mark"))
                        : I18n.t("Marka Damgası", "Brand Mark")
                    color: Theme.textSecondary
                    font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                RowLayout {
                    width: parent.width
                    height: Theme.scaled(40)
                    spacing: 8

                    Repeater {
                        model: [
                            { id: "tamga",  label: I18n.t("Enyxma Damgası", "Enyxma Tamga") },
                            { id: "tengri", label: I18n.t("Orhun Damgası",  "Orkhon Rune")  },
                            { id: "spark",  label: I18n.t("Yıldız",         "Spark")        }
                        ]

                        delegate: Rectangle {
                            id: bmBtn
                            required property var modelData
                            readonly property bool active: SettingsState.brandMark === modelData.id
                            Layout.fillWidth: true
                            Layout.preferredHeight: Theme.scaled(40)
                            radius: root.r
                            color: active
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                                : (bmMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: active
                                ? Theme.accent
                                : (bmMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.4))
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 7

                                EnyxmaGlyph {
                                    anchors.verticalCenter: parent.verticalCenter
                                    glyph: bmBtn.modelData.id
                                    tint: bmBtn.active ? Theme.accent : Theme.textPrimary
                                    size: Theme.scaled(16)
                                    strokeWidth: 2.0
                                    sharp: StyleTokens.isSolid
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: bmBtn.modelData.label
                                    color: bmBtn.active ? Theme.accent : Theme.textPrimary
                                    font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: bmBtn.active
                                }
                            }

                            MouseArea {
                                id: bmMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SettingsState.setBrandMark(bmBtn.modelData.id)
                            }
                        }
                    }
                }
            }

            Item { width: parent.width; height: 6 }
            Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle; opacity: 0.18 }
            Item { width: parent.width; height: 4 }

            // 2. Calisma Alani Stili Secici
            Column {
                width: parent.width
                spacing: 8

                Text {
                    text: StyleTokens.isSolid
                        ? I18n.upper(I18n.t("Çalışma Alanı İşaretleri", "Workspace Indicators"))
                        : I18n.t("Çalışma Alanı İşaretleri", "Workspace Indicators")
                    color: Theme.textSecondary
                    font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                RowLayout {
                    width: parent.width
                    height: Theme.scaled(40)
                    spacing: 8

                    Repeater {
                        model: [
                            { id: "tamga",   label: I18n.t("Göktürk",  "Orkhon")  },
                            { id: "numbers", label: I18n.t("Rakamlar", "Numbers") },
                            { id: "dots",    label: I18n.t("Noktalar", "Dots")    }
                        ]

                        delegate: Rectangle {
                            id: wsBtn
                            required property var modelData
                            readonly property bool active: SettingsState.workspaceLabelStyle === modelData.id
                            Layout.fillWidth: true
                            Layout.preferredHeight: Theme.scaled(40)
                            radius: root.r
                            color: active
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                                : (wsBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: active
                                ? Theme.accent
                                : (wsBtnMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.4))
                            border.width: 1

                            Row {
                                anchors.centerIn: parent
                                spacing: 7

                                EnyxmaGlyph {
                                    visible: wsBtn.modelData.id === "tamga"
                                    anchors.verticalCenter: parent.verticalCenter
                                    glyph: "ws9"
                                    tint: wsBtn.active ? Theme.accent : Theme.textPrimary
                                    size: Theme.scaled(14)
                                    strokeWidth: 2.0
                                    sharp: StyleTokens.isSolid
                                }

                                Text {
                                    visible: wsBtn.modelData.id === "numbers"
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "01"
                                    color: wsBtn.active ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                Row {
                                    visible: wsBtn.modelData.id === "dots"
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3
                                    Rectangle {
                                        width: 12; height: 6; radius: 3
                                        color: wsBtn.active ? Theme.accent : Theme.textPrimary
                                    }
                                    Rectangle {
                                        width: 6; height: 6; radius: 3
                                        color: wsBtn.active ? Theme.accent : Theme.textMuted
                                    }
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: wsBtn.modelData.label
                                    color: wsBtn.active ? Theme.accent : Theme.textPrimary
                                    font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: wsBtn.active
                                }
                            }

                            MouseArea {
                                id: wsBtnMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SettingsState.setWorkspaceLabelStyle(wsBtn.modelData.id)
                            }
                        }
                    }
                }
            }
        }

        // Alt sekme 1: Sol ve Orta Moduller
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Sol ve Orta Modüller", "Left & Center Modules")
            subtitle: I18n.t("Çalışma alanları, pencere adı ve saat", "Workspaces, window title, and clock")

            Repeater {
                model: root.leftCenterModules
                delegate: SettingsSwitchRow {
                    required property var modelData
                    required property int index
                    width: parent.width
                    showDivider: index < root.leftCenterModules.length - 1
                    icon: modelData.icon
                    title: modelData.label
                    subtitle: modelData.desc
                    checked: !!SettingsState[modelData.prop]
                    onToggled: SettingsState.toggleBoolSetting(modelData.prop, modelData.label + I18n.t(" güncellendi", " updated"))
                }
            }
        }

        // Alt sekme 1: Sag Moduller ve Sira
        SettingsCard {
            visible: root.subTab === 1
            title: I18n.t("Sağ Modüller ve Sıra", "Right Modules & Order")
            subtitle: I18n.t("Sağdaki göstergeleri açıp kapatın ve sıralayın", "Toggle and reorder right-side modules")

            headerRight: Rectangle {
                implicitWidth: resetBarTxt.implicitWidth + 14; height: 22; radius: StyleTokens.isSolid ? 0 : 6
                color: resetBarMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.color: resetBarMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.4); border.width: 1
                Text { id: resetBarTxt; anchors.centerIn: parent; text: I18n.t("SIRAYI SIFIRLA", "RESET ORDER"); color: resetBarMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                MouseArea { id: resetBarMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetBarOrder() }
            }

            Repeater {
                model: root.rightModules
                delegate: Rectangle {
                    id: barRow
                    required property var modelData
                    required property int index
                    readonly property bool isOn: !!SettingsState[modelData.prop]
                    width: parent.width
                    height: 48
                    radius: root.r
                    color: barRowMa.containsMouse ? Theme.surfaceHover : "transparent"

                    Rectangle {
                        visible: barRow.index < root.rightModules.length - 1
                        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        height: 1; color: Theme.borderSubtle; opacity: 0.18
                    }

                    MouseArea {
                        id: barRowMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: SettingsState.toggleBoolSetting(barRow.modelData.prop, barRow.modelData.label + I18n.t(" güncellendi", " updated"))
                    }

                    RowLayout {
                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 10
                        Text { text: barRow.modelData.icon; color: barRow.isOn ? Theme.accent : Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                        Column {
                            Layout.fillWidth: true; spacing: 2
                            Text {
                                width: parent.width
                                text: StyleTokens.isSolid ? I18n.upper(barRow.modelData.label) : barRow.modelData.label
                                color: Theme.textPrimary; font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall; font.bold: true; elide: Text.ElideRight
                            }
                            Text { width: parent.width; text: barRow.modelData.desc; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideRight }
                        }
                        Row {
                            spacing: 4
                            Rectangle {
                                width: 24; height: 24; radius: StyleTokens.isSolid ? 0 : 6
                                color: upMa.containsMouse ? Theme.surfaceActive : Theme.bgDark
                                border.color: upMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                                Text { anchors.centerIn: parent; text: "↑"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                MouseArea { id: upMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: (mouse) => { mouse.accepted = true; SettingsState.moveBarModule(barRow.modelData.orderKey, -1) } }
                            }
                            Rectangle {
                                width: 24; height: 24; radius: StyleTokens.isSolid ? 0 : 6
                                color: dnMa.containsMouse ? Theme.surfaceActive : Theme.bgDark
                                border.color: dnMa.containsMouse ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35); border.width: 1
                                Text { anchors.centerIn: parent; text: "↓"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                MouseArea { id: dnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: (mouse) => { mouse.accepted = true; SettingsState.moveBarModule(barRow.modelData.orderKey, 1) } }
                            }
                        }
                        EnyxmaSwitch { checked: barRow.isOn }
                    }
                }
            }
        }
    }
}
