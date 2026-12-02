import QtQuick
import "../../services"
import "../../widgets"

/**
 * NetworkPanel — Ağ, Wi-Fi, VPN ve Hız Testi Paneli Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-network"
    isOpen: NetworkState.isOpen
    onCloseRequested: NetworkState.close()

    dynamicComponent: Component {
        DynamicNetworkPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamNetworkPanel {
            anchors.fill: parent
        }
    }
}
