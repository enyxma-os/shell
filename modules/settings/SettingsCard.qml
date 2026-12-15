import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * SettingsCard — Tek dis cerceveli, ic cizgi kalabaligindan arindirilmis grup karti.
 */
Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    default property alias content: bodyCol.data
    property alias headerRight: headerRightSlot.data

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    width: (parent && parent.colWidth > 0) ? parent.colWidth : 760
    implicitWidth: width
    implicitHeight: innerCol.implicitHeight + 28
    height: implicitHeight
    radius: root.r
    color: Theme.surface1
    border.color: Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.38)
    border.width: 1

    ColumnLayout {
        id: innerCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 14
        spacing: 8

        RowLayout {
            visible: root.title.length > 0
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: Theme.isGotham ? root.title.toLocaleUpperCase("tr-TR") : root.title
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: Theme.isGotham ? 1.0 : 0.3
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.subtitle.length > 0
                    Layout.fillWidth: true
                    text: root.subtitle
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            Row {
                id: headerRightSlot
                spacing: 6
                Layout.alignment: Qt.AlignVCenter
            }
        }

        Column {
            id: bodyCol
            Layout.fillWidth: true
            spacing: 4
        }
    }
}
