import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandHomeTab — 3 sutunlu gercek Enyxma OS Komuta Kokpiti.
 *
 *  1. Sol kart  : Canli Donanim Kontrolu (Ses + Parlaklik kaydiricilari, Guc Profili, 2x2 Sistem Anahtarlari)
 *  2. Orta sutun: Su An Calan Medya (veya Saat) + Odak / Kronometre Sayaci
 *  3. Sag kart  : Sistem Radari (CPU/RAM halkalari, GPU/NVMe/Bos Disk, Saglik, NixOS #nesil) + Kompakt Hava Seridi
 *  4. Alt serit : Enyxma Sahne Modlari (Calisma · Oyun · Odak · Sinema)
 */
ColumnLayout {
    id: root
    spacing: 10

    readonly property bool solid: StyleTokens.isSolid
    readonly property int cardRadius: solid ? 0 : Theme.radiusCard
    readonly property color softStroke: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.16)

    // Dairesel metrik halkasi (Canvas)
    component RingGauge: Item {
        id: rg
        property real percent: 0
        property color ringColor: Theme.accent
        property string centerLabel: ""
        implicitWidth: Theme.scaled(48)
        implicitHeight: Theme.scaled(48)

        onPercentChanged: canvas.requestPaint()
        onRingColorChanged: canvas.requestPaint()
        onWidthChanged: canvas.requestPaint()
        onHeightChanged: canvas.requestPaint()

        Canvas {
            id: canvas
            anchors.fill: parent
            Component.onCompleted: requestPaint()
            onAvailableChanged: if (available) requestPaint()
            onPaint: {
                if (width <= 0 || height <= 0) return
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = width / 2
                var cy = height / 2
                var rad = Math.min(cx, cy) - 4
                var start = -Math.PI / 2
                var frac = Math.max(0, Math.min(1, rg.percent / 100.0))

                ctx.lineWidth = 4
                ctx.lineCap = "round"

                ctx.beginPath()
                ctx.arc(cx, cy, rad, 0, Math.PI * 2, false)
                ctx.strokeStyle = Qt.rgba(Theme.textSecondary.r, Theme.textSecondary.g, Theme.textSecondary.b, 0.28)
                ctx.stroke()

                if (frac > 0.005) {
                    var sweep = Math.max(0.14, Math.PI * 2 * frac)
                    ctx.beginPath()
                    ctx.arc(cx, cy, rad, start, start + sweep, false)
                    ctx.strokeStyle = rg.ringColor
                    ctx.stroke()
                }
            }
        }

        Text {
            anchors.centerIn: parent
            text: rg.centerLabel
            color: Theme.textPrimary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXS
            font.bold: true
        }
    }

    // Kokpit icinde suruklenebilir canli donanim kaydiricisi
    component CockpitSlider: ColumnLayout {
        id: cs
        property string icon: ""
        property string label: ""
        property real ratio: 0.0
        property bool muted: false
        property bool interactive: true
        signal valuePicked(real val)
        signal iconClicked()

        Layout.fillWidth: true
        spacing: 4

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: cs.icon
                color: cs.muted ? Theme.danger : Theme.accent
                font.family: Theme.fontMono
                font.pixelSize: Theme.iconSm

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: cs.iconClicked()
                }
            }

            Text {
                Layout.fillWidth: true
                text: cs.label
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                text: cs.muted ? I18n.t("SESSİZ", "MUTE") : (Math.round(Math.max(0, Math.min(1, cs.ratio)) * 100) + "%")
                color: cs.muted ? Theme.danger : Theme.textPrimary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
            }
        }

        Item {
            id: trackWrap
            Layout.fillWidth: true
            implicitHeight: Theme.scaled(16)

            Rectangle {
                id: trackBg
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                height: Theme.scaled(7)
                radius: root.solid ? 0 : Theme.scaled(4)
                color: Theme.bgDark

                Rectangle {
                    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                    width: Math.max(0, Math.min(parent.width, parent.width * (cs.muted ? 0 : Math.max(0, Math.min(1, cs.ratio)))))
                    radius: parent.radius
                    color: cs.muted ? Theme.danger : Theme.accent
                }
            }

            MouseArea {
                anchors.fill: parent
                enabled: cs.interactive
                cursorShape: cs.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
                function emitPos(mx) {
                    if (width <= 0) return
                    var r = Math.max(0.0, Math.min(1.0, mx / width))
                    cs.valuePicked(r)
                }
                onPressed: (m) => emitPos(m.x)
                onPositionChanged: (m) => { if (pressed) emitPos(m.x) }
                onWheel: (w) => {
                    var step = w.angleDelta.y > 0 ? 0.05 : -0.05
                    cs.valuePicked(Math.max(0.0, Math.min(1.0, cs.ratio + step)))
                }
            }
        }
    }

    // 2x2 kompakt komuta anahtari
    component ToggleTile: Rectangle {
        id: tt
        property string icon: ""
        property string label: ""
        property bool active: false
        signal triggered()

        Layout.fillWidth: true
        implicitHeight: Theme.scaled(32)
        radius: root.solid ? 0 : Theme.scaled(8)
        color: tt.active
            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.20)
            : (ttMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
        border.width: tt.active ? 1 : 0
        border.color: Theme.accent

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            spacing: 6

            Text {
                text: tt.icon
                color: tt.active ? Theme.accent : Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.iconSm
            }

            Text {
                Layout.fillWidth: true
                text: root.solid ? I18n.upper(tt.label) : tt.label
                color: tt.active ? Theme.textPrimary : Theme.textSecondary
                font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                font.bold: tt.active
                elide: Text.ElideRight
            }
        }

        MouseArea {
            id: ttMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tt.triggered()
        }
    }

    // Ust 3 sutunlu kokpit kartlari
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

    // ── 1. SOL KART: CANLI DONANIM KONTROL MERKEZI ────────────────────
    Rectangle {
        Layout.preferredWidth: Theme.scaled(278)
        Layout.fillHeight: true
        radius: root.cardRadius
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰒓  " + I18n.upper(I18n.t("Donanım Kontrolü", "Hardware Control"))
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "󰒔"
                    color: ccJumpMa.containsMouse ? Theme.accent : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.iconSm
                    MouseArea {
                        id: ccJumpMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            IslandState.close()
                            SettingsState.open()
                        }
                    }
                }
            }

            // Canli Ses Kaydiricisi
            CockpitSlider {
                icon: AudioState.muted ? "󰝟" : (AudioState.volume > 0.5 ? "󰕾" : "󰖀")
                label: AudioState.sinkName || I18n.t("SES", "AUDIO")
                ratio: AudioState.volume
                muted: AudioState.muted
                onIconClicked: AudioState.toggleMute()
                onValuePicked: (v) => AudioState.setVolume(v)
            }

            // Canli Ekran Parlakligi Kaydiricisi (DDC/CI + Backlight)
            CockpitSlider {
                icon: "󰃠"
                label: BrightnessState.hasDevice
                    ? (BrightnessState.deviceName || I18n.t("PARLAKLIK", "BRIGHTNESS"))
                    : I18n.t("PARLAKLIK", "BRIGHTNESS")
                ratio: BrightnessState.level
                muted: false
                interactive: BrightnessState.hasDevice
                onIconClicked: BrightnessState.refresh()
                onValuePicked: (v) => BrightnessState.setBrightness(v)
            }

            // Guc Profili Secici (powerprofilesctl)
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [
                        { id: "power-saver", icon: "󰌪", label: I18n.t("Tasarruf", "Saver") },
                        { id: "balanced",    icon: "󰾅", label: I18n.t("Dengeli", "Balanced") },
                        { id: "performance", icon: "󰓅", label: I18n.t("Perf", "Perf") }
                    ]
                    delegate: Rectangle {
                        id: ppBtn
                        required property var modelData
                        readonly property bool active: SystemState.powerProfile === modelData.id

                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(26)
                        radius: root.solid ? 0 : Theme.scaled(8)
                        color: active
                            ? Theme.accent
                            : (ppMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                        clip: true

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 3
                            Text {
                                text: ppBtn.modelData.icon
                                color: ppBtn.active ? Theme.accentOn : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                            Text {
                                text: root.solid ? I18n.upper(ppBtn.modelData.label) : ppBtn.modelData.label
                                color: ppBtn.active ? Theme.accentOn : Theme.textPrimary
                                font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: ppBtn.active
                            }
                        }

                        MouseArea {
                            id: ppMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SystemState.setPowerProfile(ppBtn.modelData.id)
                        }
                    }
                }
            }

            Item { Layout.fillHeight: true }

            // 2x2 Hizli Sistem Komuta Anahtarlari
            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 6
                columnSpacing: 6

                ToggleTile {
                    icon: NotificationState.dnd ? "󰂛" : "󰂚"
                    label: I18n.t("Sessiz", "DND")
                    active: NotificationState.dnd
                    onTriggered: NotificationState.toggleDnd()
                }

                ToggleTile {
                    icon: "󰔎"
                    label: I18n.t("Gece Işığı", "Night")
                    active: SettingsState.nightLightEnabled
                    onTriggered: SettingsState.toggleNightLight()
                }

                ToggleTile {
                    icon: "󰅶"
                    label: I18n.t("Uyanık", "Awake")
                    active: SettingsState.keepAwake
                    onTriggered: SettingsState.toggleKeepAwake()
                }

                ToggleTile {
                    icon: "󰑋"
                    label: I18n.t("Kayıt", "Record")
                    active: false
                    onTriggered: {
                        IslandState.close()
                        Quickshell.execDetached(["enyxma-record", "panel", "toggle"])
                    }
                }
            }
        }
    }

    // ── 2. ORTA SUTUN: SU AN CALAN MEDYA + ODAK SAYACI ───────────────
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        // Ust kart: Su An Calan (medya yoksa canli saat)
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.cardRadius
            color: (mediaCardMa.containsMouse && MediaState.hasMedia) ? Theme.surfaceHover : Theme.surface1
            border.width: root.solid ? 1 : 0
            border.color: root.softStroke

            MouseArea {
                id: mediaCardMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: MediaState.hasMedia ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    if (MediaState.hasMedia) IslandState.setTab("media")
                }
            }

            // Medya varken
            ColumnLayout {
                visible: MediaState.hasMedia
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: MediaState.isPlaying
                            ? ("󰝚  " + I18n.upper(I18n.t("Şu An Çalıyor", "Now Playing")))
                            : ("󰝚  " + I18n.upper(I18n.t("Duraklatıldı", "Paused")))
                        color: MediaState.isPlaying ? Theme.accent : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: "›"
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeLarge
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: Theme.scaled(48)
                        Layout.preferredHeight: Theme.scaled(48)
                        radius: root.solid ? 0 : 8
                        color: Theme.bgDark
                        border.width: 1
                        border.color: Theme.borderSubtle
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: MediaState.artUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: MediaState.artUrl === ""
                            text: "󰝚"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontPx(20)
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: MediaState.trackTitle || MediaState.identity || I18n.t("Medya", "Media")
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeNormal
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: MediaState.artist || MediaState.identity || ""
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            elide: Text.ElideRight
                        }
                    }
                }

                // Oynatma kontrol seridi (Onceki · Oynat/Duraklat · Sonraki)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        implicitWidth: Theme.scaled(30); implicitHeight: Theme.scaled(28)
                        radius: root.solid ? 0 : Theme.scaled(14)
                        color: prevMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                        opacity: MediaState.canGoPrevious ? 1.0 : 0.4
                        Text {
                            anchors.centerIn: parent
                            text: "󰒮"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono; font.pixelSize: Theme.iconSm
                        }
                        MouseArea {
                            id: prevMa; anchors.fill: parent; hoverEnabled: true
                            enabled: MediaState.canGoPrevious
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.previous()
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(28)
                        radius: root.solid ? 0 : Theme.scaled(14)
                        color: miniPlayMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.18)
                        border.width: 1
                        border.color: Theme.accent

                        Text {
                            anchors.centerIn: parent
                            text: MediaState.isPlaying ? ("󰏤  " + I18n.t("Duraklat", "Pause")) : ("󰐊  " + I18n.t("Oynat", "Play"))
                            color: miniPlayMa.containsMouse ? Theme.accentOn : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        MouseArea {
                            id: miniPlayMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.togglePlayPause()
                        }
                    }

                    Rectangle {
                        implicitWidth: Theme.scaled(30); implicitHeight: Theme.scaled(28)
                        radius: root.solid ? 0 : Theme.scaled(14)
                        color: nextMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                        opacity: MediaState.canGoNext ? 1.0 : 0.4
                        Text {
                            anchors.centerIn: parent
                            text: "󰒭"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono; font.pixelSize: Theme.iconSm
                        }
                        MouseArea {
                            id: nextMa; anchors.fill: parent; hoverEnabled: true
                            enabled: MediaState.canGoNext
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.next()
                        }
                    }
                }
            }

            // Medya yokken: Canli saat ve gun ozeti
            ColumnLayout {
                visible: !MediaState.hasMedia
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                Text {
                    text: "󰥔  " + I18n.upper(I18n.t("Canlı Saat", "Live Clock"))
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                Item { Layout.fillHeight: true }

                Row {
                    spacing: 4
                    Text {
                        id: homeClockHm
                        text: TimeState.hours + ":" + TimeState.minutes
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontPx(30)
                        font.bold: true
                    }
                    Text {
                        text: ":" + TimeState.seconds
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeLarge
                        font.bold: true
                        anchors.baseline: homeClockHm.baseline
                    }
                }

                Text {
                    text: TimeState.formattedDate + " · " + TimeState.dayName + " · H" + TimeState.weekNumber
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Alt kart: Odak / Kronometre
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.scaled(96)
            radius: root.cardRadius
            color: focusCardMa.containsMouse ? Theme.surfaceHover : Theme.surface1
            border.width: root.solid ? 1 : 0
            border.color: root.softStroke

            MouseArea {
                id: focusCardMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: IslandState.setTab("timer")
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 11
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    readonly property bool showSw: !FocusState.running && FocusState.stopwatchRunning
                    Text {
                        text: parent.showSw
                            ? ("●  " + I18n.upper(I18n.t("Kronometre", "Stopwatch")))
                            : ((FocusState.running ? "●  " : "󰔟  ") + I18n.upper(FocusState.modeLabel))
                        color: FocusState.anyActive ? Theme.accent : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        visible: FocusState.running && FocusState.stopwatchRunning
                        text: I18n.t("KRON ", "SW ") + FocusState.stopwatchDisplay
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                    Text {
                        visible: !(FocusState.running && FocusState.stopwatchRunning) && FocusState.completedSessions > 0
                        text: "✓ " + FocusState.completedSessions
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    readonly property bool showSw: !FocusState.running && FocusState.stopwatchRunning

                    Text {
                        text: parent.showSw ? FocusState.stopwatchDisplay : FocusState.displayText
                        color: FocusState.anyActive ? Theme.accent : Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontPx(24)
                        font.bold: true
                    }

                    Item { Layout.fillWidth: true }

                    Rectangle {
                        implicitWidth: Theme.scaled(30); implicitHeight: Theme.scaled(30)
                        radius: root.solid ? 0 : Theme.scaled(15)
                        color: fPlayMa.containsMouse ? Theme.accent : Theme.surface2
                        Text {
                            anchors.centerIn: parent
                            readonly property bool active: (!FocusState.running && FocusState.stopwatchRunning) ? FocusState.stopwatchRunning : FocusState.running
                            text: active ? "󰏤" : "󰐊"
                            color: fPlayMa.containsMouse ? Theme.accentOn : Theme.accent
                            font.family: Theme.fontMono; font.pixelSize: Theme.iconSm
                        }
                        MouseArea {
                            id: fPlayMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!FocusState.running && FocusState.stopwatchRunning) FocusState.toggleStopwatch()
                                else FocusState.toggle()
                            }
                        }
                    }

                    Rectangle {
                        implicitWidth: Theme.scaled(30); implicitHeight: Theme.scaled(30)
                        radius: root.solid ? 0 : Theme.scaled(15)
                        color: fRstMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                        Text {
                            anchors.centerIn: parent
                            text: "󰑓"
                            color: Theme.textSecondary
                            font.family: Theme.fontMono; font.pixelSize: Theme.iconSm
                        }
                        MouseArea {
                            id: fRstMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (!FocusState.running && FocusState.stopwatchRunning) FocusState.resetStopwatch()
                                else FocusState.reset()
                            }
                        }
                    }
                }
            }
        }
    }

    // ── 3. SAG KART: SISTEM RADARI, SAGLIK VE KOMPAKT HAVA ───────────
    Rectangle {
        Layout.preferredWidth: Theme.scaled(268)
        Layout.fillHeight: true
        radius: root.cardRadius
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: "󰍛  " + I18n.upper(I18n.t("Sistem", "System"))
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                // NixOS aktif nesil rozeti
                Rectangle {
                    visible: SettingsState.isNixos && SettingsState.nixosGeneration !== "—" && SettingsState.nixosGeneration !== ""
                    implicitWidth: genTxt.implicitWidth + 12
                    implicitHeight: Theme.scaled(22)
                    radius: root.solid ? 0 : Theme.scaled(11)
                    color: genMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)

                    Text {
                        id: genTxt
                        anchors.centerIn: parent
                        text: "NixOS #" + SettingsState.nixosGeneration
                        color: genMa.containsMouse ? Theme.accentOn : Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: genMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            IslandState.close()
                            SettingsState.openTimeMachine()
                        }
                    }
                }
            }

            // CPU ve RAM dairesel gostergeler
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    RingGauge {
                        percent: PerformanceState.cpuPercent
                        ringColor: PerformanceState.cpuPercent > 80 ? Theme.danger : Theme.accent
                        centerLabel: PerformanceState.cpuPercent + "%"
                    }

                    ColumnLayout {
                        spacing: 1
                        Text {
                            text: "CPU"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }
                        Text {
                            text: PerformanceState.cpuTempC > 0 ? (PerformanceState.cpuTempC + "°C") : (PerformanceState.cpuCores + " core")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    RingGauge {
                        percent: PerformanceState.memPercent
                        ringColor: PerformanceState.memPercent > 85 ? Theme.danger : Theme.success
                        centerLabel: PerformanceState.memPercent + "%"
                    }

                    ColumnLayout {
                        spacing: 1
                        Text {
                            text: "RAM"
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }
                        Text {
                            text: PerformanceState.memUsedGiB.toFixed(1) + "/" + Math.round(PerformanceState.memTotalGiB) + "G"
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }
                    }
                }
            }

            // GPU · NVMe · Gercek Bos Disk + Saglik Ozeti
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: "GPU " + PerformanceState.gpuPercent + "%" + (PerformanceState.gpuTempC > 0 ? (" · " + PerformanceState.gpuTempC + "°C") : "")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: StorageState.rootFreeGiB > 0
                        ? ("󰋊 " + StorageState.rootFreeGiB.toFixed(1) + " GiB")
                        : ("󰋊 " + StorageState.rootPercent + "%")
                    color: StorageState.rootPercent > 85 ? Theme.danger : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            // Donanim Saglik Seridi (tiklaninca Ayarlar -> Donanim Gozetimi)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: Theme.scaled(28)
                radius: root.solid ? 0 : Theme.scaled(8)
                color: healthMa.containsMouse ? Theme.surfaceHover : Theme.bgDark

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    spacing: 6

                    Text {
                        text: HealthState.hasCritical ? "󰅚" : (HealthState.hasAlerts ? "󰀦" : "󰄬")
                        color: HealthState.hasCritical ? Theme.danger : (HealthState.hasAlerts ? Theme.warning : Theme.success)
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.iconSm
                    }

                    Text {
                        Layout.fillWidth: true
                        text: HealthState.hasAlerts
                            ? HealthState.badgeText
                            : I18n.t("Sistem Sağlıklı", "System Healthy")
                        color: HealthState.hasCritical ? Theme.danger : (HealthState.hasAlerts ? Theme.warning : Theme.textPrimary)
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: HealthState.hasAlerts
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: HealthState.telemetry.nvmeTempC > 0
                        text: "NVMe " + HealthState.telemetry.nvmeTempC + "°C"
                        color: HealthState.telemetry.nvmeTempC >= 70 ? Theme.warning : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }
                }

                MouseArea {
                    id: healthMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        IslandState.close()
                        SettingsState.openHealth()
                    }
                }
            }

            Item { Layout.fillHeight: true }

            // Kompakt Hava Durumu Seridi (tiklaninca Takvim / Detayli Hava sekmesi)
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: Theme.scaled(42)
                radius: root.solid ? 0 : Theme.scaled(8)
                color: weatherStripMa.containsMouse ? Theme.surfaceHover : Theme.bgDark

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: WeatherState.conditionGlyph
                        font.pixelSize: Theme.fontPx(20)
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Text {
                            Layout.fillWidth: true
                            text: WeatherState.formatTemp(WeatherState.tempC) + "  ·  " + WeatherState.conditionText
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: WeatherState.city + "  ·  󰖎 " + WeatherState.humidity + "%  󰖝 " + WeatherState.windSpeed + " km/h"
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        text: "›"
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeLarge
                    }
                }

                MouseArea {
                    id: weatherStripMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: IslandState.setTab("calendar")
                }
            }
        }
    }
    }

    // ── ALT KOKPIT SERIDI: ENYXMA SAHNE MODLARI ──────────────────────
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: Theme.scaled(36)
        radius: root.cardRadius
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 8

            Text {
                text: I18n.upper(I18n.t("Sahne", "Scene"))
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
            }

            Repeater {
                model: SceneState.scenes
                delegate: Rectangle {
                    id: iscnBtn
                    required property var modelData
                    readonly property bool active: SceneState.activeScene === modelData.id

                    implicitHeight: Theme.scaled(26)
                    implicitWidth: iscnRow.implicitWidth + 16
                    radius: root.solid ? 0 : Theme.scaled(13)
                    color: active
                        ? Theme.accent
                        : (iscnMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                    border.width: 0

                    RowLayout {
                        id: iscnRow
                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            text: iscnBtn.modelData.icon
                            color: iscnBtn.active ? Theme.accentOn : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                        }

                        Text {
                            text: root.solid ? I18n.upper(iscnBtn.modelData.label) : iscnBtn.modelData.label
                            color: iscnBtn.active ? Theme.accentOn : Theme.textPrimary
                            font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: iscnBtn.active
                        }
                    }

                    MouseArea {
                        id: iscnMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SceneState.setScene(iscnBtn.modelData.id)
                    }
                }
            }

            Item { Layout.fillWidth: true }

            Text {
                text: SceneState.currentSceneObj ? SceneState.currentSceneObj.desc : ""
                color: SceneState.isDefault ? Theme.textMuted : Theme.accent
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                elide: Text.ElideRight
                Layout.maximumWidth: Theme.scaled(240)
            }
        }
    }
}
