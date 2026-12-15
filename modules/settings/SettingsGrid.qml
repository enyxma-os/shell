import QtQuick

/**
 * SettingsGrid — Tek ortalanmis temiz kart sutunu (GNOME/macOS Clamp standardi).
 *
 * Kartlar en fazla `maxColumnWidth` genisliginde ortalanarak alt alta dizilir;
 * ne 2560px ekranda suner ne de sutun boyu farkindan olu bosluk olusturur.
 */
Column {
    id: root

    property int maxColumnWidth: 760

    readonly property real availW: parent ? parent.width : 0
    readonly property int colWidth: availW > 0 ? Math.min(availW, maxColumnWidth) : maxColumnWidth

    width: colWidth
    spacing: 12
    anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
}
