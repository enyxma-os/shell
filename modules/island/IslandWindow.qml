import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandWindow — Enyxma Island (Notchy Kokpit) bagimsiz katmani.
 *
 * Mimari:
 *  - PanelWindow + WlrLayer.Overlay + mask: Region ile dis alan %100 tiklama gecirgen.
 *  - Acik ve sabitlenmemisken tam ekran backdrop dis tiklamayi yakalar, Esc kapatir.
 *  - Sabitlenmisken (Pin) maske yalnizca ada cercevesine daralir; alttaki pencerelerde calisilabilir.
 *  - Tam ekran uygulama/oyunda otomatik gizlenir.
 *  - Kapaliyken sekme icerigi Loader ile 0 MB bellek tutar.
 */
PanelWindow {
    id: root

    readonly property bool solid: StyleTokens.isSolid
    property bool osdReady: false
    property bool osdActive: false
    property string osdMode: "audio" // audio | brightness

    readonly property bool osdMuted: root.osdMode === "audio" && AudioState.muted
    readonly property real osdRatio: root.osdMode === "brightness"
        ? Math.max(0.0, Math.min(1.0, BrightnessState.level))
        : (AudioState.muted ? 0.0 : Math.max(0.0, Math.min(1.0, AudioState.volume)))
    readonly property int osdSegments: Math.round(root.osdRatio * 16)

    function triggerIslandOsd(mode) {
        if (!root.osdReady || !root.visible || IslandState.expanded) return
        root.osdMode = mode
        root.osdActive = true
        osdHideTimer.restart()
    }

    Timer {
        id: osdInitTimer
        interval: 350
        running: true
        onTriggered: root.osdReady = true
    }

    Timer {
        id: osdHideTimer
        interval: 1800
        onTriggered: root.osdActive = false
    }

    Connections {
        target: AudioState
        function onVolumeChanged() { root.triggerIslandOsd("audio") }
        function onMutedChanged() { root.triggerIslandOsd("audio") }
    }

    Connections {
        target: BrightnessState
        function onLevelChanged() {
            if (BrightnessState.syncing) return
            root.triggerIslandOsd("brightness")
        }
    }

    readonly property string visualState: {
        if (IslandState.expanded) return "expanded"
        if (root.osdActive) return "osd"
        if (NotificationState.routePopupToIsland) return "notif"
        if (MediaState.hasMedia && MediaState.isPlaying) return "media"
        return "idle"
    }

    readonly property bool showScenePill: !SceneState.isDefault && !(SceneState.activeScene === "focus" && FocusState.anyActive)
    readonly property bool showHealthPill: HealthState.hasAlerts
    readonly property real scenePillExtra: (showScenePill ? Theme.scaled(86) : 0) + (showHealthPill ? Theme.scaled(94) : 0)

    readonly property real targetWidth: {
        if (visualState === "expanded") return Theme.scaled(864)
        if (visualState === "osd") return Theme.scaled(376)
        if (visualState === "notif") return Theme.scaled(456)
        if (visualState === "media") return Theme.scaled(FocusState.anyActive ? (FocusState.running && FocusState.stopwatchRunning ? 536 : 476) : 376) + scenePillExtra
        if (FocusState.anyActive) return Theme.scaled((FocusState.running && FocusState.stopwatchRunning) ? 426 : 362) + scenePillExtra
        return Theme.scaled(252) + scenePillExtra
    }

    readonly property real targetHeight: {
        if (visualState === "expanded") return NotificationState.routePopupToIsland ? Theme.scaled(446) : Theme.scaled(404)
        if (visualState === "osd") return Theme.barHeight + Theme.scaled(12)
        if (visualState === "notif") return Theme.scaled(96)
        if (visualState === "media") return Theme.barHeight + Theme.scaled(8)
        return FocusState.anyActive ? (Theme.barHeight + Theme.scaled(4)) : Theme.barHeight
    }

    readonly property bool captureOutsideClicks: IslandState.expanded && !IslandState.pinned
    readonly property var compactCavaIndices: [1, 4, 7, 10, 13, 16, 19, 22]

    readonly property var notifItem: NotificationState.activePopup
    readonly property string notifSummary: {
        if (!notifItem) return ""
        var s = String(notifItem.summary || "").trim()
        return s.length > 0 ? s : String(notifItem.body || "").trim()
    }
    readonly property string notifBody: {
        if (!notifItem) return ""
        var s = String(notifItem.summary || "").trim()
        var b = String(notifItem.body || "").trim()
        return (s.length > 0 && b.length > 0 && b !== s) ? b : ""
    }

    visible: SettingsState.enableIsland
        && SettingsState.barVisible
        && SystemState.isBarVisible
        && !HyprlandState.isFullscreen

    WlrLayershell.namespace: "enyxma-island"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: IslandState.expanded ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    mask: Region {
        item: root.captureOutsideClicks ? backdrop : notchSurface
    }

    // Dis tiklama yakalayici (yalnizca acik ve sabitlenmemisken aktif)
    Item {
        id: backdrop
        anchors.fill: parent

        MouseArea {
            anchors.fill: parent
            enabled: root.captureOutsideClicks
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: IslandState.close()
        }
    }

    FocusScope {
        anchors.fill: parent
        focus: root.captureOutsideClicks
        Keys.onEscapePressed: IslandState.close()
    }

    // ── GERCEK MORF EDEN ADA GOVDESI ─────────────────────────────────
    Rectangle {
        id: notchSurface

        anchors.top: parent.top
        anchors.topMargin: root.solid ? 0 : Theme.barMarginTop
        anchors.horizontalCenter: parent.horizontalCenter

        width: root.targetWidth
        height: root.targetHeight
        clip: true

        Behavior on width {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
        }
        Behavior on height {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: 250; easing.type: Easing.OutQuint }
        }

        radius: root.solid ? 0 : (root.visualState === "idle" ? Theme.radiusPanel : 18)
        color: Theme.bgPanel
        border.width: 1
        border.color: root.visualState === "notif"
            ? Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.70)
            : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, root.solid ? 0.55 : 0.35)

        // Ic tiklamalarin backdrop'a sizmasini engeller
        MouseArea {
            anchors.fill: parent
            enabled: root.visualState === "expanded"
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: {}
        }

        // Solid profil alt 2 px vurgu cizgisi
        Rectangle {
            visible: root.solid && root.visualState !== "idle"
            z: 20
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 2
            color: Theme.accent
        }

        // ── DURUM 1: BOSTA KOMPAKT CENTIK (SAAT + HAVA + CANLI SAYAC) ─
        Item {
            id: idleView
            anchors.fill: parent
            visible: root.visualState === "idle"

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: (m) => {
                    if (m.button === Qt.RightButton) IslandState.open("media")
                    else IslandState.open("home")
                }
            }

            RowLayout {
                anchors.centerIn: parent
                spacing: 7

                // Yalnizca gercek donanim/servis arizasi varken gorunen saglik rozeti
                Item {
                    visible: root.showHealthPill
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: 20
                    implicitWidth: idleHealthRow.implicitWidth + 4

                    RowLayout {
                        id: idleHealthRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: HealthState.hasCritical ? "󰅚" : "󰀦"
                            color: HealthState.hasCritical ? Theme.danger : Theme.warning
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: HealthState.badgeText
                            color: HealthState.hasCritical ? Theme.danger : Theme.warning
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: SettingsState.openHealth()
                    }
                }

                Rectangle {
                    visible: root.showHealthPill
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 12
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.borderSubtle
                    opacity: 0.45
                }

                // Aktif Sahne Modu rozeti (Oyun / Sinema / duraklatilmis Odak)
                Item {
                    visible: root.showScenePill
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: 20
                    implicitWidth: idleSceneRow.implicitWidth + 4

                    RowLayout {
                        id: idleSceneRow
                        anchors.centerIn: parent
                        spacing: 4

                        Text {
                            text: SceneState.badgeIcon
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: SceneState.badgeText
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: IslandState.open("home")
                    }
                }

                Rectangle {
                    visible: root.showScenePill
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 12
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.borderSubtle
                    opacity: 0.45
                }

                // Canli Odak / Kronometre metni (kutusuz, cercevesiz, net etiketli!)
                Item {
                    visible: FocusState.anyActive
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: 20
                    implicitWidth: liveTimerRow.implicitWidth + 4

                    RowLayout {
                        id: liveTimerRow
                        anchors.centerIn: parent
                        spacing: 5

                        Rectangle {
                            Layout.preferredWidth: 6
                            Layout.preferredHeight: 6
                            radius: root.solid ? 0 : 3
                            color: Theme.accent
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: FocusState.liveBadgeText
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: IslandState.open("timer")
                    }
                }

                Rectangle {
                    visible: FocusState.anyActive
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 12
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.borderSubtle
                    opacity: 0.45
                }

                // Uyanik Tut aktifse mini vurgu noktasi
                Rectangle {
                    visible: !FocusState.anyActive && SettingsState.keepAwake
                    Layout.preferredWidth: 6
                    Layout.preferredHeight: 6
                    radius: root.solid ? 0 : 3
                    color: Theme.accent
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: WeatherState.conditionGlyph
                    font.pixelSize: Theme.fontSizeNormal
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: TimeState.hours + ":" + TimeState.minutes
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeNormal
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: "·"
                    color: Theme.textSecondary
                    font.pixelSize: Theme.fontSizeXS
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: I18n.upper(TimeState.formattedDate)
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: WeatherState.displayTemp
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }

        // ── DURUM 2: KOMPAKT MEDYA CENTIGI (KAPAK + BASLIK + 8 BANT CAVA) ─
        Item {
            id: mediaCompactView
            anchors.fill: parent
            visible: root.visualState === "media"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 12
                spacing: 9

                // 24x24 album kapagi
                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    Layout.alignment: Qt.AlignVCenter
                    radius: root.solid ? 0 : 6
                    color: Theme.surface2
                    border.width: 1
                    border.color: Theme.accent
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
                        font.pixelSize: Theme.fontSizeNormal
                    }
                }

                // Parca adi + saat
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        text: MediaState.trackTitle || MediaState.identity || I18n.t("Medya", "Media")
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        text: (MediaState.artist ? (MediaState.artist + "  ·  ") : "") + TimeState.hours + ":" + TimeState.minutes
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideRight
                    }
                }

                // 8 cubuklu belirgin 3 px genis CAVA dalgasi
                Item {
                    visible: SettingsState.enableAudioSpectrum
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 22
                    Layout.alignment: Qt.AlignVCenter

                    Repeater {
                        model: root.compactCavaIndices
                        delegate: Rectangle {
                            required property int index
                            required property int modelData
                            x: index * 5
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 1
                            width: 3
                            radius: root.solid ? 0 : 1.5
                            color: Theme.accent
                            readonly property real lvl: CavaState.active ? CavaState.levelAt(modelData) : 0
                            opacity: 0.45 + (lvl / 100.0) * 0.55
                            height: Math.max(3, Math.round((lvl / 100.0) * 20))

                            Behavior on height {
                                enabled: !Theme.reduceMotion
                                NumberAnimation { duration: 60; easing.type: Easing.OutQuad }
                            }
                        }
                    }
                }

                // Aktif Sahne Modu rozeti (medya calarken de gorunur)
                Rectangle {
                    visible: root.showScenePill
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 14
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.borderSubtle
                    opacity: 0.45
                }

                Item {
                    visible: root.showScenePill
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: 22
                    implicitWidth: mediaSceneRow.implicitWidth + 4

                    RowLayout {
                        id: mediaSceneRow
                        anchors.centerIn: parent
                        spacing: 4
                        Text { text: SceneState.badgeIcon; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                        Text { text: SceneState.badgeText; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: IslandState.open("home")
                    }
                }

                // Cift Canli Etkinlik: Medya + canli sayac (cercevesiz, temiz ayiriciyla)
                Rectangle {
                    visible: FocusState.anyActive
                    Layout.preferredWidth: 1
                    Layout.preferredHeight: 14
                    Layout.alignment: Qt.AlignVCenter
                    color: Theme.borderSubtle
                    opacity: 0.45
                }

                Item {
                    visible: FocusState.anyActive
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: 22
                    implicitWidth: dualTimerRow.implicitWidth + 4

                    RowLayout {
                        id: dualTimerRow
                        anchors.centerIn: parent
                        spacing: 5
                        Rectangle { Layout.preferredWidth: 6; Layout.preferredHeight: 6; radius: root.solid ? 0 : 3; color: Theme.accent }
                        Text { text: FocusState.liveBadgeText; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: IslandState.open("timer")
                    }
                }
            }

            MouseArea {
                z: -1
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: (m) => {
                    if (m.button === Qt.MiddleButton) MediaState.togglePlayPause()
                    else if (m.button === Qt.RightButton) IslandState.open("home")
                    else IslandState.open("media")
                }
                onWheel: (w) => {
                    const delta = w.angleDelta.y > 0 ? 0.05 : -0.05
                    AudioState.setVolume(Math.max(0.0, Math.min(1.0, AudioState.volume + delta)))
                }
            }
        }

        // ── DURUM 2.5: CANLI DONANIM OSD MORFU (SES / PARLAKLIK) ──────
        Item {
            id: osdView
            anchors.fill: parent
            visible: root.visualState === "osd"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 10

                Text {
                    text: root.osdMode === "brightness"
                        ? "󰃠"
                        : (root.osdMuted ? "󰝟" : (root.osdRatio > 0.5 ? "󰕾" : "󰖀"))
                    color: root.osdMuted ? Theme.danger : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.iconMd

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.osdMode === "audio") AudioState.toggleMute()
                        }
                    }
                }

                Text {
                    text: root.osdMode === "brightness"
                        ? I18n.upper(I18n.t("Parlaklık", "Bright"))
                        : (root.osdMuted ? I18n.upper(I18n.t("Sessiz", "Muted")) : I18n.upper(I18n.t("Ses", "Audio")))
                    color: root.osdMuted ? Theme.danger : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                // Etkilesimli ilerleme cubugu (Solid: 16 segment, Glass: akici cubuk)
                Item {
                    Layout.fillWidth: true
                    implicitHeight: Theme.scaled(16)

                    RowLayout {
                        visible: StyleTokens.osdSegmented
                        anchors.fill: parent
                        anchors.topMargin: 3
                        anchors.bottomMargin: 3
                        spacing: 3

                        Repeater {
                            model: 16
                            delegate: Rectangle {
                                required property int index
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: 0
                                color: index < root.osdSegments
                                    ? (root.osdMuted ? Theme.danger : Theme.accent)
                                    : Theme.bgDark
                            }
                        }
                    }

                    Rectangle {
                        visible: !StyleTokens.osdSegmented
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: Theme.scaled(7)
                        radius: Theme.scaled(4)
                        color: Theme.bgDark

                        Rectangle {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                            width: Math.max(0, Math.min(parent.width, parent.width * root.osdRatio))
                            radius: parent.radius
                            color: root.osdMuted ? Theme.danger : Theme.accent
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        function applyX(mx) {
                            if (width <= 0) return
                            var r = Math.max(0.0, Math.min(1.0, mx / width))
                            if (root.osdMode === "brightness") BrightnessState.setBrightness(r)
                            else AudioState.setVolume(r)
                        }
                        onPressed: (m) => applyX(m.x)
                        onPositionChanged: (m) => { if (pressed) applyX(m.x) }
                        onWheel: (w) => {
                            var step = w.angleDelta.y > 0 ? 0.05 : -0.05
                            if (root.osdMode === "brightness") BrightnessState.setBrightness(BrightnessState.level + step)
                            else AudioState.setVolume(AudioState.volume + step)
                        }
                    }
                }

                Text {
                    Layout.minimumWidth: Theme.scaled(36)
                    horizontalAlignment: Text.AlignRight
                    text: root.osdMuted ? "0%" : (Math.round(root.osdRatio * 100) + "%")
                    color: root.osdMuted ? Theme.danger : Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                }
            }
        }

        // ── DURUM 3: ANLIK BILDIRIM DUSUSU (420x86 — PANELLERE BINMEZ) ─
        Item {
            id: notifDropView
            anchors.fill: parent
            visible: root.visualState === "notif"

            // Altta akan geri sayim cizgisi (Glass'ta yuvarlak koselerin icinde kalir)
            Item {
                id: notifProgressTrack
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    leftMargin: root.solid ? 0 : 18
                    rightMargin: root.solid ? 0 : 18
                    bottomMargin: root.solid ? 0 : 6
                }
                height: 3

                Rectangle {
                    anchors.fill: parent
                    radius: root.solid ? 0 : 1.5
                    color: Theme.surface2
                    opacity: root.solid ? 0.35 : 0.65
                }

                Rectangle {
                    id: notifProgress
                    property real frac: 1.0
                    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                    radius: root.solid ? 0 : 1.5
                    color: Theme.accent
                    width: Math.max(0, parent.width * frac)

                    Connections {
                        target: NotificationState
                        function onPopupTriggered() {
                            progressAnim.stop()
                            notifProgress.frac = 1.0
                            if (NotificationState.popupTimeoutMs > 0) {
                                progressAnim.duration = NotificationState.popupTimeoutMs
                                progressAnim.start()
                            }
                        }
                    }

                    NumberAnimation {
                        id: progressAnim
                        target: notifProgress
                        property: "frac"
                        from: 1.0
                        to: 0.0
                        duration: Math.max(1000, NotificationState.popupTimeoutMs)
                    }
                }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                anchors.topMargin: 10
                anchors.bottomMargin: 12
                spacing: 12

                // Uygulama ikonu
                Rectangle {
                    Layout.preferredWidth: 38
                    Layout.preferredHeight: 38
                    Layout.alignment: Qt.AlignVCenter
                    radius: root.solid ? 0 : 10
                    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.16)
                    border.width: 1
                    border.color: Theme.accent

                    Image {
                        anchors.centerIn: parent
                        visible: !!root.notifItem && String(root.notifItem.appIcon || "").length > 0
                        source: root.notifItem ? String(root.notifItem.appIcon || "") : ""
                        width: 22; height: 22
                        fillMode: Image.PreserveAspectFit
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !root.notifItem || String(root.notifItem.appIcon || "").length === 0
                        text: "󰂚"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontPx(18)
                    }
                }

                // Baslik ve 2 satir okunakli metin
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 2

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Text {
                            text: root.notifItem ? I18n.upper(String(root.notifItem.appName || "Sistem")) : ""
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: root.notifItem ? String(root.notifItem.time || "") : ""
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: root.notifSummary
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: root.notifBody.length > 0
                        Layout.fillWidth: true
                        text: root.notifBody
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        elide: Text.ElideRight
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onEntered: {
                    progressAnim.pause()
                    NotificationState.pauseAutoDismiss()
                }
                onExited: {
                    progressAnim.resume()
                    NotificationState.resumeAutoDismiss()
                }
                onClicked: (m) => {
                    if (m.button === Qt.RightButton) {
                        NotificationState.dismissPopup()
                    } else {
                        NotificationState.dismissPopup()
                        NotificationState.open()
                    }
                }
            }
        }

        // ── DURUM 4: TAM ACIK ENYXMA KOKPIT (736x316 — TEMBEL YUKLEME) ─
        Loader {
            id: expandedLoader
            anchors.fill: parent
            active: IslandState.expanded
            visible: active

            sourceComponent: ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                anchors.topMargin: 10
                anchors.bottomMargin: 14
                spacing: 10

                IslandHeader {
                    Layout.fillWidth: true
                }

                // Ada acik veya sabitliyken gelen normal bildirimlerin ic bandi
                Rectangle {
                    visible: NotificationState.routePopupToIsland
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: root.solid ? 0 : 10
                    color: Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                    border.width: 1
                    border.color: Theme.accent

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Text {
                            text: "󰂚"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.iconSm
                        }

                        Text {
                            text: root.notifItem ? I18n.upper(String(root.notifItem.appName || "Sistem")) : ""
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: true
                        }

                        Text { text: "·"; color: Theme.textMuted; font.pixelSize: Theme.fontSizeXS }

                        Text {
                            Layout.fillWidth: true
                            text: root.notifSummary + (root.notifBody.length > 0 ? (" — " + root.notifBody) : "")
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            elide: Text.ElideRight
                        }

                        Text {
                            text: Theme.closeGlyph
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onEntered: NotificationState.pauseAutoDismiss()
                        onExited: NotificationState.resumeAutoDismiss()
                        onClicked: (m) => {
                            if (m.button === Qt.RightButton) {
                                NotificationState.dismissPopup()
                            } else {
                                NotificationState.dismissPopup()
                                IslandState.close()
                                NotificationState.open()
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.borderSubtle
                    opacity: 0.5
                }

                // Aktif sekme icerigi (5 tam canli sekme)
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    IslandHomeTab {
                        anchors.fill: parent
                        visible: IslandState.activeTab === "home"
                    }

                    IslandMediaTab {
                        anchors.fill: parent
                        visible: IslandState.activeTab === "media"
                    }

                    IslandTimerTab {
                        anchors.fill: parent
                        visible: IslandState.activeTab === "timer"
                    }

                    IslandClipboardTab {
                        anchors.fill: parent
                        visible: IslandState.activeTab === "clipboard"
                    }

                    IslandCalendarTab {
                        anchors.fill: parent
                        visible: IslandState.activeTab === "calendar"
                    }
                }
            }
        }
    }
}
