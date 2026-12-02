import QtQuick
import "../../services"
import "../../widgets"

/**
 * AudioPanel — Ses Karıştırıcı Paneli Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-audio"
    isOpen: AudioState.isOpen
    onCloseRequested: AudioState.close()

    dynamicComponent: Component {
        DynamicAudioPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamAudioPanel {
            anchors.fill: parent
        }
    }
}
