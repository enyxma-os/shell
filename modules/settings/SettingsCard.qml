import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * SettingsCard — Cift temali grup karti.
 *
 * Ilgili ayarlari tek bir cerceveli blokta toplar; SettingsGrid icinde
 * pencere genisligine gore 1, 2 veya 3 sutuna temizce yerlesir.
 */
Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    default property alias content: bodyCol.data
    property alias headerRight: headerRightSlot.data

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    width: (parent && parent.colWidth > 0) ? parent.colWidth : 480
    implicitWidth: width
    implicitHeight: innerCol.implicitHeight + 28
    height: implicitHeight
    radius: root.r
    color: Theme.surface1
    border.color: Theme.borderSubtle
    border.width: 1

    ColumnLayout {
        id: innerCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 14
        spacing: 10

        RowLayout {
            visible: root.title.length > 0
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: Theme.isGotham ? root.title.toUpperCase() : root.title
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: Theme.isGotham ? 0.8 : 0.2
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.subtitle.length > 0
                    Layout.fillWidth: true
                    text: root.subtitle
                    color: Theme.textSecondary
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

        Rectangle {
            visible: root.title.length > 0
            Layout.fillWidth: true
            implicitHeight: 1
            color: Theme.borderSubtle
        }

        Column {
            id: bodyCol
            Layout.fillWidth: true
            spacing: 8
        }
    }
}
