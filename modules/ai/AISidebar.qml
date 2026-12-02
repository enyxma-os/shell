import QtQuick
import "../../services"
import "../../widgets"

/**
 * AISidebar — Enyxma AI ve ORACLE Kenar Çubuğu Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-ai"
    isOpen: AIState.isOpen
    onCloseRequested: AIState.close()

    dynamicComponent: Component {
        DynamicAISidebar {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamAISidebar {
            anchors.fill: parent
        }
    }
}
