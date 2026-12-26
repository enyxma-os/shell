import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * ControlCenter — Tek Dosyalı Token Tabanlı Kontrol Merkezi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-cc"
    isOpen: SystemState.isControlCenterOpen
    onCloseRequested: SystemState.closeControlCenter()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            readonly property bool nightLightActive: SettingsState.nightLightEnabled
            readonly property bool dndActive: NotificationState.dnd

            EnyxmaPopupCard {
                isOpen: SystemState.isControlCenterOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthCompact
                contentHeight: contentCol.implicitHeight
                maxCardHeight: Math.max(300, parent.height - Theme.barHeight - 28)

                ColumnLayout {
                    id: contentCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰒓"
                        title: I18n.t("Kontrol Merkezi", "Control Center")
                        subtitle: (SystemState.uptime.length > 0 ? ("󰅐 " + SystemState.uptime + " · ") : "")
                            + (SystemState.isBatteryPresent ? I18n.pct(SystemState.batteryPercent) : "AC")
                            + (SystemState.isCharging ? " 󰂄" : "")
                        onCloseClicked: SystemState.closeControlCenter()
                    }

                    // 1. Hızlı Eylem Karoları — 2x2 Izgara
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        rowSpacing: Theme.spacingSmall
                        columnSpacing: Theme.spacingSmall

                        // Ağ
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(50)
                            radius: Theme.radiusWidget
                            color: SystemState.isConnected
                                ? (netMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
                                : (netMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: SystemState.isConnected ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth
                            clip: true

                            Rectangle {
                                visible: Theme.hasLeftAccentBar && SystemState.isConnected
                                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
                                width: 2; color: Theme.accent
                            }

                            MouseArea {
                                id: netMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeControlCenter()
                                    NetworkState.open()
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.spacingSmall + (Theme.hasLeftAccentBar ? 2 : 0)
                                anchors.rightMargin: Theme.spacingSmall
                                spacing: Theme.spacingSmall

                                Text {
                                    text: SystemState.isConnected ? "󰤨" : "󰤭"
                                    color: SystemState.isConnected ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconMd
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true

                                    Text {
                                        text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Ağ", "Network")) : I18n.t("Ağ", "Network")
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    Text {
                                        text: SystemState.isConnected ? (SystemState.wifiSSID || I18n.t("Bağlı", "Connected")) : I18n.t("Bağlı Değil", "Disconnected")
                                        color: SystemState.isConnected ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }

                        // Bluetooth
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(50)
                            radius: Theme.radiusWidget
                            color: BluetoothState.enabled
                                ? (btMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
                                : (btMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: BluetoothState.enabled ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth
                            clip: true

                            Rectangle {
                                visible: Theme.hasLeftAccentBar && BluetoothState.enabled
                                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
                                width: 2; color: Theme.accent
                            }

                            MouseArea {
                                id: btMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        BluetoothState.togglePower()
                                    } else if (SettingsState.enableBluetoothPanel) {
                                        SystemState.closeControlCenter()
                                        BluetoothState.open()
                                    } else {
                                        BluetoothState.togglePower()
                                    }
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.spacingSmall + (Theme.hasLeftAccentBar ? 2 : 0)
                                anchors.rightMargin: Theme.spacingSmall
                                spacing: Theme.spacingSmall

                                Text {
                                    text: "󰂯"
                                    color: BluetoothState.enabled ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconMd
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true

                                    Text {
                                        text: Theme.uppercaseLabels ? "BLUETOOTH" : "Bluetooth"
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    Text {
                                        text: BluetoothState.busy ? "…" : BluetoothState.connectedSummary
                                        color: BluetoothState.enabled ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }

                        // Gece Işığı
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(50)
                            radius: Theme.radiusWidget
                            color: SettingsState.nightLightEnabled
                                ? (nightMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
                                : (nightMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: SettingsState.nightLightEnabled ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth
                            clip: true

                            Rectangle {
                                visible: Theme.hasLeftAccentBar && SettingsState.nightLightEnabled
                                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
                                width: 2; color: Theme.accent
                            }

                            MouseArea {
                                id: nightMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: SettingsState.toggleNightLight()
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.spacingSmall + (Theme.hasLeftAccentBar ? 2 : 0)
                                anchors.rightMargin: Theme.spacingSmall
                                spacing: Theme.spacingSmall

                                Text {
                                    text: "󰔎"
                                    color: SettingsState.nightLightEnabled ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconMd
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true

                                    Text {
                                        text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Gece Işığı", "Night Light")) : I18n.t("Gece Işığı", "Night Light")
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    Text {
                                        text: SettingsState.nightLightEnabled ? (SettingsState.nightLightTemp + "K") : I18n.t("Kapalı", "Off")
                                        color: SettingsState.nightLightEnabled ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }
                            }
                        }

                        // Rahatsız Etme
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(50)
                            radius: Theme.radiusWidget
                            color: NotificationState.dnd
                                ? (dndMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
                                : (dndMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                            border.color: NotificationState.dnd ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth
                            clip: true

                            Rectangle {
                                visible: Theme.hasLeftAccentBar && NotificationState.dnd
                                anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.left: parent.left
                                width: 2; color: Theme.accent
                            }

                            MouseArea {
                                id: dndMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NotificationState.toggleDnd()
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: Theme.spacingSmall + (Theme.hasLeftAccentBar ? 2 : 0)
                                anchors.rightMargin: Theme.spacingSmall
                                spacing: Theme.spacingSmall

                                Text {
                                    text: NotificationState.dnd ? "󰂛" : "󰂚"
                                    color: NotificationState.dnd ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconMd
                                }

                                ColumnLayout {
                                    spacing: 1
                                    Layout.fillWidth: true

                                    Text {
                                        text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Bildirim", "Notif")) : I18n.t("Bildirim", "Notif")
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    Text {
                                        text: NotificationState.dnd ? I18n.t("Sessiz", "Muted") : I18n.t("Açık", "On")
                                        color: NotificationState.dnd ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                    // 2. Stil Profili & Hızlı Palet Seçici
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSmall

                            Repeater {
                                model: StyleTokens.profiles

                                delegate: Rectangle {
                                    id: profBtn
                                    required property var modelData
                                    readonly property bool isSelected: StyleTokens.profileId === modelData.id

                                    Layout.fillWidth: true
                                    implicitHeight: Theme.scaled(32)
                                    radius: Theme.radiusButton
                                    color: isSelected
                                        ? Theme.accent
                                        : (profMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: isSelected ? Theme.accent : Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    Text {
                                        anchors.centerIn: parent
                                        text: {
                                            var lbl = I18n.lang === "en" ? profBtn.modelData.nameEn : profBtn.modelData.nameTr
                                            return Theme.uppercaseLabels ? I18n.upper(lbl) : lbl
                                        }
                                        color: profBtn.isSelected ? Theme.accentOn : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                        font.letterSpacing: 0.8
                                    }

                                    MouseArea {
                                        id: profMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (StyleTokens.profileId !== profBtn.modelData.id) {
                                                WallpaperState.setStyleProfile(profBtn.modelData.id)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Temiz renk paleti noktaları — kısaltmasız, aktif paletin tam adı üstte
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Text {
                                text: Theme.uppercaseLabels
                                    ? I18n.upper(I18n.t("Renk Paleti", "Color Palette"))
                                    : I18n.t("Renk Paleti", "Color Palette")
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: ColorPalette.activePaletteName(I18n.isEn)
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                                elide: Text.ElideRight
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: ColorPalette.curatedPalettes

                                delegate: Rectangle {
                                    id: palDot
                                    required property var modelData
                                    readonly property bool active: ColorPalette.paletteId === modelData.id
                                    readonly property bool isAuto: modelData.id === "auto"
                                    Layout.fillWidth: true
                                    implicitHeight: 20
                                    radius: StyleTokens.isSolid ? 0 : 10
                                    color: active ? Theme.surfaceActive : (palMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : Theme.borderSubtle
                                    border.width: active ? 2 : Theme.borderWidth

                                    Text {
                                        visible: palDot.isAuto
                                        anchors.centerIn: parent
                                        text: "󰏘"
                                        color: palDot.active ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }

                                    Rectangle {
                                        visible: !palDot.isAuto
                                        anchors.centerIn: parent
                                        width: 10
                                        height: 10
                                        radius: StyleTokens.isSolid ? 0 : 5
                                        color: ColorPalette.accentForPalette(palDot.modelData.id)
                                    }

                                    MouseArea {
                                        id: palMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: WallpaperState.setPalette(palDot.modelData.id)
                                    }
                                }
                            }
                        }
                    }

                    // 2.5. Enyxma Sahne Modları — Çalışma / Oyun / Odak / Sinema
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: Theme.uppercaseLabels
                                    ? I18n.upper(I18n.t("Sahne Modu", "Scene Mode"))
                                    : I18n.t("Sahne Modu", "Scene Mode")
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                visible: !SceneState.isDefault
                                text: SceneState.currentSceneObj ? SceneState.currentSceneObj.desc : ""
                                color: Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                                elide: Text.ElideRight
                                Layout.maximumWidth: Theme.scaled(220)
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingXS

                            Repeater {
                                model: SceneState.scenes

                                delegate: Rectangle {
                                    id: scnBtn
                                    required property var modelData
                                    readonly property bool isSelected: SceneState.activeScene === modelData.id

                                    Layout.fillWidth: true
                                    implicitHeight: Theme.scaled(32)
                                    radius: Theme.radiusSmall
                                    color: isSelected
                                        ? Theme.accent
                                        : (scnMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: isSelected ? Theme.accent : Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    RowLayout {
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Text {
                                            text: scnBtn.modelData.icon
                                            color: scnBtn.isSelected ? Theme.accentOn : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                        }

                                        Text {
                                            text: scnBtn.modelData.label
                                            color: scnBtn.isSelected ? Theme.accentOn : Theme.textSecondary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: scnBtn.isSelected
                                        }
                                    }

                                    MouseArea {
                                        id: scnMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: SceneState.setScene(scnBtn.modelData.id)
                                    }
                                }
                            }
                        }
                    }

                    // 3. Güç Profili Seçici
                    RowLayout {
                        visible: SystemState.powerProfileAvailable
                        Layout.fillWidth: true
                        spacing: Theme.spacingXS

                        Repeater {
                            model: {
                                var _l = I18n.lang
                                return [
                                    { id: "power-saver", icon: "󰌪", label: I18n.t("Tasarruf", "Saver") },
                                    { id: "balanced",    icon: "󰾅", label: I18n.t("Dengeli", "Balanced") },
                                    { id: "performance", icon: "󱐋", label: I18n.t("Performans", "Performance") }
                                ]
                            }

                            delegate: Rectangle {
                                id: pwrBtn
                                required property var modelData
                                readonly property bool isSelected: SystemState.powerProfile === modelData.id

                                Layout.fillWidth: true
                                implicitHeight: Theme.scaled(30)
                                radius: Theme.radiusSmall
                                color: isSelected
                                    ? Theme.surfaceActive
                                    : (pwrMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                border.color: isSelected ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Text {
                                        text: pwrBtn.modelData.icon
                                        color: pwrBtn.isSelected ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                    }

                                    Text {
                                        text: pwrBtn.modelData.label
                                        color: pwrBtn.isSelected ? Theme.textPrimary : Theme.textSecondary
                                        font.family: Theme.fontPanelBody
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: pwrBtn.isSelected
                                    }
                                }

                                MouseArea {
                                    id: pwrMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SystemState.setPowerProfile(pwrBtn.modelData.id)
                                }
                            }
                        }
                    }

                    // 4. Ses Kontrolü
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: AudioState.muted ? I18n.t("󰝟 SES", "󰝟 VOLUME") : I18n.t("󰕾 SES", "󰕾 VOLUME")
                                color: AudioState.muted ? Theme.danger : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.letterSpacing: 0.8

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: AudioState.toggleMute()
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: AudioState.muted ? I18n.t("SESSİZ", "MUTE") : (Math.round(AudioState.volume * 100) + "%")
                                color: AudioState.muted ? Theme.danger : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }
                        }

                        EnyxmaSlider {
                            Layout.fillWidth: true
                            value: AudioState.muted ? 0.0 : AudioState.volume
                            accentColor: AudioState.muted ? Theme.danger : Theme.accent
                            onMoved: (v) => AudioState.setVolume(v)
                        }
                    }

                    // 5. Parlaklık Kontrolü
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: I18n.t("󰃠 PARLAKLIK", "󰃠 BRIGHTNESS")
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.letterSpacing: 0.8
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: Math.round(BrightnessState.level * 100) + "%"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }
                        }

                        EnyxmaSlider {
                            Layout.fillWidth: true
                            value: BrightnessState.level
                            onMoved: (v) => BrightnessState.setBrightness(v)
                        }
                    }

                    // 6. Medya Şeridi
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSmall
                        visible: MediaState.hasMedia

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Theme.spacingSmall

                            Text {
                                text: "󰝚"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontPx(14)
                            }

                            ColumnLayout {
                                spacing: 0
                                Layout.fillWidth: true

                                Text {
                                    text: MediaState.trackTitle || I18n.t("Bilinmeyen Parça", "Unknown Track")
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: MediaState.artist || I18n.t("Bilinmeyen Sanatçı", "Unknown Artist")
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                implicitHeight: Theme.scaled(28)
                                implicitWidth: Theme.scaled(28)
                                radius: Theme.radiusButton
                                color: prevMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth
                                Text { anchors.centerIn: parent; text: "󰒮"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                                MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.previous() }
                            }

                            Rectangle {
                                implicitHeight: Theme.scaled(28)
                                implicitWidth: Theme.scaled(28)
                                radius: Theme.radiusButton
                                color: playMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth
                                Text { anchors.centerIn: parent; text: MediaState.isPlaying ? "󰏤" : "󰐊"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                                MouseArea { id: playMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.togglePlayPause() }
                            }

                            Rectangle {
                                implicitHeight: Theme.scaled(28)
                                implicitWidth: Theme.scaled(28)
                                radius: Theme.radiusButton
                                color: nextMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth
                                Text { anchors.centerIn: parent; text: "󰒭"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                                MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.next() }
                            }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                    // 6.5. Hızlı Lens ve Anlık Ekran Çevirisi
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingXS

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(36)
                            radius: Theme.radiusButton
                            color: trMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: trMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text { text: "󰗊"; color: trMa.containsMouse ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                                Text { text: I18n.t("Ekran Çevir", "Translate"); color: trMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            }

                            MouseArea {
                                id: trMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeControlCenter()
                                    Quickshell.execDetached(["env", "-u", "QS_CONFIG_PATH", "enyxma-shot", "--translate"])
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(36)
                            radius: Theme.radiusButton
                            color: lnMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: lnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text { text: "󰚀"; color: lnMa.containsMouse ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                                Text { text: "Enyxma Lens"; color: lnMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            }

                            MouseArea {
                                id: lnMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeControlCenter()
                                    Quickshell.execDetached(["env", "-u", "QS_CONFIG_PATH", "enyxma-shot", "--lens"])
                                }
                            }
                        }
                    }

                    // 7. Güç ve Oturum Şeridi
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingXS

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(38)
                            radius: Theme.radiusButton
                            color: lockMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: lockMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text { text: "󰌾"; color: lockMa.containsMouse ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                                Text { text: I18n.t("Kilitle", "Lock"); color: lockMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            }

                            MouseArea {
                                id: lockMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeControlCenter()
                                    Quickshell.execDetached(["enyxma-lock"])
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: Theme.scaled(38)
                            radius: Theme.radiusButton
                            color: sessionMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: sessionMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors.centerIn: parent
                                spacing: 6
                                Text { text: "⏻"; color: sessionMa.containsMouse ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                                Text { text: I18n.t("Oturum & Güç →", "Session & Power →"); color: sessionMa.containsMouse ? Theme.accent : Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                            }

                            MouseArea {
                                id: sessionMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    SystemState.closeControlCenter()
                                    SystemState.openSessionMenu()
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
