import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * SettingsSwitchRow — Cizgisiz, hafif ve cift temali ayar anahtari satiri.
 */
Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool checked: false
    property bool accentBorder: false
    property bool showDivider: true

    signal toggled()

    width: parent ? parent.width : 0
    height: subtitle.length > 0 ? 50 : 42
    radius: Theme.isGotham ? 0 : Theme.radiusSmall
    color: rowMa.containsMouse ? Theme.surfaceHover : "transparent"

    Rectangle {
        visible: root.showDivider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.borderSubtle
        opacity: 0.18
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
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
                text: root.title
                color: (root.accentBorder && root.checked) ? Theme.accent : Theme.textPrimary
                font.family: Theme.fontFamily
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
