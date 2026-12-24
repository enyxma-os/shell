import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * NetworkPanel — Tek Dosyalı Ağ, Wi-Fi, VPN, DNS ve Hız Testi Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-network"
    isOpen: NetworkState.isOpen
    onCloseRequested: NetworkState.close()

    contentComponent: Component {
        Item {
            id: netRoot
            anchors.fill: parent

            property string activeTab: "networks" // networks | tools
            property string passwordSsid: ""
            property string passwordText: ""
            property bool showPassword: false
            property bool hiddenOpen: false
            property string hiddenSsid: ""
            property string hiddenPassword: ""
            property bool customDnsOpen: false
            property string customDnsText: ""

            Connections {
                target: NetworkState
                function onPasswordRequired(ssid) {
                    netRoot.activeTab = "networks"
                    netRoot.passwordSsid = ssid
                    netRoot.passwordText = ""
                    netRoot.showPassword = false
                }
                function onIsOpenChanged() {
                    if (!NetworkState.isOpen) {
                        netRoot.passwordSsid = ""
                        netRoot.passwordText = ""
                        netRoot.hiddenOpen = false
                    }
                }
            }

            EnyxmaPopupCard {
                isOpen: NetworkState.isOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthStandard
                contentHeight: contentCol.implicitHeight
                maxCardHeight: Math.max(300, parent.height - Theme.barHeight - 28)

                ColumnLayout {
                    id: contentCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: NetworkState.isConnected ? "󰤨" : "󰤭"
                        title: I18n.t("Ağ ve Wi-Fi", "Network & Wi-Fi")
                        onCloseClicked: NetworkState.close()

                        Rectangle {
                            visible: NetworkState.hasWifiDevice
                            implicitWidth: wifiToggleTxt.implicitWidth + 14
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: NetworkState.wifiEnabled ? Theme.surfaceActive : Theme.surface2
                            border.color: NetworkState.wifiEnabled ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                id: wifiToggleTxt
                                anchors.centerIn: parent
                                text: NetworkState.wifiEnabled ? "Wi-Fi" : I18n.t("Kapalı", "Off")
                                color: NetworkState.wifiEnabled ? Theme.accent : Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NetworkState.toggleWifi()
                            }
                        }

                        Rectangle {
                            visible: NetworkState.hasWifiDevice && NetworkState.wifiEnabled
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: scanMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                            border.color: scanMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: NetworkState.isScanning ? "…" : "↻"
                                color: NetworkState.isScanning ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            MouseArea {
                                id: scanMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: NetworkState.scanWifi(true)
                            }
                        }
                    }

                    // ── Aktif Bağlantı Telemetrisi ───────────────────
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: activeCol.implicitHeight + 16
                        radius: Theme.radiusButton
                        color: Theme.surface1
                        border.color: Theme.borderSubtle
                        border.width: Theme.borderWidth

                        ColumnLayout {
                            id: activeCol
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    text: {
                                        if (!NetworkState.isConnected) return I18n.t("Bağlantı Yok", "No Connection")
                                        if (NetworkState.connectionType === "wifi") return (NetworkState.ssid || NetworkState.connectionName || "Wi-Fi")
                                        return NetworkState.connectionName || "Ethernet"
                                    }
                                    color: NetworkState.isConnected ? Theme.textPrimary : Theme.textMuted
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeNormal
                                    font.bold: true
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Rectangle {
                                    visible: NetworkState.isConnected && NetworkState.bandFromFreq(NetworkState.frequency) !== ""
                                    implicitWidth: bandLbl.implicitWidth + 12
                                    implicitHeight: Theme.scaled(20)
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceActive
                                    border.color: Theme.accent
                                    border.width: Theme.borderWidth

                                    Text {
                                        id: bandLbl
                                        anchors.centerIn: parent
                                        text: NetworkState.bandFromFreq(NetworkState.frequency)
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }

                                Text {
                                    visible: NetworkState.isConnected && NetworkState.connectionType === "wifi"
                                    text: I18n.pct(NetworkState.signalStrength)
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: StyleTokens.isSolid ? 4 : 5
                                radius: StyleTokens.isSolid ? 0 : 3
                                color: Theme.surfaceActive

                                Rectangle {
                                    height: parent.height
                                    radius: parent.radius
                                    color: Theme.accent
                                    width: {
                                        if (!NetworkState.isConnected) return 0
                                        if (NetworkState.connectionType === "wifi") return parent.width * (NetworkState.signalStrength / 100)
                                        return parent.width
                                    }

                                    Behavior on width {
                                        enabled: !Theme.reduceMotion
                                        NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                visible: NetworkState.isConnected
                                spacing: 6

                                Text {
                                    text: NetworkState.interfaceName
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                }

                                Text { text: "•"; color: Theme.textMuted; font.pixelSize: Theme.fontSizeSmall }

                                Text {
                                    text: NetworkState.copiedHint !== "" ? NetworkState.copiedHint : (NetworkState.ipAddress || "—")
                                    color: NetworkState.copiedHint !== "" ? Theme.success : (ipMa.containsMouse ? Theme.accent : Theme.textPrimary)
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight

                                    MouseArea {
                                        id: ipMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: NetworkState.copyText(NetworkState.ipAddress, "IP")
                                    }
                                }

                                Rectangle {
                                    visible: SettingsState.enableWifiQr && NetworkState.isConnected && NetworkState.connectionType === "wifi"
                                    implicitWidth: 48
                                    implicitHeight: 20
                                    radius: Theme.radiusSmall
                                    color: NetworkState.qrOpen ? Theme.accent : (qrBtnMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive)
                                    border.color: NetworkState.qrOpen || qrBtnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰐲 QR"
                                        color: NetworkState.qrOpen ? Theme.accentOn : Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: qrBtnMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: NetworkState.openWifiQr()
                                    }
                                }

                                Rectangle {
                                    implicitWidth: discTxt.implicitWidth + 14
                                    implicitHeight: 20
                                    radius: Theme.radiusSmall
                                    color: discMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                                    border.color: discMa.containsMouse ? Theme.danger : Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    Text {
                                        id: discTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("Kes", "Disconnect")
                                        color: discMa.containsMouse ? Theme.danger : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }

                                    MouseArea {
                                        id: discMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: !NetworkState.actionBusy
                                        onClicked: NetworkState.disconnectActive()
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                visible: NetworkState.isConnected
                                spacing: 12

                                Text { text: "↓ " + NetworkState.formatRate(NetworkState.rxRate); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                Text { text: "↑ " + NetworkState.formatRate(NetworkState.txRate); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                Item { Layout.fillWidth: true }
                                Text { visible: NetworkState.linkSpeed.length > 0; text: NetworkState.linkSpeed; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                            }

                            // Wi-Fi QR Paylaşım Kartı
                            Rectangle {
                                visible: SettingsState.enableWifiQr && NetworkState.qrOpen && NetworkState.isConnected && NetworkState.connectionType === "wifi"
                                Layout.fillWidth: true
                                implicitHeight: qrCol.implicitHeight + 16
                                radius: Theme.radiusButton
                                color: Theme.bgDark
                                border.color: Theme.accent
                                border.width: Theme.borderWidth

                                ColumnLayout {
                                    id: qrCol
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Text {
                                            text: "Wi-Fi QR · " + NetworkState.qrSsid
                                            color: Theme.accent
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeXS
                                            font.bold: true
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }
                                        Text {
                                            text: Theme.closeGlyph
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: NetworkState.closeWifiQr() }
                                        }
                                    }

                                    Rectangle {
                                        Layout.alignment: Qt.AlignHCenter
                                        implicitWidth: 164
                                        implicitHeight: 164
                                        radius: Theme.radiusSmall
                                        color: Theme.textPrimary

                                        Image {
                                            anchors.fill: parent
                                            anchors.margins: 6
                                            visible: !NetworkState.qrBusy && NetworkState.qrImagePath !== ""
                                            source: NetworkState.qrImagePath
                                            cache: false
                                            smooth: false
                                            fillMode: Image.PreserveAspectFit
                                        }

                                        Text {
                                            anchors.centerIn: parent
                                            visible: NetworkState.qrBusy || NetworkState.qrError !== ""
                                            text: NetworkState.qrBusy ? I18n.t("Üretiliyor...", "Generating...") : NetworkState.qrError
                                            color: Theme.bgDark
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ── Sekme Çubuğu: Ağlar | DNS & Hız ──────────────
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: {
                                var _l = I18n.lang
                                return [
                                    { key: "networks", label: I18n.t("Ağlar", "Networks") },
                                    { key: "tools",    label: I18n.t("DNS & Hız", "DNS & Speed") }
                                ]
                            }

                            delegate: Rectangle {
                                id: netTab
                                required property var modelData
                                readonly property bool active: netRoot.activeTab === modelData.key
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.radiusButton
                                color: active ? Theme.surfaceActive : (tabMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                border.color: active ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                Text {
                                    anchors.centerIn: parent
                                    text: Theme.uppercaseLabels ? I18n.upper(netTab.modelData.label) : netTab.modelData.label
                                    color: netTab.active ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: netTab.active
                                }

                                MouseArea {
                                    id: tabMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: netRoot.activeTab = netTab.modelData.key
                                }
                            }
                        }
                    }

                    // ── SEKME 1: AĞLAR ───────────────────────────────
                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: netRoot.activeTab === "networks"
                        spacing: Theme.spacingXS

                        Text {
                            Layout.fillWidth: true
                            visible: NetworkState.actionError.length > 0
                            text: NetworkState.actionError
                            color: Theme.danger
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            visible: NetworkState.hasWifiDevice && !NetworkState.wifiEnabled
                            implicitHeight: 60
                            radius: Theme.radiusButton
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                Text {
                                    text: I18n.t("Wi-Fi radyosu kapalı", "Wi-Fi radio is off")
                                    color: Theme.textMuted
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeSmall
                                    Layout.fillWidth: true
                                }
                                Rectangle {
                                    implicitWidth: enWifiTxt.implicitWidth + 16
                                    implicitHeight: 26
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceActive
                                    border.color: Theme.accent
                                    border.width: Theme.borderWidth
                                    Text { id: enWifiTxt; anchors.centerIn: parent; text: I18n.t("Wi-Fi'yi Aç", "Enable Wi-Fi"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: NetworkState.toggleWifi() }
                                }
                            }
                        }

                        ListView {
                            id: wifiList
                            Layout.fillWidth: true
                            Layout.preferredHeight: Math.min(220, Math.max(40, contentHeight))
                            visible: NetworkState.hasWifiDevice && NetworkState.wifiEnabled
                            clip: true
                            spacing: 4
                            model: NetworkState.wifiNetworks

                            delegate: ColumnLayout {
                                id: netItem
                                required property var modelData
                                width: wifiList.width
                                spacing: 4

                                readonly property bool askingPass: netRoot.passwordSsid === modelData.ssid

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 34
                                    radius: Theme.radiusButton
                                    color: netItem.modelData.inUse ? Theme.surfaceActive : (netMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: netItem.modelData.inUse ? Theme.accent : (netMa.containsMouse ? Theme.accent : Theme.borderSubtle)
                                    border.width: Theme.borderWidth

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 8
                                        spacing: 6

                                        Text {
                                            text: I18n.pct(netItem.modelData.signal)
                                            color: netItem.modelData.inUse ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                            Layout.preferredWidth: 34
                                        }

                                        Text {
                                            text: netItem.modelData.ssid
                                            color: netItem.modelData.inUse ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: netItem.modelData.inUse
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                        }

                                        Text { visible: NetworkState.connectingSsid === netItem.modelData.ssid; text: "…"; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall }
                                        Text { visible: netItem.modelData.band !== ""; text: netItem.modelData.band; color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                        Text { visible: netItem.modelData.secured; text: "󰌾"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }

                                        Rectangle {
                                            visible: netItem.modelData.saved && !netItem.modelData.inUse
                                            implicitWidth: forgetTxt.implicitWidth + 12
                                            implicitHeight: 20
                                            radius: Theme.radiusSmall
                                            color: forgetMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                                            border.color: forgetMa.containsMouse ? Theme.danger : Theme.borderSubtle
                                            border.width: Theme.borderWidth

                                            Text {
                                                id: forgetTxt
                                                anchors.centerIn: parent
                                                text: I18n.t("Unut", "Forget")
                                                color: forgetMa.containsMouse ? Theme.danger : Theme.textSecondary
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }

                                            MouseArea {
                                                id: forgetMa
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: NetworkState.forgetNetwork(netItem.modelData.ssid)
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: netMa
                                        anchors.fill: parent
                                        anchors.rightMargin: (netItem.modelData.saved && !netItem.modelData.inUse) ? (forgetTxt.implicitWidth + 20) : 0
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: !NetworkState.actionBusy
                                        onClicked: {
                                            if (netItem.modelData.inUse) return
                                            if (netItem.modelData.saved || !netItem.modelData.secured) {
                                                netRoot.passwordSsid = ""
                                                NetworkState.connectWifi(netItem.modelData.ssid, "")
                                            } else {
                                                if (netRoot.passwordSsid === netItem.modelData.ssid) {
                                                    netRoot.passwordSsid = ""
                                                } else {
                                                    netRoot.passwordSsid = netItem.modelData.ssid
                                                    netRoot.passwordText = ""
                                                    passField.forceActiveFocus()
                                                }
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: netItem.askingPass
                                    spacing: 4

                                    Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: 28
                                        radius: Theme.radiusSmall
                                        color: Theme.surface1
                                        border.color: passField.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        TextInput {
                                            id: passField
                                            anchors.fill: parent
                                            anchors.leftMargin: 8
                                            anchors.rightMargin: 28
                                            verticalAlignment: TextInput.AlignVCenter
                                            echoMode: netRoot.showPassword ? TextInput.Normal : TextInput.Password
                                            text: netRoot.passwordText
                                            color: Theme.textPrimary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                            clip: true
                                            onTextChanged: netRoot.passwordText = text
                                            Keys.onReturnPressed: {
                                                if (netRoot.passwordText.length > 0) {
                                                    var target = netItem.modelData.ssid
                                                    var pw = netRoot.passwordText
                                                    netRoot.passwordSsid = ""
                                                    netRoot.passwordText = ""
                                                    NetworkState.connectWifi(target, pw)
                                                }
                                            }
                                        }

                                        Text {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 6
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: netRoot.showPassword ? "◉" : "◎"
                                            color: Theme.textSecondary
                                            font.pixelSize: Theme.fontSizeSmall
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: netRoot.showPassword = !netRoot.showPassword }
                                        }
                                    }

                                    Rectangle {
                                        implicitWidth: connTxt.implicitWidth + 16
                                        implicitHeight: 28
                                        radius: Theme.radiusSmall
                                        color: Theme.surfaceActive
                                        border.color: Theme.accent
                                        border.width: Theme.borderWidth

                                        Text { id: connTxt; anchors.centerIn: parent; text: I18n.t("Bağlan", "Connect"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (netRoot.passwordText.length > 0) {
                                                    var target = netItem.modelData.ssid
                                                    var pw = netRoot.passwordText
                                                    netRoot.passwordSsid = ""
                                                    netRoot.passwordText = ""
                                                    NetworkState.connectWifi(target, pw)
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: NetworkState.hasWifiDevice && NetworkState.wifiEnabled
                            Text {
                                text: netRoot.hiddenOpen ? I18n.t("▾ Gizli ağa bağlan", "▾ Connect to hidden network") : I18n.t("▸ Gizli ağa bağlan", "▸ Connect to hidden network")
                                color: hiddenToggleMa.containsMouse ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                MouseArea { id: hiddenToggleMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: netRoot.hiddenOpen = !netRoot.hiddenOpen }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: NetworkState.hasWifiDevice && NetworkState.wifiEnabled && netRoot.hiddenOpen
                            spacing: 4

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.radiusSmall
                                color: Theme.surface1
                                border.color: hiddenSsidInput.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                                border.width: Theme.borderWidth
                                TextInput {
                                    id: hiddenSsidInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8; anchors.rightMargin: 8
                                    verticalAlignment: TextInput.AlignVCenter
                                    text: netRoot.hiddenSsid
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    clip: true
                                    onTextChanged: netRoot.hiddenSsid = text
                                    Text { anchors.verticalCenter: parent.verticalCenter; text: I18n.t("Gizli SSID", "Hidden SSID"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; visible: parent.text.length === 0 }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: 28
                                    radius: Theme.radiusSmall
                                    color: Theme.surface1
                                    border.color: hiddenPassInput.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                                    border.width: Theme.borderWidth
                                    TextInput {
                                        id: hiddenPassInput
                                        anchors.fill: parent
                                        anchors.leftMargin: 8; anchors.rightMargin: 8
                                        verticalAlignment: TextInput.AlignVCenter
                                        echoMode: TextInput.Password
                                        text: netRoot.hiddenPassword
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                        clip: true
                                        onTextChanged: netRoot.hiddenPassword = text
                                        Text { anchors.verticalCenter: parent.verticalCenter; text: I18n.t("Parola", "Password"); color: Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; visible: parent.text.length === 0 }
                                    }
                                }
                                Rectangle {
                                    implicitWidth: hidConnTxt.implicitWidth + 16
                                    implicitHeight: 28
                                    radius: Theme.radiusSmall
                                    color: Theme.surfaceActive
                                    border.color: Theme.accent
                                    border.width: Theme.borderWidth
                                    Text { id: hidConnTxt; anchors.centerIn: parent; text: I18n.t("Bağlan", "Connect"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (netRoot.hiddenSsid.trim().length > 0) {
                                                var s = netRoot.hiddenSsid.trim()
                                                var p = netRoot.hiddenPassword
                                                netRoot.hiddenOpen = false
                                                netRoot.hiddenSsid = ""
                                                netRoot.hiddenPassword = ""
                                                NetworkState.connectHiddenWifi(s, p)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // VPN / WireGuard Profilleri
                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: NetworkState.vpnProfiles.length > 0
                            spacing: 4

                            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle }
                            Text { text: "VPN / WIREGUARD"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }

                            Repeater {
                                model: NetworkState.vpnProfiles
                                delegate: Rectangle {
                                    id: vpnRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    implicitHeight: 28
                                    radius: Theme.radiusSmall
                                    color: modelData.active ? Theme.surfaceActive : Theme.surface1
                                    border.color: modelData.active ? Theme.accent : Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8; anchors.rightMargin: 8
                                        Text { text: vpnRow.modelData.name; color: vpnRow.modelData.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; elide: Text.ElideRight; Layout.fillWidth: true }
                                        Text { text: vpnRow.modelData.active ? I18n.t("Açık", "On") : I18n.t("Kapalı", "Off"); color: vpnRow.modelData.active ? Theme.success : Theme.textMuted; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: !NetworkState.actionBusy
                                        onClicked: NetworkState.toggleVpn(vpnRow.modelData.name, vpnRow.modelData.active)
                                    }
                                }
                            }
                        }
                    }

                    // ── SEKME 2: DNS & HIZ TESTİ ─────────────────────
                    ColumnLayout {
                        Layout.fillWidth: true
                        visible: netRoot.activeTab === "tools"
                        spacing: Theme.spacingSmall

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("DNS Sağlayıcısı", "DNS Provider")) : I18n.t("DNS Sağlayıcısı", "DNS Provider")
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                                Layout.fillWidth: true
                            }
                            Text { text: NetworkState.dnsBusy ? I18n.t("uygulanıyor...", "applying...") : ""; color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; visible: NetworkState.dnsBusy }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            Repeater {
                                model: {
                                    var _l = I18n.lang
                                    return [
                                        { label: "DHCP", key: "dhcp" },
                                        { label: "Cloudflare", key: "cloudflare" },
                                        { label: "Google", key: "google" },
                                        { label: I18n.t("Özel", "Custom"), key: "custom" }
                                    ]
                                }

                                delegate: Rectangle {
                                    id: dnsBtn
                                    required property var modelData
                                    readonly property bool active: NetworkState.dnsProvider === modelData.key
                                    Layout.fillWidth: true
                                    implicitHeight: 28
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (dnsBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: active ? Theme.accent : (dnsBtnMa.containsMouse ? Theme.accent : Theme.borderSubtle)
                                    border.width: Theme.borderWidth

                                    Text { anchors.centerIn: parent; text: dnsBtn.modelData.label; color: dnsBtn.active ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }

                                    MouseArea {
                                        id: dnsBtnMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        enabled: !NetworkState.dnsBusy && NetworkState.isConnected
                                        onClicked: {
                                            if (dnsBtn.modelData.key === "custom") {
                                                netRoot.customDnsOpen = !netRoot.customDnsOpen
                                                if (netRoot.customDnsOpen && netRoot.customDnsText === "") {
                                                    netRoot.customDnsText = NetworkState.dnsServers.join(", ")
                                                }
                                            } else {
                                                netRoot.customDnsOpen = false
                                                NetworkState.setDnsProvider(dnsBtn.modelData.key, [])
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: NetworkState.isConnected && NetworkState.dnsServers.length > 0
                            text: I18n.t("Aktif: ", "Active: ") + NetworkState.dnsServers.join(", ")
                            color: Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            visible: netRoot.customDnsOpen
                            spacing: 4

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.radiusSmall
                                color: Theme.surface1
                                border.color: customInput.activeFocus ? Theme.borderFocus : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                TextInput {
                                    id: customInput
                                    anchors.fill: parent
                                    anchors.leftMargin: 8; anchors.rightMargin: 8
                                    verticalAlignment: TextInput.AlignVCenter
                                    text: netRoot.customDnsText
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    clip: true
                                    onTextChanged: netRoot.customDnsText = text
                                    Keys.onReturnPressed: {
                                        var srvs = netRoot.customDnsText.split(/[ ,]+/).filter(function(s) { return s.trim().length > 0 })
                                        if (srvs.length > 0) NetworkState.setDnsProvider("custom", srvs)
                                    }
                                }
                            }

                            Rectangle {
                                implicitWidth: saveDnsTxt.implicitWidth + 16
                                implicitHeight: 28
                                radius: Theme.radiusSmall
                                color: Theme.surfaceActive
                                border.color: Theme.accent
                                border.width: Theme.borderWidth

                                Text { id: saveDnsTxt; anchors.centerIn: parent; text: I18n.t("Kaydet", "Save"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    enabled: !NetworkState.dnsBusy
                                    onClicked: {
                                        var srvs = netRoot.customDnsText.split(/[ ,]+/).filter(function(s) { return s.trim().length > 0 })
                                        if (srvs.length > 0) NetworkState.setDnsProvider("custom", srvs)
                                    }
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            visible: NetworkState.dnsPendingApply && NetworkState.isConnected
                            implicitHeight: 28
                            radius: Theme.radiusButton
                            color: Theme.surfaceActive
                            border.color: Theme.accent
                            border.width: Theme.borderWidth

                            Text { anchors.centerIn: parent; text: I18n.t("Yeniden Bağlan ve DNS'i Uygula", "Reconnect & Apply DNS"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; enabled: !NetworkState.dnsBusy; onClicked: NetworkState.reconnect() }
                        }

                        Text { Layout.fillWidth: true; visible: NetworkState.dnsError.length > 0; text: NetworkState.dnsError; color: Theme.danger; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }

                        Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                text: Theme.uppercaseLabels ? I18n.upper(I18n.t("Hız Testi", "Speed Test")) : I18n.t("Hız Testi", "Speed Test")
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                implicitWidth: spdBtnTxt.implicitWidth + 16
                                implicitHeight: 24
                                radius: Theme.radiusSmall
                                color: speedBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                border.color: speedBtnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                Text {
                                    id: spdBtnTxt
                                    anchors.centerIn: parent
                                    text: NetworkState.speedRunning ? I18n.t("Durdur", "Stop") : I18n.t("Başlat", "Start")
                                    color: NetworkState.isConnected ? Theme.accent : Theme.textMuted
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: speedBtnMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    enabled: NetworkState.isConnected || NetworkState.speedRunning
                                    onClicked: {
                                        if (NetworkState.speedRunning) NetworkState.cancelSpeedTest()
                                        else NetworkState.startSpeedTest()
                                    }
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            visible: NetworkState.speedPhase !== "idle" && NetworkState.speedPhase !== "cancelled"

                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: I18n.t("Sunucu", "Server"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.preferredWidth: 80 }
                                Text { text: NetworkState.speedEdgeText; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: I18n.t("Gecikme", "Latency"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.preferredWidth: 80 }
                                Text { text: NetworkState.speedPhase === "latency" ? I18n.t("Ölçülüyor...", "Measuring...") : (NetworkState.speedPingMs > 0 ? (NetworkState.speedPingMs.toFixed(1) + " ms") : "—"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.fillWidth: true }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: I18n.t("İndirme", "Download"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.preferredWidth: 80 }
                                Text { text: NetworkState.speedPhase === "download" ? I18n.t("Ölçülüyor...", "Measuring...") : (NetworkState.speedDownloadMbps > 0 ? (NetworkState.speedDownloadMbps.toFixed(1) + " Mbps") : "—"); color: NetworkState.speedDownloadMbps > 0 ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.fillWidth: true }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: I18n.t("Yükleme", "Upload"); color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.preferredWidth: 80 }
                                Text { text: NetworkState.speedPhase === "upload" ? I18n.t("Ölçülüyor...", "Measuring...") : (NetworkState.speedUploadMbps > 0 ? (NetworkState.speedUploadMbps.toFixed(1) + " Mbps") : "—"); color: NetworkState.speedUploadMbps > 0 ? Theme.accent : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; Layout.fillWidth: true }
                            }
                            Text { Layout.fillWidth: true; visible: NetworkState.speedPhase === "success" && NetworkState.speedLastStamp.length > 0; text: I18n.t("Tamamlandı · ", "Completed · ") + NetworkState.speedLastStamp; color: Theme.success; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                            Text { Layout.fillWidth: true; visible: NetworkState.speedErrorText.length > 0; text: NetworkState.speedErrorText; color: Theme.danger; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                        }
                    }

                    Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: Theme.borderSubtle; opacity: 0.5 }

                    // Alt Buton: Gelişmiş Ağ Ayarları
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Theme.radiusButton
                        color: netSettingsMa.containsMouse ? Theme.surfaceHover : Theme.surfaceActive
                        border.color: netSettingsMa.containsMouse ? Theme.accent : Theme.borderSubtle
                        border.width: Theme.borderWidth

                        Text {
                            anchors.centerIn: parent
                            text: I18n.t("Gelişmiş Ağ Ayarları", "Advanced Network Settings")
                            color: Theme.textPrimary
                            font.family: Theme.fontPanelBody
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }

                        MouseArea {
                            id: netSettingsMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                NetworkState.close()
                                NetworkState.openSettings()
                            }
                        }
                    }
                }
            }
        }
    }
}
