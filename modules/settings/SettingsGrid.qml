import QtQuick

/**
 * SettingsGrid — Pencere genisligine gore 1, 2 veya 3 dengeli sutunlu kart izgarasi.
 *
 * Hicbir kart `maxCardWidth` degerini asmaz; genis ekranlarda satirlari sundurmek
 * yerine kartlari en kisa sutuna yerlestirerek dengeli ve dolu bir gorunum olusturur.
 */
Item {
    id: root

    property int minColumnWidth: 420
    property int maxCardWidth: 680
    property int maxColumns: 3
    property int columnSpacing: 14
    property int rowSpacing: 14

    default property alias cards: stage.data

    implicitHeight: layoutHeight
    height: layoutHeight
    property real layoutHeight: 0

    Item {
        id: stage
        anchors.fill: parent

        onChildrenChanged: relayoutTimer.restart()
    }

    onWidthChanged: relayout()

    Timer {
        id: relayoutTimer
        interval: 0
        repeat: false
        onTriggered: root.relayout()
    }

    function relayout() {
        if (root.width <= 0) return

        var items = []
        for (var i = 0; i < stage.children.length; i++) {
            var c = stage.children[i]
            if (c && c.visible) items.push(c)
        }
        if (items.length === 0) {
            root.layoutHeight = 0
            return
        }

        var capacity = Math.max(1, Math.min(root.maxColumns, Math.floor((root.width + root.columnSpacing) / (root.minColumnWidth + root.columnSpacing))))
        var cols = Math.max(1, Math.min(capacity, items.length))
        var rawColW = Math.floor((root.width - (cols - 1) * root.columnSpacing) / cols)
        var colW = Math.max(280, Math.min(root.maxCardWidth, rawColW))
        var totalW = cols * colW + (cols - 1) * root.columnSpacing
        var startX = Math.max(0, Math.floor((root.width - totalW) / 2))

        var heights = []
        for (var k = 0; k < cols; k++) heights.push(0)

        for (var j = 0; j < items.length; j++) {
            var item = items[j]
            item.width = colW

            // En kisa sutunu bul
            var bestCol = 0
            for (var m = 1; m < cols; m++) {
                if (heights[m] < heights[bestCol]) bestCol = m
            }

            item.x = startX + bestCol * (colW + root.columnSpacing)
            item.y = heights[bestCol]

            var h = item.implicitHeight > 0 ? item.implicitHeight : item.height
            heights[bestCol] = heights[bestCol] + h + root.rowSpacing

            if (!item._gridHooked) {
                item._gridHooked = true
                item.implicitHeightChanged.connect(function() { relayoutTimer.restart() })
                item.visibleChanged.connect(function() { relayoutTimer.restart() })
            }
        }

        var maxH = 0
        for (var n = 0; n < cols; n++) {
            if (heights[n] > maxH) maxH = heights[n]
        }
        root.layoutHeight = Math.max(0, maxH - root.rowSpacing)
    }

    Component.onCompleted: relayoutTimer.restart()
}
