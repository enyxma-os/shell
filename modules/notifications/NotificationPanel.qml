import QtQuick
import "../../services"
import "../../widgets"

/**
 * NotificationPanel — Bildirim Merkezi Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-notifications"
    isOpen: NotificationState.isPanelOpen
    onCloseRequested: NotificationState.close()

    dynamicComponent: Component {
        DynamicNotificationPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamNotificationPanel {
            anchors.fill: parent
        }
    }
}
