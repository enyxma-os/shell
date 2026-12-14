import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * SettingsContent — Enyxma OS birlesik cift temali Masaustu Kontrol Merkezi.
 *
 * Gotham 2.0 ve Dinamik Matugen temalarina tek ortak iskeletten uyum saglar;
 * 6 temiz kategori, canli global arama ve tek tikla Geri Al seridi sunar.
 */
Item {
    id: root

    property string globalFilter: ""

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    readonly property var navItems: {
        var _l = I18n.lang
        var up = Theme.isGotham
        return [
            { key: "appearance", icon: "󰏘", label: up ? I18n.t("GÖRÜNÜM", "APPEARANCE")             : I18n.t("Görünüm", "Appearance"),             title: I18n.t("Görünüm ve Pencere", "Appearance & Window"),         subtitle: I18n.t("Tasarım kimliği, duvar kağıdı ve Hyprland pencere geometrisi", "Design identity, wallpaper, and Hyprland window geometry") },
            { key: "bar",        icon: "󰕮", label: up ? I18n.t("ÜST ÇUBUK", "TOP BAR")               : I18n.t("Üst Çubuk", "Top Bar"),               title: I18n.t("Üst Çubuk", "Top Bar"),                               subtitle: I18n.t("Çubuk yüksekliği, sol/orta bileşenler ve sağ küme sıralaması", "Bar height, left/center modules, and right cluster order") },
            { key: "display",    icon: "󰍹", label: up ? I18n.t("EKRAN VE GİRİŞ", "DISPLAY & INPUT")  : I18n.t("Ekran ve Giriş", "Display & Input"),  title: I18n.t("Ekran ve Giriş", "Display & Input"),                     subtitle: I18n.t("Monitörler, VRR, Gece Işığı, klavye ve işaretçi ayarları", "Monitors, VRR, Night Light, keyboard, and pointer settings") },
            { key: "power",      icon: "󰐥", label: up ? I18n.t("GÜÇ VE BİLDİRİM", "POWER & ALERTS")  : I18n.t("Güç ve Bildirim", "Power & Alerts"),  title: I18n.t("Güç ve Bildirimler", "Power & Notifications"),           subtitle: I18n.t("Otomatik kilit, uyku zamanlayıcıları ve bildirim tercihleri", "Auto-lock, sleep timers, and notification preferences") },
            { key: "plugins",    icon: "󰏗", label: up ? I18n.t("EKLENTİLER", "PLUGINS")              : I18n.t("Eklentiler", "Plugins"),              title: I18n.t("Eklentiler ve Modüller", "Plugins & Modules"),           subtitle: I18n.t("Enyxma Time, yerleşik modüller ve yerel eklenti yuvası", "Enyxma Time, built-in modules, and local plugin slot") },
            { key: "system",     icon: "󰒓", label: up ? I18n.t("SİSTEM", "SYSTEM")                   : I18n.t("Sistem", "System"),                   title: I18n.t("Sistem ve Bakım", "System & Maintenance"),               subtitle: I18n.t("Donanım özeti, dil, varsayılan uygulamalar ve bakım komutları", "Hardware overview, language, default apps, and maintenance") }
        ]
    }

    readonly property var currentNav: {
        for (var i = 0; i < navItems.length; i++) {
            if (navItems[i].key === SettingsState.activeTab) return navItems[i]
        }
        return navItems[0]
    }

    readonly property var searchResults: {
        var q = root.globalFilter.trim().toLowerCase()
        if (q === "") return []
        var list = SettingsState.searchEntries || []
        var out = []
        for (var i = 0; i < list.length; i++) {
            var item = list[i]
            if (String(item.title).toLowerCase().indexOf(q) >= 0 ||
                String(item.keywords).toLowerCase().indexOf(q) >= 0) {
                out.push(item)
            }
        }
        return out
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 920)
        height: Math.min(parent.height - 72, 600)
        color: Theme.bgPanel
        radius: Theme.isGotham ? 0 : Theme.radiusPanel
        border.color: Theme.isGotham ? Theme.borderFocus : Theme.borderSubtle
        border.width: 1
        clip: true

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        // Gotham 2.0 ust vurgu seridi
        Rectangle {
            visible: Theme.isGotham
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
            height: 2
            color: Theme.accent
            z: 10
        }

        // ── SOL YAN PANEL ────────────────────────────────────────────────────
        Rectangle {
            id: sidebar
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: 236
            color: Theme.bgDark

            Rectangle {
                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
                width: 1
                color: Theme.borderSubtle
            }

            Column {
                id: brandHeader
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                anchors.topMargin: 18; anchors.leftMargin: 16; anchors.rightMargin: 16
                spacing: 3

                Text {
                    text: Theme.isGotham
                        ? I18n.t("ENYXMA // AYARLAR", "ENYXMA // SETTINGS")
                        : I18n.t("Enyxma Ayarlar", "Enyxma Settings")
                    color: Theme.isGotham ? Theme.accent : Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.isGotham ? 13 : 16
                    font.bold: true
                    font.letterSpacing: Theme.isGotham ? 1.2 : 0.2
                }

                Text {
                    text: Theme.isGotham
                        ? I18n.t("MASAÜSTÜ KONTROL MERKEZİ", "DESKTOP CONTROL CENTER")
                        : I18n.t("Masaüstü Kontrol Merkezi", "Desktop Control Center")
                    color: Theme.textSecondary
                    font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily
                    font.pixelSize: Theme.isGotham ? 9 : 11
                    font.letterSpacing: Theme.isGotham ? 0.6 : 0
                }
            }

            // Global arama kutusu
            Rectangle {
                id: searchBox
                anchors.top: brandHeader.bottom; anchors.topMargin: 14
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 14; anchors.rightMargin: 14
                height: 32
                radius: root.r
                color: Theme.surface1
                border.color: searchInput.activeFocus ? Theme.accent : Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 8; spacing: 6

                    Text { text: "󰍉"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 13 }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        clip: true
                        selectByMouse: true
                        text: root.globalFilter
                        onTextChanged: root.globalFilter = text

                        Keys.onEscapePressed: {
                            if (text.length > 0) text = ""
                            else SettingsState.close()
                        }

                        Keys.onUpPressed: {
                            var idx = 0
                            for (var i = 0; i < root.navItems.length; i++) {
                                if (root.navItems[i].key === SettingsState.activeTab) { idx = i; break }
                            }
                            var prev = (idx - 1 + root.navItems.length) % root.navItems.length
                            SettingsState.setActiveTab(root.navItems[prev].key)
                        }

                        Keys.onDownPressed: {
                            var idx = 0
                            for (var i = 0; i < root.navItems.length; i++) {
                                if (root.navItems[i].key === SettingsState.activeTab) { idx = i; break }
                            }
                            var next = (idx + 1) % root.navItems.length
                            SettingsState.setActiveTab(root.navItems[next].key)
                        }

                        Keys.onReturnPressed: {
                            if (root.searchResults.length > 0) {
                                SettingsState.setActiveTab(root.searchResults[0].tab)
                                text = ""
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: parent.text.length === 0
                            text: I18n.t("Ayar ara...", "Search settings...")
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }

                    Text {
                        visible: root.globalFilter.length > 0
                        text: "✕"
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: searchInput.text = ""
                        }
                    }
                }
            }

            // Navigasyon listesi
            Column {
                visible: root.globalFilter.trim() === ""
                anchors.top: searchBox.bottom; anchors.topMargin: 12
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 12; anchors.rightMargin: 12
                spacing: 4

                Repeater {
                    model: root.navItems
                    delegate: Rectangle {
                        id: navBtn
                        required property var modelData
                        readonly property bool active: SettingsState.activeTab === modelData.key
                        width: parent.width
                        height: 36
                        radius: root.r
                        color: active ? Theme.surfaceActive : (navMa.containsMouse ? Theme.surfaceHover : "transparent")
                        border.color: active ? Theme.accent : "transparent"
                        border.width: active ? 1 : 0

                        Rectangle {
                            visible: Theme.isGotham && navBtn.active
                            anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                            width: 3
                            color: Theme.accent
                        }

                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; spacing: 10
                            Text {
                                text: navBtn.modelData.icon
                                color: navBtn.active ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }
                            Text {
                                Layout.fillWidth: true
                                text: navBtn.modelData.label
                                color: navBtn.active ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily
                                font.pixelSize: Theme.isGotham ? 11 : 12
                                font.bold: navBtn.active
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            id: navMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsState.setActiveTab(navBtn.modelData.key)
                        }
                    }
                }
            }

            // Arama sonuclari
            Column {
                visible: root.globalFilter.trim() !== ""
                anchors.top: searchBox.bottom; anchors.topMargin: 10
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 12; anchors.rightMargin: 12
                spacing: 4

                Repeater {
                    model: root.searchResults
                    delegate: Rectangle {
                        id: srRow
                        required property var modelData
                        width: parent.width
                        height: 32
                        radius: root.r
                        color: srMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.color: srMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                            text: srRow.modelData.title
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: srMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                SettingsState.setActiveTab(srRow.modelData.tab)
                                searchInput.text = ""
                            }
                        }
                    }
                }

                Text {
                    visible: root.searchResults.length === 0
                    width: parent.width
                    topPadding: 12
                    horizontalAlignment: Text.AlignHCenter
                    text: I18n.t("Sonuç bulunamadı", "No results found")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }

            // Alt durum seridi
            RowLayout {
                anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                anchors.margins: 14
                spacing: 6

                Rectangle {
                    implicitWidth: modeBadge.implicitWidth + 12
                    implicitHeight: 20
                    radius: Theme.isGotham ? 0 : 6
                    color: Theme.surface1
                    border.color: Theme.borderSubtle
                    border.width: 1
                    Text {
                        id: modeBadge
                        anchors.centerIn: parent
                        text: Theme.isGotham ? "GOTHAM 2.0" : I18n.t("DİNAMİK", "DYNAMIC")
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: I18n.t("ESC İLE KAPAT", "ESC TO CLOSE")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                }
            }
        }

        // ── SAG ICERIK ALANI ─────────────────────────────────────────────────
        Item {
            id: contentArea
            anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.left: sidebar.right; anchors.right: parent.right

            // Baslik seridi (sade ve net: gereksiz OTO KAYIT ve ust SIFIRLA kaldirildi)
            Item {
                id: headerBar
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                height: 64

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 22; anchors.rightMargin: 18
                    spacing: 12

                    Column {
                        Layout.fillWidth: true
                        spacing: 2
                        Text {
                            text: Theme.isGotham ? root.currentNav.title.toUpperCase() : root.currentNav.title
                            color: Theme.textPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: Theme.isGotham ? 15 : 17
                            font.bold: true
                            font.letterSpacing: Theme.isGotham ? 0.6 : 0
                        }
                        Text {
                            text: root.currentNav.subtitle
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            width: parent.width
                        }
                    }

                    // Yalnizca kayit aninda kisaca beliren temiz bildirim
                    Text {
                        visible: SettingsState.justSaved
                        text: "✓ " + I18n.t("Kaydedildi", "Saved")
                        color: Theme.success
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    Rectangle {
                        width: 28; height: 28
                        radius: root.r
                        color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.color: closeMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: 1
                        Text { anchors.centerIn: parent; text: "✕"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11 }
                        MouseArea { id: closeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.close() }
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                    height: 1
                    color: Theme.borderSubtle
                }
            }

            // Tek tikla Geri Al seridi
            Rectangle {
                id: undoBar
                visible: SettingsState.undoLabel !== ""
                anchors.top: headerBar.bottom; anchors.topMargin: visible ? 10 : 0
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 22; anchors.rightMargin: 22
                height: visible ? 34 : 0
                radius: root.r
                color: Theme.surfaceActive
                border.color: Theme.accent
                border.width: 1

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; spacing: 10
                    Text { Layout.fillWidth: true; text: SettingsState.undoLabel; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                    Rectangle {
                        implicitWidth: undoTxt.implicitWidth + 16; implicitHeight: 22; radius: Theme.isGotham ? 0 : 6
                        color: Theme.accent
                        Text { id: undoTxt; anchors.centerIn: parent; text: I18n.t("GERİ AL", "UNDO"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: 9; font.bold: true }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.undo() }
                    }
                    Text {
                        text: "✕"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 10
                        MouseArea { anchors.fill: parent; anchors.margins: -4; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.dismissUndo() }
                    }
                }
            }

            // Sekme icerik alani
            Item {
                anchors.top: undoBar.bottom; anchors.topMargin: 14
                anchors.bottom: parent.bottom; anchors.bottomMargin: 14
                anchors.left: parent.left; anchors.leftMargin: 22
                anchors.right: parent.right; anchors.rightMargin: 22

                AppearanceTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "appearance"
                }

                BarTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "bar"
                }

                DisplayInputTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "display"
                }

                PowerNotifTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "power"
                }

                PluginsTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "plugins"
                }

                SystemTab {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "system"
                }
            }
        }
    }
}
