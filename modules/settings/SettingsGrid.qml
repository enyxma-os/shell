import QtQuick

/**
 * SettingsGrid — Tek ortalanmis temiz kart sutunu.
 *
 * Kartlar en fazla `maxColumnWidth` genisliginde pencere icinde tam ortalanir;
 * hem 27 inc genis ekranda hem kucuk pencerelerde dengeli gorunur.
 */
Column {
    id: root

    property int maxColumnWidth: 960

    readonly property real availW: parent ? parent.width : 0
    readonly property int colWidth: availW > 0 ? Math.min(availW, maxColumnWidth) : maxColumnWidth

    width: colWidth
    x: Math.max(0, Math.floor((availW - width) / 2))
    spacing: 12
}
