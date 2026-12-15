import QtQuick

/**
 * SettingsGrid — Native QtQuick Grid tabanli 1/2/3 sutunlu kart izgarasi.
 *
 * Her SettingsCard genisligini dogrudan `parent.colWidth` uzerinden alir;
 * pencere genisligine gore kesin 1, 2 veya 3 dengeli sutun olusturur.
 */
Grid {
    id: root

    property int maxColumns: 3
    property int cardMaxWidth: 560

    readonly property real availW: parent ? parent.width : 0
    readonly property int cardCount: {
        var n = 0
        for (var i = 0; i < children.length; i++) {
            if (children[i] && children[i].visible) n++
        }
        return Math.max(1, n)
    }
    readonly property int capacity: availW >= 1320 ? Math.min(maxColumns, 3) : (availW >= 840 ? Math.min(maxColumns, 2) : 1)

    columns: Math.max(1, Math.min(capacity, cardCount))
    columnSpacing: 14
    rowSpacing: 14

    readonly property int colWidth: {
        if (availW <= 0) return 480
        var raw = Math.floor((availW - (columns - 1) * columnSpacing) / columns)
        return Math.max(280, Math.min(cardMaxWidth, raw))
    }

    width: Math.min(availW, columns * colWidth + (columns - 1) * columnSpacing)
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
}
