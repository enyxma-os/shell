import QtQuick
import "../../services"
import "../../widgets"

/**
 * SettingsPanel — Enyxma Ayarlar Penceresi Yonlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-settings"
    isOpen: SettingsState.isOpen
    scrimOpacity: 0.52
    onCloseRequested: SettingsState.close()

    dynamicComponent: Component {
        SettingsContent {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        SettingsContent {
            anchors.fill: parent
        }
    }
}
