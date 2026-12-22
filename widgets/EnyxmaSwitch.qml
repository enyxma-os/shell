import QtQuick
import "../services"

Rectangle {
    id: root

    property bool checked: false
    readonly property bool solid: StyleTokens.isSolid

    implicitWidth: 42
    implicitHeight: solid ? 20 : 22
    radius: solid ? 0 : 11
    color: checked ? Theme.accent : Theme.surface2
    border.color: checked ? Theme.accent : Theme.borderSubtle
    border.width: 1

    Behavior on color {
        enabled: !Theme.reduceMotion
        ColorAnimation { duration: Theme.animFast }
    }

    Rectangle {
        width: root.solid ? 14 : 16
        height: root.solid ? 14 : 16
        radius: root.solid ? 0 : 8
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? Theme.accentOn : Theme.textSecondary

        Behavior on x {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic }
        }
    }
}
