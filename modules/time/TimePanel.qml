import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * TimePanel — Tek Dosyalı Zaman, Takvim ve Meteoroloji Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-time-panel"
    isOpen: TimeState.isPanelOpen
    onCloseRequested: TimeState.isPanelOpen = false

    contentComponent: Component {
        Item {
            id: timeRoot
            anchors.fill: parent

            readonly property string utcLabel: {
                var offMin = -TimeState.now.getTimezoneOffset()
                var sign = offMin >= 0 ? "+" : "-"
                var absMin = Math.abs(offMin)
                var h = Math.floor(absMin / 60)
                var m = absMin % 60
                return "UTC" + sign + h + (m > 0 ? (":" + (m < 10 ? "0" : "") + m) : "")
            }

            EnyxmaPopupCard {
                isOpen: TimeState.isPanelOpen
                anchorSide: "center"
                cardWidth: 740
                contentHeight: deckCol.implicitHeight

                ColumnLayout {
                    id: deckCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: 10

                    EnyxmaPanelHeader {
                        icon: "󰃭"
                        title: I18n.t("Takvim ve Meteoroloji", "Calendar & Weather")
                        subtitle: I18n.t("Hafta ", "Week ") + TimeState.weekNumber + I18n.t(" · Gün ", " · Day ") + TimeState.dayOfYear
                        onCloseClicked: TimeState.isPanelOpen = false
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        // SOL SÜTUN: TAKVİM MATRİSİ
                        Rectangle {
                            id: calendarBox
                            Layout.preferredWidth: 332
                            Layout.fillHeight: true
                            radius: Theme.radiusCard
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            property int viewYear: TimeState.year
                            property int viewMonth: TimeState.now.getMonth()
                            property int selectedDay: TimeState.dayNumber

                            readonly property var monthNames: I18n.isEn ? [
                                "January", "February", "March", "April", "May", "June",
                                "July", "August", "September", "October", "November", "December"
                            ] : [
                                "Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran",
                                "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"
                            ]

                            function prevMonth() {
                                if (viewMonth === 0) { viewMonth = 11; viewYear-- }
                                else viewMonth--
                            }

                            function nextMonth() {
                                if (viewMonth === 11) { viewMonth = 0; viewYear++ }
                                else viewMonth++
                            }

                            function resetToToday() {
                                const today = new Date()
                                viewYear = today.getFullYear()
                                viewMonth = today.getMonth()
                                selectedDay = today.getDate()
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 8

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Rectangle {
                                        width: 24; height: 24
                                        radius: Theme.radiusSmall
                                        color: prevMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                                        border.color: prevMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        Text { anchors.centerIn: parent; text: "‹"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14); font.bold: true }
                                        MouseArea { id: prevMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: calendarBox.prevMonth() }
                                    }

                                    Text {
                                        text: {
                                            var m = calendarBox.monthNames[calendarBox.viewMonth] + " " + calendarBox.viewYear
                                            return Theme.uppercaseLabels ? I18n.upper(m) : m
                                        }
                                        color: Theme.textPrimary
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: true
                                        font.letterSpacing: StyleTokens.isSolid ? 1 : 0.2
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignHCenter
                                    }

                                    Rectangle {
                                        width: 24; height: 24
                                        radius: Theme.radiusSmall
                                        color: nextMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                                        border.color: nextMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        Text { anchors.centerIn: parent; text: "›"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(14); font.bold: true }
                                        MouseArea { id: nextMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: calendarBox.nextMonth() }
                                    }

                                    Rectangle {
                                        implicitWidth: todayTxt.implicitWidth + 14
                                        height: 24
                                        radius: Theme.radiusSmall
                                        color: todayMa.containsMouse ? Theme.accent : Theme.bgDark
                                        border.color: Theme.accent
                                        border.width: Theme.borderWidth

                                        Text {
                                            id: todayTxt
                                            anchors.centerIn: parent
                                            text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Bugün", "Today")) : I18n.t("Bugün", "Today")
                                            color: todayMa.containsMouse ? Theme.accentOn : Theme.accent
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                        }
                                        MouseArea { id: todayMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: calendarBox.resetToToday() }
                                    }
                                }

                                Row {
                                    Layout.fillWidth: true
                                    spacing: 0

                                    Repeater {
                                        model: I18n.isEn ? ["MO", "TU", "WE", "TH", "FR", "SA", "SU"] : ["PT", "SA", "ÇA", "PE", "CU", "CT", "PZ"]

                                        Item {
                                            width: (332 - 20) / 7
                                            height: Theme.scaled(20)

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData
                                                color: (index >= 5) ? Theme.accent : Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }
                                    }
                                }

                                Grid {
                                    id: calendarGrid
                                    columns: 7
                                    rows: 6
                                    spacing: 2
                                    Layout.alignment: Qt.AlignHCenter

                                    readonly property int firstDayOfWeek: {
                                        const d = new Date(calendarBox.viewYear, calendarBox.viewMonth, 1).getDay()
                                        return (d + 6) % 7
                                    }
                                    readonly property int daysInMonth: new Date(calendarBox.viewYear, calendarBox.viewMonth + 1, 0).getDate()
                                    readonly property int daysInPrevMonth: new Date(calendarBox.viewYear, calendarBox.viewMonth, 0).getDate()

                                    Repeater {
                                        model: 42

                                        Rectangle {
                                            id: dayCell
                                            required property int index
                                            width: Math.floor((332 - 20 - 12) / 7)
                                            height: 26
                                            radius: Theme.radiusSmall

                                            readonly property int cellDay: {
                                                const first = calendarGrid.firstDayOfWeek
                                                if (index < first) return calendarGrid.daysInPrevMonth - first + index + 1
                                                else if (index < first + calendarGrid.daysInMonth) return index - first + 1
                                                else return index - (first + calendarGrid.daysInMonth) + 1
                                            }

                                            readonly property bool isOtherMonth: (index < calendarGrid.firstDayOfWeek || index >= calendarGrid.firstDayOfWeek + calendarGrid.daysInMonth)
                                            readonly property bool isToday: (!isOtherMonth &&
                                                calendarBox.viewYear === TimeState.year &&
                                                calendarBox.viewMonth === TimeState.now.getMonth() &&
                                                cellDay === TimeState.dayNumber)
                                            readonly property bool isSelected: (!isOtherMonth && cellDay === calendarBox.selectedDay)

                                            color: isToday ? Theme.accent : (isSelected ? Theme.surfaceActive : (cellMa.containsMouse ? Theme.surfaceHover : Theme.bgDark))
                                            border.color: isSelected && !isToday ? Theme.accent : Theme.borderSubtle
                                            border.width: isSelected && !isToday ? 1 : 0

                                            Rectangle {
                                                visible: Theme.hasLeftAccentBar && dayCell.isSelected && !dayCell.isToday
                                                anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                                                width: 2
                                                color: Theme.accent
                                            }

                                            Text {
                                                anchors.centerIn: parent
                                                text: String(dayCell.cellDay)
                                                color: dayCell.isToday ? Theme.accentOn : (dayCell.isOtherMonth ? Theme.textMuted : Theme.textPrimary)
                                                opacity: dayCell.isOtherMonth ? 0.35 : 1.0
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: dayCell.isToday || dayCell.isSelected
                                            }

                                            MouseArea {
                                                id: cellMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    if (dayCell.isOtherMonth) {
                                                        if (dayCell.index < calendarGrid.firstDayOfWeek) calendarBox.prevMonth()
                                                        else calendarBox.nextMonth()
                                                    } else {
                                                        calendarBox.selectedDay = dayCell.cellDay
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 46
                                    radius: Theme.radiusSmall
                                    color: Theme.bgDark
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 6
                                        spacing: 2

                                        RowLayout {
                                            Layout.fillWidth: true

                                            Text {
                                                text: I18n.isEn
                                                    ? ("󰃭  " + calendarBox.monthNames[calendarBox.viewMonth] + " " + calendarBox.selectedDay + ", " + calendarBox.viewYear)
                                                    : ("󰃭  " + calendarBox.selectedDay + " " + calendarBox.monthNames[calendarBox.viewMonth] + " " + calendarBox.viewYear)
                                                color: Theme.textPrimary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: timeRoot.utcLabel
                                                color: Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }

                                        RowLayout {
                                            Layout.fillWidth: true

                                            Text {
                                                text: I18n.t("Hafta ", "Week ") + TimeState.weekNumber
                                                color: Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }

                                            Item { Layout.fillWidth: true }

                                            Text {
                                                text: I18n.isEn ? ("Day " + TimeState.dayOfYear + " of year") : ("Yılın " + TimeState.dayOfYear + ". günü")
                                                color: Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // SAĞ SÜTUN: SAAT + METEOROLOJİ
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 86
                                radius: Theme.radiusCard
                                color: Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth
                                clip: true

                                Rectangle {
                                    visible: Theme.hasLeftAccentBar
                                    anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
                                    width: 3
                                    color: Theme.accent
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    anchors.leftMargin: Theme.hasLeftAccentBar ? 16 : 12
                                    spacing: 14

                                    Row {
                                        Layout.alignment: Qt.AlignVCenter
                                        spacing: 2

                                        Text {
                                            text: TimeState.hours + ":" + TimeState.minutes
                                            color: Theme.textPrimary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontPx(36)
                                            font.bold: true
                                        }

                                        Text {
                                            anchors.baseline: parent.children[0].baseline
                                            text: ":" + TimeState.seconds
                                            color: Theme.accent
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontPx(18)
                                            font.bold: true
                                        }

                                        Text {
                                            anchors.baseline: parent.children[0].baseline
                                            text: " " + TimeState.ampm
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                            visible: !TimeState.use24h
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.alignment: Qt.AlignVCenter
                                        spacing: 2

                                        Text {
                                            text: Theme.uppercaseLabels ? I18n.upper(TimeState.dayName) : TimeState.dayName
                                            color: Theme.accent
                                            font.family: Theme.fontDisplay
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                            font.letterSpacing: StyleTokens.isSolid ? 1 : 0.2
                                        }

                                        Text {
                                            text: TimeState.formattedDate
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }

                                        Text {
                                            text: (SystemState.uptime && SystemState.uptime.length > 0)
                                                ? (I18n.t("Çalışma: ", "Uptime: ") + SystemState.uptime)
                                                : I18n.t("Sistem Aktif", "System Active")
                                            color: Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 108
                                radius: Theme.radiusCard
                                color: Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 12

                                    RowLayout {
                                        Layout.preferredWidth: 158
                                        spacing: 10

                                        Text {
                                            text: WeatherState.conditionGlyph
                                            font.pixelSize: Theme.fontPx(30)
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        ColumnLayout {
                                            Layout.alignment: Qt.AlignVCenter
                                            spacing: 2

                                            Text {
                                                text: WeatherState.displayTemp
                                                color: Theme.textPrimary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontPx(22)
                                                font.bold: true
                                            }

                                            Text {
                                                text: WeatherState.conditionText
                                                color: Theme.textSecondary
                                                font.family: Theme.fontFamily
                                                font.pixelSize: Theme.fontSizeXS
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: "󰍎 " + (Theme.uppercaseLabels ? I18n.upper(WeatherState.city) : WeatherState.city)
                                                color: Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }
                                    }

                                    Rectangle { width: 1; Layout.fillHeight: true; color: Theme.borderSubtle }

                                    GridLayout {
                                        Layout.fillWidth: true
                                        columns: 2
                                        rowSpacing: 8
                                        columnSpacing: 10

                                        RowLayout {
                                            spacing: 6
                                            Text { text: "󰖝"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
                                            ColumnLayout {
                                                spacing: 0
                                                Text { text: WeatherState.windSpeed + I18n.t(" km/s ", " km/h ") + WeatherState.windDir; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                                Text { text: I18n.t("Rüzgar", "Wind"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                            }
                                        }

                                        RowLayout {
                                            spacing: 6
                                            Text { text: "󰖌"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
                                            ColumnLayout {
                                                spacing: 0
                                                Text { text: WeatherState.humidity + "%"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                                Text { text: I18n.t("Nem", "Humidity"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                            }
                                        }

                                        RowLayout {
                                            spacing: 6
                                            Text { text: "󰖗"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
                                            ColumnLayout {
                                                spacing: 0
                                                Text { text: WeatherState.rainProb + "%"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                                Text { text: I18n.t("Yağış", "Precip"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                            }
                                        }

                                        RowLayout {
                                            spacing: 6
                                            Text { text: "󰔏"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
                                            ColumnLayout {
                                                spacing: 0
                                                Text { text: WeatherState.displayFeels; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                                Text { text: I18n.t("Hissedilen", "Feels Like"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                            }
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 96
                                radius: Theme.radiusCard
                                color: Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true

                                        Text {
                                            text: Theme.uppercaseLabels
                                                ? I18n.upper(I18n.t("Saatlik Tahmin", "Hourly Forecast"))
                                                : I18n.t("Saatlik Tahmin", "Hourly Forecast")
                                            color: Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                            Layout.fillWidth: true
                                        }

                                        Text {
                                            text: WeatherState.lastUpdated.length > 0 ? WeatherState.lastUpdated : ""
                                            color: Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Repeater {
                                            model: WeatherState.hourlyForecast.slice(0, 6)

                                            Rectangle {
                                                id: hrCard
                                                required property var modelData
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 58
                                                radius: Theme.radiusSmall
                                                color: hourlyMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                                                border.color: hourlyMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                                border.width: Theme.borderWidth

                                                ColumnLayout {
                                                    anchors.centerIn: parent
                                                    spacing: 2

                                                    Text { text: hrCard.modelData.time; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.alignment: Qt.AlignHCenter }
                                                    Text { text: hrCard.modelData.glyph; font.pixelSize: Theme.fontSizeNormal; Layout.alignment: Qt.AlignHCenter }
                                                    Text { text: WeatherState.formatTemp(hrCard.modelData.temp); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true; Layout.alignment: Qt.AlignHCenter }
                                                }

                                                MouseArea { id: hourlyMa; anchors.fill: parent; hoverEnabled: true }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
