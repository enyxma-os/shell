import QtQuick
import "../../services"
import "../../widgets"

/**
 * ContainerPanel — Docker / Podman Konteyner İzleyici Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-containers"
    isOpen: ContainerState.isOpen
    onCloseRequested: ContainerState.close()

    dynamicComponent: Component {
        DynamicContainerPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamContainerPanel {
            anchors.fill: parent
        }
    }
}
