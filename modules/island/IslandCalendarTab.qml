import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandCalendarTab — Kompakt ay takvimi, canli saat ve hizli masaustu kisayollari.
 */
RowLayout {
    id: root
    spacing: 12

    readonly property bool solid: StyleTokens.isSolid
    readonly property int r: solid ? 0 : Theme.radiusSmall

    property int viewYear: TimeState.year
    property int viewMonth: TimeState.now.getMonth()
    property int selectedDay: TimeState.dayNumber

    readonly property var monthNames: I18n.isEn
        ? ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
        : ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]

    readonly property var dayHeaders: I18n.isEn
        ? ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        : ["Pt", "Sa", "Ça", "Pe", "Cu", "Ct", "Pz"]

    readonly property var calendarCells: {
        var y = root.viewYear
        var m = root.viewMonth
        var first = new Date(y, m, 1)
        var startDow = (first.getDay() + 6) % 7 // Pazartesi = 0
        var daysInMonth = new Date(y, m + 1, 0).getDate()
        var daysInPrev = new Date(y, m, 0).getDate()
        var cells = []
        for (var i = startDow - 1; i >= 0; i--) {
            cells.push({ day: daysInPrev - i, cur: false })
        }
        for (var d = 1; d <= daysInMonth; d++) {
            cells.push({ day: d, cur: true })
        }
        while (cells.length < 42) {
            cells.push({ day: cells.length - (startDow + daysInMonth) + 1, cur: false })
        }
        return cells
    }

    function prevMonth() {
        if (viewMonth === 0) { viewMonth = 11; viewYear-- }
        else viewMonth--
    }

    function nextMonth() {
        if (viewMonth === 11) { viewMonth = 0; viewYear++ }
        else viewMonth++
    }

    function goToday() {
        var now = new Date()
        viewYear = now.getFullYear()
        viewMonth = now.getMonth()
        selectedDay = now.getDate()
    }

    // Sol: Interaktif ay takvimi matrisi
    Rectangle {
        Layout.preferredWidth: 332
        Layout.fillHeight: true
        radius: root.solid ? 0 : Theme.radiusCard
        color: Theme.surface1
        border.width: 0

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: root.monthNames[root.viewMonth] + " " + root.viewYear
                    color: Theme.textPrimary
                    font.family: root.solid ? Theme.fontMono : Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    implicitWidth: todayTxt.implicitWidth + 14; implicitHeight: Theme.scaled(24)
                    radius: root.r
                    color: tdMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.width: 0
                    Text { id: todayTxt; anchors.centerIn: parent; text: I18n.t("Bugün", "Today"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                    MouseArea { id: tdMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.goToday() }
                }

                Rectangle {
                    implicitWidth: Theme.scaled(24); implicitHeight: Theme.scaled(24); radius: root.r
                    color: pmMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.width: 0
                    Text { anchors.centerIn: parent; text: "‹"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal; font.bold: true }
                    MouseArea { id: pmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.prevMonth() }
                }

                Rectangle {
                    implicitWidth: Theme.scaled(24); implicitHeight: Theme.scaled(24); radius: root.r
                    color: nmMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.width: 0
                    Text { anchors.centerIn: parent; text: "›"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal; font.bold: true }
                    MouseArea { id: nmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.nextMonth() }
                }
            }

            // Hafta gun basliklari
            GridLayout {
                Layout.fillWidth: true
                columns: 7
                columnSpacing: 4

                Repeater {
                    model: root.dayHeaders
                    delegate: Text {
                        required property string modelData
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: modelData
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }
            }

            // 42 gunluk 6x7 matris
            GridLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                columns: 7
                rowSpacing: 2
                columnSpacing: 4

                Repeater {
                    model: root.calendarCells
                    delegate: Rectangle {
                        id: dayCell
                        required property var modelData
                        readonly property bool isToday: modelData.cur
                            && root.viewYear === TimeState.year
                            && root.viewMonth === TimeState.now.getMonth()
                            && modelData.day === TimeState.dayNumber
                        readonly property bool isSel: modelData.cur && modelData.day === root.selectedDay

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        radius: root.solid ? 0 : 6
                        color: isToday
                            ? Theme.accent
                            : (isSel ? Theme.surfaceActive : (dcMa.containsMouse && modelData.cur ? Theme.surfaceHover : "transparent"))
                        border.width: (isSel && !isToday) ? 1 : 0
                        border.color: Theme.accent

                        Text {
                            anchors.centerIn: parent
                            text: String(dayCell.modelData.day)
                            color: dayCell.isToday
                                ? Theme.accentOn
                                : (dayCell.modelData.cur ? Theme.textPrimary : Theme.textMuted)
                            opacity: dayCell.modelData.cur ? 1.0 : 0.35
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            font.bold: dayCell.isToday || dayCell.isSel
                        }

                        MouseArea {
                            id: dcMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: dayCell.modelData.cur ? Qt.PointingHandCursor : Qt.ArrowCursor
                            onClicked: {
                                if (dayCell.modelData.cur) root.selectedDay = dayCell.modelData.day
                            }
                        }
                    }
                }
            }
        }
    }

    // Sag: Buyuk canli saat, hafta/gun bilgisi ve hizli masaustu dugmeleri
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: 10

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: root.solid ? 0 : Theme.radiusCard
            color: Theme.surface1
            border.width: 0

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "󰥔  " + I18n.upper(TimeState.dayName)
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: I18n.t("Hafta ", "Week ") + TimeState.weekNumber + " · " + I18n.t("Gün ", "Day ") + TimeState.dayOfYear
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }
                }

                Item { Layout.fillHeight: true }

                RowLayout {
                    spacing: 4
                    Text {
                        text: TimeState.hours + ":" + TimeState.minutes
                        color: Theme.textPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: Theme.fontPx(38)
                        font.bold: true
                    }
                    Text {
                        text: ":" + TimeState.seconds
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontPx(18)
                        font.bold: true
                        Layout.alignment: Qt.AlignBottom
                        Layout.bottomMargin: 6
                    }
                }

                Text {
                    text: TimeState.formattedDate + " " + TimeState.year + "  ·  " + WeatherState.conditionGlyph + " " + WeatherState.displayTemp + " " + WeatherState.conditionText
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Item { Layout.fillHeight: true }
            }
        }

        // Hizli masaustu eylemleri (eski CenterQuickShelf + Galeri + Ayarlar)
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Repeater {
                model: [
                    { icon: "󰏘", label: I18n.t("Duvar Kağıdı", "Wallpaper"), action: "wp" },
                    { icon: "󰋩", label: I18n.t("Galeri", "Gallery"),         action: "gal" },
                    { icon: "󰒓", label: I18n.t("Ayarlar", "Settings"),       action: "cfg" }
                ]
                delegate: Rectangle {
                    id: qaBtn
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 38
                    radius: root.r
                    color: qaMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.width: 0

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 6
                        Text {
                            text: qaBtn.modelData.icon
                            color: qaMa.containsMouse ? Theme.accent : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.iconSm
                        }
                        Text {
                            text: qaBtn.modelData.label
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }
                    }

                    MouseArea {
                        id: qaMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            IslandState.close()
                            if (qaBtn.modelData.action === "wp") WallpaperState.togglePicker()
                            else if (qaBtn.modelData.action === "gal") MediaBrowserState.toggle("screenshots")
                            else SettingsState.open("")
                        }
                    }
                }
            }
        }
    }
}
