import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * SettingsContent — Enyxma OS birlesik cift temali Masaustu Kontrol Merkezi.
 *
 * 3 gruplu modern sol menu, 7 temiz kategori, hafif Profil acilis ekrani,
 * canli global arama ve kalici Geri Al / guvenli Sifirla ust seridi.
 */
Item {
    id: root

    property var hostWindow: null
    property string globalFilter: ""

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    readonly property var navGroups: {
        var _l = I18n.lang
        var up = StyleTokens.isSolid
        return [
            {
                heading: I18n.t("01 · GENEL", "01 · OVERVIEW"),
                items: [
                    { key: "profile",    icon: "󰀄", label: up ? I18n.t("SİSTEM ÖZETİ", "SYSTEM OVERVIEW")      : I18n.t("Sistem Özeti", "System Overview"),      title: I18n.t("Sistem Özeti", "System Overview"),          subtitle: I18n.t("Donanım durumu, kimlik ve aktif renk paleti", "Hardware status, identity, and active color palette") }
                ]
            },
            {
                heading: I18n.t("02 · MASAÜSTÜ", "02 · DESKTOP"),
                items: [
                    { key: "appearance", icon: "󰏘", label: up ? I18n.t("GÖRÜNÜM", "APPEARANCE")                : I18n.t("Görünüm", "Appearance"),                title: I18n.t("Görünüm", "Appearance"),                     subtitle: I18n.t("Tema, pencere boşlukları ve görsel efektler", "Theme, window geometry, and visual effects") },
                    { key: "bar",        icon: "󰕮", label: up ? I18n.t("ÜST ÇUBUK", "TOP BAR")                  : I18n.t("Üst Çubuk", "Top Bar"),                  title: I18n.t("Üst Çubuk", "Top Bar"),                       subtitle: I18n.t("Görünürlük, yükseklik, modüller ve sıralama", "Visibility, height, modules, and order") },
                    { key: "plugins",    icon: "󰏗", label: up ? I18n.t("EKLENTİLER", "PLUGINS")                 : I18n.t("Eklentiler", "Plugins"),                 title: I18n.t("Eklentiler", "Plugins"),                      subtitle: I18n.t("Yerleşik modüller ve yerel eklenti dizini", "Built-in modules and local plugin directory") }
                ]
            },
            {
                heading: I18n.t("03 · CİHAZLAR VE SİSTEM", "03 · DEVICES & SYSTEM"),
                items: [
                    { key: "display",    icon: "󰍹", label: up ? I18n.t("EKRAN VE GİRİŞ", "DISPLAY & INPUT")     : I18n.t("Ekran ve Giriş", "Display & Input"),     title: I18n.t("Ekran ve Giriş", "Display & Input"),          subtitle: I18n.t("Monitörler, yenileme hızı, Gece Işığı, klavye ve fare", "Monitors, refresh rate, Night Light, keyboard, and pointer") },
                    { key: "power",      icon: "󰐥", label: up ? I18n.t("GÜÇ VE BİLDİRİM", "POWER & ALERTS")     : I18n.t("Güç ve Bildirim", "Power & Alerts"),     title: I18n.t("Güç ve Bildirim", "Power & Alerts"),          subtitle: I18n.t("Performans modu, uyku zamanlayıcıları ve bildirimler", "Performance mode, idle timers, and notifications") },
                    { key: "system",     icon: "󰒓", label: up ? I18n.t("SİSTEM", "SYSTEM")                      : I18n.t("Sistem", "System"),                      title: I18n.t("Sistem", "System"),                           subtitle: I18n.t("Dil, varsayılan uygulamalar ve bakım komutları", "Language, default apps, and maintenance commands") }
                ]
            }
        ]
    }

    readonly property var navItems: {
        var flat = []
        for (var g = 0; g < navGroups.length; g++) {
            var list = navGroups[g].items
            for (var i = 0; i < list.length; i++) flat.push(list[i])
        }
        return flat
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
        anchors.fill: parent
        color: Theme.bgPanel
        radius: 0
        border.width: 0
        clip: true

        // ── SOL YAN PANEL ────────────────────────────────────────────────────
        Rectangle {
            id: sidebar
            anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
            width: Math.max(216, Math.min(252, Math.round(card.width * 0.22)))
            color: Theme.bgDark

            MouseArea {
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                height: 64
                onPressed: {
                    if (root.hostWindow) root.hostWindow.startSystemMove()
                }
            }

            Rectangle {
                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
                width: 1
                color: Theme.borderSubtle
                opacity: 0.22
            }

            // Marka basligi
            RowLayout {
                id: brandHeader
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                anchors.topMargin: 16; anchors.leftMargin: 14; anchors.rightMargin: 14
                spacing: 10

                Rectangle {
                    width: 30; height: 30
                    radius: root.r
                    color: Theme.surface1
                    border.color: Theme.accent
                    border.width: 1
                    EnyxmaGlyph {
                        anchors.centerIn: parent
                        glyph: SettingsState.brandMark
                        tint: Theme.accent
                        size: Theme.iconSm
                        strokeWidth: 2.0
                        sharp: StyleTokens.isSolid
                    }
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 1
                    Text {
                        text: StyleTokens.isSolid ? "ENYXMA" : "Enyxma"
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: StyleTokens.isSolid ? Theme.fontSizeNormal : Theme.fontSizeLarge
                        font.bold: true
                        font.letterSpacing: StyleTokens.isSolid ? 1.4 : 0.2
                    }
                    Text {
                        text: I18n.t("AYARLAR", "SETTINGS")
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.letterSpacing: 1.0
                    }
                }
            }

            // Global arama kutusu
            Rectangle {
                id: searchBox
                anchors.top: brandHeader.bottom; anchors.topMargin: 14
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 14; anchors.rightMargin: 14
                height: Theme.scaled(34)
                radius: root.r
                color: Theme.surface1
                border.color: searchInput.activeFocus ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.45)
                border.width: 1

                RowLayout {
                    anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 8; spacing: 6

                    Text { text: "󰍉"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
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
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    Text {
                        visible: root.globalFilter.length > 0
                        text: "✕"
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -4
                            cursorShape: Qt.PointingHandCursor
                            onClicked: searchInput.text = ""
                        }
                    }
                }
            }

            // 3 Gruplu Temiz Navigasyon
            Flickable {
                visible: root.globalFilter.trim() === ""
                anchors.top: searchBox.bottom; anchors.topMargin: 12
                anchors.bottom: sideFooter.top; anchors.bottomMargin: 8
                anchors.left: parent.left; anchors.right: parent.right
                anchors.leftMargin: 12; anchors.rightMargin: 12
                contentWidth: width
                contentHeight: navGroupsCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: navGroupsCol
                    width: parent.width
                    spacing: 14

                    Repeater {
                        model: root.navGroups
                        delegate: Column {
                            id: grpCol
                            required property var modelData
                            width: parent.width
                            spacing: 3

                            Text {
                                leftPadding: 8
                                bottomPadding: 2
                                text: grpCol.modelData.heading
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                font.letterSpacing: 0.8
                            }

                            Repeater {
                                model: grpCol.modelData.items
                                delegate: Rectangle {
                                    id: navBtn
                                    required property var modelData
                                    readonly property bool active: SettingsState.activeTab === modelData.key
                                    width: parent.width
                                    height: Theme.scaled(36)
                                    radius: root.r
                                    color: active ? Theme.surfaceActive : (navMa.containsMouse ? Theme.surfaceHover : "transparent")

                                    Rectangle {
                                        visible: navBtn.active
                                        anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom
                                        anchors.topMargin: StyleTokens.isSolid ? 0 : 6
                                        anchors.bottomMargin: StyleTokens.isSolid ? 0 : 6
                                        width: 3
                                        radius: StyleTokens.isSolid ? 0 : 2
                                        color: Theme.accent
                                    }

                                    RowLayout {
                                        anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; spacing: 10
                                        Text {
                                            text: navBtn.modelData.icon
                                            color: navBtn.active ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.iconSm
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            text: navBtn.modelData.label
                                            color: navBtn.active ? Theme.textPrimary : Theme.textSecondary
                                            font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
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
                        color: srMa.containsMouse ? Theme.surfaceHover : "transparent"

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10
                            text: srRow.modelData.title
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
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
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            // Alt durum seridi
            RowLayout {
                id: sideFooter
                anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                anchors.margins: 14
                spacing: 6

                Text {
                    text: I18n.upper(StyleTokens.profileLabel) + " · " + I18n.upper(ColorPalette.activePaletteName(I18n.isEn))
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: I18n.t("ESC KAPAT", "ESC CLOSE")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }
            }
        }

        // ── SAG ICERIK ALANI ─────────────────────────────────────────────────
        Item {
            id: contentArea
            anchors.top: parent.top; anchors.bottom: parent.bottom
            anchors.left: sidebar.right; anchors.right: parent.right

            property bool confirmReset: false

            Timer {
                id: resetConfirmTimer
                interval: 3000
                repeat: false
                onTriggered: contentArea.confirmReset = false
            }

            // Sabit baslik seridi
            Item {
                id: headerBar
                anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                height: 60

                MouseArea {
                    anchors.fill: parent
                    onPressed: {
                        if (root.hostWindow) root.hostWindow.startSystemMove()
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 24; anchors.rightMargin: 20
                    spacing: 8

                    Column {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        clip: true
                        spacing: 2
                        Text {
                            width: parent.width
                            text: StyleTokens.isSolid ? I18n.upper(root.currentNav.title) : root.currentNav.title
                            color: Theme.textPrimary
                            font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontDisplay
                            font.pixelSize: StyleTokens.isSolid ? Theme.fontPx(15) : Theme.fontPx(17)
                            font.bold: true
                            font.letterSpacing: StyleTokens.isSolid ? 0.8 : 0
                            elide: Text.ElideRight
                        }
                        Text {
                            text: (SettingsState.justSaved && SettingsState.undoLabel !== "")
                                ? ("✓ " + SettingsState.undoLabel)
                                : root.currentNav.subtitle
                            color: (SettingsState.justSaved && SettingsState.undoLabel !== "")
                                ? Theme.success
                                : Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                            width: parent.width
                        }
                    }

                    // Kalici Geri Al
                    Rectangle {
                        visible: SettingsState.canUndo
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: undoBtnTxt.implicitWidth + 16
                        height: Theme.scaled(30)
                        radius: root.r
                        color: undoBtnMa.containsMouse ? Theme.surfaceActive : Theme.surface1
                        border.color: Theme.accent
                        border.width: 1

                        Text {
                            id: undoBtnTxt
                            anchors.centerIn: parent
                            text: "↩ " + I18n.t("GERİ AL", "UNDO")
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        MouseArea {
                            id: undoBtnMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SettingsState.undoLast()
                        }
                    }

                    // 2 tikli guvenli Sifirla
                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        implicitWidth: resetBtnTxt.implicitWidth + 16
                        height: Theme.scaled(30)
                        radius: root.r
                        color: contentArea.confirmReset
                            ? Theme.danger
                            : (resetBtnMa.containsMouse ? Theme.surfaceHover : "transparent")
                        border.color: (contentArea.confirmReset || resetBtnMa.containsMouse) ? Theme.danger : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5)
                        border.width: 1

                        Text {
                            id: resetBtnTxt
                            anchors.centerIn: parent
                            text: contentArea.confirmReset
                                ? I18n.t("EMİN MİSİN?", "CONFIRM?")
                                : I18n.t("SIFIRLA", "RESET")
                            color: contentArea.confirmReset
                                ? Theme.accentOn
                                : (resetBtnMa.containsMouse ? Theme.danger : Theme.textSecondary)
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        MouseArea {
                            id: resetBtnMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (contentArea.confirmReset) {
                                    contentArea.confirmReset = false
                                    resetConfirmTimer.stop()
                                    SettingsState.resetDefaults()
                                } else {
                                    contentArea.confirmReset = true
                                    resetConfirmTimer.restart()
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.alignment: Qt.AlignVCenter
                        width: Theme.scaled(30); height: Theme.scaled(30)
                        radius: root.r
                        color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"
                        Text { anchors.centerIn: parent; text: "✕"; color: closeMa.containsMouse ? Theme.textPrimary : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                        MouseArea { id: closeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.close() }
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right
                    height: 1
                    color: Theme.borderSubtle
                    opacity: 0.22
                }
            }

            // Sekme icerik alani (her sekme yalnizca acildiginda yuklenir)
            Item {
                anchors.top: headerBar.bottom; anchors.topMargin: 16
                anchors.bottom: parent.bottom; anchors.bottomMargin: 16
                anchors.left: parent.left; anchors.leftMargin: 24
                anchors.right: parent.right; anchors.rightMargin: 24

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "profile"
                    visible: active
                    sourceComponent: Component { ProfileTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "appearance"
                    visible: active
                    sourceComponent: Component { AppearanceTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "bar"
                    visible: active
                    sourceComponent: Component { BarTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "display"
                    visible: active
                    sourceComponent: Component { DisplayInputTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "power"
                    visible: active
                    sourceComponent: Component { PowerNotifTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "plugins"
                    visible: active
                    sourceComponent: Component { PluginsTab {} }
                }

                Loader {
                    anchors.fill: parent
                    active: SettingsState.activeTab === "system"
                    visible: active
                    sourceComponent: Component { SystemTab {} }
                }
            }
        }
    }
}
