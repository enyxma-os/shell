import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * SettingsSubTabs — Sayfa ici yatay alt sekme seridi.
 */
RowLayout {
    id: root

    property var tabs: []
    property int currentIndex: 0

    readonly property int r: StyleTokens.isSolid ? 0 : Theme.radiusSmall

    width: parent ? parent.width : 0
    spacing: 6

    Repeater {
        model: root.tabs
        delegate: Rectangle {
            id: tabBtn
            required property string modelData
            required property int index
            readonly property bool active: root.currentIndex === index

            implicitWidth: tabLbl.implicitWidth + 24
            implicitHeight: Theme.scaled(32)
            radius: root.r
            color: active ? Theme.accent : (tabMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
            border.color: active ? Theme.accent : Qt.rgba(Theme.borderSubtle.r, Theme.borderSubtle.g, Theme.borderSubtle.b, 0.5)
            border.width: 1

            Text {
                id: tabLbl
                anchors.centerIn: parent
                text: StyleTokens.isSolid ? I18n.upper(tabBtn.modelData) : tabBtn.modelData
                color: tabBtn.active ? Theme.accentOn : Theme.textSecondary
                font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                font.bold: true
                font.letterSpacing: StyleTokens.isSolid ? 0.6 : 0
            }

            MouseArea {
                id: tabMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.currentIndex = tabBtn.index
            }
        }
    }

    Item { Layout.fillWidth: true }
}
