import QtQuick
import QtQuick.Layouts
import "../services"

/**
 * EnyxmaPanelHeader — Tüm açılır paneller için standart üst başlık çubuğu.
 */
ColumnLayout {
    id: hdr

    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool showClose: true
    property bool showDivider: true
    default property alias actions: actionsRow.data

    signal closeClicked()

    Layout.fillWidth: true
    spacing: 8

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Text {
            visible: hdr.icon.length > 0
            text: hdr.icon
            color: Theme.accent
            font.family: Theme.fontMono
            font.pixelSize: Theme.iconSm
            verticalAlignment: Text.AlignVCenter
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1

            Text {
                Layout.fillWidth: true
                text: Theme.uppercaseLabels ? I18n.upper(hdr.title) : hdr.title
                color: Theme.textPrimary
                font.family: Theme.fontDisplay
                font.pixelSize: StyleTokens.isSolid ? Theme.fontSizeNormal : Theme.fontSizeLarge
                font.bold: true
                font.letterSpacing: StyleTokens.isSolid ? 1.0 : 0.2
                elide: Text.ElideRight
            }

            Text {
                visible: hdr.subtitle.length > 0
                Layout.fillWidth: true
                text: hdr.subtitle
                color: Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                elide: Text.ElideRight
            }
        }

        RowLayout {
            id: actionsRow
            spacing: 6
        }

        Rectangle {
            visible: hdr.showClose
            implicitWidth: Theme.scaled(28)
            implicitHeight: Theme.scaled(28)
            radius: Theme.radiusSmall
            color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface2
            border.color: closeMa.containsMouse ? Theme.accent : Theme.borderSubtle
            border.width: Theme.borderWidth

            Text {
                anchors.centerIn: parent
                text: Theme.closeGlyph
                color: closeMa.containsMouse ? Theme.textPrimary : Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
            }

            MouseArea {
                id: closeMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: hdr.closeClicked()
            }
        }
    }

    Rectangle {
        visible: hdr.showDivider
        Layout.fillWidth: true
        height: 1
        color: Theme.borderSubtle
        opacity: StyleTokens.isSolid ? 0.8 : 0.45
    }
}
