import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"
import "."

/**
 * DynamicBar — Enyxma Shell Dinamik Tema Ustu Paneli.
 *
 * Yuvarlatilmis cam paneller, Matugen renk uyumu ve yuzen bar karakteri.
 */
Rectangle {
    id: root
    anchors.fill: parent
    color: Theme.bgGlass
    radius: Theme.radiusPanel
    border.color: Theme.borderSubtle
    border.width: Theme.borderWidth

    // ── MERKEZ: Dinamik Saat ve Tarih Bileseni + Ortak Hizli Arac Rafi ──
    DynamicClockWidget {
        id: clockWidget
        visible: SettingsState.showClock
        anchors.centerIn: parent
        z: 3
    }

    CenterQuickShelf {
        id: quickShelf
        anchors.right: clockWidget.left
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        clockHovered: clockWidget.hovered
        z: 3
    }

    // ── SOL KUME: Masaustu, Gorsel ve Medya Kumesi ──
    RowLayout {
        id: leftLayout
        anchors {
            left: parent.left
            leftMargin: Theme.spacingMedium
            right: clockWidget.left
            rightMargin: Theme.spacingMedium
            verticalCenter: parent.verticalCenter
        }
        spacing: Theme.spacingSmall

        // Enyxma Ayarlar ve Komut Menusu (Sol tik: Ayarlar, Sag tik: Baslatici)
        EnyxmaPill {
            id: menuPill
            implicitHeight: 24
            isActive: SettingsState.isOpen || LauncherState.isOpen
            onClicked: SettingsState.toggle()
            onRightClicked: LauncherState.toggle()

            Text {
                text: "✦"
                color: (SettingsState.isOpen || LauncherState.isOpen) ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontDisplay
                font.pixelSize: Theme.fontSizeNormal
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // Calisma Alanlari
        DynamicWorkspaces {
            id: workspaces
            visible: SettingsState.showWorkspaces
        }

        // Calan Medya (sabit konum — pencere adi degisse de kaymaz)
        MediaWidget {
            id: mediaWidget
        }

        // Aktif Pencere Basligi
        Text {
            visible: SettingsState.showWindowTitle && HyprlandState.activeWindowTitle.length > 0
            text: HyprlandState.activeWindowTitle
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            elide: Text.ElideRight
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: Theme.spacingXS
            Layout.maximumWidth: 260
        }

        // Kalan boslugu saga dogru it
        Item {
            Layout.fillWidth: true
        }
    }

    // ── SAG KUME: Donanim Telemetrisi, AI, Sistem Kontrolu ve Bildirimler ──
    GridLayout {
        id: rightLayout
        rows: 1
        rowSpacing: 0
        columnSpacing: Theme.spacingXS
        anchors {
            left: clockWidget.right
            leftMargin: Theme.spacingMedium
            right: parent.right
            rightMargin: Theme.spacingMedium
            verticalCenter: parent.verticalCenter
        }

        // Sol tarafi bos birakip bilesenleri saga yasla
        Item {
            Layout.column: 0
            Layout.fillWidth: true
        }

        // Performans ve Depolama: CPU, RAM ve Disk
        PerformanceWidget {
            id: performanceWidget
            Layout.column: SettingsState.barOrderIndex("systemStats") + 1
            visible: SettingsState.showSystemStats
        }

        // Ag Durumu ve RX/TX
        NetworkWidget {
            id: networkWidget
            Layout.column: SettingsState.barOrderIndex("network") + 1
            visible: SettingsState.showNetwork && !SettingsState.unifiedSystemCapsule
        }

        // Ses Duzeyi ve Karistirici
        EnyxmaPill {
            id: volumePill
            Layout.column: SettingsState.barOrderIndex("volume") + 1
            visible: SettingsState.showVolume && !SettingsState.unifiedSystemCapsule
            implicitHeight: 24
            isActive: AudioState.isOpen || AudioState.muted

            onClicked: {
                if (SettingsState.enableAudioMixer) AudioState.toggle()
                else AudioState.toggleMute()
            }
            onRightClicked: AudioState.toggleMute()

            Text {
                text: AudioState.muted
                    ? I18n.t("󰝟 SESSİZ", "󰝟 MUTE")
                    : ((AudioState.volume > 0.66 ? "󰕾 " : (AudioState.volume > 0.33 ? "󰖀 " : "󰕿 ")) + Math.round(AudioState.volume * 100) + "%")
                color: AudioState.muted ? Theme.danger : (AudioState.isOpen ? Theme.accent : Theme.textPrimary)
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        // Pil ve Guc Durumu / Kontrol Merkezi
        SystemMetrics {
            id: systemMetrics
            Layout.column: SettingsState.barOrderIndex("power") + 1
            visible: SettingsState.showPower
        }

        // Odak Zamanlayici
        EnyxmaPill {
            id: focusPill
            Layout.column: SettingsState.barOrderIndex("focus") + 1
            visible: SettingsState.enableFocusTimer
            implicitHeight: 24
            isActive: FocusState.running

            onClicked: FocusState.toggle()
            onRightClicked: FocusState.cycleMode()

            Text {
                text: "󰔟 " + FocusState.displayText
                color: FocusState.running ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        // Konteyner Izleyici
        EnyxmaPill {
            id: containerPill
            Layout.column: SettingsState.barOrderIndex("containers") + 1
            visible: SettingsState.enableContainerMonitor
            implicitHeight: 24
            isActive: ContainerState.isOpen

            onClicked: ContainerState.toggle()

            Text {
                text: "󰡨 " + ContainerState.runningCount
                color: ContainerState.isOpen ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
            }
        }

        // Yerel Bar Eklentileri (~/.config/enyxma/plugins)
        RowLayout {
            Layout.column: SettingsState.barOrderIndex("plugins") + 1
            visible: PluginState.activeBarPlugins.length > 0
            spacing: Theme.spacingXS

            Repeater {
                model: PluginState.activeBarPlugins
                delegate: Loader {
                    required property var modelData
                    source: "file://" + modelData.entryPath
                    asynchronous: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }

        // Enyxma Time (Ekran Suresi) Hapi
        EnyxmaPill {
            id: screenTimePill
            Layout.column: SettingsState.barOrderIndex("screenTime") + 1
            visible: SettingsState.showScreenTime
            implicitHeight: 24
            isActive: ScreenTimeState.isOpen
            onClicked: ScreenTimeState.toggle()

            RowLayout {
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
        }

        // Bildirim Merkezi
        NotificationWidget {
            id: notificationWidget
            Layout.column: SettingsState.barOrderIndex("notifications") + 1
            visible: SettingsState.showNotifications
        }

        // Sistem Tepsisi
        Tray {
            id: tray
            Layout.column: SettingsState.barOrderIndex("tray") + 1
            visible: SettingsState.showTray && tray.hasItems
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
