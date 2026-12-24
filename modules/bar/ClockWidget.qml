import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * ClockWidget — Tek Dosyalı Üst Çubuk Saat, Tarih ve Hava Durumu Hücresi.
 */
Rectangle {
    id: root

    readonly property bool isActive: TimeState.isPanelOpen
    readonly property bool hovered: clockMouse.containsMouse

    implicitHeight: StyleTokens.clockStacked ? (Theme.barHeight - 1) : Theme.scaled(26)
    implicitWidth: StyleTokens.clockStacked ? (stackedCol.implicitWidth + 18) : (inlineRow.implicitWidth + 20)
    radius: StyleTokens.clockStacked ? 0 : Theme.radiusButton

    color: isActive
        ? Theme.surfaceActive
        : (clockMouse.containsMouse
            ? Theme.surfaceHover
            : (StyleTokens.clockStacked ? "transparent" : Theme.surface1))
    border.color: StyleTokens.clockStacked ? "transparent" : (isActive ? Theme.accent : Theme.borderSubtle)
    border.width: StyleTokens.clockStacked ? 0 : Theme.borderWidth

    // Solid: ince yan ayırıcılar ve alt aktif çizgi
    Rectangle {
        visible: StyleTokens.clockStacked
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom }
        width: 1
        color: Theme.borderSubtle
    }

    Rectangle {
        visible: StyleTokens.clockStacked
        anchors { right: parent.right; top: parent.top; bottom: parent.bottom }
        width: 1
        color: Theme.borderSubtle
    }

    Rectangle {
        visible: StyleTokens.clockStacked && root.isActive
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 2
        color: Theme.accent
    }

    // Solid: 2 satırlı kompakt hücre
    ColumnLayout {
        id: stackedCol
        visible: StyleTokens.clockStacked
        anchors.centerIn: parent
        spacing: 0

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 3

            Text {
                text: TimeState.hours + ":" + TimeState.minutes
                color: root.isActive ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontDisplay
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                visible: TimeState.showSeconds
                text: ":" + TimeState.seconds
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                Layout.alignment: Qt.AlignVCenter
            }

            Text { text: "·"; color: Theme.borderSubtle; font.pixelSize: Theme.fontSizeXS; Layout.alignment: Qt.AlignVCenter }

            Text {
                text: WeatherState.displayTemp
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                Layout.alignment: Qt.AlignVCenter
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 3

            Text {
                text: I18n.upper(TimeState.formattedDate)
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: "· " + I18n.upper(TimeState.dayName)
                color: root.isActive ? Theme.accent : Theme.textMuted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    // Glass: tek satırlı kapsül
    RowLayout {
        id: inlineRow
        visible: !StyleTokens.clockStacked
        anchors.centerIn: parent
        spacing: 5

        Text {
            text: WeatherState.conditionGlyph
            font.pixelSize: Theme.fontSizeSmall
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: TimeState.formattedTime
            color: root.isActive ? Theme.accent : Theme.textPrimary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
            Layout.alignment: Qt.AlignVCenter
        }

        Text { text: "•"; color: Theme.textMuted; font.pixelSize: Theme.fontSizeXS; Layout.alignment: Qt.AlignVCenter }

        Text {
            text: TimeState.formattedDate + " · " + TimeState.dayName
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: WeatherState.displayTemp
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXS
            Layout.alignment: Qt.AlignVCenter
        }
    }

    MouseArea {
        id: clockMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton
        onClicked: TimeState.togglePanel()
    }
}
