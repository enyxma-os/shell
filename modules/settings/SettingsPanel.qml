import QtQuick
import "../../services"
import "../../widgets"

/**
 * SettingsPanel — Enyxma Ayarlar Penceresi Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-settings"
    isOpen: SettingsState.isOpen
    scrimOpacity: 0.52
    onCloseRequested: SettingsState.close()

    dynamicComponent: Component {
        DynamicSettingsPanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamSettingsPanel {
            anchors.fill: parent
        }
    }
}
