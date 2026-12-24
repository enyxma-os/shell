import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"
import "."

/**
 * Bar — Tek Dosyalı Üst Çubuk.
 *
 * Solid profilde tam kenara yaslı 1 px ince ayırıcılı hücreler,
 * Glass profilde yüzen yarı saydam kapsüller olarak çalışır.
 * Tüm modüller, sıralama ve kısayollar tek kaynakta toplanır.
 */
Rectangle {
    id: root
    anchors.fill: parent
    color: StyleTokens.isSolid ? Theme.bgDark : Theme.bgGlass
    radius: Theme.radiusPanel
    border.color: StyleTokens.isSolid ? "transparent" : Theme.borderSubtle
    border.width: StyleTokens.isSolid ? 0 : Theme.borderWidth

    readonly property bool solid: StyleTokens.isSolid
    readonly property bool compactMode: root.width > 0 && root.width < 1420
    readonly property int cellPad: root.compactMode ? 10 : 16

    function pad2(n) {
        var v = Math.max(0, Math.round(n))
        return v < 10 ? ("0" + v) : String(v)
    }

    // Ortak üst çubuk hücresi: Solid'de tam boy düz hücre, Glass'ta 24 px kapsül
    component BarCell: Item {
        id: cell
        property bool isActive: false
        property bool isAlert: false
        property bool showLeftDivider: true
        property int padH: root.cellPad
        default property alias content: cellRow.data

        signal clicked(var mouse)
        signal wheelScrolled(var wheel)

        Layout.fillHeight: root.solid
        Layout.alignment: Qt.AlignVCenter
        implicitHeight: root.solid ? (Theme.barHeight - 1) : Theme.scaled(26)
        implicitWidth: (root.solid && cell.showLeftDivider ? 1 : 0) + cellRow.implicitWidth + (root.solid ? cell.padH : 16)

        Rectangle {
            visible: root.solid && cell.showLeftDivider
            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
            width: 1
            color: Theme.borderSubtle
        }

        Rectangle {
            id: cellBg
            anchors {
                left: parent.left
                leftMargin: (root.solid && cell.showLeftDivider) ? 1 : 0
                right: parent.right
                top: parent.top
                bottom: parent.bottom
            }
            radius: root.solid ? 0 : Theme.radiusButton
            color: cell.isActive
                ? Theme.surfaceActive
                : (cellMa.containsMouse ? Theme.surfaceHover : (root.solid ? "transparent" : Theme.surface1))
            border.color: root.solid ? "transparent" : (cell.isAlert ? Theme.danger : (cell.isActive ? Theme.accent : Theme.borderSubtle))
            border.width: root.solid ? 0 : Theme.borderWidth

            Rectangle {
                visible: root.solid && (cell.isActive || cell.isAlert)
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: cell.isAlert ? Theme.danger : Theme.accent
            }

            RowLayout {
                id: cellRow
                anchors.centerIn: parent
                spacing: 5
            }

            MouseArea {
                id: cellMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: (mouse) => cell.clicked(mouse)
                onWheel: (wheel) => cell.wheelScrolled(wheel)
            }
        }
    }

    // ── MERKEZ: Enyxma Island acikken bosluk tutucu, kapaliyken klasik saat ─
    Item {
        id: clockWidget
        visible: SettingsState.showClock || SettingsState.enableIsland
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: SettingsState.enableIsland ? Theme.scaled(256) : classicClock.implicitWidth
        implicitHeight: SettingsState.enableIsland ? Theme.barHeight : classicClock.implicitHeight
        readonly property bool hovered: !SettingsState.enableIsland && classicClock.hovered
        z: 3

        ClockWidget {
            id: classicClock
            visible: !SettingsState.enableIsland && SettingsState.showClock
            anchors.centerIn: parent
        }
    }

    CenterQuickShelf {
        id: quickShelf
        visible: !SettingsState.enableIsland && (SettingsState.centerQuickShelf || SettingsState.keepAwake || FocusState.running)
        anchors.right: clockWidget.left
        anchors.rightMargin: root.solid ? 0 : 6
        anchors.verticalCenter: parent.verticalCenter
        clockHovered: clockWidget.hovered
        z: 3
    }

    // ── SOL KÜME: Komuta, Çalışma Alanları, Medya ve Pencere Başlığı ─
    RowLayout {
        id: leftLayout
        clip: true
        anchors {
            left: parent.left
            leftMargin: root.solid ? 0 : Theme.spacingMedium
            right: clockWidget.left
            rightMargin: Theme.spacingSmall
            top: parent.top
            bottom: root.solid ? bottomLine.top : parent.bottom
        }
        spacing: root.solid ? 0 : Theme.spacingSmall

        // 1. Enyxma Komuta / Ayarlar (Sol tık: Ayarlar, Sağ tık: Başlatıcı)
        BarCell {
            showLeftDivider: false
            padH: 20
            isActive: SettingsState.isOpen || LauncherState.isOpen
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) LauncherState.toggle()
                else SettingsState.toggle()
            }

            Text {
                text: root.solid ? "󰈈" : "✦"
                color: root.solid ? Theme.accent : ((SettingsState.isOpen || LauncherState.isOpen) ? Theme.accent : Theme.textPrimary)
                font.family: root.solid ? Theme.fontMono : Theme.fontDisplay
                font.pixelSize: Theme.fontSizeNormal
            }

            Text {
                visible: root.solid
                text: "ENYXMA"
                color: (SettingsState.isOpen || LauncherState.isOpen) ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontDisplay
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                font.letterSpacing: 1
            }
        }

        Rectangle {
            visible: root.solid
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 2. Çalışma Alanları
        Item {
            visible: SettingsState.showWorkspaces
            Layout.fillHeight: root.solid
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: root.solid ? Theme.spacingSmall : 0
            Layout.rightMargin: root.solid ? Theme.spacingSmall : 0
            implicitWidth: workspaces.implicitWidth
            implicitHeight: workspaces.implicitHeight

            Workspaces {
                id: workspaces
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        Rectangle {
            visible: root.solid && SettingsState.showWorkspaces && ((!SettingsState.enableIsland && MediaState.hasMedia) || (SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0))
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 3. Çalan Medya (Enyxma Island acikken medya sadece Ada icinde yasar)
        MediaWidget {
            id: mediaWidget
            visible: !SettingsState.enableIsland && MediaState.hasMedia
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: root.solid ? Theme.spacingSmall : 0
            Layout.rightMargin: root.solid ? Theme.spacingSmall : 0
        }

        Rectangle {
            visible: root.solid && !SettingsState.enableIsland && MediaState.hasMedia && SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 4. Aktif Pencere Başlığı
        Text {
            visible: SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0
            text: HyprlandState.activeWindowTitle
            color: Theme.textSecondary
            font.family: root.solid ? Theme.fontMono : Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: root.solid ? Theme.spacingSmall : Theme.spacingXS
            Layout.rightMargin: root.solid ? Theme.spacingSmall : 0
            Layout.maximumWidth: 260
        }

        Item { Layout.fillWidth: true }
    }

    // ── SAĞ KÜME: Sıralanabilir Sistem, Eklenti, Bildirim ve Tepsi ───
    GridLayout {
        id: rightLayout
        clip: true
        rows: 1
        rowSpacing: 0
        columnSpacing: root.solid ? 0 : Theme.spacingXS
        anchors {
            left: clockWidget.right
            leftMargin: Theme.spacingSmall
            right: parent.right
            rightMargin: root.solid ? 0 : Theme.spacingMedium
            top: parent.top
            bottom: root.solid ? bottomLine.top : parent.bottom
        }

        Item {
            Layout.column: 0
            Layout.fillWidth: true
        }

        // 1. Sistem Telemetrisi: CPU + RAM + Disk
        BarCell {
            Layout.column: SettingsState.barOrderIndex("systemStats") + 1
            visible: SettingsState.showSystemStats
            isActive: PerformanceState.isOpen
            onClicked: PerformanceState.toggle()

            Text { text: "󰍛"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text {
                text: root.pad2(PerformanceState.cpuPercent) + "%"
                color: PerformanceState.cpuPercent > 80 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
            }

            Text { text: "󰘚"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text {
                text: root.pad2(PerformanceState.memPercent) + "%"
                color: PerformanceState.memPercent > 85 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
            }

            Text { visible: !root.compactMode; text: "󰋊"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text {
                visible: !root.compactMode
                text: root.pad2(StorageState.rootPercent) + "%"
                color: StorageState.rootPercent > 85 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
            }
        }

        // 2. Ağ Hücresi (ayrı modda)
        BarCell {
            Layout.column: SettingsState.barOrderIndex("network") + 1
            visible: SettingsState.showNetwork && !SettingsState.unifiedSystemCapsule
            isActive: NetworkState.isOpen
            onClicked: NetworkState.toggle()

            Text {
                text: {
                    if (!NetworkState.isConnected) return "󰤭"
                    if (NetworkState.connectionType === "ethernet") return "󰈀"
                    if (NetworkState.signalStrength > 75) return "󰤨"
                    if (NetworkState.signalStrength > 50) return "󰤥"
                    if (NetworkState.signalStrength > 25) return "󰤢"
                    return "󰤟"
                }
                color: NetworkState.isOpen ? Theme.accent : (NetworkState.isConnected ? Theme.textPrimary : Theme.textMuted)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
            }

            Column {
                spacing: 2
                Layout.alignment: Qt.AlignVCenter
                Rectangle { width: 8; height: 3; radius: root.solid ? 0 : 1; color: NetworkState.rxLevel > 0.08 ? Theme.accent : Theme.surfaceActive }
                Rectangle { width: 8; height: 3; radius: root.solid ? 0 : 1; color: NetworkState.txLevel > 0.08 ? Theme.accent : Theme.surfaceActive }
            }
        }

        // 3. Ses Hücresi (ayrı modda)
        BarCell {
            Layout.column: SettingsState.barOrderIndex("volume") + 1
            visible: SettingsState.showVolume && !SettingsState.unifiedSystemCapsule
            isActive: AudioState.isOpen
            isAlert: AudioState.muted
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) AudioState.toggleMute()
                else if (SettingsState.enableAudioMixer) AudioState.toggle()
                else AudioState.toggleMute()
            }
            onWheelScrolled: (wheel) => {
                const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                AudioState.setVolume(Math.max(0.0, Math.min(1.0, AudioState.volume + delta)))
            }

            Text {
                text: AudioState.muted ? "󰝟" : (AudioState.volume > 0.66 ? "󰕾" : (AudioState.volume > 0.33 ? "󰖀" : "󰕿"))
                color: AudioState.muted ? Theme.danger : (AudioState.isOpen ? Theme.accent : Theme.textSecondary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
            }
            Text {
                text: AudioState.muted ? I18n.t("SESSİZ", "MUTE") : (root.pad2(Math.round(AudioState.volume * 100)) + "%")
                color: AudioState.muted ? Theme.danger : (AudioState.isOpen ? Theme.accent : Theme.textPrimary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
            }
        }

        // 4. Birleşik Sistem / Kontrol Merkezi Hücresi (Ağ + Ses + Pil/AC)
        BarCell {
            Layout.column: SettingsState.barOrderIndex("power") + 1
            visible: SettingsState.showPower
            isActive: SystemState.isControlCenterOpen
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton && SettingsState.unifiedSystemCapsule) AudioState.toggleMute()
                else SystemState.toggleControlCenter()
            }
            onWheelScrolled: (wheel) => {
                if (!SettingsState.unifiedSystemCapsule) return
                const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                AudioState.setVolume(Math.max(0.0, Math.min(1.0, AudioState.volume + delta)))
            }

            Text {
                visible: SettingsState.unifiedSystemCapsule
                text: {
                    if (!NetworkState.isConnected) return "󰤭"
                    if (NetworkState.connectionType === "ethernet") return "󰈀"
                    if (NetworkState.signalStrength > 75) return "󰤨"
                    if (NetworkState.signalStrength > 50) return "󰤥"
                    return "󰤢"
                }
                color: SystemState.isControlCenterOpen ? Theme.accent : (NetworkState.isConnected ? Theme.textSecondary : Theme.textMuted)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
            }

            Row {
                visible: SettingsState.unifiedSystemCapsule
                spacing: 3
                Text {
                    text: AudioState.muted ? "󰝟" : (AudioState.volume > 0.66 ? "󰕾" : (AudioState.volume > 0.33 ? "󰖀" : "󰕿"))
                    color: AudioState.muted ? Theme.danger : (SystemState.isControlCenterOpen ? Theme.accent : Theme.textSecondary)
                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                }
                Text {
                    text: AudioState.muted ? I18n.t("SESSİZ", "MUTE") : (root.pad2(Math.round(AudioState.volume * 100)) + "%")
                    color: AudioState.muted ? Theme.danger : (SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary)
                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
                }
            }

            Row {
                spacing: 4
                Text {
                    text: SystemState.isBatteryPresent ? (SystemState.isCharging ? "󰂄" : "󰁹") : "󰚥"
                    color: SystemState.isControlCenterOpen ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                }
                Text {
                    text: SystemState.isBatteryPresent ? I18n.pct(SystemState.batteryPercent) : "AC"
                    color: SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary
                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
                }
            }
        }

        // 5. Odak Zamanlayıcı
        BarCell {
            Layout.column: SettingsState.barOrderIndex("focus") + 1
            visible: SettingsState.enableFocusTimer
            padH: 14
            isActive: FocusState.running
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton) FocusState.cycleMode()
                else if (mouse.button === Qt.MiddleButton) FocusState.reset()
                else FocusState.toggle()
            }

            Text { text: "󰔟"; color: FocusState.running ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text { text: FocusState.displayText; color: FocusState.running ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
        }

        // 6. Konteyner İzleyici
        BarCell {
            Layout.column: SettingsState.barOrderIndex("containers") + 1
            visible: SettingsState.enableContainerMonitor
            padH: 14
            isActive: ContainerState.isOpen
            onClicked: ContainerState.toggle()

            Text { text: "󰡨"; color: ContainerState.isOpen ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text { text: String(ContainerState.runningCount); color: ContainerState.isOpen ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
        }

        // 7. Yerel Bar Eklentileri (~/.config/enyxma/plugins)
        RowLayout {
            Layout.column: SettingsState.barOrderIndex("plugins") + 1
            Layout.fillHeight: root.solid
            Layout.alignment: Qt.AlignVCenter
            visible: PluginState.activeBarPlugins.length > 0
            spacing: root.solid ? 0 : Theme.spacingXS

            Repeater {
                model: PluginState.activeBarPlugins
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillHeight: root.solid
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0

                    Rectangle {
                        visible: root.solid
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        color: Theme.borderSubtle
                    }

                    Loader {
                        source: "file://" + modelData.entryPath
                        asynchronous: true
                        Layout.fillHeight: root.solid
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }
        }

        // 8. Ekran Süresi
        BarCell {
            Layout.column: SettingsState.barOrderIndex("screenTime") + 1
            visible: SettingsState.showScreenTime
            isActive: ScreenTimeState.isOpen
            onClicked: ScreenTimeState.toggle()

            Text { text: "󰔟"; color: ScreenTimeState.goalReached ? Theme.danger : Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
            Text { text: ScreenTimeState.fmtCompact(ScreenTimeState.activeToday); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
        }

        // 9. Bildirim Merkezi
        BarCell {
            Layout.column: SettingsState.barOrderIndex("notifications") + 1
            visible: SettingsState.showNotifications
            isActive: NotificationState.isPanelOpen
            onClicked: NotificationState.toggle()

            Text {
                text: "󰂚"
                color: NotificationState.isPanelOpen ? Theme.accent
                    : (NotificationState.notifications.length > 0 ? Theme.textPrimary : Theme.textSecondary)
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal
            }

            Rectangle {
                visible: NotificationState.notifications.length > 0
                implicitWidth: notifCountTxt.implicitWidth + 8
                implicitHeight: Theme.scaled(18)
                radius: root.solid ? 0 : Theme.radiusSmall
                color: Theme.accent

                Text {
                    id: notifCountTxt
                    anchors.centerIn: parent
                    text: NotificationState.notifications.length > 99 ? "99" : String(NotificationState.notifications.length)
                    color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                }
            }
        }

        // 10. Sistem Tepsisi
        RowLayout {
            Layout.column: SettingsState.barOrderIndex("tray") + 1
            Layout.fillHeight: root.solid
            Layout.alignment: Qt.AlignVCenter
            visible: SettingsState.showTray && tray.hasItems
            spacing: 0

            Rectangle {
                visible: root.solid
                Layout.fillHeight: true
                Layout.preferredWidth: 1
                color: Theme.borderSubtle
            }

            Tray {
                id: tray
                Layout.fillWidth: false
                Layout.fillHeight: root.solid
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    // Solid profil alt ince ayrım hattı
    Rectangle {
        id: bottomLine
        visible: root.solid
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 1
        color: Theme.borderSubtle
    }
}
