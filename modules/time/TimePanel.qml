import QtQuick
import "../../services"
import "../../widgets"

/**
 * TimePanel — Zaman, Takvim ve Meteoroloji Paneli Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-time-panel"
    isOpen: TimeState.isPanelOpen
    onCloseRequested: TimeState.isPanelOpen = false

    dynamicComponent: Component {
        DynamicTimePanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamTimePanel {
            anchors.fill: parent
        }
    }
}
