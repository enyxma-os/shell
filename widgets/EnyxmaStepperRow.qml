import QtQuick
import QtQuick.Layouts
import "../services"

Rectangle {
    id: stp

    property string title: ""
    property string subtitle: ""
    property string valueText: ""
    readonly property bool solid: StyleTokens.isSolid
    property bool flat: false
    property bool showDivider: true

    signal decrement()
    signal increment()

    width: parent ? parent.width : 0
    height: Theme.scaled(54)
    radius: flat ? 0 : (solid ? 0 : Theme.radiusButton)
    color: flat ? "transparent" : Theme.surface1
    border.color: Theme.borderSubtle
    border.width: flat ? 0 : 1

    Rectangle {
        visible: stp.flat && stp.showDivider
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.borderSubtle
        opacity: 0.18
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: stp.flat ? 6 : 14
        anchors.rightMargin: stp.flat ? 6 : 14
        spacing: 10

        Column {
            Layout.fillWidth: true
            spacing: 2

            Text {
                width: parent.width
                text: stp.title
                color: Theme.textPrimary
                font.family: stp.solid ? Theme.fontMono : Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                elide: Text.ElideRight
            }

            Text {
                width: parent.width
                text: stp.subtitle
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeXS
                elide: Text.ElideRight
            }
        }

        Rectangle {
            implicitWidth: Theme.scaled(30)
            implicitHeight: Theme.scaled(28)
            radius: stp.solid ? 0 : Theme.radiusSmall
            color: decMa.containsMouse ? Theme.surfaceHover : Theme.surface2
            border.color: decMa.containsMouse ? Theme.accent : Theme.borderSubtle
            border.width: 1

            Text { anchors.centerIn: parent; text: "−"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
            MouseArea { id: decMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: stp.decrement() }
        }

        Text {
            text: stp.valueText
            color: Theme.accent
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
            Layout.preferredWidth: Theme.scaled(62)
        }

        Rectangle {
            implicitWidth: Theme.scaled(30)
            implicitHeight: Theme.scaled(28)
            radius: stp.solid ? 0 : Theme.radiusSmall
            color: incMa.containsMouse ? Theme.surfaceHover : Theme.surface2
            border.color: incMa.containsMouse ? Theme.accent : Theme.borderSubtle
            border.width: 1

            Text { anchors.centerIn: parent; text: "+"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
            MouseArea { id: incMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: stp.increment() }
        }
    }
}

