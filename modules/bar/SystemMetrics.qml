import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

EnyxmaPill {
    id: root

    implicitHeight: 24
    isActive: SystemState.isControlCenterOpen
    onClicked: SystemState.toggleControlCenter()
    onRightClicked: {
        if (SettingsState.unifiedSystemCapsule) AudioState.toggleMute()
    }

    RowLayout {
        Layout.alignment: Qt.AlignVCenter
        spacing: 6

        // Birlesik Sistem Kapsulu: Ag simgesi
        Text {
            visible: SettingsState.unifiedSystemCapsule
            text: {
                if (!NetworkState.isConnected) return "󰤭"
                if (NetworkState.connectionType === "ethernet") return "󰈀"
                if (NetworkState.signalStrength > 75) return "󰤨"
                if (NetworkState.signalStrength > 50) return "󰤥"
                return "󰤢"
            }
            color: SystemState.isControlCenterOpen ? Theme.accent : (NetworkState.isConnected ? Theme.textPrimary : Theme.textMuted)
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }

        // Birlesik Sistem Kapsulu: Ses
        Text {
            visible: SettingsState.unifiedSystemCapsule
            text: AudioState.muted
                ? "󰖁"
                : ((AudioState.volume > 0.66 ? "󰕾 " : (AudioState.volume > 0.33 ? "󰖀 " : "󰕿 ")) + Math.round(AudioState.volume * 100) + "%")
            color: AudioState.muted ? Theme.danger : (SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary)
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }

        // Pil / Guc Durumu
        Text {
            text: (SystemState.isBatteryPresent ? ("󰁹 %" + SystemState.batteryPercent) : "AC") + (SystemState.isCharging ? (Theme.isGotham ? " 󰂄" : " ⚡") : "")
            color: SystemState.isControlCenterOpen ? Theme.accent : Theme.textPrimary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
