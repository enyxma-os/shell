import QtQuick
import Quickshell
import "../../services"

/**
 * SettingsPanel — Enyxma Ayarlar gercek Wayland xdg_toplevel penceresi.
 *
 * LazyLoader ile kapaliyken bellekten tamamen bosaltilir; acildiginda
 * arka plani karartmayan, tasinabilir ve boyutlandirilabilir bir
 * FloatingWindow olarak calisir.
 */
LazyLoader {
    id: root
    active: SettingsState.isOpen

    FloatingWindow {
        id: settingsWindow
        title: I18n.t("Enyxma Ayarlar", "Enyxma Settings")
        implicitWidth: Theme.scaled(1040)
        implicitHeight: Theme.scaled(680)
        minimumSize: Qt.size(760, 500)
        color: Theme.bgPanel
        visible: true

        // Pencere yoneticisinden kapatildiginda (SUPER+Q vb.) durumu esitle
        onClosed: {
            if (SettingsState.isOpen) SettingsState.close()
        }
        onVisibleChanged: {
            if (!visible && SettingsState.isOpen) {
                SettingsState.close()
            }
        }

        Item {
            id: focusRoot
            anchors.fill: parent
            focus: true

            Component.onCompleted: forceActiveFocus()

            Keys.onEscapePressed: SettingsState.close()

            SettingsContent {
                anchors.fill: parent
                hostWindow: settingsWindow
            }
        }
    }
}
