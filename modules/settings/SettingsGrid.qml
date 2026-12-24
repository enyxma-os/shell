import QtQuick

/**
 * SettingsGrid — Tam genislikli temiz kart sutunu.
 *
 * Ust baslik cubuguyla birebir ayni sol ve sag hizada akar.
 */
Column {
    id: root

    readonly property real availW: {
        if (!parent) return 0
        if (parent.width > 0) return parent.width
        if (parent.parent && parent.parent.width > 0) return parent.parent.width
        return 0
    }
    readonly property int colWidth: availW > 0 ? Math.floor(availW) : 760

    width: colWidth
    x: 0
    spacing: 12
}
