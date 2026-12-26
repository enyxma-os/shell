import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../performance"

/**
 * IslandHomeTab — 3 sutunlu canli Enyxma Kokpiti.
 *
 *  1. Sol kart  : Canli Hava Durumu + 4 saatlik tahmin
 *  2. Orta sutun: Su An Calan Medya (veya Saat) + Odak Sayaci
 *  3. Sag kart  : Dairesel CPU/RAM halkalari, GPU/Disk, canli Sparkline ve NixOS nesil rozeti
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
        implicitWidth: Theme.scaled(50)
        implicitHeight: Theme.scaled(50)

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

                // Zemin halkasi (Solid ve Glass'ta her zaman net gorunur)
                ctx.beginPath()
                ctx.arc(cx, cy, rad, 0, Math.PI * 2, false)
                ctx.strokeStyle = Qt.rgba(Theme.textSecondary.r, Theme.textSecondary.g, Theme.textSecondary.b, 0.28)
                ctx.stroke()

                // Dolu yay (dusuk yuzdelerde de en az ince bir belirti cizer)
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

    // Ust 3 sutunlu kokpit kartlari
    RowLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

    // ── 1. SOL KART: CANLI HAVA DURUMU ────────────────────────────────
    Rectangle {
        Layout.preferredWidth: Theme.scaled(236)
        Layout.fillHeight: true
        radius: root.cardRadius
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 13
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "󰖐  " + I18n.upper(I18n.t("Hava Durumu", "Weather"))
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: WeatherState.city
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeXS
                    elide: Text.ElideRight
                    Layout.maximumWidth: Theme.scaled(86)
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: WeatherState.formatTemp(WeatherState.tempC)
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontPx(34)
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: WeatherState.conditionGlyph
                    font.pixelSize: Theme.scaled(30)
                    Layout.alignment: Qt.AlignVCenter
                }
            }

            Text {
                Layout.fillWidth: true
                text: WeatherState.conditionText + "  ·  " + I18n.t("Hissedilen ", "Feels ") + WeatherState.displayFeels
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                text: "󰖎 " + WeatherState.humidity + "%   󰖝 " + WeatherState.windSpeed + " km/h"
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
            }

            Item { Layout.fillHeight: true }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle; opacity: 0.4 }

            // 4 saatlik tahmin satiri
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: WeatherState.hourlyForecast ? WeatherState.hourlyForecast.slice(0, 4) : []
                    delegate: ColumnLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: String(modelData.time || "").slice(0, 2) + "h"
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.glyph || "☀️"
                            font.pixelSize: Theme.fontSizeNormal
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: WeatherState.formatTemp(modelData.temp || 0)
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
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

        // Ust kart: Su An Calan (medya yoksa canli saat + hizli araclar)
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
                        Layout.preferredWidth: 50
                        Layout.preferredHeight: 50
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

                    Rectangle {
                        Layout.preferredWidth: Theme.scaled(36)
                        Layout.preferredHeight: Theme.scaled(36)
                        radius: root.solid ? 0 : Theme.scaled(18)
                        color: miniPlayMa.containsMouse ? Theme.accent : Theme.surface2
                        border.width: 1
                        border.color: Theme.accent

                        Text {
                            anchors.centerIn: parent
                            text: MediaState.isPlaying ? "󰏤" : "󰐊"
                            color: miniPlayMa.containsMouse ? Theme.accentOn : Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.iconSm
                        }

                        MouseArea {
                            id: miniPlayMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: MediaState.togglePlayPause()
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

        // Alt kart: Odak / Kronometre (hangisi aktifse onu net gosterir)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: Theme.scaled(104)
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
                        implicitWidth: Theme.scaled(32); implicitHeight: Theme.scaled(32)
                        radius: root.solid ? 0 : Theme.scaled(16)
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
                        implicitWidth: Theme.scaled(32); implicitHeight: Theme.scaled(32)
                        radius: root.solid ? 0 : Theme.scaled(16)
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

    // ── 3. SAG KART: SISTEM KOKPITI VE NIXOS ROZETI ──────────────────
    Rectangle {
        Layout.preferredWidth: Theme.scaled(272)
        Layout.fillHeight: true
        radius: root.cardRadius
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 13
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

                // NixOS aktif nesil rozeti (kutusuz yumusak yuzey hapi)
                Rectangle {
                    visible: SettingsState.isNixos && SettingsState.nixosGeneration !== "—" && SettingsState.nixosGeneration !== ""
                    implicitWidth: genTxt.implicitWidth + 14
                    implicitHeight: Theme.scaled(22)
                    radius: root.solid ? 0 : Theme.scaled(11)
                    color: genMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                    border.width: 0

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
                spacing: 12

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

            // GPU, NVMe ve Saglik ozeti
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "GPU " + PerformanceState.gpuPercent + "%" + (PerformanceState.gpuTempC > 0 ? (" · " + PerformanceState.gpuTempC + "°C") : "")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }

                Item { Layout.fillWidth: true }

                Text {
                    visible: HealthState.hasAlerts
                    text: (HealthState.hasCritical ? "󰅚 " : "󰀦 ") + HealthState.badgeText
                    color: HealthState.hasCritical ? Theme.danger : Theme.warning
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            IslandState.close()
                            SettingsState.openHealth()
                        }
                    }
                }

                Text {
                    visible: !HealthState.hasAlerts && HealthState.telemetry.nvmeTempC > 0
                    text: "NVMe " + HealthState.telemetry.nvmeTempC + "°C"
                    color: HealthState.telemetry.nvmeTempC >= 70 ? Theme.warning : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            IslandState.close()
                            SettingsState.openHealth()
                        }
                    }
                }

                Text {
                    text: "󰋊 " + StorageState.rootPercent + "%"
                    color: StorageState.rootPercent > 85 ? Theme.danger : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            Item { Layout.fillHeight: true }

            // Canli CPU sparkline cerceveli kokpit kutusu
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.scaled(56)
                radius: root.solid ? 0 : 8
                color: Theme.bgDark
                border.width: 0
                clip: true

                // Orta referans cizgisi (%50)
                Rectangle {
                    anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
                    height: 1
                    color: Theme.borderSubtle
                    opacity: 0.28
                }

                Text {
                    anchors { top: parent.top; left: parent.left; topMargin: 5; leftMargin: 8 }
                    text: I18n.t("CPU YÜKÜ", "CPU LOAD")
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    z: 2
                }

                Sparkline {
                    anchors.fill: parent
                    anchors.margins: 4
                    value: PerformanceState.cpuPercent
                    max: 100
                    samples: 36
                    intervalMs: 1200
                    active: IslandState.expanded && IslandState.activeTab === "home"
                    lineColor: Theme.accent
                    fillOpacity: 0.22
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
