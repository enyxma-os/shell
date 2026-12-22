import QtQuick
import "../services"

/**
 * EnyxmaSlider — Stil profiline uyumlu ortak yatay kaydırıcı.
 * AudioPanel, ControlCenter ve diğer panellerdeki çift slider kodunu tekleştirir.
 */
Item {
    id: sl

    property real value: 0.0
    property real maxValue: 1.0
    property color accentColor: Theme.accent
    property int trackHeight: StyleTokens.isSolid ? 6 : 6
    property bool interactive: true

    signal moved(real newValue)

    implicitWidth: 160
    implicitHeight: 20

    readonly property real normVal: Math.max(0.0, Math.min(1.0, sl.maxValue > 0 ? (sl.value / sl.maxValue) : 0.0))

    Rectangle {
        id: track
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: sl.trackHeight
        radius: StyleTokens.isSolid ? 0 : (height / 2)
        color: Theme.surface2
        border.color: StyleTokens.isSolid ? Theme.borderSubtle : "transparent"
        border.width: StyleTokens.isSolid ? 1 : 0

        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.max(0, Math.min(parent.width, parent.width * sl.normVal))
            radius: parent.radius
            color: sl.accentColor
        }
    }

    Rectangle {
        id: thumb
        width: Theme.sliderThumbWidth
        height: Theme.sliderThumbHeight
        radius: Theme.sliderThumbRadius
        anchors.verticalCenter: track.verticalCenter
        x: Math.max(0, Math.min(track.width - width, track.width * sl.normVal - width / 2))
        color: dragMa.containsMouse || dragMa.pressed ? Theme.textPrimary : sl.accentColor
        border.color: Theme.bgDark
        border.width: 1
    }

    MouseArea {
        id: dragMa
        anchors.fill: parent
        enabled: sl.interactive
        hoverEnabled: true
        cursorShape: sl.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

        function emitAt(mouseX) {
            if (track.width <= 0) return
            var ratio = Math.max(0.0, Math.min(1.0, mouseX / track.width))
            sl.moved(ratio * sl.maxValue)
        }

        onPressed: (mouse) => emitAt(mouse.x)
        onPositionChanged: (mouse) => { if (pressed) emitAt(mouse.x) }
    }
}
