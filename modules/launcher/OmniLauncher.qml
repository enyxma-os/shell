import Quickshell
import Quickshell.Wayland
import QtQuick
import "../../services"

/**
 * OmniLauncher — Uygulama, Komut ve Pano Baslatici Yonlendiricisi.
 *
 * Scrim kapatma ve klavye odagini yonetir; aktif temaya gore
 * DynamicOmniLauncher veya GothamOmniLauncher yukler.
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (LauncherState.isOpen && visible) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: LauncherState.isOpen || contentHost.opacity > 0.0

    function grabLauncherFocus() {
        if (!LauncherState.isOpen) return
        contentHost.forceActiveFocus()
        if (launcherLoader.item && launcherLoader.item.syncFocus) {
            launcherLoader.item.syncFocus()
        }
    }

    Connections {
        target: LauncherState
        function onIsOpenChanged() {
            if (LauncherState.isOpen) {
                root.grabLauncherFocus()
                Qt.callLater(root.grabLauncherFocus)
            }
        }
    }

    FocusScope {
        id: contentHost
        anchors.fill: parent
        focus: LauncherState.isOpen
        opacity: LauncherState.isOpen ? 1.0 : 0.0

        Keys.onEscapePressed: (event) => {
            LauncherState.close()
            event.accepted = true
        }

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: LauncherState.close()
        }

        Loader {
            id: launcherLoader
            anchors.fill: parent
            focus: LauncherState.isOpen
            active: LauncherState.isOpen || contentHost.opacity > 0.0
            sourceComponent: Theme.isGotham ? gothamLauncherComponent : dynamicLauncherComponent
            onLoaded: {
                if (LauncherState.isOpen) {
                    root.grabLauncherFocus()
                    Qt.callLater(root.grabLauncherFocus)
                }
            }
        }

        Component {
            id: dynamicLauncherComponent
            DynamicOmniLauncher {
                anchors.fill: parent
            }
        }

        Component {
            id: gothamLauncherComponent
            GothamOmniLauncher {
                anchors.fill: parent
            }
        }
    }
}
