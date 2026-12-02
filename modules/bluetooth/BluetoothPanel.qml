import QtQuick
import "../../services"
import "../../widgets"

/**
 * BluetoothPanel — BlueZ Bluetooth Yönetim Paneli Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-bluetooth"
    isOpen: BluetoothState.isOpen
    onCloseRequested: BluetoothState.close()

    dynamicComponent: Component {
        DynamicBluetoothPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamBluetoothPanel {
            anchors.fill: parent
        }
    }
}
