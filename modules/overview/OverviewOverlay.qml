import QtQuick
import "../../services"
import "../../widgets"

/**
 * OverviewOverlay — Tembel yüklemeli çalışma alanı ve pencere kuşbakışı katmanı.
 *
 * Kapalıyken EnyxmaOverlayWindow Loader'ı tüm ScreencopyView düğümlerini
 * bellekten düşürür (0 MB RAM, 0 GPU yakalama).
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-overview"
    isOpen: OverviewState.isOpen
    exclusiveFocus: true
    scrimOpacity: StyleTokens.isSolid ? 0.78 : 0.62
    onCloseRequested: OverviewState.close()

    contentComponent: Component {
        OverviewContent {
            screenObj: root.screen
        }
    }
}
