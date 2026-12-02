import QtQuick
import "../../services"
import "../../widgets"

/**
 * PerformancePanel — Birleşik Sistem Paneli Yönlendiricisi (Performans & Depolama).
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-performance"
    isOpen: PerformanceState.isOpen
    onCloseRequested: PerformanceState.close()

    dynamicComponent: Component {
        DynamicPerformancePanel {
            anchors.fill: parent
        }
    }

    gothamComponent: Component {
        GothamPerformancePanel {
            anchors.fill: parent
        }
    }
}
