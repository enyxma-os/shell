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

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    width: (parent && parent.colWidth > 0) ? parent.colWidth : 760
    implicitWidth: width
    implicitHeight: innerCol.implicitHeight + 28
    height: implicitHeight
    radius: root.r
    color: Theme.surface1
    border.width: 0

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
                    text: StyleTokens.isSolid ? I18n.upper(root.title) : root.title
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    font.letterSpacing: StyleTokens.isSolid ? 1.0 : 0.3
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.subtitle.length > 0
                    Layout.fillWidth: true
                    text: root.subtitle
                    color: Theme.textMuted
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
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
