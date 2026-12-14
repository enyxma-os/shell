import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * PowerNotifTab — Bosta kalma zamanlayicilari (Hypridle) ve bildirim tercihleri.
 */
Flickable {
    id: root
    contentHeight: col.height + 16
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property int r: Theme.isGotham ? 0 : Theme.radiusSmall

    Column {
        id: col
        width: parent.width
        spacing: 12

        // 1. Guc ve Bosta Kalma
        Text {
            text: I18n.t("OTOMATİK KİLİT VE UYKU", "AUTO LOCK & SLEEP")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        SettingsSwitchRow {
            icon: "󰌾"
            title: I18n.t("Otomatik Kilit ve Uyku", "Auto Lock & Sleep")
            subtitle: I18n.t("Etkinlik olmadığında ekran kilidi ve güç tasarrufu uygular", "Locks screen and manages display power when idle")
            checked: SettingsState.idleEnabled
            onToggled: SettingsState.setIdleSetting("idleEnabled", !SettingsState.idleEnabled, I18n.t("Otomatik kilit durumu güncellendi", "Auto-lock state updated"))
        }

        RowLayout {
            width: parent.width; spacing: 6
            opacity: SettingsState.idleEnabled ? 1.0 : 0.45
            Text { text: I18n.t("EKRANI KİLİTLE", "LOCK SCREEN"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; Layout.preferredWidth: 118 }
            Repeater {
                model: [ 0, 3, 5, 10, 15 ]
                delegate: Rectangle {
                    id: lockChip
                    required property int modelData
                    readonly property bool active: SettingsState.idleLockMin === modelData
                    Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                    color: active ? Theme.surfaceActive : (lockMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: lockChip.modelData === 0 ? I18n.t("KAPALI", "OFF") : (lockChip.modelData + I18n.t(" DK", " MIN")); color: lockChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: lockChip.active }
                    MouseArea { id: lockMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleLockMin", lockChip.modelData, I18n.t("Kilit süresi güncellendi", "Lock timeout updated")) }
                }
            }
        }

        RowLayout {
            width: parent.width; spacing: 6
            opacity: SettingsState.idleEnabled ? 1.0 : 0.45
            Text { text: I18n.t("EKRANI KAPAT", "SCREEN OFF"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; Layout.preferredWidth: 118 }
            Repeater {
                model: [ 0, 5, 10, 15, 30 ]
                delegate: Rectangle {
                    id: dpmsChip
                    required property int modelData
                    readonly property bool active: SettingsState.idleScreenOffMin === modelData
                    Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                    color: active ? Theme.surfaceActive : (dpmsMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: dpmsChip.modelData === 0 ? I18n.t("KAPALI", "OFF") : (dpmsChip.modelData + I18n.t(" DK", " MIN")); color: dpmsChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: dpmsChip.active }
                    MouseArea { id: dpmsMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleScreenOffMin", dpmsChip.modelData, I18n.t("Ekran kapatma süresi güncellendi", "Screen-off timeout updated")) }
                }
            }
        }

        RowLayout {
            width: parent.width; spacing: 6
            opacity: SettingsState.idleEnabled ? 1.0 : 0.45
            Text { text: I18n.t("SİSTEMİ UYUT", "SUSPEND SYSTEM"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; Layout.preferredWidth: 118 }
            Repeater {
                model: [ 0, 15, 30, 60 ]
                delegate: Rectangle {
                    id: suspChip
                    required property int modelData
                    readonly property bool active: SettingsState.idleSuspendMin === modelData
                    Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                    color: active ? Theme.surfaceActive : (suspMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: suspChip.modelData === 0 ? I18n.t("KAPALI", "OFF") : (suspChip.modelData + I18n.t(" DK", " MIN")); color: suspChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: suspChip.active }
                    MouseArea { id: suspMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setIdleSetting("idleSuspendMin", suspChip.modelData, I18n.t("Uyku süresi güncellendi", "Suspend timeout updated")) }
                }
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.borderSubtle }

        // 2. Bildirim Tercihleri
        Text {
            text: I18n.t("BİLDİRİM TERCİHLERİ", "NOTIFICATION PREFERENCES")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 0.8
        }

        SettingsSwitchRow {
            icon: "󰂛"
            title: I18n.t("Rahatsız Etme Modu", "Do Not Disturb")
            subtitle: I18n.t("Açılır bildirimleri susturup yalnızca geçmişe kaydeder", "Silences popup toasts and keeps history")
            checked: NotificationState.dnd
            accentBorder: true
            onToggled: NotificationState.dnd = !NotificationState.dnd
        }

        RowLayout {
            width: parent.width; spacing: 8
            Text { text: I18n.t("BİLDİRİM SÜRESİ", "TOAST DURATION"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: 10; Layout.preferredWidth: 118 }
            Repeater {
                model: [ 3, 5, 8, 12 ]
                delegate: Rectangle {
                    id: ntChip
                    required property int modelData
                    readonly property bool active: SettingsState.notifTimeoutSec === modelData
                    Layout.fillWidth: true; implicitHeight: 28; radius: root.r
                    color: active ? Theme.surfaceActive : (ntMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                    border.color: active ? Theme.accent : Theme.borderSubtle; border.width: 1
                    Text { anchors.centerIn: parent; text: ntChip.modelData + I18n.t(" SN", " S"); color: ntChip.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: 10; font.bold: ntChip.active }
                    MouseArea { id: ntMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: SettingsState.setNotifTimeout(ntChip.modelData) }
                }
            }
        }
    }
}
