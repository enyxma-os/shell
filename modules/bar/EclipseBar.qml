import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * EclipseBar — "Nightmare Eclipse" bağımsız üst kenar ada barı.
 *
 * - Tek sabit yükseklikli PanelWindow + dinamik `mask: Region`:
 *   yüzey hiçbir zaman yeniden boyutlanmaz, adanın dışındaki tüm tıklamalar
 *   doğrudan arkadaki pencerelere geçer.
 * - Dinlenme halinde minimal üst bant rezerve eder; açıldığında pencereleri
 *   aşağı itmeden akışkan biçimde üstten sarkar.
 * - Hem Gotham 2.0 (keskin mimari monolit) hem Dinamik Matugen (yumuşak
 *   kapsül + uydu baloncukları) kimliğine tam sadıktır.
 */
Item {
    id: root

    property var modelData: null
    property bool expanded: false

    readonly property bool isGotham: Theme.isGotham
    readonly property int topGap: isGotham ? 0 : 6
    readonly property int restH: isGotham ? 32 : 34
    readonly property int openW: 564
    readonly property int openH: 264
    readonly property int maxReach: openH + topGap + 24

    // ── Ana Ada Penceresi ────────────────────────────────────────────
    PanelWindow {
        id: win
        screen: root.modelData
        visible: SystemState.isBarVisible && SettingsState.barVisible && SettingsState.barStyle === "eclipse"

        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        exclusiveZone: root.restH + root.topGap
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: "enyxma-eclipse-bar"

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: root.maxReach

        // Yalnızca ada ve uydu baloncukları girdi alır; geri kalanı geçirgendir.
        mask: Region {
            x: cluster.x
            y: cluster.y
            width: cluster.width
            height: cluster.height
        }

        Item {
            id: cluster
            y: root.topGap
            x: Math.round((win.width - width) / 2)
            width: root.expanded ? eclipseBody.width : (leftSat.width + 8 + eclipseBody.width + 8 + rightSat.width)
            height: eclipseBody.height

            Behavior on width {
                enabled: !Theme.reduceMotion
                NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
            }

            // ── Sol Uydu: Enyxma / Workspace ─────────────────────────
            Rectangle {
                id: leftSat
                visible: !root.expanded
                anchors.left: parent.left
                anchors.verticalCenter: eclipseBody.verticalCenter
                width: leftSatRow.implicitWidth + 16
                height: root.restH
                radius: root.isGotham ? 0 : (height / 2)
                color: leftSatMa.containsMouse ? Theme.surfaceHover : Theme.bgPanel
                border.width: 1
                border.color: root.isGotham ? Theme.borderFocus : Theme.borderSubtle

                RowLayout {
                    id: leftSatRow
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        text: root.isGotham ? "ENYXMA" : "✦"
                        color: Theme.accent
                        font.family: root.isGotham ? Theme.fontDisplay : Theme.fontMono
                        font.pixelSize: root.isGotham ? 9 : 12
                        font.bold: true
                        font.letterSpacing: root.isGotham ? 1.2 : 0
                    }

                    Text {
                        readonly property int wsId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
                        text: wsId < 10 ? ("0" + wsId) : String(wsId)
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Text {
                        visible: HyprlandState.magicCount > 0
                        text: "✦" + HyprlandState.magicCount
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                MouseArea {
                    id: leftSatMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) SettingsState.toggle()
                        else LauncherState.toggle()
                    }
                    onWheel: (wheel) => {
                        if (wheel.angleDelta.y > 0) Hyprland.dispatch("workspace e-1")
                        else if (wheel.angleDelta.y < 0) Hyprland.dispatch("workspace e+1")
                    }
                }
            }

            // ── Merkez Nightmare Eclipse Kapsülü ─────────────────────
            Rectangle {
                id: eclipseBody
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                width: root.expanded ? root.openW : Math.max(210, restRow.implicitWidth + 28)
                height: root.expanded ? root.openH : root.restH
                radius: root.isGotham ? 0 : (root.expanded ? 18 : (root.restH / 2))
                color: Theme.bgPanel
                border.width: 1
                border.color: root.expanded ? Theme.accent : (root.isGotham ? Theme.borderFocus : Theme.borderSubtle)
                clip: true

                Behavior on width {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                }
                Behavior on height {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                }
                Behavior on radius {
                    enabled: !Theme.reduceMotion
                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                }

                // Gotham alt vurgu hattı
                Rectangle {
                    visible: root.isGotham
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 2
                    color: Theme.accent
                }

                // ── DİNLENME HALİ ŞERİDİ ─────────────────────────────
                Item {
                    id: restStrip
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    height: root.restH

                    RowLayout {
                        id: restRow
                        anchors.centerIn: parent
                        spacing: 10

                        // Canlı medya kapağı + sabit 10x14 ekolayzır
                        RowLayout {
                            visible: MediaState.hasMedia && MediaState.isPlaying
                            spacing: 6

                            Rectangle {
                                width: 18; height: 18
                                radius: root.isGotham ? 0 : 9
                                color: Theme.surface2
                                clip: true
                                Image {
                                    anchors.fill: parent
                                    source: MediaState.artUrl || ""
                                    fillMode: Image.PreserveAspectCrop
                                    visible: status === Image.Ready
                                }
                            }

                            Item {
                                implicitWidth: 10
                                implicitHeight: 14
                                Row {
                                    anchors.centerIn: parent
                                    spacing: 2
                                    Repeater {
                                        model: [10, 14, 8]
                                        delegate: Rectangle {
                                            required property int modelData
                                            width: 2; height: modelData; radius: 1
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: Theme.accent
                                        }
                                    }
                                }
                            }
                        }

                        // Saat
                        Text {
                            text: TimeState.formattedTime
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            font.bold: true
                        }

                        // Tarih ve hava durumu
                        Text {
                            text: TimeState.formattedDate + (WeatherState.displayTemp ? ("  ·  " + WeatherState.displayTemp) : "")
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }

                        // Genişlet / Daralt oku
                        Text {
                            text: root.expanded ? "▴" : "▾"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.expanded = !root.expanded
                    }
                }

                // ── GENİŞLETİLMİŞ BENTO İÇERİĞİ ──────────────────────
                ColumnLayout {
                    visible: root.expanded
                    opacity: root.expanded ? 1.0 : 0.0
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: restStrip.bottom
                        bottom: parent.bottom
                        margins: 12
                        topMargin: 4
                    }
                    spacing: 10

                    Behavior on opacity {
                        enabled: !Theme.reduceMotion
                        NumberAnimation { duration: Theme.animFast }
                    }

                    // Üst Bento Satırı: Sol (Hava + Telemetri) | Sağ (Medya veya Hızlı Başlat)
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 10

                        // Sol Kart: Hava Durumu + Canlı Sistem Özeti
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            radius: root.isGotham ? 0 : 12
                            color: Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    Text {
                                        text: WeatherState.conditionGlyph || "󰖐"
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: 22
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text {
                                            text: (WeatherState.displayTemp || "--") + "  ·  " + (WeatherState.city || "Enyxma")
                                            color: Theme.textPrimary
                                            font.family: Theme.fontMono
                                            font.pixelSize: 12
                                            font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: TimeState.fullDateString
                                            color: Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                                // Canlı Telemetri Satırı
                                GridLayout {
                                    Layout.fillWidth: true
                                    columns: 2
                                    rowSpacing: 4
                                    columnSpacing: 8

                                    Text {
                                        text: "CPU  " + PerformanceState.cpuPercent + "%"
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                    }
                                    Text {
                                        text: "RAM  " + PerformanceState.memPercent + "%"
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                    }
                                    Text {
                                        text: "GPU  " + PerformanceState.gpuPercent + "%"
                                        color: Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                    }
                                    Text {
                                        text: "UP   " + ScreenTimeState.fmtDuration(ScreenTimeState.uptimeSeconds)
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }
                            }
                        }

                        // Sağ Kart: Canlı Medya Oynatıcı (veya Boşsa Hızlı Kısayollar)
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1.25
                            radius: root.isGotham ? 0 : 12
                            color: Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                // Medya Aktifse
                                RowLayout {
                                    visible: MediaState.hasMedia
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Rectangle {
                                        width: 52; height: 52
                                        radius: root.isGotham ? 0 : 8
                                        color: Theme.surface2
                                        clip: true
                                        Image {
                                            anchors.fill: parent
                                            source: MediaState.artUrl || ""
                                            fillMode: Image.PreserveAspectCrop
                                            visible: status === Image.Ready
                                        }
                                        Text {
                                            anchors.centerIn: parent
                                            visible: !MediaState.artUrl
                                            text: "󰎆"
                                            color: Theme.accent
                                            font.family: Theme.fontMono
                                            font.pixelSize: 20
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Text {
                                            text: MediaState.trackTitle || I18n.t("Medya", "Media")
                                            color: Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 12
                                            font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: MediaState.artist || MediaState.identity || ""
                                            color: Theme.textMuted
                                            font.family: Theme.fontFamily
                                            font.pixelSize: 10
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }

                                RowLayout {
                                    visible: MediaState.hasMedia
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { icon: "󰒮", act: "prev" },
                                            { icon: MediaState.isPlaying ? "󰏤" : "󰐊", act: "toggle" },
                                            { icon: "󰒭", act: "next" }
                                        ]
                                        delegate: Rectangle {
                                            required property var modelData
                                            Layout.fillWidth: true
                                            implicitHeight: 28
                                            radius: root.isGotham ? 0 : 8
                                            color: mBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                            border.width: 1
                                            border.color: modelData.act === "toggle" ? Theme.accent : Theme.borderSubtle
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.icon
                                                color: modelData.act === "toggle" ? Theme.accent : Theme.textPrimary
                                                font.family: Theme.fontMono
                                                font.pixelSize: 14
                                            }
                                            MouseArea {
                                                id: mBtnMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (modelData.act === "prev") MediaState.previous()
                                                    else if (modelData.act === "next") MediaState.next()
                                                    else MediaState.togglePlayPause()
                                                }
                                            }
                                        }
                                    }
                                }

                                // Medya Yoksa: Hızlı Enyxma Kısayolları
                                ColumnLayout {
                                    visible: !MediaState.hasMedia
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    spacing: 6

                                    Text {
                                        text: "NIGHTMARE ECLIPSE"
                                        color: Theme.accent
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: 10
                                        font.bold: true
                                        font.letterSpacing: 1.5
                                    }

                                    Text {
                                        text: I18n.t("Aktif medya yok. Hızlı araçlara buradan geçebilirsin.", "No active media. Jump to quick tools below.")
                                        color: Theme.textMuted
                                        font.family: Theme.fontFamily
                                        font.pixelSize: 10
                                        wrapMode: Text.Wrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }

                    // Alt Hızlı Eylem Şeridi
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: {
                                var _l = I18n.lang
                                return [
                                    { id: "kit",      icon: "󰇚", label: "Kit" },
                                    { id: "settings", icon: "󰒓", label: I18n.t("Ayarlar", "Settings") },
                                    { id: "cc",       icon: "󰕾", label: AudioState.muted ? I18n.t("Sessiz", "Muted") : (Math.round(AudioState.volume * 100) + "%") },
                                    { id: "theme",    icon: Theme.isGotham ? "󰖔" : "󰏘", label: Theme.isGotham ? "Gotham" : I18n.t("Dinamik", "Dynamic") },
                                    { id: "classic",  icon: "󰕮", label: I18n.t("Klasik Bar", "Classic") }
                                ]
                            }
                            delegate: Rectangle {
                                id: qPill
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: 30
                                radius: root.isGotham ? 0 : 8
                                color: qPillMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.width: 1
                                border.color: Theme.borderSubtle

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 5
                                    Text { text: qPill.modelData.icon; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 12 }
                                    Text { text: qPill.modelData.label; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                                }

                                MouseArea {
                                    id: qPillMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.expanded = false
                                        if (qPill.modelData.id === "kit") KitState.toggle()
                                        else if (qPill.modelData.id === "settings") SettingsState.toggle()
                                        else if (qPill.modelData.id === "cc") SystemState.toggleControlCenter()
                                        else if (qPill.modelData.id === "theme") Qt.callLater(() => SettingsState.setTheme(Theme.isGotham ? "dynamic" : "gotham"))
                                        else if (qPill.modelData.id === "classic") Qt.callLater(() => SettingsState.setBarStyle("classic"))
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ── Sağ Uydu: Kontrol Merkezi & Bildirim ─────────────────
            Rectangle {
                id: rightSat
                visible: !root.expanded
                anchors.right: parent.right
                anchors.verticalCenter: eclipseBody.verticalCenter
                width: rightSatRow.implicitWidth + 16
                height: root.restH
                radius: root.isGotham ? 0 : (height / 2)
                color: rightSatMa.containsMouse ? Theme.surfaceHover : Theme.bgPanel
                border.width: 1
                border.color: root.isGotham ? Theme.borderFocus : Theme.borderSubtle

                RowLayout {
                    id: rightSatRow
                    anchors.centerIn: parent
                    spacing: 8

                    Text {
                        text: AudioState.muted ? "󰝟" : "󰕾"
                        color: AudioState.muted ? Theme.textMuted : Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                    Text {
                        text: NetworkState.isConnected ? "󰖩" : "󰖪"
                        color: NetworkState.isConnected ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                    RowLayout {
                        visible: NotificationState.notifications.length > 0
                        spacing: 3
                        Text { text: "󰂚"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: 11 }
                        Text { text: String(NotificationState.notifications.length); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: true }
                    }
                }

                MouseArea {
                    id: rightSatMa
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) NotificationState.toggle()
                        else SystemState.toggleControlCenter()
                    }
                }
            }
        }
    }

    // ── Dışarı Tıklayınca Kapatma Katmanı ────────────────────────────
    PanelWindow {
        id: dismissWin
        screen: root.modelData
        visible: root.expanded && SettingsState.barStyle === "eclipse"
        color: "transparent"
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        WlrLayershell.namespace: "enyxma-eclipse-dismiss"

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onPressed: root.expanded = false
        }
    }
}
