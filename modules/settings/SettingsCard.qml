import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * SettingsCard — Cift temali grup karti.
 *
 * Ilgili ayarlari tek bir cerceveli blokta toplar; SettingsGrid tarafindan
 * pencere genisligine gore 1, 2 veya 3 sutuna yerlestirilir.
 */
Rectangle {
    id: root

    property string title: ""
    property string subtitle: ""
    default property alias content: bodyCol.data
    property alias headerRight: headerRightSlot.data

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    implicitHeight: innerCol.implicitHeight + 28
    height: implicitHeight
    radius: root.r
    color: Theme.surface1
    border.color: Theme.borderSubtle
    border.width: 1

    Column {
        id: innerCol
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 14
        spacing: 10

        RowLayout {
            visible: root.title.length > 0
            width: parent.width
            spacing: 8

            Column {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    width: parent.width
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
                    width: parent.width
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
            width: parent.width
            height: 1
            color: Theme.borderSubtle
        }

        Column {
            id: bodyCol
            width: parent.width
            spacing: 8
        }
    }
}
