import QtQuick
import "../services"

/**
 * EnyxmaSlider — Çift temalı (Gotham 2.0 / Dynamic) ortak kaydırıcı bileşeni.
 */
Item {
    id: root

    property real value: 0.0
    property real from: 0.0
    property real to: 1.0
    property bool gotham: Theme.isGotham
    property color fillColor: Theme.accent
    property bool interactive: true

    signal moved(real newValue)

    readonly property real normalized: {
        var span = root.to - root.from
        if (span <= 0) return 0.0
        return Math.max(0.0, Math.min(1.0, (root.value - root.from) / span))
    }

    implicitWidth: 180
    implicitHeight: 20

    function updateFromX(mouseX) {
        if (!root.interactive || width <= 0) return
        var frac = Math.max(0.0, Math.min(1.0, mouseX / width))
        var next = root.from + frac * (root.to - root.from)
        root.moved(next)
    }

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: root.gotham ? 4 : 6
        radius: root.gotham ? 0 : 3
        color: Theme.surface2
        border.color: Theme.borderSubtle
        border.width: root.gotham ? 1 : 0

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: parent.width * root.normalized
            radius: parent.radius
            color: root.fillColor

            Behavior on width {
                enabled: !dragArea.pressed && !Theme.reduceMotion
                NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
            }
        }
    }

    Rectangle {
        id: thumb
        width: root.gotham ? 10 : (dragArea.containsMouse || dragArea.pressed ? 14 : 12)
        height: root.gotham ? 14 : width
        radius: root.gotham ? 0 : width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(root.width - width, root.width * root.normalized - width / 2))
        color: Theme.textPrimary
        border.color: root.fillColor
        border.width: 2

        Behavior on width {
            enabled: !Theme.reduceMotion
            NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutQuint }
        }
    }

    MouseArea {
        id: dragArea
        anchors.fill: parent
        hoverEnabled: true
        enabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onPressed: (mouse) => root.updateFromX(mouse.x)
        onPositionChanged: (mouse) => {
            if (pressed) root.updateFromX(mouse.x)
        }
    }
}
