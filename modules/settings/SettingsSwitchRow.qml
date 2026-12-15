import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * SettingsSwitchRow — Cift temali standart ayar anahtari satiri.
 */
Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false
    property bool accentBorder: false

    signal toggled()

    width: parent ? parent.width : 0
    height: subtitle.length > 0 ? 50 : 42
    radius: Theme.isGotham ? 0 : Theme.radiusSmall
    color: rowMa.containsMouse ? Theme.surfaceHover : Theme.surface2
    border.color: (accentBorder && checked) ? Theme.accent : Theme.borderSubtle
    border.width: 1

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Text {
            visible: root.icon.length > 0
            text: root.icon
            color: root.checked ? Theme.accent : Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: 15
        }

        Column {
            Layout.fillWidth: true
            spacing: 2

            Text {
                width: parent.width
                text: Theme.isGotham ? root.title.toUpperCase() : root.title
                color: Theme.textPrimary
                font.family: Theme.isGotham ? Theme.fontMono : Theme.fontFamily
                font.pixelSize: 12
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                visible: root.subtitle.length > 0
                width: parent.width
                text: root.subtitle
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }

        EnyxmaSwitch {
            gotham: Theme.isGotham
            checked: root.checked
        }
    }

    MouseArea {
        id: rowMa
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
