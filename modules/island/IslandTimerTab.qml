import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandTimerTab — Pomodoro geri sayim ve Kronometre (Stopwatch) sekmesi.
 * Calisan herhangi bir sayac kapali Ada centiginde de canli olarak gorunur.
 */
RowLayout {
    id: root
    spacing: 16

    readonly property bool solid: StyleTokens.isSolid
    readonly property int r: solid ? 0 : Theme.radiusSmall
    readonly property color softStroke: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.16)
    property string subMode: (FocusState.stopwatchRunning && !FocusState.running) ? "stopwatch" : "pomodoro"
    readonly property bool isSw: subMode === "stopwatch"

    // Sol: Buyuk dairesel gosterge halkasi (temiz yuzey, kalabalik kenar yok)
    Rectangle {
        Layout.preferredWidth: 214
        Layout.fillHeight: true
        radius: root.solid ? 0 : Theme.radiusCard
        color: Theme.surface1
        border.width: root.solid ? 1 : 0
        border.color: root.softStroke

        Item {
            anchors.centerIn: parent
            width: 158
            height: 158

            Canvas {
                id: ringCanvas
                anchors.fill: parent

                Connections {
                    target: FocusState
                    function onRemainingSecondsChanged() { ringCanvas.requestPaint() }
                    function onTotalSecondsChanged() { ringCanvas.requestPaint() }
                    function onRunningChanged() { ringCanvas.requestPaint() }
                    function onModeChanged() { ringCanvas.requestPaint() }
                    function onStopwatchSecondsChanged() { ringCanvas.requestPaint() }
                    function onStopwatchRunningChanged() { ringCanvas.requestPaint() }
                }
                Connections {
                    target: root
                    function onSubModeChanged() { ringCanvas.requestPaint() }
                }

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    var cx = width / 2
                    var cy = height / 2
                    var rad = Math.min(cx, cy) - 8
                    var start = -Math.PI / 2
                    var frac = root.isSw
                        ? ((FocusState.stopwatchSeconds % 60) / 60.0)
                        : FocusState.progress
                    var isActive = root.isSw ? FocusState.stopwatchRunning : FocusState.running

                    ctx.lineWidth = 7
                    ctx.lineCap = "round"

                    ctx.beginPath()
                    ctx.arc(cx, cy, rad, 0, Math.PI * 2, false)
                    ctx.strokeStyle = Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.35)
                    ctx.stroke()

                    if (frac > 0.005) {
                        ctx.beginPath()
                        ctx.arc(cx, cy, rad, start, start + Math.PI * 2 * frac, false)
                        ctx.strokeStyle = isActive ? Theme.accent : Theme.textSecondary
                        ctx.stroke()
                    }
                }
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 2

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.isSw
                        ? I18n.upper(I18n.t("Kronometre", "Stopwatch"))
                        : I18n.upper(FocusState.modeLabel)
                    color: (root.isSw ? FocusState.stopwatchRunning : FocusState.running) ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    font.letterSpacing: 0.8
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: root.isSw ? FocusState.stopwatchDisplay : FocusState.displayText
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontPx(30)
                    font.bold: true
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: {
                        if (root.isSw) {
                            if (FocusState.stopwatchRunning) return I18n.t("● ÇALIŞIYOR", "● RUNNING")
                            return FocusState.stopwatchSeconds > 0 ? I18n.t("DURAKLATILDI", "PAUSED") : I18n.t("Hazır", "Ready")
                        }
                        if (FocusState.running) return I18n.t("● ÇALIŞIYOR", "● RUNNING")
                        if (FocusState.remainingSeconds < FocusState.totalSeconds) return I18n.t("DURAKLATILDI", "PAUSED")
                        return FocusState.completedSessions > 0
                            ? ("✓ " + FocusState.completedSessions + " " + I18n.t("oturum", "sessions"))
                            : I18n.t("Hazır", "Ready")
                    }
                    color: (root.isSw ? FocusState.stopwatchRunning : FocusState.running) ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: (root.isSw ? FocusState.stopwatchRunning : FocusState.running)
                }
            }
        }
    }

    // Sag: Alt mod gecisi, presetler ve kontroller
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        // Pomodoro <-> Kronometre ana secici (hangisi calisiyorsa ustunde canli sure gorunur!)
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: [
                    { id: "pomodoro",  icon: "󰔟", label: I18n.t("Pomodoro", "Pomodoro"),   live: FocusState.running,          badge: FocusState.displayText },
                    { id: "stopwatch", icon: "󱎫", label: I18n.t("Kronometre", "Stopwatch"), live: FocusState.stopwatchRunning, badge: FocusState.stopwatchDisplay }
                ]
                delegate: Rectangle {
                    id: smBtn
                    required property var modelData
                    readonly property bool active: root.subMode === modelData.id
                    Layout.fillWidth: true
                    implicitHeight: 32
                    radius: root.r
                    color: active ? Theme.accent : (smMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.width: 0

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6

                        Rectangle {
                            visible: smBtn.modelData.live
                            Layout.preferredWidth: 6
                            Layout.preferredHeight: 6
                            radius: root.solid ? 0 : 3
                            color: smBtn.active ? Theme.accentOn : Theme.accent
                        }

                        Text {
                            text: (smBtn.modelData.live ? "" : (smBtn.modelData.icon + "  "))
                                + (root.solid ? I18n.upper(smBtn.modelData.label) : smBtn.modelData.label)
                                + (smBtn.modelData.live ? (" · " + smBtn.modelData.badge) : "")
                            color: smBtn.active ? Theme.accentOn : (smBtn.modelData.live ? Theme.accent : Theme.textPrimary)
                            font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: smBtn.active || smBtn.modelData.live
                        }
                    }

                    MouseArea {
                        id: smMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.subMode = smBtn.modelData.id
                    }
                }
            }
        }

        // Pomodoro icerigi
        ColumnLayout {
            visible: !root.isSw
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            // Mod cipleri
            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [
                        { id: "work",  label: I18n.t("Odak · 25d", "Focus · 25m") },
                        { id: "short", label: I18n.t("Kısa Mola · 5d", "Short · 5m") },
                        { id: "long",  label: I18n.t("Uzun Mola · 15d", "Long · 15m") }
                    ]
                    delegate: Rectangle {
                        id: mBtn
                        required property var modelData
                        readonly property bool active: FocusState.mode === modelData.id
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: root.r
                        color: active ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.20) : (mMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                        border.width: 0

                        Text {
                            anchors.centerIn: parent
                            text: mBtn.modelData.label
                            color: mBtn.active ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: mBtn.active
                        }

                        MouseArea {
                            id: mMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: FocusState.setMode(mBtn.modelData.id)
                        }
                    }
                }
            }

            // Hizli dakika tuslari
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: root.solid ? 0 : Theme.radiusCard
                color: Theme.surface1
                border.width: 0

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 6

                    Repeater {
                        model: [1, 3, 5, 10, 15, 25, 45]
                        delegate: Rectangle {
                            id: preBtn
                            required property int modelData
                            readonly property bool selected: !FocusState.running && FocusState.remainingSeconds === modelData * 60
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: root.r
                            color: selected
                                ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.22)
                                : (preMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                            border.width: 0

                            Text {
                                anchors.centerIn: parent
                                text: preBtn.modelData + I18n.t("d", "m")
                                color: preBtn.selected ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeNormal
                                font.bold: true
                            }

                            MouseArea {
                                id: preMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: FocusState.setPresetMinutes(preBtn.modelData)
                            }
                        }
                    }
                }
            }
        }

        // Kronometre icerigi
        Rectangle {
            visible: root.isSw
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.solid ? 0 : Theme.radiusCard
            color: Theme.surface1
            border.width: 0

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 6

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: I18n.t("Kronometre aktifken üst ortadaki çentikte canlı sayar", "Shows live elapsed time on the top-center notch while running")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: I18n.t("Ada kapansa veya müzik çalsa bile süre her zaman görünür kalır", "Stays visible even when the Island is collapsed or media is playing")
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }

        // Alt ana kontroller
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 36
                radius: root.r
                color: startMa.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent

                Text {
                    anchors.centerIn: parent
                    readonly property bool active: root.isSw ? FocusState.stopwatchRunning : FocusState.running
                    text: active
                        ? ("󰏤  " + I18n.upper(I18n.t("Duraklat", "Pause")))
                        : ("󰐊  " + I18n.upper(I18n.t("Başlat", "Start")))
                    color: Theme.accentOn
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: startMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.isSw) FocusState.toggleStopwatch()
                        else FocusState.toggle()
                    }
                }
            }

            Rectangle {
                visible: !root.isSw
                implicitWidth: Theme.scaled(74)
                implicitHeight: Theme.scaled(38)
                radius: root.r
                color: plusMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.width: 0

                Text {
                    anchors.centerIn: parent
                    text: "+5" + I18n.t("d", "m")
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }

                MouseArea {
                    id: plusMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: FocusState.addMinutes(5)
                }
            }

            Rectangle {
                implicitWidth: Theme.scaled(98)
                implicitHeight: Theme.scaled(38)
                radius: root.r
                color: rstMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.width: 0

                Text {
                    anchors.centerIn: parent
                    text: "󰑓  " + I18n.upper(I18n.t("Sıfırla", "Reset"))
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                MouseArea {
                    id: rstMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.isSw) FocusState.resetStopwatch()
                        else FocusState.reset()
                    }
                }
            }
        }
    }
}
