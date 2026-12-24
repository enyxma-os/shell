import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * BluetoothPanel — Tek Dosyalı BlueZ Bluetooth Yönetim Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-bluetooth"
    isOpen: BluetoothState.isOpen
    onCloseRequested: BluetoothState.close()

    function deviceGlyph(iconName) {
        var s = String(iconName || "").toLowerCase()
        if (s.indexOf("audio") >= 0 || s.indexOf("head") >= 0) return "󰋋"
        if (s.indexOf("keyboard") >= 0) return "󰌌"
        if (s.indexOf("mouse") >= 0) return "󰍽"
        if (s.indexOf("phone") >= 0) return "󰏲"
        return "󰂯"
    }

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                isOpen: BluetoothState.isOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthStandard
                height: Math.min(parent.height - Theme.barHeight - 28,
                    (!BluetoothState.supported || !BluetoothState.enabled)
                        ? 210
                        : Math.max(180, 96 + (BluetoothState.lastError !== "" ? 36 : 0) + Math.min(6, Math.max(1, BluetoothState.devices.length)) * 60))

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰂯"
                        title: "Bluetooth"
                        onCloseClicked: BluetoothState.close()

                        Rectangle {
                            visible: BluetoothState.supported
                            implicitWidth: pwrTxt.implicitWidth + 14
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: BluetoothState.enabled ? Theme.surfaceActive : Theme.surface2
                            border.color: BluetoothState.enabled ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                id: pwrTxt
                                anchors.centerIn: parent
                                text: {
                                    var t = BluetoothState.enabled ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off")
                                    return Theme.uppercaseLabels ? I18n.upper(t) : t
                                }
                                color: BluetoothState.enabled ? Theme.accent : Theme.textMuted
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: BluetoothState.togglePower()
                            }
                        }

                        Rectangle {
                            visible: BluetoothState.enabled
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: scanMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                            border.color: scanMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: BluetoothState.isScanning ? "…" : "↻"
                                color: BluetoothState.isScanning ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            MouseArea {
                                id: scanMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: BluetoothState.startScan()
                            }
                        }
                    }

                    Rectangle {
                        visible: BluetoothState.lastError !== ""
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: Theme.radiusSmall
                        color: Theme.surface1
                        border.color: Theme.danger
                        border.width: Theme.borderWidth

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 8
                            text: BluetoothState.lastError
                            color: Theme.danger
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 110
                            visible: !BluetoothState.supported || !BluetoothState.enabled
                            radius: Theme.radiusButton
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Column {
                                anchors.centerIn: parent
                                spacing: 10

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: !BluetoothState.supported
                                        ? I18n.t("BlueZ aracı bulunamadı", "BlueZ tools not found")
                                        : I18n.t("Bluetooth adaptörü kapalı", "Bluetooth adapter is off")
                                    color: Theme.textPrimary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                }

                                Rectangle {
                                    visible: BluetoothState.supported && !BluetoothState.enabled
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    implicitWidth: enTxt.implicitWidth + 24
                                    implicitHeight: 30
                                    radius: Theme.radiusButton
                                    color: Theme.surfaceActive
                                    border.color: Theme.accent
                                    border.width: Theme.borderWidth

                                    Text {
                                        id: enTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("Bluetooth'u Aç", "Enable Bluetooth")
                                        color: Theme.accent
                                        font.family: Theme.fontPanelBody
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: true
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: BluetoothState.togglePower()
                                    }
                                }
                            }
                        }

                        ListView {
                            anchors.fill: parent
                            visible: BluetoothState.supported && BluetoothState.enabled
                            clip: true
                            spacing: 6
                            boundsBehavior: Flickable.StopAtBounds
                            model: BluetoothState.devices

                            delegate: Rectangle {
                                id: devRow
                                required property var modelData
                                readonly property bool isBusy: BluetoothState.busyMac === modelData.mac
                                width: ListView.view.width
                                height: 54
                                radius: Theme.radiusButton
                                color: modelData.connected ? Theme.surfaceActive : Theme.surface1
                                border.color: modelData.connected ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 10
                                    spacing: 10

                                    Text {
                                        text: root.deviceGlyph(devRow.modelData.icon)
                                        color: devRow.modelData.connected ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeLarge
                                    }

                                    Column {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: devRow.modelData.name
                                            color: Theme.textPrimary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: devRow.modelData.connected
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            width: parent.width
                                            text: {
                                                var st = devRow.modelData.connected
                                                    ? I18n.t("Bağlı", "Connected")
                                                    : (devRow.modelData.paired
                                                        ? I18n.t("Eşleştirilmiş", "Paired")
                                                        : I18n.t("Bulunan", "Discovered"))
                                                if (devRow.modelData.battery >= 0) {
                                                    st += I18n.t(" · Pil %", " · Battery %") + devRow.modelData.battery
                                                }
                                                return st
                                            }
                                            color: devRow.modelData.connected ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeXS
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        implicitWidth: actTxt.implicitWidth + 16
                                        implicitHeight: 26
                                        radius: Theme.radiusSmall
                                        color: actMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                        border.color: devRow.modelData.connected ? Theme.borderSubtle : Theme.accent
                                        border.width: Theme.borderWidth

                                        Text {
                                            id: actTxt
                                            anchors.centerIn: parent
                                            text: devRow.isBusy ? "…" : (devRow.modelData.connected
                                                ? I18n.t("Ayır", "Disconnect")
                                                : (devRow.modelData.paired ? I18n.t("Bağlan", "Connect") : I18n.t("Eşle", "Pair")))
                                            color: devRow.modelData.connected ? Theme.textPrimary : Theme.accent
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                        }

                                        MouseArea {
                                            id: actMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (devRow.modelData.connected) BluetoothState.disconnectDevice(devRow.modelData.mac)
                                                else if (devRow.modelData.paired) BluetoothState.connectDevice(devRow.modelData.mac)
                                                else BluetoothState.pairDevice(devRow.modelData.mac)
                                            }
                                        }
                                    }

                                    Rectangle {
                                        visible: devRow.modelData.paired
                                        implicitWidth: 26
                                        implicitHeight: 26
                                        radius: Theme.radiusSmall
                                        color: remMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                        border.color: remMa.containsMouse ? Theme.danger : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰆴"
                                            color: remMa.containsMouse ? Theme.danger : Theme.textMuted
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                        }

                                        MouseArea {
                                            id: remMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: BluetoothState.removeDevice(devRow.modelData.mac)
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: BluetoothState.devices.length === 0
                                text: BluetoothState.isScanning
                                    ? I18n.t("Cihazlar taranıyor...", "Scanning for devices...")
                                    : I18n.t("Kayıtlı veya yakında cihaz yok", "No paired or nearby devices")
                                color: Theme.textMuted
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }
                    }
                }
            }
        }
    }
}
