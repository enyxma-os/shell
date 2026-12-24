import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * AudioPanel — Tek Dosyalı PipeWire Ses Karıştırıcı Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-audio"
    isOpen: AudioState.isOpen
    onCloseRequested: AudioState.close()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                isOpen: AudioState.isOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthStandard
                height: Math.min(parent.height - Theme.barHeight - 28, 540)

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰓃"
                        title: I18n.t("Ses Karıştırıcı", "Audio Mixer")
                        onCloseClicked: AudioState.close()
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        spacing: 6

                        Repeater {
                            model: {
                                var _l = I18n.lang
                                return [
                                    { key: "devices", label: I18n.t("Cihazlar", "Devices") },
                                    { key: "apps",    label: I18n.t("Uygulamalar · ", "Applications · ") + AudioState.streams.length }
                                ]
                            }
                            delegate: Rectangle {
                                id: tabBtn
                                required property var modelData
                                readonly property bool active: AudioState.activeTab === modelData.key
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: Theme.radiusButton
                                color: active ? Theme.surfaceActive : (tabMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                border.color: active ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                Text {
                                    anchors.centerIn: parent
                                    text: Theme.uppercaseLabels ? I18n.upper(tabBtn.modelData.label) : tabBtn.modelData.label
                                    color: tabBtn.active ? Theme.accent : Theme.textPrimary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: tabBtn.active
                                }

                                MouseArea {
                                    id: tabMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: AudioState.activeTab = tabBtn.modelData.key
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Flickable {
                            anchors.fill: parent
                            visible: AudioState.activeTab === "devices"
                            contentHeight: devicesCol.height
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds

                            Column {
                                id: devicesCol
                                width: parent.width
                                spacing: 10

                                // Ana Çıkış Kanalı
                                Rectangle {
                                    width: parent.width
                                    height: 70
                                    radius: Theme.radiusButton
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 6

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Rectangle {
                                                implicitWidth: 26
                                                implicitHeight: 24
                                                radius: Theme.radiusSmall
                                                color: AudioState.muted ? Theme.danger : Theme.surface2

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: AudioState.muted ? "󰝟" : "󰕾"
                                                    color: AudioState.muted ? Theme.accentOn : Theme.accent
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: Theme.fontSizeNormal
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: AudioState.toggleMute()
                                                }
                                            }

                                            Text {
                                                text: AudioState.sinkName
                                                color: Theme.textPrimary
                                                font.family: Theme.fontPanelBody
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: true
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: AudioState.muted ? I18n.t("Sessiz", "Muted") : (Math.round(AudioState.volume * 100) + "%")
                                                color: AudioState.muted ? Theme.danger : Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }

                                        EnyxmaSlider {
                                            Layout.fillWidth: true
                                            value: AudioState.volume
                                            accentColor: AudioState.muted ? Theme.danger : Theme.accent
                                            onMoved: (v) => AudioState.setVolume(v)
                                        }
                                    }
                                }

                                // Mikrofon Kanalı
                                Rectangle {
                                    width: parent.width
                                    height: 70
                                    radius: Theme.radiusButton
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 6

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Rectangle {
                                                implicitWidth: 26
                                                implicitHeight: 24
                                                radius: Theme.radiusSmall
                                                color: AudioState.micMuted ? Theme.danger : Theme.surface2

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: AudioState.micMuted ? "󰍭" : "󰍬"
                                                    color: AudioState.micMuted ? Theme.accentOn : Theme.accent
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: Theme.fontSizeNormal
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: AudioState.toggleMicMute()
                                                }
                                            }

                                            Text {
                                                text: AudioState.sourceName
                                                color: Theme.textPrimary
                                                font.family: Theme.fontPanelBody
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: true
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: AudioState.micMuted ? I18n.t("Sessiz", "Muted") : (Math.round(AudioState.micVolume * 100) + "%")
                                                color: AudioState.micMuted ? Theme.danger : Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }

                                        EnyxmaSlider {
                                            Layout.fillWidth: true
                                            value: AudioState.micVolume
                                            accentColor: AudioState.micMuted ? Theme.danger : Theme.accent
                                            onMoved: (v) => AudioState.setMicVolume(v)
                                        }
                                    }
                                }

                                Text {
                                    text: Theme.uppercaseLabels
                                        ? I18n.upper(I18n.t("Çıkış Cihazları", "Output Devices"))
                                        : I18n.t("Çıkış Cihazları", "Output Devices")
                                    color: Theme.textSecondary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                Repeater {
                                    model: AudioState.sinks
                                    delegate: Rectangle {
                                        id: sinkRow
                                        required property var modelData
                                        width: devicesCol.width
                                        height: 36
                                        radius: Theme.radiusButton
                                        color: modelData.isDefault ? Theme.surfaceActive : (sinkMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                        border.color: modelData.isDefault ? Theme.accent : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12
                                            anchors.rightMargin: 12
                                            spacing: 8

                                            Text {
                                                text: sinkRow.modelData.isDefault ? "●" : "○"
                                                color: sinkRow.modelData.isDefault ? Theme.accent : Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }

                                            Text {
                                                text: sinkRow.modelData.name
                                                color: sinkRow.modelData.isDefault ? Theme.textPrimary : Theme.textSecondary
                                                font.family: Theme.fontFamily
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: sinkRow.modelData.isDefault
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: Math.round(sinkRow.modelData.volume * 100) + "%"
                                                color: Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }
                                        }

                                        MouseArea {
                                            id: sinkMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: AudioState.setDefaultNode(sinkRow.modelData.id)
                                        }
                                    }
                                }

                                Text {
                                    text: Theme.uppercaseLabels
                                        ? I18n.upper(I18n.t("Giriş Cihazları", "Input Devices"))
                                        : I18n.t("Giriş Cihazları", "Input Devices")
                                    color: Theme.textSecondary
                                    font.family: Theme.fontPanelBody
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                Repeater {
                                    model: AudioState.sources
                                    delegate: Rectangle {
                                        id: srcRow
                                        required property var modelData
                                        width: devicesCol.width
                                        height: 36
                                        radius: Theme.radiusButton
                                        color: modelData.isDefault ? Theme.surfaceActive : (srcMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                        border.color: modelData.isDefault ? Theme.accent : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 12
                                            anchors.rightMargin: 12
                                            spacing: 8

                                            Text {
                                                text: srcRow.modelData.isDefault ? "●" : "○"
                                                color: srcRow.modelData.isDefault ? Theme.accent : Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }

                                            Text {
                                                text: srcRow.modelData.name
                                                color: srcRow.modelData.isDefault ? Theme.textPrimary : Theme.textSecondary
                                                font.family: Theme.fontFamily
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: srcRow.modelData.isDefault
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: Math.round(srcRow.modelData.volume * 100) + "%"
                                                color: Theme.textMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                            }
                                        }

                                        MouseArea {
                                            id: srcMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: AudioState.setDefaultNode(srcRow.modelData.id)
                                        }
                                    }
                                }
                            }
                        }

                        Item {
                            anchors.fill: parent
                            visible: AudioState.activeTab === "apps"

                            ListView {
                                anchors.fill: parent
                                clip: true
                                spacing: 8
                                boundsBehavior: Flickable.StopAtBounds
                                model: AudioState.streams

                                delegate: Rectangle {
                                    id: streamRow
                                    required property var modelData
                                    width: ListView.view.width
                                    height: 70
                                    radius: Theme.radiusButton
                                    color: Theme.surface1
                                    border.color: Theme.borderSubtle
                                    border.width: Theme.borderWidth

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 6

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8

                                            Rectangle {
                                                implicitWidth: 26
                                                implicitHeight: 24
                                                radius: Theme.radiusSmall
                                                color: streamRow.modelData.muted ? Theme.danger : Theme.surface2

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: streamRow.modelData.muted ? "󰝟" : "󰕾"
                                                    color: streamRow.modelData.muted ? Theme.accentOn : Theme.accent
                                                    font.family: Theme.fontMono
                                                    font.pixelSize: Theme.fontSizeNormal
                                                }

                                                MouseArea {
                                                    anchors.fill: parent
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: AudioState.toggleNodeMute(streamRow.modelData.id)
                                                }
                                            }

                                            Text {
                                                text: streamRow.modelData.name
                                                color: Theme.textPrimary
                                                font.family: Theme.fontPanelBody
                                                font.pixelSize: Theme.fontSizeSmall
                                                font.bold: true
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: streamRow.modelData.muted ? I18n.t("Sessiz", "Muted") : (Math.round(streamRow.modelData.volume * 100) + "%")
                                                color: streamRow.modelData.muted ? Theme.danger : Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }

                                        EnyxmaSlider {
                                            Layout.fillWidth: true
                                            value: streamRow.modelData.volume
                                            accentColor: streamRow.modelData.muted ? Theme.danger : Theme.accent
                                            onMoved: (v) => AudioState.setNodeVolume(streamRow.modelData.id, v)
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: AudioState.streams.length === 0
                                    text: I18n.t("Aktif ses akışı yok", "No active audio streams")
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
}
