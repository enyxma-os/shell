import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * DynamicSettingsPanel — Enyxma Dinamik Ayarlar 2.0 kontrol merkezi.
 *
 * Matugen uyumlu yumusak yuzeyler, global ayar arama, canli Hyprland pencere
 * geometrisi, ekran/giris kontrolleri ve tek tikla Geri Al seridi icerir.
 */
Item {
    id: root

    property string globalFilter: ""
    property string shortcutFilter: ""

    readonly property var navItems: {
        var _l = I18n.lang
        return [
            { key: "overview",   icon: "󰋜", label: I18n.t("Genel Bakış", "Overview"),         title: I18n.t("Sistem Genel Bakış", "System Overview"),           subtitle: I18n.t("Donanım telemetrisi, aktif ekran ve hızlı ayar kısayolları", "Hardware telemetry, active display, and quick settings") },
            { key: "usage",      icon: "󰄪", label: I18n.t("Kullanım", "Usage"),               title: I18n.t("Ekran Süresi ve Kullanım", "Screen Time & Usage"),   subtitle: I18n.t("Günlük aktif süre, sistem çalışma süresi ve uygulama dağılımı", "Daily active time, system uptime, and application breakdown") },
            { key: "appearance", icon: "󰏘", label: I18n.t("Görünüm", "Appearance"),           title: I18n.t("Görünüm ve Pencere", "Appearance & Window"),       subtitle: I18n.t("Tasarım kimliği, canlı önizleme ve Hyprland pencere geometrisi", "Visual identity, live preview, and Hyprland window geometry") },
            { key: "bar",        icon: "󰕮", label: I18n.t("Üst Çubuk", "Top Bar"),             title: I18n.t("Üst Çubuk Modülleri", "Top Bar Modules"),          subtitle: I18n.t("Panelde görünecek bileşenleri canlı olarak yönetin", "Toggle top bar components live") },
            { key: "display",    icon: "󰍹", label: I18n.t("Ekran", "Display"),                title: I18n.t("Ekran ve Monitörler", "Display & Monitors"),       subtitle: I18n.t("Çözünürlük, yenileme hızı ve görüntü ölçeklendirme", "Resolution, refresh rate, and display scaling") },
            { key: "input",      icon: "󰌌", label: I18n.t("Klavye ve Fare", "Input"),         title: I18n.t("Klavye ve İşaretçi", "Keyboard & Pointer"),       subtitle: I18n.t("Klavye düzeni, tuş tekrar hızı ve fare hassasiyeti", "Keyboard layout, repeat rate, and pointer sensitivity") },
            { key: "nixos",      icon: SettingsState.isNixos ? "󱄅" : "󰢻", label: SettingsState.isNixos ? "NixOS" : I18n.t("Bakım", "Maintenance"), title: SettingsState.isNixos ? I18n.t("NixOS ve Bakım", "NixOS & Maintenance") : I18n.t("Sistem ve Bakım", "System & Maintenance"), subtitle: SettingsState.isNixos ? I18n.t("Sistem kimliği, nesil komutları ve kalıcı yapılandırma", "System identity, generation commands, and persistent config") : I18n.t("Sistem kimliği, bakım komutları ve kalıcı yapılandırma", "System identity, maintenance commands, and persistent config") },
            { key: "system",     icon: "󰒓", label: I18n.t("Sistem", "System"),                title: I18n.t("Sistem ve Modüller", "System & Modules"),         subtitle: I18n.t("Arayüz dili, yerleşik eklentiler ve varsayılan uygulamalar", "Interface language, built-in modules, and default apps") }
        ]
    }

    readonly property var barModules: {
        var _l = I18n.lang
        var fixed = [
            { prop: "showWorkspaces",   orderKey: "", icon: "󰍹", label: I18n.t("Çalışma Alanları", "Workspaces"), desc: I18n.t("Aktif ve dolu masaüstü numaraları", "Active and occupied workspace indicators") },
            { prop: "showWindowTitle",  orderKey: "", icon: "󰖯", label: I18n.t("Aktif Pencere Adı", "Active Window Title"), desc: I18n.t("Üst çubukta odaktaki pencere başlığını gösterir", "Shows the focused window title in the top bar") },
            { prop: "unifiedSystemCapsule", orderKey: "", icon: "󰒓", label: I18n.t("Birleşik Sistem Kapsülü", "Unified System Capsule"), desc: I18n.t("Ağ, ses ve güç göstergelerini tek Kontrol Merkezi kapsülünde toplar", "Combines network, audio, and power into one Control Center capsule") },
            { prop: "showClock",        orderKey: "", icon: "󰥔", label: I18n.t("Saat ve Hava Durumu", "Clock & Weather"), desc: I18n.t("Tarih, saat ve canlı sıcaklık bilgisi", "Date, time, and live weather status") },
            { prop: "showClockSeconds", orderKey: "", icon: "󱎫", label: I18n.t("Saniye Göster", "Show Seconds"), desc: I18n.t("Üst bar saatinde saniye bilgisini gösterir", "Display seconds on the top bar clock") },
            { prop: "clock24h",         orderKey: "", icon: "󰥔", label: I18n.t("24 Saat Biçimi", "24-Hour Clock"), desc: I18n.t("Kapalıysa 12 saatlik AM/PM biçimi kullanılır", "Uses 12-hour AM/PM format when disabled") },
            { prop: "centerQuickShelf", orderKey: "", icon: "󰅶", label: I18n.t("Merkez Hızlı Raf", "Center Quick Shelf"), desc: I18n.t("Saat üzerine gelince uyanık tut, kayıt, SS, odak, duvar kağıdı ve galeri açılır", "Reveal awake, record, screenshot, focus, wallpaper, and gallery on clock hover") }
        ]
        var right = [
            { prop: "showSystemStats",   orderKey: "systemStats",   icon: "󰍛", label: I18n.t("Sistem Telemetri", "System Telemetry"), desc: I18n.t("CPU, bellek ve disk kullanım özeti", "CPU, memory, and disk usage summary") },
            { prop: "showNetwork",       orderKey: "network",       icon: "󰖩", label: I18n.t("Ağ ve Wi-Fi", "Network & Wi-Fi"),       desc: I18n.t("Bağlantı durumu, VPN ve hız göstergesi", "Connection status, VPN, and speed indicator") },
            { prop: "showVolume",        orderKey: "volume",        icon: "󰕾", label: I18n.t("Ses Düzeyi", "Volume"),                 desc: I18n.t("Ses karıştırıcı ve hızlı susturma", "Audio mixer and quick mute") },
            { prop: "showPower",         orderKey: "power",         icon: "󰐥", label: I18n.t("Güç ve Kontrol", "Power & Control"),    desc: I18n.t("Kontrol merkezi ve oturum eylemleri", "Control center and session actions") },
            { prop: "showNotifications", orderKey: "notifications", icon: "󰂚", label: I18n.t("Bildirim Merkezi", "Notifications"),    desc: I18n.t("Okunmamış uyarı sayacı ve geçmişi", "Unread alert counter and history") },
            { prop: "showTray",          orderKey: "tray",          icon: "󰀻", label: I18n.t("Sistem Tepsisi", "System Tray"),        desc: I18n.t("Arka plan uygulama simgeleri", "Background application icons") }
        ]
        right.sort((a, b) => SettingsState.barOrderIndex(a.orderKey) - SettingsState.barOrderIndex(b.orderKey))
        return fixed.concat(right)
    }

    readonly property var pluginModules: {
        var _l = I18n.lang
        return [
            { prop: "enableAudioMixer",       icon: "󰓃", label: I18n.t("Ses Karıştırıcı", "Audio Mixer"),           desc: I18n.t("Uygulama bazlı ses düzeyi kontrolü", "Per-application volume control") },
            { prop: "enableBluetoothPanel",   icon: "󰂯", label: I18n.t("Bluetooth Yöneticisi", "Bluetooth Manager"), desc: I18n.t("Cihaz eşleştirme ve pil takibi", "Device pairing and battery tracking") },
            { prop: "enableWifiQr",           icon: "󰐲", label: I18n.t("Wi-Fi QR Paylaşımı", "Wi-Fi QR Sharing"),   desc: I18n.t("Aktif ağ için hızlı QR kodu üretimi", "Instant QR code generation for active Wi-Fi") },
            { prop: "enableFocusTimer",       icon: "󰔟", label: I18n.t("Odak Zamanlayıcı", "Focus Timer"),         desc: I18n.t("Pomodoro çalışma ve mola sayacı", "Pomodoro work and break timer") },
            { prop: "enableContainerMonitor", icon: "󰡨", label: I18n.t("Konteyner İzleyici", "Container Monitor"),  desc: I18n.t("Docker ve Podman servis durumu", "Docker and Podman container status") }
        ]
    }

    readonly property int activeBarModuleCount: {
        var count = 0
        for (var i = 0; i < barModules.length; i++) {
            if (SettingsState[barModules[i].prop]) count++
        }
        return count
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

    readonly property var filteredShortcuts: {
        var q = root.shortcutFilter.trim().toLowerCase()
        var list = SettingsState.shortcuts || []
        if (q === "") return list
        var out = []
        for (var i = 0; i < list.length; i++) {
            var item = list[i]
            if (String(item.keys).toLowerCase().indexOf(q) >= 0 ||
                String(item.action).toLowerCase().indexOf(q) >= 0) {
                out.push(item)
            }
        }
        return out
    }

    component DynamicSwitch: EnyxmaSwitch {
        gotham: false
    }

    component DynamicStepperRow: EnyxmaStepperRow {
        gotham: false
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(parent.width - 48, 920)
        height: Math.min(parent.height - 72, 600)
        color: Theme.bgPanel
        radius: Theme.radiusPanel
        border.color: Theme.borderSubtle
        border.width: Theme.borderWidth
        clip: true

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        // ── SOL YAN PANEL ────────────────────────────────────────────────────
        Rectangle {
            id: sidebar
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            width: 236
            color: Theme.bgDark

            Rectangle {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: 1
                color: Theme.borderSubtle
            }

            Column {
                id: brandHeader
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 20
                anchors.leftMargin: 18
                anchors.rightMargin: 16
                spacing: 3

                Text {
                    text: I18n.t("Enyxma Ayarlar", "Enyxma Settings")
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 16
                    font.bold: true
                }

                Text {
                    text: I18n.t("Masaüstü Kontrol Merkezi", "Desktop Control Center")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }

            Rectangle {
                id: globalSearchBox
                anchors.top: brandHeader.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 12
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                height: 34
                radius: Theme.radiusButton
                color: Theme.surface1
                border.color: globalSearchInp.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 8
                    spacing: 6

                    Text {
                        text: "󰍉"
                        color: globalSearchInp.activeFocus ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 13
                    }

                    TextInput {
                        id: globalSearchInp
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        verticalAlignment: TextInput.AlignVCenter
                        text: root.globalFilter
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        clip: true
                        onTextChanged: root.globalFilter = text

                        Component.onCompleted: if (SettingsState.isOpen) focusTimer.restart()

                        Connections {
                            target: SettingsState
                            function onIsOpenChanged() {
                                if (SettingsState.isOpen) focusTimer.restart()
                            }
                        }

                        Timer {
                            id: focusTimer
                            interval: 60
                            repeat: false
                            onTriggered: globalSearchInp.forceActiveFocus()
                        }

                        Keys.onUpPressed: (event) => {
                            if (root.globalFilter.trim() === "") {
                                var idx = 0
                                for (var i = 0; i < root.navItems.length; i++) {
                                    if (root.navItems[i].key === SettingsState.activeTab) { idx = i; break }
                                }
                                var prev = (idx - 1 + root.navItems.length) % root.navItems.length
                                SettingsState.setActiveTab(root.navItems[prev].key)
                                event.accepted = true
                            }
                        }

                        Keys.onDownPressed: (event) => {
                            if (root.globalFilter.trim() === "") {
                                var idx = 0
                                for (var i = 0; i < root.navItems.length; i++) {
                                    if (root.navItems[i].key === SettingsState.activeTab) { idx = i; break }
                                }
                                var next = (idx + 1) % root.navItems.length
                                SettingsState.setActiveTab(root.navItems[next].key)
                                event.accepted = true
                            }
                        }

                        Keys.onReturnPressed: (event) => {
                            if (root.searchResults.length > 0) {
                                SettingsState.setActiveTab(root.searchResults[0].tab)
                                globalSearchInp.text = ""
                                event.accepted = true
                            }
                        }

                        Keys.onEscapePressed: (event) => {
                            if (globalSearchInp.text.length > 0) {
                                globalSearchInp.text = ""
                                event.accepted = true
                            } else {
                                SettingsState.close()
                                event.accepted = true
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.t("Ayar ara...", "Search settings...")
                            color: Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 12
                            visible: parent.text.length === 0
                        }
                    }

                    Text {
                        visible: root.globalFilter.length > 0
                        text: "✕"
                        color: Theme.textSecondary
                        font.pixelSize: 11

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: globalSearchInp.text = ""
                        }
                    }
                }
            }

            Column {
                visible: root.globalFilter.trim() === ""
                anchors.top: globalSearchBox.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.topMargin: 12
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 4

                Repeater {
                    model: root.navItems
                    delegate: Rectangle {
                        id: navBtn
                        required property var modelData
                        readonly property bool active: SettingsState.activeTab === modelData.key
                        width: parent.width
                        height: 36
                        radius: Theme.radiusButton
                        color: active ? Theme.surfaceActive : (navMa.containsMouse ? Theme.surfaceHover : "transparent")
                        border.color: active ? Theme.borderFocus : "transparent"
                        border.width: 1

                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 12
                            anchors.rightMargin: 8
                            spacing: 10

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: navBtn.modelData.icon
                                color: navBtn.active ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 14
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: navBtn.modelData.label
                                color: navBtn.active ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: 12
                                font.bold: navBtn.active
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

            ListView {
                visible: root.globalFilter.trim() !== ""
                anchors.top: globalSearchBox.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: sidebarFooter.top
                anchors.topMargin: 10
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                anchors.bottomMargin: 8
                clip: true
                spacing: 4
                model: root.searchResults

                delegate: Rectangle {
                    id: srRow
                    required property var modelData
                    width: ListView.view.width
                    height: 36
                    radius: Theme.radiusButton
                    color: srMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.color: srMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: 1

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 10
                        text: srRow.modelData.title
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: srMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SettingsState.activeTab = srRow.modelData.tab
                            globalSearchInp.text = ""
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: root.searchResults.length === 0
                    text: I18n.t("Sonuç bulunamadı", "No results found")
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }

            Column {
                id: sidebarFooter
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 14
                spacing: 8

                Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                RowLayout {
                    width: parent.width
                    spacing: 6

                    Rectangle {
                        implicitWidth: badgeText.implicitWidth + 14
                        implicitHeight: 22
                        radius: Theme.radiusSmall
                        color: Theme.surface1
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: I18n.t("DİNAMİK · MATUGEN", "DYNAMIC · MATUGEN")
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 9
                            font.bold: true
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text { text: "Esc"; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 10 }
                }
            }
        }

        // ── SAG ICERIK ALANI ─────────────────────────────────────────────────
        Item {
            id: contentPane
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: sidebar.right
            anchors.right: parent.right
            clip: true

            Item {
                id: contentHeader
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 62

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: headerActions.left
                    anchors.leftMargin: 22
                    anchors.rightMargin: 12
                    spacing: 3

                    Text {
                        width: parent.width
                        text: root.currentNav.title
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: 16
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: root.currentNav.subtitle
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }
                }

                RowLayout {
                    id: headerActions
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    spacing: 8

                    Rectangle {
                        visible: SettingsState.undoLabel !== ""
                        implicitWidth: undoInlineRow.implicitWidth + 14
                        implicitHeight: 28
                        radius: Theme.radiusButton
                        color: Theme.bgDark
                        border.color: Theme.accent
                        border.width: 1

                        RowLayout {
                            id: undoInlineRow
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: I18n.t("Geri Al", "Undo")
                                color: undoMa.containsMouse ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: true

                                MouseArea {
                                    id: undoMa
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SettingsState.undoLast()
                                }
                            }

                            Text {
                                text: "✕"
                                color: undoDismissMa.containsMouse ? Theme.accent : Theme.textMuted
                                font.pixelSize: 10

                                MouseArea {
                                    id: undoDismissMa
                                    anchors.fill: parent
                                    anchors.margins: -3
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SettingsState.dismissUndo()
                                }
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: saveBadgeText.implicitWidth + 14
                        implicitHeight: 28
                        radius: Theme.radiusButton
                        color: Theme.surface1
                        border.color: SettingsState.justSaved ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: saveBadgeText
                            anchors.centerIn: parent
                            text: SettingsState.justSaved
                                ? I18n.t("Kaydedildi ✓", "Saved ✓")
                                : I18n.t("Oto Kayıt", "Auto-Save")
                            color: SettingsState.justSaved ? Theme.accent : Theme.textMuted
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: SettingsState.justSaved
                        }
                    }

                    Rectangle {
                        id: headerResetBtn
                        property bool armed: false
                        implicitWidth: headerResetText.implicitWidth + 14
                        implicitHeight: 28
                        radius: Theme.radiusButton
                        color: headerResetBtn.armed ? Theme.danger : (headerResetMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                        border.color: (headerResetBtn.armed || headerResetMa.containsMouse) ? Theme.danger : Theme.borderSubtle
                        border.width: 1

                        Timer {
                            id: resetArmTimer
                            interval: 3000
                            onTriggered: headerResetBtn.armed = false
                        }

                        Text {
                            id: headerResetText
                            anchors.centerIn: parent
                            text: headerResetBtn.armed ? I18n.t("Emin misin?", "Confirm?") : I18n.t("Sıfırla", "Reset")
                            color: headerResetBtn.armed ? Theme.textPrimary : (headerResetMa.containsMouse ? Theme.danger : Theme.textSecondary)
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: headerResetBtn.armed
                        }

                        MouseArea {
                            id: headerResetMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (headerResetBtn.armed) {
                                    headerResetBtn.armed = false
                                    resetArmTimer.stop()
                                    SettingsState.resetDefaults()
                                } else {
                                    headerResetBtn.armed = true
                                    resetArmTimer.restart()
                                }
                            }
                        }
                    }

                    Rectangle {
                        id: closeBtn
                        width: 28
                        height: 28
                        radius: Theme.radiusButton
                        color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.color: closeMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: 1

                        Text { anchors.centerIn: parent; text: "✕"; color: closeMa.containsMouse ? Theme.accent : Theme.textSecondary; font.pixelSize: 12 }
                        MouseArea { id: closeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.close() }
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: Theme.borderSubtle
                }
            }

            Item {
                id: bodyArea
                anchors.top: contentHeader.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 20
                clip: true

                // ── SEKME 1: GENEL BAKIS ─────────────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "overview"
                    contentHeight: overviewCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: overviewCol
                        width: parent.width
                        spacing: 12

                        Text { text: I18n.t("Donanım ve Oturum Özeti", "Hardware & Session Summary"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        GridLayout {
                            width: parent.width
                            columns: 2
                            rowSpacing: 8
                            columnSpacing: 8

                            Repeater {
                                model: {
                                    var _l = I18n.lang
                                    return [
                                        { label: I18n.t("İşlemci", "Processor"),     value: PerformanceState.cpuModel + " · " + I18n.pct(PerformanceState.cpuPercent) },
                                        { label: I18n.t("Ekran Kartı", "GPU"), value: PerformanceState.gpuModel },
                                        { label: I18n.t("Bellek", "Memory"),      value: PerformanceState.memUsedGiB.toFixed(1) + " / " + PerformanceState.memTotalGiB.toFixed(1) + " GiB · " + I18n.pct(PerformanceState.memPercent) },
                                        { label: I18n.t("Depolama", "Storage"),    value: StorageState.rootMount + " · " + I18n.pct(StorageState.rootPercent) + " · " + StorageState.rootUsedGiB.toFixed(0) + " GiB" },
                                        { label: I18n.t("Ekran", "Display"),       value: (SettingsState.monitors.length > 0) ? (SettingsState.monitors[0].name + " · " + SettingsState.monitors[0].width + "×" + SettingsState.monitors[0].height + " @ " + Math.round(SettingsState.monitors[0].refreshRate) + "Hz") : I18n.t("Algılanıyor", "Detecting") },
                                        { label: I18n.t("Ağ", "Network"),          value: NetworkState.isConnected ? ((NetworkState.ssid || NetworkState.connectionName || I18n.t("Bağlı", "Connected")) + " · " + NetworkState.ipAddress) : I18n.t("Çevrimdışı", "Offline") }
                                    ]
                                }
                                delegate: Rectangle {
                                    id: ovCard
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 56
                                    radius: Theme.radiusButton
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: 1

                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.margins: 12
                                        spacing: 3

                                        Text { text: ovCard.modelData.label; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                                        Text { width: parent.width; text: ovCard.modelData.value; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true; elide: Text.ElideRight }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            visible: SettingsState.isNixos
                            width: parent.width
                            implicitHeight: 54
                            radius: Theme.radiusButton
                            color: Theme.surface1
                            border.color: UpdateState.staleCount > 0 ? Theme.accent : Theme.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 12
                                spacing: 10

                                Rectangle {
                                    width: 8
                                    height: 8
                                    radius: 4
                                    color: !UpdateState.hasData ? Theme.textMuted : (UpdateState.staleCount > 0 ? Theme.accent : Theme.success)
                                }

                                Column {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: I18n.t("Sistem Güncelliği", "System Freshness")
                                        color: Theme.textMuted
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        font.bold: true
                                    }

                                    Text {
                                        width: parent.width
                                        text: UpdateState.refreshing
                                            ? I18n.t("Denetleniyor...", "Checking...")
                                            : (UpdateState.toolMissing
                                                ? I18n.t("enyxma-update bu sistemde kurulu değil", "enyxma-update is not installed on this host")
                                                : (UpdateState.hasData
                                                    ? (I18n.t(UpdateState.summaryTr, UpdateState.summaryEn) + (UpdateState.staleNames !== "" ? (" · " + UpdateState.staleNames) : ""))
                                                    : I18n.t("Henüz denetlenmedi · enyxma status", "Not checked yet · enyxma status")))
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                }

                                Rectangle {
                                    implicitWidth: updBtnTxt.implicitWidth + 18
                                    implicitHeight: 28
                                    radius: Theme.radiusButton
                                    color: UpdateState.justChecked ? Theme.surfaceActive : (updMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                                    border.color: UpdateState.justChecked ? Theme.success : (updMa.containsMouse ? Theme.accent : Theme.borderSubtle)
                                    border.width: 1

                                    Text {
                                        id: updBtnTxt
                                        anchors.centerIn: parent
                                        text: UpdateState.refreshing
                                            ? "…"
                                            : (UpdateState.justChecked ? I18n.t("✓ Denetlendi", "✓ Checked") : I18n.t("Denetle", "Check"))
                                        color: UpdateState.justChecked ? Theme.success : Theme.textPrimary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: updMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: UpdateState.refresh()
                                    }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        Text { text: I18n.t("Hızlı Erişim", "Quick Access"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width
                            spacing: 8

                            Repeater {
                                model: [
                                    { tab: "appearance", icon: "󰏘", label: "Tema ve Stil" },
                                    { tab: "display",    icon: "󰍹", label: I18n.t("Ekran Ayarları", "Display Settings") },
                                    { tab: "nixos",      icon: SettingsState.isNixos ? "󱄅" : "󰢻", label: SettingsState.isNixos ? "NixOS" : I18n.t("Bakım", "Maintenance") }
                                ]
                                delegate: Rectangle {
                                    id: qBtn
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 42
                                    radius: Theme.radiusButton
                                    color: qMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                    border.color: qMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Row {
                                        anchors.centerIn: parent
                                        spacing: 8

                                        Text { text: qBtn.modelData.icon; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 14 }
                                        Text { text: qBtn.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    }

                                    MouseArea {
                                        id: qMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                        onClicked: SettingsState.activeTab = qBtn.modelData.tab
                                    }
                                }
                            }
                        }
                    }
                }

                // ── SEKME 2: GORUNUM VE PENCERE ──────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "appearance"
                    contentHeight: appearanceCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: appearanceCol
                        width: parent.width
                        spacing: 12

                        Text { text: I18n.t("Tasarım Kimliği", "Design Identity"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width
                            spacing: 10

                            Repeater {
                                model: [
                                    { key: "dynamic", title: I18n.t("Dinamik · Matugen", "Dynamic · Matugen"),  desc: I18n.t("Duvar kağıdından türetilen yumuşak renkler", "Adaptive colors extracted from your wallpaper") },
                                    { key: "gotham",  title: I18n.t("Gotham · Brutalist", "Gotham · Brutalist"), desc: I18n.t("Keskin köşeler, koyu yüzey ve kehribar vurgu", "Sharp corners, dark obsidian surfaces, and amber accents") }
                                ]
                                delegate: Rectangle {
                                    id: themeCard
                                    required property var modelData
                                    readonly property bool active: (modelData.key === "gotham") ? Theme.isGotham : !Theme.isGotham
                                    Layout.fillWidth: true
                                    implicitHeight: 70
                                    radius: Theme.radiusButton
                                    color: active ? Theme.surfaceActive : (themeMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Column {
                                        anchors.fill: parent; anchors.margins: 12; spacing: 5

                                        RowLayout {
                                            width: parent.width; spacing: 6
                                            Text { text: themeCard.modelData.title; color: themeCard.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                                            Rectangle {
                                                visible: themeCard.active; implicitWidth: activeLbl.implicitWidth + 12; implicitHeight: 18; radius: Theme.radiusSmall; color: Theme.accent
                                                Text { id: activeLbl; anchors.centerIn: parent; text: I18n.t("Aktif", "Active"); color: Theme.accentOn; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                                            }
                                        }

                                        Text { width: parent.width; text: themeCard.modelData.desc; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                                    }

                                    MouseArea { id: themeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: WallpaperState.setThemePreset(themeCard.modelData.key) }
                                }
                            }
                        }

                        // Kompakt Enyxma Canli Onizleme
                        Rectangle {
                            width: parent.width
                            height: 54
                            radius: Theme.radiusButton
                            color: Theme.bgDark
                            border.color: Theme.borderSubtle
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Text { text: I18n.t("Canlı Önizleme", "Live Preview"); color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                                Rectangle {
                                    implicitWidth: 36; implicitHeight: 24
                                    radius: SettingsState.customHyprStyle ? Math.min(8, SettingsState.hyprRounding) : Theme.radiusSmall
                                    color: Theme.surface1; border.color: Theme.accent; border.width: SettingsState.customHyprStyle ? Math.max(1, SettingsState.hyprBorderSize) : 1
                                }
                                DynamicSwitch { checked: true }
                                Rectangle {
                                    implicitWidth: 88; implicitHeight: 26; radius: Theme.radiusSmall; color: Theme.accent
                                    Text { anchors.centerIn: parent; text: I18n.t("Örnek Eylem", "Sample Action"); color: Theme.accentOn; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: wpMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: wpMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Text { text: "󰸉"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 18 }
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Duvar Kağıdı Galerisi", "Wallpaper Gallery"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Arka plan görselini değiştirin ve renk paletini yenileyin", "Change wallpaper and refresh theme palette"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                                }
                                Rectangle {
                                    implicitWidth: 68; implicitHeight: 26; radius: Theme.radiusSmall; color: Theme.surface2; border.color: wpMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: I18n.t("Aç →", "Open →"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                }
                            }
                            MouseArea { id: wpMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { SettingsState.close(); WallpaperState.openPicker() } }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        RowLayout {
                            width: parent.width
                            Text { text: I18n.t("Hyprland Pencere Geometrisi", "Hyprland Window Geometry"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                            Rectangle {
                                visible: SettingsState.customHyprStyle; implicitWidth: 118; implicitHeight: 22; radius: Theme.radiusSmall
                                color: rstHyprMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("Tema Varsayılanı", "Theme Default"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                                MouseArea { id: rstHyprMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetHyprStyle() }
                            }
                        }

                        DynamicStepperRow {
                            title: I18n.t("Köşe Yuvarlaklığı", "Corner Radius")
                            subtitle: I18n.t("Pencere köşelerinin piksel cinsinden yumuşaklığı", "Window corner rounding in pixels")
                            valueText: SettingsState.hyprRounding + " px"
                            onDecrement: SettingsState.setHyprSetting("hyprRounding", Math.max(0, SettingsState.hyprRounding - 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprRounding", Math.min(24, SettingsState.hyprRounding + 2), I18n.t("Köşe yuvarlaklığı güncellendi", "Corner radius updated"))
                        }

                        DynamicStepperRow {
                            title: I18n.t("İç Pencere Boşluğu", "Inner Gaps")
                            subtitle: I18n.t("Yan yana pencereler arasındaki mesafe", "Spacing between tiled windows")
                            valueText: SettingsState.hyprGapsIn + " px"
                            onDecrement: SettingsState.setHyprSetting("hyprGapsIn", Math.max(0, SettingsState.hyprGapsIn - 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprGapsIn", Math.min(24, SettingsState.hyprGapsIn + 2), I18n.t("İç boşluk güncellendi", "Inner gaps updated"))
                        }

                        DynamicStepperRow {
                            title: I18n.t("Dış Kenar Boşluğu", "Outer Gaps")
                            subtitle: I18n.t("Pencereler ile ekran kenarı arasındaki mesafe", "Spacing between windows and screen edge")
                            valueText: SettingsState.hyprGapsOut + " px"
                            onDecrement: SettingsState.setHyprSetting("hyprGapsOut", Math.max(0, SettingsState.hyprGapsOut - 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprGapsOut", Math.min(32, SettingsState.hyprGapsOut + 2), I18n.t("Dış boşluk güncellendi", "Outer gaps updated"))
                        }

                        DynamicStepperRow {
                            title: I18n.t("Kenarlık Kalınlığı", "Border Width")
                            subtitle: I18n.t("Aktif ve pasif pencere çerçeve kalınlığı", "Active and inactive window border thickness")
                            valueText: SettingsState.hyprBorderSize + " px"
                            onDecrement: SettingsState.setHyprSetting("hyprBorderSize", Math.max(0, SettingsState.hyprBorderSize - 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprBorderSize", Math.min(6, SettingsState.hyprBorderSize + 1), I18n.t("Kenarlık kalınlığı güncellendi", "Border width updated"))
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: blurMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Pencere Bulanıklığı", "Window Blur"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Saydam pencerelerin arkasındaki bulanıklık efektini açar", "Enable background blur behind translucent windows"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.hyprBlur }
                            }
                            MouseArea { id: blurMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setHyprSetting("hyprBlur", !SettingsState.hyprBlur, I18n.t("Bulanıklık güncellendi", "Blur updated")) }
                        }

                        DynamicStepperRow {
                            title: I18n.t("Aktif Pencere Opaklığı", "Active Window Opacity")
                            subtitle: I18n.t("Odaktaki pencerenin saydamlık oranı", "Opacity of the focused window")
                            valueText: Math.round(SettingsState.hyprActiveOpacity * 100) + "%"
                            onDecrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.max(0.75, Math.round((SettingsState.hyprActiveOpacity - 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprActiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprActiveOpacity + 0.05) * 100) / 100), I18n.t("Aktif opaklık güncellendi", "Active opacity updated"))
                        }

                        DynamicStepperRow {
                            title: I18n.t("Pasif Pencere Opaklığı", "Inactive Window Opacity")
                            subtitle: I18n.t("Arka plandaki pencerelerin saydamlık oranı", "Opacity of unfocused windows")
                            valueText: Math.round(SettingsState.hyprInactiveOpacity * 100) + "%"
                            onDecrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.max(0.70, Math.round((SettingsState.hyprInactiveOpacity - 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
                            onIncrement: SettingsState.setHyprSetting("hyprInactiveOpacity", Math.min(1.00, Math.round((SettingsState.hyprInactiveOpacity + 0.05) * 100) / 100), I18n.t("Pasif opaklık güncellendi", "Inactive opacity updated"))
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: shadowMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Pencere Gölgesi", "Window Shadow"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Pencerelerin altında derinlik gölgesi oluşturur", "Render drop shadows beneath windows"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.hyprShadow }
                            }
                            MouseArea { id: shadowMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setHyprSetting("hyprShadow", !SettingsState.hyprShadow, I18n.t("Pencere gölgesi güncellendi", "Window shadow updated")) }
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: animMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Hyprland Animasyonları", "Hyprland Animations"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Pencere açılış ve çalışma alanı geçiş efektlerini kontrol eder", "Toggle window and workspace transition animations"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.hyprAnimations }
                            }
                            MouseArea { id: animMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setHyprSetting("hyprAnimations", !SettingsState.hyprAnimations, I18n.t("Hyprland animasyonları güncellendi", "Hyprland animations updated")) }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Davranış ve Çubuk Geometrisi", "Behavior & Bar Geometry"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: lpMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: SettingsState.lowPowerMode ? Theme.accent : Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Düşük Güç / Performans Modu", "Low Power / Performance Mode"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Bulanıklık, gölge ve tüm animasyonları tek tıkla kapatır", "Disables blur, shadows, and animations at once"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.lowPowerMode }
                            }
                            MouseArea { id: lpMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.toggleLowPowerMode() }
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: rmMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Hareket ve Animasyonları Azalt", "Reduce Motion"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Panel geçişleri ve açılış animasyonlarını anlık hale getirir", "Make panel transitions instant"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.reduceMotion }
                            }
                            MouseArea { id: rmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.toggleBoolSetting("reduceMotion", I18n.t("Hareket tercihi güncellendi", "Motion preference updated")) }
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: bvMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Üst Çubuk Görünür", "Top Bar Visible"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Ekranın üstündeki Enyxma durum çubuğunu gösterir veya gizler", "Show or hide the Enyxma top status bar"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.barVisible }
                            }
                            MouseArea { id: bvMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.toggleBoolSetting("barVisible", I18n.t("Üst çubuk görünürlüğü güncellendi", "Top bar visibility updated")) }
                        }

                        DynamicStepperRow {
                            title: I18n.t("Üst Çubuk Yüksekliği", "Top Bar Height")
                            subtitle: I18n.t("Üst panelin piksel cinsinden dikey kalınlığı", "Vertical height offset of the top bar")
                            valueText: Theme.barHeight + " px"
                            onDecrement: SettingsState.adjustBarHeight(-1)
                            onIncrement: SettingsState.adjustBarHeight(1)
                        }
                    }
                }

                // ── SEKME 3: UST CUBUK MODULLERI ─────────────────────────────
                Item {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "bar"

                    // ── ÜST ÇUBUK STİLİ SEÇİCİ ───────────────────────
                    ColumnLayout {
                        id: barStyleBox
                        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right
                        spacing: 6

                        Text {
                            text: I18n.t("Üst Çubuk Stili", "Top Bar Style")
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Repeater {
                                model: {
                                    var _l = I18n.lang
                                    return [
                                        { id: "classic", icon: "󰕮", label: I18n.t("Klasik Çubuk", "Classic Bar"), desc: I18n.t("Tam genişlikli modüler üst çubuk", "Full-width modular top bar") },
                                        { id: "eclipse", icon: "󰖔", label: "Nightmare Eclipse", desc: I18n.t("Üst kenara yaslı bağımsız canlı ada", "Standalone top-edge live island") }
                                    ]
                                }
                                delegate: Rectangle {
                                    id: stCard
                                    required property var modelData
                                    readonly property bool sel: SettingsState.barStyle === modelData.id
                                    Layout.fillWidth: true
                                    implicitHeight: 54
                                    radius: Theme.radiusButton
                                    color: sel ? Theme.surfaceActive : (stMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.width: 1
                                    border.color: sel ? Theme.accent : Theme.borderSubtle

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 10

                                        Text {
                                            text: stCard.modelData.icon
                                            color: stCard.sel ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: 18
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Text {
                                                text: stCard.modelData.label
                                                color: stCard.sel ? Theme.accent : Theme.textPrimary
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 12
                                                font.bold: true
                                            }
                                            Text {
                                                text: stCard.modelData.desc
                                                color: Theme.textMuted
                                                font.family: Theme.fontFamily
                                                font.pixelSize: 10
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: stMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Qt.callLater(() => SettingsState.setBarStyle(stCard.modelData.id))
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        id: barSummaryRow
                        anchors.top: barStyleBox.bottom; anchors.topMargin: 12; anchors.left: parent.left; anchors.right: parent.right; height: 26; spacing: 10
                        Text { text: I18n.t("Aktif Modüller", "Active Modules"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                        Text { text: root.activeBarModuleCount + " / " + root.barModules.length + I18n.t(" aktif", " active"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true }
                        Rectangle {
                            implicitWidth: dynResetBarTxt.implicitWidth + 16; height: 24; radius: Theme.radiusSmall
                            color: dynResetBarMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: dynResetBarMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                            Text { id: dynResetBarTxt; anchors.centerIn: parent; text: I18n.t("Sırayı Sıfırla", "Reset Order"); color: dynResetBarMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                            MouseArea { id: dynResetBarMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetBarOrder() }
                        }
                    }

                    ListView {
                        anchors.top: barSummaryRow.bottom; anchors.topMargin: 10; anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
                        clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
                        model: root.barModules

                        delegate: Rectangle {
                            id: barRow
                            required property var modelData
                            required property int index
                            readonly property bool isOn: !!SettingsState[modelData.prop]
                            readonly property bool canReorder: modelData.orderKey !== ""
                            width: ListView.view.width; height: 48; radius: Theme.radiusButton
                            color: barRowMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1

                            MouseArea {
                                id: barRowMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: SettingsState.toggleBoolSetting(barRow.modelData.prop, barRow.modelData.label + I18n.t(" güncellendi", " updated"))
                            }

                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 10
                                Text { text: barRow.modelData.icon; color: barRow.isOn ? Theme.accent : Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 15 }
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { width: parent.width; text: barRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight }
                                    Text { width: parent.width; text: barRow.modelData.desc; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                                }
                                Row {
                                    visible: barRow.canReorder
                                    spacing: 4
                                    Rectangle {
                                        width: 24; height: 24; radius: Theme.radiusSmall
                                        color: upMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                                        border.color: upMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                        Text { anchors.centerIn: parent; text: "↑"; color: upMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 11 }
                                        MouseArea { id: upMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.moveBarModule(barRow.modelData.orderKey, -1) }
                                    }
                                    Rectangle {
                                        width: 24; height: 24; radius: Theme.radiusSmall
                                        color: dnMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                                        border.color: dnMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                        Text { anchors.centerIn: parent; text: "↓"; color: dnMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 11 }
                                        MouseArea { id: dnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.moveBarModule(barRow.modelData.orderKey, 1) }
                                    }
                                }
                                DynamicSwitch { checked: barRow.isOn }
                            }
                        }
                    }
                }

                // ── SEKME 4: EKRAN VE MONITORLER ─────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "display"
                    contentHeight: displayCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: displayCol
                        width: parent.width
                        spacing: 12

                        RowLayout {
                            width: parent.width
                            Text { text: I18n.t("Bağlı Monitörler", "Connected Monitors"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                            Rectangle {
                                implicitWidth: 74; implicitHeight: 24; radius: Theme.radiusSmall
                                color: refMonMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: refMonMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("↻ Yenile", "↻ Refresh"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                MouseArea { id: refMonMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.refreshMonitors() }
                            }
                        }

                        Repeater {
                            model: SettingsState.monitors
                            delegate: Rectangle {
                                id: monCard
                                required property var modelData
                                width: displayCol.width
                                height: monCol.implicitHeight + 24
                                radius: Theme.radiusButton
                                color: Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: 1

                                Column {
                                    id: monCol
                                    anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 12; spacing: 10

                                    RowLayout {
                                        width: parent.width
                                        Text { text: monCard.modelData.name + " · " + monCard.modelData.model; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 13; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
                                        Text { text: monCard.modelData.width + "×" + monCard.modelData.height + " @ " + Math.round(monCard.modelData.refreshRate) + "Hz · " + Number(monCard.modelData.scale).toFixed(2) + "x"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                                    }

                                    Text { text: I18n.t("Çözünürlük ve Yenileme Hızı", "Resolution & Refresh Rate"); color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }

                                    Flow {
                                        width: parent.width; spacing: 6
                                        Repeater {
                                            model: monCard.modelData.modes
                                            delegate: Rectangle {
                                                id: modeChip
                                                required property var modelData
                                                readonly property bool isCur: (monCard.modelData.width + "x" + monCard.modelData.height + "@" + Math.round(monCard.modelData.refreshRate)) === modelData.spec
                                                implicitWidth: modeLbl.implicitWidth + 16; implicitHeight: 26; radius: Theme.radiusSmall
                                                color: isCur ? Theme.surfaceActive : (modeMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                                                border.color: isCur ? Theme.accent : Theme.borderSubtle; border.width: 1
                                                Text { id: modeLbl; anchors.centerIn: parent; text: modeChip.modelData.label; color: modeChip.isCur ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10 }
                                                MouseArea { id: modeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.applyMonitorMode(monCard.modelData.name, modeChip.modelData.spec, monCard.modelData.x, monCard.modelData.y, monCard.modelData.scale) }
                                            }
                                        }
                                    }

                                    Text { text: I18n.t("Görüntü Ölçeği", "Display Scale"); color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }

                                    RowLayout {
                                        width: parent.width; spacing: 6
                                        Repeater {
                                            model: [ 1.0, 1.25, 1.5, 2.0 ]
                                            delegate: Rectangle {
                                                id: scaleChip
                                                required property real modelData
                                                readonly property bool isCur: Math.abs(monCard.modelData.scale - modelData) < 0.05
                                                Layout.fillWidth: true; implicitHeight: 28; radius: Theme.radiusSmall
                                                color: isCur ? Theme.surfaceActive : (scaleMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
                                                border.color: isCur ? Theme.accent : Theme.borderSubtle; border.width: 1
                                                Text { anchors.centerIn: parent; text: Number(scaleChip.modelData).toFixed(2) + "x"; color: scaleChip.isCur ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: scaleChip.isCur }
                                                MouseArea { id: scaleMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setMonitorScale(monCard.modelData.name, monCard.modelData.width, monCard.modelData.height, monCard.modelData.refreshRate, monCard.modelData.x, monCard.modelData.y, scaleChip.modelData) }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        Text { text: I18n.t("Adaptif Yenileme — VRR", "Adaptive Sync — VRR"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [
                                    { mode: 0, label: I18n.t("Kapalı", "Off") },
                                    { mode: 1, label: I18n.t("Her Zaman", "Always") },
                                    { mode: 2, label: I18n.t("Tam Ekran", "Fullscreen") }
                                ]
                                delegate: Rectangle {
                                    id: vrrChip
                                    required property var modelData
                                    readonly property bool active: SettingsState.hyprVrr === modelData.mode
                                    Layout.fillWidth: true; implicitHeight: 32; radius: Theme.radiusButton
                                    color: active ? Theme.surfaceActive : (vrrMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: vrrChip.modelData.label; color: vrrChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: vrrChip.active }
                                    MouseArea { id: vrrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.applyVrr(vrrChip.modelData.mode) }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width; height: 54; radius: Theme.radiusButton
                            color: hdrMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Tam Ekran Otomatik HDR", "Fullscreen Auto HDR"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Tam ekran videoda 1–2 sn siyah ekran oluyorsa kapalı bırakın", "Keep off if fullscreen video causes a brief black screen"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.hyprAutoHdr }
                            }
                            MouseArea { id: hdrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.applyAutoHdr(!SettingsState.hyprAutoHdr) }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        Text { text: I18n.t("Gece Işığı — Hyprsunset", "Night Light — Hyprsunset"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: nlMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Gece Işığı Filtresi", "Night Light Filter"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Mavi ışığı azaltarak göz yorgunluğunu düşürür", "Reduces blue light to ease eye strain"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.nightLightEnabled }
                            }
                            MouseArea { id: nlMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.toggleNightLight() }
                        }

                        DynamicStepperRow {
                            title: I18n.t("Renk Sıcaklığı", "Color Temperature")
                            subtitle: I18n.t("Düşük Kelvin değeri daha sıcak kehribar tonu verir", "Lower Kelvin values produce warmer amber tones")
                            valueText: SettingsState.nightLightTemp + " K"
                            onDecrement: SettingsState.setNightLightTemp(SettingsState.nightLightTemp - 250)
                            onIncrement: SettingsState.setNightLightTemp(SettingsState.nightLightTemp + 250)
                        }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [
                                    { temp: 3500, label: I18n.t("3500K · Sıcak", "3500K · Warm") },
                                    { temp: 4500, label: I18n.t("4500K · Dengeli", "4500K · Balanced") },
                                    { temp: 5500, label: I18n.t("5500K · Hafif", "5500K · Mild") }
                                ]
                                delegate: Rectangle {
                                    id: nlPreset
                                    required property var modelData
                                    readonly property bool active: SettingsState.nightLightTemp === modelData.temp
                                    Layout.fillWidth: true; implicitHeight: 30; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (nlPMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: nlPreset.modelData.label; color: nlPreset.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: nlPreset.active }
                                    MouseArea { id: nlPMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setNightLightTemp(nlPreset.modelData.temp) }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        Text { text: I18n.t("Güç ve Otomatik Kilit — Hypridle", "Power & Auto Lock — Hypridle"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: idleEnMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Otomatik Kilit ve Uyku", "Auto Lock & Sleep"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Etkinlik olmadığında ekran kilidi ve güç tasarrufu uygular", "Locks screen and manages display power when idle"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.idleEnabled }
                            }
                            MouseArea { id: idleEnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleEnabled", !SettingsState.idleEnabled, I18n.t("Otomatik kilit durumu güncellendi", "Auto-lock state updated")) }
                        }

                        RowLayout {
                            width: parent.width; spacing: 6
                            Text { text: I18n.t("Ekranı Kilitle", "Lock Screen"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; Layout.preferredWidth: 118 }
                            Repeater {
                                model: [ 0, 3, 5, 10, 15 ]
                                delegate: Rectangle {
                                    id: lockChip
                                    required property int modelData
                                    readonly property bool active: SettingsState.idleLockMin === modelData
                                    Layout.fillWidth: true; implicitHeight: 28; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (lockMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: lockChip.modelData === 0 ? I18n.t("Kapalı", "Off") : (lockChip.modelData + I18n.t(" dk", " min")); color: lockChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: lockChip.active }
                                    MouseArea { id: lockMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleLockMin", lockChip.modelData, I18n.t("Kilit süresi güncellendi", "Lock timeout updated")) }
                                }
                            }
                        }

                        RowLayout {
                            width: parent.width; spacing: 6
                            Text { text: I18n.t("Ekranı Kapat", "Screen Off"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; Layout.preferredWidth: 118 }
                            Repeater {
                                model: [ 0, 5, 10, 15, 30 ]
                                delegate: Rectangle {
                                    id: dpmsChip
                                    required property int modelData
                                    readonly property bool active: SettingsState.idleScreenOffMin === modelData
                                    Layout.fillWidth: true; implicitHeight: 28; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (dpmsMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: dpmsChip.modelData === 0 ? I18n.t("Kapalı", "Off") : (dpmsChip.modelData + I18n.t(" dk", " min")); color: dpmsChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: dpmsChip.active }
                                    MouseArea { id: dpmsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleScreenOffMin", dpmsChip.modelData, I18n.t("Ekran kapatma süresi güncellendi", "Screen-off timeout updated")) }
                                }
                            }
                        }

                        RowLayout {
                            width: parent.width; spacing: 6
                            Text { text: I18n.t("Sistemi Uyut", "Suspend System"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; Layout.preferredWidth: 118 }
                            Repeater {
                                model: [ 0, 15, 30, 60 ]
                                delegate: Rectangle {
                                    id: suspChip
                                    required property int modelData
                                    readonly property bool active: SettingsState.idleSuspendMin === modelData
                                    Layout.fillWidth: true; implicitHeight: 28; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (suspMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: suspChip.modelData === 0 ? I18n.t("Kapalı", "Off") : (suspChip.modelData + I18n.t(" dk", " min")); color: suspChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: suspChip.active }
                                    MouseArea { id: suspMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleSuspendMin", suspChip.modelData, I18n.t("Uyku süresi güncellendi", "Suspend timeout updated")) }
                                }
                            }
                        }
                    }
                }

                // ── SEKME 5: KLAVYE VE FARE ──────────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "input"
                    contentHeight: inputCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: inputCol
                        width: parent.width
                        spacing: 12

                        Text { text: I18n.t("Klavye Düzeni", "Keyboard Layout"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [
                                    { code: "tr",    label: "TR · Türkçe Q" },
                                    { code: "us",    label: I18n.t("US · İngilizce", "US · English") },
                                    { code: "tr,us", label: "TR + US" },
                                    { code: "de",    label: I18n.t("DE · Almanca", "DE · German") }
                                ]
                                delegate: Rectangle {
                                    id: kbChip
                                    required property var modelData
                                    readonly property bool active: SettingsState.kbLayout === modelData.code
                                    Layout.fillWidth: true; implicitHeight: 34; radius: Theme.radiusButton
                                    color: active ? Theme.surfaceActive : (kbMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: kbChip.modelData.label; color: kbChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: kbChip.active }
                                    MouseArea { id: kbMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setInputSetting("kbLayout", kbChip.modelData.code, I18n.t("Klavye düzeni değişti", "Keyboard layout changed")) }
                                }
                            }
                        }

                        DynamicStepperRow {
                            title: I18n.t("Tuş Tekrar Hızı", "Repeat Rate")
                            subtitle: I18n.t("Basılı tutulan tuşun saniyedeki tekrar sayısı", "Key repeats per second while held")
                            valueText: SettingsState.kbRepeatRate + " /sn"
                            onDecrement: SettingsState.setInputSetting("kbRepeatRate", Math.max(15, SettingsState.kbRepeatRate - 5), I18n.t("Tekrar hızı güncellendi", "Repeat rate updated"))
                            onIncrement: SettingsState.setInputSetting("kbRepeatRate", Math.min(80, SettingsState.kbRepeatRate + 5), I18n.t("Tekrar hızı güncellendi", "Repeat rate updated"))
                        }

                        DynamicStepperRow {
                            title: I18n.t("Tuş Tekrar Gecikmesi", "Repeat Delay")
                            subtitle: I18n.t("Tekrar başlamadan önce beklenecek süre", "Delay before key repeat starts")
                            valueText: SettingsState.kbRepeatDelay + " ms"
                            onDecrement: SettingsState.setInputSetting("kbRepeatDelay", Math.max(150, SettingsState.kbRepeatDelay - 50), I18n.t("Tekrar gecikmesi güncellendi", "Repeat delay updated"))
                            onIncrement: SettingsState.setInputSetting("kbRepeatDelay", Math.min(600, SettingsState.kbRepeatDelay + 50), I18n.t("Tekrar gecikmesi güncellendi", "Repeat delay updated"))
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Fare ve Dokunmatik Yüzey", "Mouse & Touchpad"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        DynamicStepperRow {
                            title: I18n.t("Fare Hassasiyeti", "Pointer Sensitivity")
                            subtitle: I18n.t("Hyprland işaretçi hız çarpanı", "Hyprland pointer speed multiplier")
                            valueText: SettingsState.mouseSensitivity.toFixed(1)
                            onDecrement: SettingsState.setInputSetting("mouseSensitivity", Math.max(-0.8, Math.round((SettingsState.mouseSensitivity - 0.1) * 10) / 10), I18n.t("Fare hassasiyeti güncellendi", "Pointer sensitivity updated"))
                            onIncrement: SettingsState.setInputSetting("mouseSensitivity", Math.min(0.8, Math.round((SettingsState.mouseSensitivity + 0.1) * 10) / 10), I18n.t("Fare hassasiyeti güncellendi", "Pointer sensitivity updated"))
                        }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: nsMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Doğal Kaydırma", "Natural Scrolling"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Dokunmatik yüzeyde içerik yönünü parmak hareketiyle eşler", "Reverses scroll direction on touchpads"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: SettingsState.naturalScroll }
                            }
                            MouseArea { id: nsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setInputSetting("naturalScroll", !SettingsState.naturalScroll, I18n.t("Doğal kaydırma güncellendi", "Natural scrolling updated")) }
                        }
                    }
                }

                // ── SEKME 6: NIXOS VE BAKIM ──────────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "nixos"
                    contentHeight: nixosCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: nixosCol
                        width: parent.width
                        spacing: 12

                        RowLayout {
                            width: parent.width; spacing: 8
                            Text {
                                Layout.fillWidth: true
                                text: SettingsState.isNixos ? I18n.t("NixOS Sistem Kimliği ve Günlük Komutlar", "NixOS System Identity & Daily Commands") : I18n.t("Sistem Kimliği ve Bakım Komutları", "System Identity & Maintenance Commands")
                                color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true
                            }
                            Text {
                                visible: SettingsState.copyFeedback !== ""
                                text: "✓ " + SettingsState.copyFeedback
                                color: Theme.success; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true
                            }
                        }

                        GridLayout {
                            width: parent.width; columns: 2; columnSpacing: 8; rowSpacing: 8
                            Repeater {
                                model: [
                                    { label: SettingsState.isNixos ? "NixOS" : I18n.t("Sistem", "OS"), value: SettingsState.nixosVersion },
                                    { label: SettingsState.isNixos ? I18n.t("Nesil", "Generation") : I18n.t("Oturum", "Session"), value: SettingsState.isNixos ? ("#" + SettingsState.nixosGeneration) : (Quickshell.env("XDG_CURRENT_DESKTOP") || "Wayland") },
                                    { label: "Kernel", value: SettingsState.nixosKernel },
                                    { label: "Host", value: SettingsState.nixosHost }
                                ]
                                delegate: Rectangle {
                                    required property var modelData
                                    Layout.fillWidth: true; implicitHeight: 42; radius: Theme.radiusSmall
                                    color: Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter; anchors.left: parent.left; anchors.right: parent.right; anchors.margins: 10; spacing: 2
                                        Text { text: modelData.label; color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                                        Text { text: modelData.value; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 11; font.bold: true; elide: Text.ElideRight; width: parent.width }
                                    }
                                }
                            }
                        }

                        Repeater {
                            model: SettingsState.maintenanceCommands
                            delegate: Rectangle {
                                id: nixCmdRow
                                required property var modelData
                                width: parent.width; height: 42; radius: Theme.radiusSmall
                                color: nixCmdMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: Theme.borderSubtle; border.width: 1
                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 10; spacing: 10
                                    Column {
                                        Layout.fillWidth: true; spacing: 1
                                        Text { text: nixCmdRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                        Text { text: nixCmdRow.modelData.cmd; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 10; elide: Text.ElideMiddle; width: parent.width }
                                    }
                                    Rectangle {
                                        width: 68; height: 24; radius: Theme.radiusSmall
                                        color: nixCmdMa.containsMouse ? Theme.accent : Theme.surface2
                                        border.color: Theme.borderSubtle; border.width: 1
                                        Text { anchors.centerIn: parent; text: I18n.t("Kopyala", "Copy"); color: nixCmdMa.containsMouse ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true }
                                    }
                                }
                                MouseArea {
                                    id: nixCmdMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: SettingsState.copyCommand(nixCmdRow.modelData.cmd)
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width; height: 34; radius: Theme.radiusButton
                            color: kitBtnMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                            border.color: Theme.accent; border.width: 1
                            Text { anchors.centerIn: parent; text: I18n.t("Enyxma Kit Aç — Kısayollar, Komutlar ve Araçlar (SUPER + K)", "Open Enyxma Kit — Shortcuts, Commands & Tools (SUPER + K)"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                            MouseArea {
                                id: kitBtnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: { SettingsState.close(); KitState.open("commands") }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Kalıcı Ayar Dosyası", "Persistent Config File"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Rectangle {
                            width: parent.width; height: 40; radius: Theme.radiusButton; color: Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 12; anchors.rightMargin: 12; spacing: 8
                                Text { text: "󰈔"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 14 }
                                Text { Layout.fillWidth: true; text: SettingsState.configPath; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 11; elide: Text.ElideMiddle }
                            }
                        }

                        RowLayout {
                            width: parent.width; spacing: 10
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 36; radius: Theme.radiusButton
                                color: openCfgMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive; border.color: Theme.accent; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("Ayar Dosyasını Aç", "Open Config File"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                MouseArea { id: openCfgMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.openConfigFile() }
                            }
                            Rectangle {
                                Layout.fillWidth: true; implicitHeight: 36; radius: Theme.radiusButton
                                color: resetMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: resetMa.containsMouse ? Theme.danger : Theme.borderSubtle; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("Varsayılanlara Sıfırla", "Reset to Defaults"); color: resetMa.containsMouse ? Theme.danger : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: resetMa.containsMouse }
                                MouseArea { id: resetMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.resetDefaults() }
                            }
                        }
                    }
                }

                // ── SEKME 2: KULLANIM (EKRAN SURESI) ─────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "usage"
                    contentHeight: usageSection.implicitHeight + 16
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    UsageSettingsSection {
                        id: usageSection
                        width: parent.width
                        cardRadius: Theme.radiusWidget
                    }
                }

                // ── SEKME 7: SISTEM ──────────────────────────────────────────
                Flickable {
                    anchors.fill: parent
                    visible: SettingsState.activeTab === "system"
                    contentHeight: systemCol.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: systemCol
                        width: parent.width
                        spacing: 12

                        Text { text: I18n.t("Arayüz Dili", "Interface Language"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [
                                    { code: "tr", label: "Türkçe" },
                                    { code: "en", label: "English" }
                                ]
                                delegate: Rectangle {
                                    id: langChip
                                    required property var modelData
                                    readonly property bool active: SettingsState.language === modelData.code
                                    Layout.fillWidth: true; implicitHeight: 34; radius: Theme.radiusButton
                                    color: active ? Theme.surfaceActive : (langMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: langChip.modelData.label; color: langChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: langChip.active }
                                    MouseArea { id: langMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setLanguage(langChip.modelData.code) }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Yerleşik Eklenti Modülleri", "Built-in Module Toggles"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Repeater {
                            model: root.pluginModules
                            delegate: Rectangle {
                                id: pluginRow
                                required property var modelData
                                readonly property bool isOn: !!SettingsState[modelData.prop]
                                width: systemCol.width; height: 48; radius: Theme.radiusButton
                                color: pluginMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1

                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                    Text { text: pluginRow.modelData.icon; color: pluginRow.isOn ? Theme.accent : Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 15 }
                                    Column {
                                        Layout.fillWidth: true; spacing: 2
                                        Text { width: parent.width; text: pluginRow.modelData.label; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight }
                                        Text { width: parent.width; text: pluginRow.modelData.desc; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                                    }
                                    DynamicSwitch { checked: pluginRow.isOn }
                                }
                                MouseArea {
                                    id: pluginMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: SettingsState.toggleBoolSetting(pluginRow.modelData.prop, pluginRow.modelData.label + I18n.t(" güncellendi", " updated"))
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Bildirim Tercihleri", "Notification Preferences"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        Rectangle {
                            width: parent.width; height: 52; radius: Theme.radiusButton
                            color: dndMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            RowLayout {
                                anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                Column {
                                    Layout.fillWidth: true; spacing: 2
                                    Text { text: I18n.t("Rahatsız Etme Modu", "Do Not Disturb"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true }
                                    Text { text: I18n.t("Açılır bildirimleri susturup yalnızca geçmişe kaydeder", "Silences popup toasts and keeps history"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11 }
                                }
                                DynamicSwitch { checked: NotificationState.dnd }
                            }
                            MouseArea { id: dndMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: NotificationState.dnd = !NotificationState.dnd }
                        }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Repeater {
                                model: [ 3, 5, 8, 12 ]
                                delegate: Rectangle {
                                    id: ntChip
                                    required property int modelData
                                    readonly property bool active: SettingsState.notifTimeoutSec === modelData
                                    Layout.fillWidth: true; implicitHeight: 30; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (ntMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: ntChip.modelData + I18n.t(" sn", " s"); color: ntChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: ntChip.active }
                                    MouseArea { id: ntMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setNotifTimeout(ntChip.modelData) }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }
                        Text { text: I18n.t("Varsayılan Uygulamalar", "Default Applications"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Text { text: "Terminal"; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; Layout.preferredWidth: 110 }
                            Repeater {
                                model: [ "kitty", "foot" ]
                                delegate: Rectangle {
                                    id: termChip
                                    required property string modelData
                                    readonly property bool active: SettingsState.defaultTerminal === modelData
                                    Layout.fillWidth: true; implicitHeight: 30; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (termMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: termChip.modelData; color: termChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: termChip.active }
                                    MouseArea { id: termMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultTerminal", termChip.modelData, I18n.t("Varsayılan terminal güncellendi", "Default terminal updated")) }
                                }
                            }
                        }

                        RowLayout {
                            width: parent.width; spacing: 8
                            Text { text: I18n.t("Dosya Yöneticisi", "File Manager"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; Layout.preferredWidth: 110 }
                            Repeater {
                                model: [ "nautilus", "yazi", "thunar" ]
                                delegate: Rectangle {
                                    id: fmChip
                                    required property string modelData
                                    readonly property bool active: SettingsState.defaultFileManager === modelData
                                    Layout.fillWidth: true; implicitHeight: 30; radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (fmMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                                    Text { anchors.centerIn: parent; text: fmChip.modelData; color: fmChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: fmChip.active }
                                    MouseArea { id: fmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setDefaultApp("defaultFileManager", fmChip.modelData, I18n.t("Varsayılan dosya yöneticisi güncellendi", "Default file manager updated")) }
                                }
                            }
                        }

                        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

                        RowLayout {
                            width: parent.width
                            Text { text: I18n.t("Yerel Eklenti Yuvası", "Local Plugin Slot"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true; Layout.fillWidth: true }
                            Rectangle {
                                implicitWidth: 92; implicitHeight: 24; radius: Theme.radiusSmall
                                color: plOpenMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: plOpenMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("Klasörü Aç", "Open Folder"); color: Theme.accent; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                MouseArea { id: plOpenMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: PluginState.openPluginsDir() }
                            }
                            Rectangle {
                                implicitWidth: 64; implicitHeight: 24; radius: Theme.radiusSmall
                                color: plRefMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: plRefMa.containsMouse ? Theme.accent : Theme.borderSubtle; border.width: 1
                                Text { anchors.centerIn: parent; text: I18n.t("Yenile", "Refresh"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 11; font.bold: true }
                                MouseArea { id: plRefMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: PluginState.refresh() }
                            }
                        }

                        Rectangle {
                            width: parent.width; height: 42; radius: Theme.radiusButton
                            visible: PluginState.plugins.length === 0
                            color: Theme.surface1; border.color: Theme.borderSubtle; border.width: 1
                            Text {
                                anchors.centerIn: parent
                                text: I18n.t("Özel eklenti bulunamadı · ", "No local plugins found · ") + PluginState.pluginsDir
                                color: Theme.textMuted; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideMiddle; width: parent.width - 20; horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        Repeater {
                            model: PluginState.plugins
                            delegate: Rectangle {
                                id: lpRow
                                required property var modelData
                                readonly property bool isOn: SettingsState.isPluginEnabled(modelData.id)
                                width: systemCol.width; height: 48; radius: Theme.radiusButton
                                color: lpMa.containsMouse ? Theme.surfaceHover : Theme.surface1; border.color: Theme.borderSubtle; border.width: 1

                                RowLayout {
                                    anchors.fill: parent; anchors.leftMargin: 14; anchors.rightMargin: 14; spacing: 12
                                    Text { text: "󰏗"; color: lpRow.isOn ? Theme.accent : Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: 15 }
                                    Column {
                                        Layout.fillWidth: true; spacing: 2
                                        Text { width: parent.width; text: lpRow.modelData.name; color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: 12; font.bold: true; elide: Text.ElideRight }
                                        Text { width: parent.width; text: (I18n.isEn && lpRow.modelData.descriptionEn) ? lpRow.modelData.descriptionEn : lpRow.modelData.description; color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: 11; elide: Text.ElideRight }
                                    }
                                    DynamicSwitch { checked: lpRow.isOn }
                                }
                                MouseArea {
                                    id: lpMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: SettingsState.togglePluginEnabled(lpRow.modelData.id, lpRow.modelData.name)
                                }
                            }
                        }
                    }
                }
            }

        }
    }
}
