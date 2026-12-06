import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "../../services"

/**
 * GothamControlCenter — Gotham 2.0 Brutalist Mimari Kenar Cekmecesi.
 *
 * Yuzeysel baloncuk yerine GothamBar altina ve ekranin sag kenarina sifir
 * oturan endustriyel sistem konsolu.
 */
Item {
    id: root

    property bool nightLightActive: false
    signal toggleNightLightRequested()

    readonly property bool dndActive: NotificationState.dnd

    Rectangle {
        id: drawerCard
        anchors {
            top: parent.top
            topMargin: SystemState.isControlCenterOpen ? Theme.panelTopMargin : Math.max(0, Theme.panelTopMargin - 16)
            right: parent.right
            rightMargin: Theme.panelRightMargin
        }
        width: 360
        implicitHeight: contentCol.implicitHeight + Theme.spacingMedium * 2
        radius: 0
        color: Theme.bgPanel

        Behavior on anchors.topMargin {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        // Sol ve alt kenar icin 1px keskin sinir hatlari
        Rectangle {
            anchors {
                left: parent.left
                top: parent.top
                bottom: parent.bottom
            }
            width: 1
            color: Theme.borderFocus
        }

        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 1
            color: Theme.borderFocus
        }

        // Ust 2px kontrollu kehribar vurgu hatti
        Rectangle {
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
            }
            height: 2
            color: Theme.accent
        }

        // Cekmece icindeki bos tiklamalarin dis kapatmaya gecmesini onle
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: Theme.spacingMedium
            }
            spacing: Theme.spacingSmall

            // 1. Taktiksel Baslik ve Telemetri Seridi
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: I18n.t("KONTROL MERKEZİ", "CONTROL CENTER")
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontSizeNormal
                        font.bold: true
                        font.letterSpacing: 2
                    }

                    Text {
                        text: (SystemState.uptime.length > 0 ? (I18n.t("ÇALIŞMA: ", "UPTIME: ") + SystemState.uptime.toUpperCase() + " · ") : "")
                            + I18n.t("GÜÇ: ", "POWER: ") + (SystemState.isBatteryPresent ? I18n.pct(SystemState.batteryPercent) : "AC")
                            + (SystemState.isCharging ? " 󰂄" : "")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.letterSpacing: 1
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.borderSubtle
            }

            // 2. Endustriyel 2x2 Anahtar Modulleri
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: Theme.spacingSmall
                columnSpacing: Theme.spacingSmall

                // Ag Modulu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Theme.radiusButton
                    color: netMa.containsMouse ? Theme.surfaceHover : (SystemState.isConnected ? Theme.surfaceActive : Theme.surface1)
                    border.color: Theme.borderSubtle
                    border.width: Theme.borderWidth

                    Rectangle {
                        visible: SystemState.isConnected
                        anchors {
                            left: parent.left
                            top: parent.top
                            bottom: parent.bottom
                        }
                        width: 2
                        color: Theme.accent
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
                        anchors.leftMargin: Theme.spacingSmall + 2
                        anchors.rightMargin: Theme.spacingSmall
                        spacing: Theme.spacingSmall

                        Text {
                            text: SystemState.isConnected ? "󰤨" : "󰤭"
                            color: SystemState.isConnected ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        ColumnLayout {
                            spacing: 1
                            Layout.fillWidth: true

                            Text {
                                text: I18n.t("AĞ", "NETWORK")
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1
                            }

                            Text {
                                text: SystemState.isConnected ? (SystemState.wifiSSID || I18n.t("BAĞLI", "CONNECTED")) : I18n.t("ÇEVRİMDIŞI", "OFFLINE")
                                color: SystemState.isConnected ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }
                }

                // Bluetooth Modulu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Theme.radiusButton
                    color: btMa.containsMouse ? Theme.surfaceHover : (BluetoothState.enabled ? Theme.surfaceActive : Theme.surface1)
                    border.color: Theme.borderSubtle
                    border.width: Theme.borderWidth

                    Rectangle {
                        visible: BluetoothState.enabled
                        anchors {
                            left: parent.left
                            top: parent.top
                            bottom: parent.bottom
                        }
                        width: 2
                        color: Theme.accent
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
                        anchors.leftMargin: Theme.spacingSmall + 2
                        anchors.rightMargin: Theme.spacingSmall
                        spacing: Theme.spacingSmall

                        Text {
                            text: "󰂯"
                            color: BluetoothState.enabled ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        ColumnLayout {
                            spacing: 1
                            Layout.fillWidth: true

                            Text {
                                text: "BLUETOOTH"
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1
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

                // Gece Isigi Modulu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Theme.radiusButton
                    color: nightMa.containsMouse ? Theme.surfaceHover : (root.nightLightActive ? Theme.surfaceActive : Theme.surface1)
                    border.color: Theme.borderSubtle
                    border.width: Theme.borderWidth

                    Rectangle {
                        visible: root.nightLightActive
                        anchors {
                            left: parent.left
                            top: parent.top
                            bottom: parent.bottom
                        }
                        width: 2
                        color: Theme.accent
                    }

                    MouseArea {
                        id: nightMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.toggleNightLightRequested()
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.spacingSmall + 2
                        anchors.rightMargin: Theme.spacingSmall
                        spacing: Theme.spacingSmall

                        Text {
                            text: "󰔎"
                            color: root.nightLightActive ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        ColumnLayout {
                            spacing: 1
                            Layout.fillWidth: true

                            Text {
                                text: I18n.t("GECE IŞIĞI", "NIGHT LIGHT")
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1
                            }

                            Text {
                                text: root.nightLightActive ? (SettingsState.nightLightTemp + I18n.t("K AKTİF", "K ACTIVE")) : I18n.t("KAPALI", "OFF")
                                color: root.nightLightActive ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                        }
                    }
                }

                // Bildirim / Sessiz Modu
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 48
                    radius: Theme.radiusButton
                    color: dndMa.containsMouse ? Theme.surfaceHover : (root.dndActive ? Theme.surfaceActive : Theme.surface1)
                    border.color: Theme.borderSubtle
                    border.width: Theme.borderWidth

                    Rectangle {
                        visible: root.dndActive
                        anchors {
                            left: parent.left
                            top: parent.top
                            bottom: parent.bottom
                        }
                        width: 2
                        color: Theme.accent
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
                        anchors.leftMargin: Theme.spacingSmall + 2
                        anchors.rightMargin: Theme.spacingSmall
                        spacing: Theme.spacingSmall

                        Text {
                            text: NotificationState.dnd ? "󰂛" : "󰂚"
                            color: root.dndActive ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        ColumnLayout {
                            spacing: 1
                            Layout.fillWidth: true

                            Text {
                                text: I18n.t("BİLDİRİM", "NOTIF")
                                color: Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1
                            }

                            Text {
                                text: NotificationState.dnd ? I18n.t("SESSİZ", "MUTE") : I18n.t("AÇIK", "ON")
                                color: root.dndActive ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                        }
                    }
                }
            }

            // 2c. Keskin Segmentli Tema Profili Anahtari
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 34
                radius: Theme.radiusButton
                color: Theme.bgDark
                border.color: Theme.borderSubtle
                border.width: Theme.borderWidth

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 2
                    spacing: 2

                    Repeater {
                        model: [
                            { id: "dynamic", label: I18n.t("DİNAMİK", "DYNAMIC") },
                            { id: "gotham",  label: "GOTHAM" }
                        ]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isSelected: WallpaperState.currentTheme === modelData.id

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: Theme.radiusSmall
                            color: isSelected
                                ? Theme.accent
                                : (segMa.containsMouse ? Theme.surfaceHover : "transparent")

                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: isSelected ? Theme.accentOn : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                                font.bold: true
                                font.letterSpacing: 1
                            }

                            MouseArea {
                                id: segMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (WallpaperState.currentTheme !== modelData.id) {
                                        WallpaperState.setThemePreset(modelData.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 2d. Gotham Alt Palet Secici (Kehribar / Crimson Noir / Arkham)
            RowLayout {
                visible: Theme.isGotham
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [
                        { id: "amber",   label: I18n.t("KEHRİBAR", "AMBER") },
                        { id: "crimson", label: I18n.t("NOİR", "NOIR") },
                        { id: "arkham",  label: "ARKHAM" }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSelected: WallpaperState.gothamTone === modelData.id

                        Layout.fillWidth: true
                        implicitHeight: 26
                        radius: 0
                        color: isSelected
                            ? Theme.surfaceActive
                            : (toneMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Rectangle {
                            visible: isSelected
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }
                            width: 2
                            color: GeneratedColors.gothamToneColor(modelData.id)
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 5

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 0
                                color: GeneratedColors.gothamToneColor(modelData.id)
                            }

                            Text {
                                text: modelData.label
                                color: isSelected ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                font.bold: true
                                font.letterSpacing: 0.8
                            }
                        }

                        MouseArea {
                            id: toneMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WallpaperState.setGothamTone(modelData.id)
                        }
                    }
                }
            }

            // 2e. Guc Profili Secici (Tasarruf / Dengeli / Performans)
            RowLayout {
                visible: SystemState.powerProfileAvailable
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [
                        { id: "power-saver", icon: "󰌪", label: I18n.t("TASARRUF", "SAVER") },
                        { id: "balanced",    icon: "󰾅", label: I18n.t("DENGELİ", "BALANCED") },
                        { id: "performance", icon: "󱐋", label: I18n.t("PERFORMANS", "PERFORMANCE") }
                    ]

                    delegate: Rectangle {
                        required property var modelData
                        readonly property bool isSelected: SystemState.powerProfile === modelData.id

                        Layout.fillWidth: true
                        implicitHeight: 26
                        radius: 0
                        color: isSelected
                            ? Theme.surfaceActive
                            : (pwrMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        border.color: Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Rectangle {
                            visible: isSelected
                            anchors {
                                left: parent.left
                                top: parent.top
                                bottom: parent.bottom
                            }
                            width: 2
                            color: Theme.accent
                        }

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 4

                            Text {
                                text: modelData.icon
                                color: isSelected ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                            }

                            Text {
                                text: modelData.label
                                color: isSelected ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                font.bold: true
                                font.letterSpacing: 0.6
                            }
                        }

                        MouseArea {
                            id: pwrMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SystemState.setPowerProfile(modelData.id)
                        }
                    }
                }
            }

            // 3. Endustriyel Ses Kanali
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: AudioState.muted ? I18n.t("󰝟 SES KANALI", "󰝟 AUDIO OUTPUT") : I18n.t("󰕾 SES KANALI", "󰕾 AUDIO OUTPUT")
                        color: AudioState.muted ? Theme.danger : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.letterSpacing: 1

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: AudioState.toggleMute()
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitWidth: volValTxt.implicitWidth + 12
                        implicitHeight: 18
                        radius: Theme.radiusButton
                        color: Theme.surface1
                        border.color: AudioState.muted ? Theme.danger : Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: volValTxt
                            anchors.centerIn: parent
                            text: AudioState.muted ? I18n.t("SESSİZ", "MUTE") : Math.round(AudioState.volume * 100) + "%"
                            color: AudioState.muted ? Theme.danger : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }
                }

                Slider {
                    id: volumeSlider
                    Layout.fillWidth: true
                    implicitHeight: 20
                    from: 0.0
                    to: 1.0
                    value: AudioState.muted ? 0.0 : AudioState.volume

                    Behavior on value {
                        enabled: !volumeSlider.pressed && !Theme.reduceMotion
                        NumberAnimation {
                            duration: Theme.animFast
                            easing.type: Easing.OutQuint
                        }
                    }

                    onMoved: AudioState.setVolume(value)

                    background: Rectangle {
                        x: volumeSlider.leftPadding
                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 4
                        width: volumeSlider.availableWidth
                        height: implicitHeight
                        radius: Theme.radiusSmall
                        color: Theme.surfaceActive

                        Rectangle {
                            width: volumeSlider.visualPosition * parent.width
                            height: parent.height
                            color: AudioState.muted ? Theme.danger : Theme.accent
                            radius: Theme.radiusSmall
                        }
                    }

                    handle: Rectangle {
                        x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                        implicitWidth: 10
                        implicitHeight: 14
                        radius: Theme.radiusSmall
                        color: Theme.accent
                        border.color: Theme.bgDark
                        border.width: 1
                    }
                }
            }

            // 4. Endustriyel Parlaklik Kontrolu
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: I18n.t("󰃠 PARLAKLIK", "󰃠 BRIGHTNESS")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.letterSpacing: 1
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitWidth: brightValTxt.implicitWidth + 12
                        implicitHeight: 18
                        radius: Theme.radiusButton
                        color: Theme.surface1
                        border.color: Theme.borderSubtle
                        border.width: 1

                        Text {
                            id: brightValTxt
                            anchors.centerIn: parent
                            text: Math.round(BrightnessState.level * 100) + "%"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }
                }

                Slider {
                    id: brightSlider
                    Layout.fillWidth: true
                    implicitHeight: 20
                    from: 0.05
                    to: 1.0
                    value: BrightnessState.level

                    Behavior on value {
                        enabled: !brightSlider.pressed && !Theme.reduceMotion
                        NumberAnimation {
                            duration: Theme.animFast
                            easing.type: Easing.OutQuint
                        }
                    }

                    onMoved: BrightnessState.setBrightness(value)

                    background: Rectangle {
                        x: brightSlider.leftPadding
                        y: brightSlider.topPadding + brightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 200
                        implicitHeight: 4
                        width: brightSlider.availableWidth
                        height: implicitHeight
                        radius: Theme.radiusSmall
                        color: Theme.surfaceActive

                        Rectangle {
                            width: brightSlider.visualPosition * parent.width
                            height: parent.height
                            color: Theme.accent
                            radius: Theme.radiusSmall
                        }
                    }

                    handle: Rectangle {
                        x: brightSlider.leftPadding + brightSlider.visualPosition * (brightSlider.availableWidth - width)
                        y: brightSlider.topPadding + brightSlider.availableHeight / 2 - height / 2
                        implicitWidth: 10
                        implicitHeight: 14
                        radius: Theme.radiusSmall
                        color: Theme.accent
                        border.color: Theme.bgDark
                        border.width: 1
                    }
                }
            }

            // 5. Medya Seridi
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingSmall
                visible: MediaState.hasMedia

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Theme.borderSubtle
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Theme.spacingSmall

                    Text {
                        text: "󰝚"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                    }

                    ColumnLayout {
                        spacing: 0
                        Layout.fillWidth: true

                        Text {
                            text: MediaState.trackTitle || I18n.t("Bilinmeyen Parça", "Unknown Track")
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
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
                        implicitHeight: 24
                        implicitWidth: 24
                        radius: Theme.radiusButton
                        color: prevMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.color: prevMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Text {
                            anchors.centerIn: parent
                            text: "󰒮"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: prevMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.previous()
                        }
                    }

                    Rectangle {
                        implicitHeight: 24
                        implicitWidth: 24
                        radius: Theme.radiusButton
                        color: playMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                        border.color: playMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Text {
                            anchors.centerIn: parent
                            text: MediaState.isPlaying ? "󰏤" : "󰐊"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }

                        MouseArea {
                            id: playMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.togglePlayPause()
                        }
                    }

                    Rectangle {
                        implicitHeight: 24
                        implicitWidth: 24
                        radius: Theme.radiusButton
                        color: nextMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.color: nextMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Text {
                            anchors.centerIn: parent
                            text: "󰒭"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }

                        MouseArea {
                            id: nextMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.next()
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 1
                color: Theme.borderSubtle
            }

            // 6. Taktiksel Guc Komut Hucreleri
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXS

                // Kilitle
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: Theme.radiusButton
                    color: lockMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.color: lockMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: Theme.borderWidth

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "󰌾"
                            color: lockMa.containsMouse ? Theme.accent : Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }

                        Text {
                            text: I18n.t("KİLİTLE", "LOCK")
                            color: lockMa.containsMouse ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                    }

                    MouseArea {
                        id: lockMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            SystemState.closeControlCenter()
                            Quickshell.execDetached(["hyprlock"])
                        }
                    }
                }

                // Oturum & Guc Menusu (SessionPanel)
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: Theme.radiusButton
                    color: sessionMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.color: sessionMa.containsMouse ? Theme.accent : Theme.borderSubtle
                    border.width: Theme.borderWidth

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Text {
                            text: "⏻"
                            color: sessionMa.containsMouse ? Theme.accent : Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 13
                        }

                        Text {
                            text: I18n.t("OTURUM & GÜÇ →", "SESSION & POWER →")
                            color: sessionMa.containsMouse ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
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
