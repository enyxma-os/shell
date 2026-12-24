import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * ContainerPanel — Docker / Podman Konteyner İzleyici Paneli.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-containers"
    isOpen: ContainerState.isOpen
    onCloseRequested: ContainerState.close()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                isOpen: ContainerState.isOpen
                anchorSide: "right"
                cardWidth: StyleTokens.panelWidthStandard
                height: Math.min(parent.height - Theme.barHeight - 28, 500)

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Theme.spacingSmall

                    EnyxmaPanelHeader {
                        icon: "󰡨"
                        title: I18n.t("Konteynerler", "Containers")
                        subtitle: (ContainerState.engine !== "" && ContainerState.engine !== "none") ? ContainerState.engine : ""
                        onCloseClicked: ContainerState.close()

                        Rectangle {
                            visible: ContainerState.engine !== "none"
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: refMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                            border.color: refMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: "↻"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            MouseArea {
                                id: refMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: ContainerState.refresh()
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 90
                            visible: ContainerState.engine === "none"
                            radius: Theme.radiusButton
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: I18n.t("Docker veya Podman kurulu değil", "Docker or Podman is not installed")
                                color: Theme.textSecondary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }

                        ListView {
                            anchors.fill: parent
                            visible: ContainerState.engine !== "none"
                            clip: true
                            spacing: 6
                            boundsBehavior: Flickable.StopAtBounds
                            model: ContainerState.containers

                            delegate: Rectangle {
                                id: cRow
                                required property var modelData
                                readonly property bool isBusy: ContainerState.busyId === modelData.id
                                width: ListView.view.width
                                height: 60
                                radius: Theme.radiusButton
                                color: modelData.running ? Theme.surfaceActive : Theme.surface1
                                border.color: modelData.running ? Theme.accent : Theme.borderSubtle
                                border.width: Theme.borderWidth

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 12
                                    anchors.rightMargin: 10
                                    spacing: 10

                                    Rectangle {
                                        width: 8
                                        height: 8
                                        radius: Math.min(4, Theme.radiusPill)
                                        color: cRow.modelData.running ? Theme.success : Theme.textMuted
                                    }

                                    Column {
                                        Layout.fillWidth: true
                                        spacing: 2

                                        Text {
                                            width: parent.width
                                            text: cRow.modelData.name
                                            color: Theme.textPrimary
                                            font.family: Theme.fontPanelBody
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            width: parent.width
                                            text: cRow.modelData.image + " · " + cRow.modelData.status
                                            color: Theme.textSecondary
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
                                        border.color: cRow.modelData.running ? Theme.danger : Theme.accent
                                        border.width: Theme.borderWidth

                                        Text {
                                            id: actTxt
                                            anchors.centerIn: parent
                                            text: cRow.isBusy ? "…" : (cRow.modelData.running ? I18n.t("Durdur", "Stop") : I18n.t("Başlat", "Start"))
                                            color: cRow.modelData.running ? Theme.danger : Theme.accent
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
                                                if (cRow.modelData.running) ContainerState.stopContainer(cRow.modelData.id)
                                                else ContainerState.startContainer(cRow.modelData.id)
                                            }
                                        }
                                    }

                                    Rectangle {
                                        visible: cRow.modelData.running
                                        implicitWidth: 26
                                        implicitHeight: 26
                                        radius: Theme.radiusSmall
                                        color: rstMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                                        border.color: rstMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                        border.width: Theme.borderWidth

                                        Text {
                                            anchors.centerIn: parent
                                            text: "↻"
                                            color: Theme.textPrimary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeSmall
                                        }

                                        MouseArea {
                                            id: rstMa
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: ContainerState.restartContainer(cRow.modelData.id)
                                        }
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: ContainerState.containers.length === 0
                                text: ContainerState.lastError !== "" ? ContainerState.lastError : I18n.t("Konteyner bulunamadı", "No containers found")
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
