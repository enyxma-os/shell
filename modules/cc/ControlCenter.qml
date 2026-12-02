import QtQuick
import "../../services"
import "../../widgets"

/**
 * ControlCenter — Enyxma Shell Kontrol Merkezi Yönlendiricisi.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-cc"
    isOpen: SystemState.isControlCenterOpen
    onCloseRequested: SystemState.closeControlCenter()

    dynamicComponent: Component {
        DynamicControlCenter {
            anchors.fill: parent
            nightLightActive: SettingsState.nightLightEnabled
            onToggleNightLightRequested: SettingsState.toggleNightLight()
        }
    }

    gothamComponent: Component {
        GothamControlCenter {
            anchors.fill: parent
            nightLightActive: SettingsState.nightLightEnabled
            onToggleNightLightRequested: SettingsState.toggleNightLight()
        }
    }
}
