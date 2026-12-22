import Quickshell
import Quickshell.Wayland
import QtQuick
import "../services"

/**
 * EnyxmaOverlayWindow — Ortak tembel yüklemeli overlay pencere bileşeni.
 *
 * Tüm açılır panellerin ortak davranışını tek noktada toplar:
 *   - Dışarıya tıklama ve Esc ile kapatma
 *   - Klavye odağı yönetimi (OnDemand / Exclusive)
 *   - Tek `contentComponent` veya geçiş dönemi ikili bileşen desteği
 *   - Kapalıyken iç panel ağacını bellekten düşüren tembel Loader
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    property string panelNamespace: "enyxma-overlay"
    property bool isOpen: false
    property bool keepLoaded: false
    property bool exclusiveFocus: false
    property real scrimOpacity: 0.0
    property Component contentComponent: null
    property Component dynamicComponent: null
    property Component gothamComponent: null
    readonly property alias panelItem: panelLoader.item

    signal closeRequested()

    WlrLayershell.namespace: root.panelNamespace
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (root.isOpen && root.visible)
        ? (root.exclusiveFocus ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand)
        : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: root.isOpen || contentHost.opacity > 0.0

    function grabPanelFocus() {
        if (!root.isOpen) return
        contentHost.forceActiveFocus()
        if (panelLoader.item) panelLoader.item.forceActiveFocus()
    }

    onIsOpenChanged: {
        if (root.isOpen) {
            grabPanelFocus()
            Qt.callLater(root.grabPanelFocus)
        }
    }

    FocusScope {
        id: contentHost
        anchors.fill: parent
        focus: root.isOpen
        opacity: root.isOpen ? 1.0 : 0.0

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        Keys.onEscapePressed: (event) => {
            root.closeRequested()
            event.accepted = true
        }

        Rectangle {
            anchors.fill: parent
            visible: root.scrimOpacity > 0.0
            color: Theme.scrim
            opacity: root.scrimOpacity
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.closeRequested()
        }

        Loader {
            id: panelLoader
            anchors.fill: parent
            focus: root.isOpen
            active: root.keepLoaded || root.isOpen || contentHost.opacity > 0.0
            sourceComponent: root.contentComponent
                ? root.contentComponent
                : (StyleTokens.isSharp ? root.gothamComponent : root.dynamicComponent)

            onLoaded: {
                if (root.isOpen) {
                    root.grabPanelFocus()
                    Qt.callLater(root.grabPanelFocus)
                }
            }
        }
    }
}
