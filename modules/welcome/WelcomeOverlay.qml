import QtQuick
import "../../services"
import "../../widgets"

/**
 * WelcomeOverlay — Tembel yüklemeli 4 adımlı Enyxma İlk Açılış Sihirbazı katmanı.
 *
 * Kapalıyken EnyxmaOverlayWindow Loader'ı tüm içeriği bellekten düşürür (0 MB RAM).
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-welcome"
    isOpen: WelcomeState.isOpen
    exclusiveFocus: true
    scrimOpacity: StyleTokens.isSolid ? 0.72 : 0.56
    onCloseRequested: WelcomeState.finish()

    contentComponent: Component {
        WelcomeContent {}
    }
}
