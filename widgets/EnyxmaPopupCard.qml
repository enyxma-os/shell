import QtQuick
import "../services"

/**
 * EnyxmaPopupCard — Tüm üst çubuk açılır panelleri için ortak kart kabuğu.
 *
 * Tek standart:
 *   - Konumlandırma: "right" | "left" | "center" | "modal"
 *   - Stil profili uyumlu yüzey, köşe yarıçapı, kenarlık ve üst vurgu şeridi
 *   - Reduce-motion uyumlu açılış animasyonu
 *   - İç tıklamaların dış kapatma katmanına sızmasını engelleyen MouseArea
 */
Rectangle {
    id: card

    property bool isOpen: true
    property string anchorSide: "right" // right | left | center | modal
    property int cardWidth: StyleTokens.panelWidthStandard
    property int contentHeight: 0
    property int maxCardHeight: 0
    property int cardPadding: Theme.spacingMedium
    property real topOffset: Theme.panelTopMargin
    property real sideMargin: Theme.panelRightMargin
    property bool showTopAccent: Theme.hasTopAccentBar

    default property alias contentData: bodyHost.data

    width: card.cardWidth
    height: {
        var base = card.contentHeight > 0
            ? (card.contentHeight + card.cardPadding * 2)
            : (bodyHost.childrenRect.height + card.cardPadding * 2)
        if (base <= card.cardPadding * 2) base = 200
        return card.maxCardHeight > 0 ? Math.min(base, card.maxCardHeight) : base
    }

    anchors.top: (card.anchorSide !== "modal" && parent) ? parent.top : undefined
    anchors.topMargin: card.isOpen ? card.topOffset : (card.topOffset - 16)
    anchors.right: (card.anchorSide === "right" && parent) ? parent.right : undefined
    anchors.rightMargin: card.anchorSide === "right" ? card.sideMargin : 0
    anchors.left: (card.anchorSide === "left" && parent) ? parent.left : undefined
    anchors.leftMargin: card.anchorSide === "left" ? card.sideMargin : 0
    anchors.horizontalCenter: (card.anchorSide === "center" && parent) ? parent.horizontalCenter : undefined
    anchors.centerIn: (card.anchorSide === "modal" && parent) ? parent : undefined

    color: Theme.bgPanel
    radius: Theme.radiusPanel
    border.color: Theme.panelBorder
    border.width: Theme.borderWidth
    clip: true

    Behavior on anchors.topMargin {
        enabled: !Theme.reduceMotion && card.anchorSide !== "modal"
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutQuint
        }
    }

    // Dış kapatma katmanına tıklama sızmasını engelle
    MouseArea {
        anchors.fill: parent
        z: -1
    }

    // Keskin profilde 2 px üst vurgu şeridi
    Rectangle {
        visible: card.showTopAccent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 2
        color: Theme.accent
        z: 10
    }

    Item {
        id: bodyHost
        anchors.fill: parent
        anchors.margins: card.cardPadding
    }
}
