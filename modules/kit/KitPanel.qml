import QtQuick
import "../../services"
import "../../widgets"

/**
 * KitPanel — Enyxma Kit (SUPER + K) tembel yuklemeli overlay yonlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-kit"
    isOpen: KitState.isOpen
    scrimOpacity: 0.56
    onCloseRequested: KitState.close()

    dynamicComponent: Component {
        KitContent {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        KitContent {
            anchors.fill: parent
        }
    }
}
