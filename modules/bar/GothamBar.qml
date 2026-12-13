import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * GothamBar — Enyxma Shell Gotham 2.0 Kapsulsuz Kokpit Ust Paneli.
 *
 * Ic kapsuller olmadan yalnizca 1px soguk grafit dikey izgaralarla bolunmus,
 * sabit genislikli teknik telemetri ve komuta hucrelerinden olusur.
 */
Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.bgDark
    radius: 0

    readonly property bool compactMode: root.width > 0 && root.width < 1420
    readonly property int cellPad: root.compactMode ? 10 : 16

    function pad2(n) {
        var v = Math.max(0, Math.round(n))
        return v < 10 ? ("0" + v) : String(v)
    }

    // Merkez: Iki Katmanli Taktiksel Kronometre + Ortak Hover Hizli Arac Rafi
    GothamClockWidget {
        id: clockWidget
        visible: SettingsState.showClock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.bottom: bottomLine.top
        z: 3
    }

    CenterQuickShelf {
        id: quickShelf
        anchors.right: clockWidget.left
        anchors.top: parent.top
        anchors.bottom: bottomLine.top
        clockHovered: clockWidget.hovered
        z: 3
    }

    // Sol Kume: Komuta, Sektorler ve Gorsel Araclar
    RowLayout {
        id: leftLayout
        clip: true
        anchors {
            left: parent.left
            right: clockWidget.left
            rightMargin: Theme.spacingSmall
            top: parent.top
            bottom: bottomLine.top
        }
        spacing: 0

        // 1. ENYXMA Komuta ve Ayarlar Hucresi (Sol tik: Ayarlar, Sag tik: Baslatici)
        Rectangle {
            Layout.fillHeight: true
            implicitWidth: enyxmaRow.implicitWidth + 20
            radius: 0
            color: (SettingsState.isOpen || LauncherState.isOpen) ? Theme.surfaceActive : (enyxmaMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: SettingsState.isOpen || LauncherState.isOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: enyxmaRow
                anchors.centerIn: parent
                spacing: 6

                Text {
                    text: "󰈈"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                }

                Text {
                    text: "ENYXMA"
                    color: (SettingsState.isOpen || LauncherState.isOpen) ? Theme.accent : Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                    font.letterSpacing: 1
                }
            }

            MouseArea {
                id: enyxmaMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) LauncherState.toggle()
                    else SettingsState.toggle()
                }
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 2. Calisma Alanlari: Gotham Mimari Hucre Izgarasi
        Item {
            visible: SettingsState.showWorkspaces
            Layout.fillHeight: true
            Layout.leftMargin: Theme.spacingSmall
            Layout.rightMargin: Theme.spacingSmall
            implicitWidth: workspaces.implicitWidth

            GothamWorkspaces {
                id: workspaces
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            visible: SettingsState.showWorkspaces && (MediaState.hasMedia || (SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0))
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // Calan Medya Bileseni (sabit konum — pencere adi degisse de kaymaz)
        MediaWidget {
            id: mediaWidget
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: Theme.spacingSmall
            Layout.rightMargin: Theme.spacingSmall
        }

        // Dikey Izgara Ayirici (Medya ile Pencere Basligi arasinda)
        Rectangle {
            visible: MediaState.hasMedia && SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // Aktif Pencere Basligi
        Text {
            visible: SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0
            text: HyprlandState.activeWindowTitle
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: Theme.spacingSmall
            Layout.rightMargin: Theme.spacingSmall
            Layout.maximumWidth: 260
        }

        Item {
            Layout.fillWidth: true
        }
    }

    // Sag Kume: Kapsulsuz Kokpit Telemetri ve Sistem Bloklari
    GridLayout {
        id: rightLayout
        clip: true
        rows: 1
        rowSpacing: 0
        columnSpacing: 0
        anchors {
            left: clockWidget.right
            leftMargin: Theme.spacingSmall
            right: parent.right
            top: parent.top
            bottom: bottomLine.top
        }

        Item {
            Layout.column: 0
            Layout.fillWidth: true
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("systemStats") + 1) * 2
            visible: SettingsState.showSystemStats
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 1. CPU + RAM + DISK Tek Birlesik Sistem Telemetri Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("systemStats") + 1) * 2 + 1
            visible: SettingsState.showSystemStats
            readonly property bool sysActive: PerformanceState.isOpen
            Layout.fillHeight: true
            implicitWidth: perfRow.implicitWidth + root.cellPad
            radius: 0
            color: sysActive ? Theme.surfaceActive : (perfMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: parent.sysActive
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: perfRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰍛"
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: root.pad2(PerformanceState.cpuPercent) + "%"
                    color: PerformanceState.cpuPercent > 80 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                Text {
                    text: "󰘚"
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: root.pad2(PerformanceState.memPercent) + "%"
                    color: PerformanceState.memPercent > 85 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                Text {
                    visible: !root.compactMode
                    text: "󰋊"
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    visible: !root.compactMode
                    text: root.pad2(StorageState.rootPercent) + "%"
                    color: StorageState.rootPercent > 85 ? Theme.danger : (PerformanceState.isOpen ? Theme.accent : Theme.textPrimary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }

            MouseArea {
                id: perfMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: PerformanceState.toggle()
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("network") + 1) * 2
            visible: SettingsState.showNetwork && !SettingsState.unifiedSystemCapsule
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 3. Ag Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("network") + 1) * 2 + 1
            visible: SettingsState.showNetwork && !SettingsState.unifiedSystemCapsule
            Layout.fillHeight: true
            implicitWidth: netRow.implicitWidth + 16
            radius: 0
            color: NetworkState.isOpen ? Theme.surfaceActive : (netMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: NetworkState.isOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: netRow
                anchors.centerIn: parent
                spacing: 6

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
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Column {
                    spacing: 2
                    Layout.alignment: Qt.AlignVCenter

                    Rectangle {
                        width: 8
                        height: 3
                        radius: 0
                        color: NetworkState.rxLevel > 0.08 ? Theme.accent : Theme.surfaceActive
                    }

                    Rectangle {
                        width: 8
                        height: 3
                        radius: 0
                        color: NetworkState.txLevel > 0.08 ? Theme.accent : Theme.surfaceActive
                    }
                }
            }

            MouseArea {
                id: netMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: NetworkState.toggle()
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("volume") + 1) * 2
            visible: SettingsState.showVolume && !SettingsState.unifiedSystemCapsule
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 4. Ses Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("volume") + 1) * 2 + 1
            visible: SettingsState.showVolume && !SettingsState.unifiedSystemCapsule
            Layout.fillHeight: true
            implicitWidth: volRow.implicitWidth + root.cellPad
            radius: 0
            color: (AudioState.isOpen || AudioState.muted) ? Theme.surfaceActive : (volMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: AudioState.isOpen || AudioState.muted
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: AudioState.muted ? Theme.danger : Theme.accent
            }

            RowLayout {
                id: volRow
                anchors.centerIn: parent
                spacing: 4

                Text {
                    text: AudioState.muted ? "󰖁" : (AudioState.volume > 0.66 ? "󰕾" : (AudioState.volume > 0.33 ? "󰖀" : "󰕿"))
                    color: AudioState.muted ? Theme.danger : (AudioState.isOpen ? Theme.accent : Theme.textSecondary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: AudioState.muted ? "MUTE" : (root.pad2(Math.round(AudioState.volume * 100)) + "%")
                    color: AudioState.muted ? Theme.danger : (AudioState.isOpen ? Theme.accent : Theme.textPrimary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }

            MouseArea {
                id: volMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) AudioState.toggleMute()
                    else if (SettingsState.enableAudioMixer) AudioState.toggle()
                    else AudioState.toggleMute()
                }
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("power") + 1) * 2
            visible: SettingsState.showPower
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 5. SYS // PWR Kontrol Merkezi Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("power") + 1) * 2 + 1
            visible: SettingsState.showPower
            Layout.fillHeight: true
            implicitWidth: sysRow.implicitWidth + root.cellPad
            radius: 0
            color: SystemState.isControlCenterOpen ? Theme.surfaceActive : (sysMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: SystemState.isControlCenterOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: sysRow
                anchors.centerIn: parent
                spacing: 6

                // Birlesik Sistem Kapsulu: Ag simgesi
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
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                // Birlesik Sistem Kapsulu: Ses simgesi ve yuzde
                Row {
                    visible: SettingsState.unifiedSystemCapsule
                    spacing: 3
                    Text {
                        text: AudioState.muted ? "󰖁" : (AudioState.volume > 0.66 ? "󰕾" : (AudioState.volume > 0.33 ? "󰖀" : "󰕿"))
                        color: AudioState.muted ? Theme.danger : (SystemState.isControlCenterOpen ? Theme.accent : Theme.textSecondary)
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    Text {
                        text: AudioState.muted ? "MUTE" : (root.pad2(Math.round(AudioState.volume * 100)) + "%")
                        color: AudioState.muted ? Theme.danger : (SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary)
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                    }
                }

                // Guc / Pil simgesi
                Row {
                    spacing: 4
                    Text {
                        text: SystemState.isBatteryPresent ? (SystemState.isCharging ? "󰂄" : "󰁹") : "󰚥"
                        color: SystemState.isControlCenterOpen ? Theme.accent : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Text {
                        text: SystemState.isBatteryPresent ? I18n.pct(SystemState.batteryPercent) : "AC"
                        color: SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                    }
                }
            }

            MouseArea {
                id: sysMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton && SettingsState.unifiedSystemCapsule) {
                        AudioState.toggleMute()
                    } else {
                        SystemState.toggleControlCenter()
                    }
                }
                onWheel: (wheel) => {
                    if (!SettingsState.unifiedSystemCapsule) return
                    const delta = wheel.angleDelta.y > 0 ? 0.05 : -0.05
                    AudioState.setVolume(Math.max(0.0, Math.min(1.0, AudioState.volume + delta)))
                }
            }
        }

        // Odak Zamanlayici Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("focus") + 1) * 2
            visible: SettingsState.enableFocusTimer
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("focus") + 1) * 2 + 1
            visible: SettingsState.enableFocusTimer
            Layout.fillHeight: true
            implicitWidth: focusRow.implicitWidth + 14
            radius: 0
            color: FocusState.running ? Theme.surfaceActive : (focusMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: FocusState.running
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: focusRow
                anchors.centerIn: parent
                spacing: 5
                Text { text: "󰔟"; color: FocusState.running ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                Text { text: FocusState.displayText; color: FocusState.running ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
            }

            MouseArea {
                id: focusMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: (mouse) => {
                    if (mouse.button === Qt.RightButton) FocusState.cycleMode()
                    else if (mouse.button === Qt.MiddleButton) FocusState.reset()
                    else FocusState.toggle()
                }
            }
        }

        // Konteyner Izleyici Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("containers") + 1) * 2
            visible: SettingsState.enableContainerMonitor
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("containers") + 1) * 2 + 1
            visible: SettingsState.enableContainerMonitor
            Layout.fillHeight: true
            implicitWidth: contRow.implicitWidth + 14
            radius: 0
            color: ContainerState.isOpen ? Theme.surfaceActive : (contMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: ContainerState.isOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: contRow
                anchors.centerIn: parent
                spacing: 5
                Text { text: "󰡨"; color: ContainerState.isOpen ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                Text { text: String(ContainerState.runningCount); color: ContainerState.isOpen ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
            }

            MouseArea {
                id: contMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ContainerState.toggle()
            }
        }

        // Yerel Bar Eklentileri (~/.config/enyxma/plugins)
        RowLayout {
            Layout.column: (SettingsState.barOrderIndex("plugins") + 1) * 2
            Layout.columnSpan: 2
            Layout.fillHeight: true
            visible: PluginState.activeBarPlugins.length > 0
            spacing: 0

            Repeater {
                model: PluginState.activeBarPlugins
                delegate: RowLayout {
                    required property var modelData
                    Layout.fillHeight: true
                    spacing: 0

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.preferredWidth: 1
                        color: Theme.borderSubtle
                    }

                    Loader {
                        source: "file://" + modelData.entryPath
                        asynchronous: true
                        Layout.fillHeight: true
                    }
                }
            }
        }

        // Dikey Izgara Ayirici (Enyxma Time)
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("screenTime") + 1) * 2
            visible: SettingsState.showScreenTime
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // Enyxma Time (Ekran Suresi) Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("screenTime") + 1) * 2 + 1
            visible: SettingsState.showScreenTime
            Layout.fillHeight: true
            implicitWidth: stBarRow.implicitWidth + root.cellPad
            radius: 0
            color: ScreenTimeState.isOpen
                ? Theme.surfaceActive
                : (stBarMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: ScreenTimeState.isOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: stBarRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰔟"
                    color: ScreenTimeState.goalReached ? Theme.danger : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: ScreenTimeState.fmtCompact(ScreenTimeState.activeToday)
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }

            MouseArea {
                id: stBarMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ScreenTimeState.toggle()
            }
        }

        // Dikey Izgara Ayirici
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("notifications") + 1) * 2
            visible: SettingsState.showNotifications
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        // 7. Bildirim Hucresi
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("notifications") + 1) * 2 + 1
            visible: SettingsState.showNotifications
            Layout.fillHeight: true
            implicitWidth: notifRow.implicitWidth + 16
            radius: 0
            color: NotificationState.isPanelOpen ? Theme.surfaceActive : (notifMa.containsMouse ? Theme.surfaceHover : "transparent")

            Rectangle {
                visible: NotificationState.isPanelOpen
                anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                height: 2
                color: Theme.accent
            }

            RowLayout {
                id: notifRow
                anchors.centerIn: parent
                spacing: 5

                Text {
                    text: "󰂚"
                    color: NotificationState.isPanelOpen ? Theme.accent
                        : (NotificationState.notifications.length > 0 ? Theme.textPrimary : Theme.textSecondary)
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeNormal
                }

                Rectangle {
                    visible: NotificationState.notifications.length > 0
                    implicitWidth: notifCountTxt.implicitWidth + 6
                    implicitHeight: 16
                    radius: 0
                    color: Theme.accent

                    Text {
                        id: notifCountTxt
                        anchors.centerIn: parent
                        text: NotificationState.notifications.length > 99 ? "99" : String(NotificationState.notifications.length)
                        color: Theme.accentOn
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }
            }

            MouseArea {
                id: notifMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: NotificationState.toggle()
            }
        }

        // Sistem Tepsisi (tam boy kokpit hücresi + 1px ayrım çizgisi)
        Rectangle {
            Layout.column: (SettingsState.barOrderIndex("tray") + 1) * 2
            visible: SettingsState.showTray && tray.hasItems
            Layout.fillHeight: true
            Layout.preferredWidth: 1
            color: Theme.borderSubtle
        }

        Tray {
            id: tray
            Layout.column: (SettingsState.barOrderIndex("tray") + 1) * 2 + 1
            visible: SettingsState.showTray && tray.hasItems
            Layout.fillWidth: false
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignVCenter
        }
    }

    // Gotham 2.0 alt ayrim hatti: 1 piksel keskin grafit
    Rectangle {
        id: bottomLine
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: 1
        color: Theme.borderSubtle
    }
}
