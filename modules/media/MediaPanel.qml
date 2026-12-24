import Quickshell
import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

/**
 * MediaPanel — Ortak EnyxmaOverlayWindow + EnyxmaPopupCard Üzerinde
 * Tek Dosyalı Medya Oynatıcı Kartı.
 */
EnyxmaOverlayWindow {
    id: root

    panelNamespace: "enyxma-media-panel"
    isOpen: MediaState.isPanelOpen
    onCloseRequested: MediaState.close()

    contentComponent: Component {
        Item {
            anchors.fill: parent

            EnyxmaPopupCard {
                id: mainCard
                isOpen: MediaState.isPanelOpen
                anchorSide: "left"
                cardWidth: StyleTokens.panelWidthStandard
                contentHeight: contentCol.implicitHeight

                HoverHandler {
                    onHoveredChanged: MediaState.setHovered(hovered)
                }

                ColumnLayout {
                    id: contentCol
                    anchors {
                        top: parent.top
                        left: parent.left
                        right: parent.right
                    }
                    spacing: Theme.spacingMedium

                    // 1. Üst Bilgi & Rozetler
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSmall

                        Rectangle {
                            implicitHeight: 22
                            implicitWidth: playerRow.implicitWidth + 14
                            radius: Math.min(height / 2, Theme.radiusPill)
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth

                            RowLayout {
                                id: playerRow
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    text: {
                                        var id = (MediaState.identity || "").toLowerCase()
                                        if (id.indexOf("chrom") !== -1 || id.indexOf("brave") !== -1 || id.indexOf("fire") !== -1) return "󰈹"
                                        if (id.indexOf("spot") !== -1) return "󰓇"
                                        if (id.indexOf("mpv") !== -1 || id.indexOf("vlc") !== -1) return "󰕼"
                                        return "󰝚"
                                    }
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                }

                                Text {
                                    text: MediaState.identity || I18n.t("Medya", "Media")
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            implicitHeight: 22
                            implicitWidth: sinkRow.implicitWidth + 14
                            radius: Math.min(height / 2, Theme.radiusPill)
                            color: Theme.surface1
                            border.color: Theme.borderSubtle
                            border.width: Theme.borderWidth
                            Layout.maximumWidth: 160

                            RowLayout {
                                id: sinkRow
                                anchors.centerIn: parent
                                spacing: 4

                                Text {
                                    text: AudioState.sinkName.toLowerCase().indexOf("head") !== -1 ? "󰋋" : "󰓃"
                                    color: Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                }

                                Text {
                                    text: AudioState.sinkName
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    elide: Text.ElideRight
                                    Layout.maximumWidth: 120
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            implicitWidth: 26
                            implicitHeight: 26
                            radius: Theme.radiusSmall
                            color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                            border.color: closeMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: Theme.closeGlyph
                                color: closeMa.containsMouse ? Theme.accent : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }

                            MouseArea {
                                id: closeMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MediaState.close()
                            }
                        }
                    }

                    // 2. Hero: Albüm Kapağı + Parça Bilgisi + Ritim
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingMedium

                        Item {
                            implicitWidth: 88
                            implicitHeight: 88

                            Rectangle {
                                anchors.fill: parent
                                anchors.margins: -2
                                radius: StyleTokens.isSolid ? 0 : (Theme.radiusCard + 2)
                                color: Theme.accent
                                opacity: MediaState.isPlaying ? 0.22 : 0.08
                                scale: MediaState.isPlaying ? 1.04 : 1.0

                                Behavior on scale {
                                    enabled: !Theme.reduceMotion
                                    NumberAnimation { duration: Theme.animNormal; easing.type: Easing.OutQuint }
                                }
                                Behavior on opacity {
                                    enabled: !Theme.reduceMotion
                                    NumberAnimation { duration: Theme.animNormal }
                                }
                            }

                            Rectangle {
                                id: coverFrame
                                anchors.fill: parent
                                radius: Theme.radiusCard
                                color: Theme.surface1
                                border.color: Theme.borderSubtle
                                border.width: Theme.borderWidth
                                clip: true

                                Image {
                                    id: coverImg
                                    anchors.fill: parent
                                    source: MediaState.artUrl
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: true
                                    visible: status === Image.Ready
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: MediaState.artUrl === "" || coverImg.status !== Image.Ready
                                    text: "󰝚"
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontPx(36)
                                    opacity: 0.65
                                }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true

                                Text {
                                    text: MediaState.isPlaying ? I18n.t("OYNATILIYOR", "PLAYING") : I18n.t("DURAKLATILDI", "PAUSED")
                                    color: MediaState.isPlaying ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall - 1
                                    font.bold: true
                                    font.letterSpacing: 1.5
                                }

                                Item { Layout.fillWidth: true }

                                Row {
                                    id: liveEqBars
                                    spacing: 2
                                    Layout.alignment: Qt.AlignVCenter
                                    property real phase: 0.0

                                    Timer {
                                        interval: 100
                                        repeat: true
                                        running: MediaState.isPlaying && MediaState.isPanelOpen
                                        onTriggered: liveEqBars.phase = (liveEqBars.phase + 1) % 8
                                    }

                                    Repeater {
                                        model: 5
                                        delegate: Rectangle {
                                            required property int index
                                            width: 3
                                            radius: StyleTokens.isSolid ? 0 : 1.5
                                            color: Theme.accent
                                            height: {
                                                if (!MediaState.isPlaying) return 3
                                                var p = (liveEqBars.phase + index * 2) % 8
                                                return [4, 12, 16, 7, 14, 9, 5, 11][p]
                                            }
                                            Behavior on height {
                                                enabled: !Theme.reduceMotion
                                                NumberAnimation { duration: 90; easing.type: Easing.OutQuad }
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                text: MediaState.trackTitle.length > 0 ? MediaState.trackTitle : I18n.t("Parça Çalmıyor", "Nothing Playing")
                                color: Theme.textPrimary
                                font.family: Theme.fontPanelBody
                                font.pixelSize: Theme.fontSizeNormal + 1
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: MediaState.artist.length > 0 ? MediaState.artist : (MediaState.hasMedia ? I18n.t("Bilinmeyen Sanatçı", "Unknown Artist") : "—")
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                visible: MediaState.album.length > 0
                                text: MediaState.album
                                color: Theme.textMuted
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall - 1
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // 3. Zaman Çubuğu & Scrubber
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 3

                        EnyxmaSlider {
                            Layout.fillWidth: true
                            value: MediaState.curLen > 0 ? Math.min(1.0, MediaState.shownPos / MediaState.curLen) : 0.0
                            onMoved: (v) => MediaState.seekToFraction(v)
                        }

                        RowLayout {
                            Layout.fillWidth: true

                            Text {
                                text: MediaState.formatTime(MediaState.shownPos)
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall - 1
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: MediaState.formatTime(MediaState.curLen)
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall - 1
                            }
                        }
                    }

                    // 4. Oynatma Kontrolleri
                    RowLayout {
                        Layout.alignment: Qt.AlignHCenter
                        spacing: 16

                        Rectangle {
                            implicitWidth: 36
                            implicitHeight: 36
                            radius: Math.min(18, Theme.radiusPill)
                            color: prevMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: prevMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: "󰒮"
                                color: prevMa.containsMouse ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeNormal
                            }

                            MouseArea {
                                id: prevMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MediaState.previous()
                            }
                        }

                        Rectangle {
                            implicitWidth: 46
                            implicitHeight: 46
                            radius: Math.min(23, Theme.radiusPill)
                            color: Theme.accent

                            Text {
                                anchors.centerIn: parent
                                text: MediaState.isPlaying ? "󰏤" : "󰐊"
                                color: Theme.accentOn
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontPx(22)
                                font.bold: true
                            }

                            MouseArea {
                                id: playMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MediaState.togglePlayPause()
                            }
                        }

                        Rectangle {
                            implicitWidth: 36
                            implicitHeight: 36
                            radius: Math.min(18, Theme.radiusPill)
                            color: nextMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.color: nextMa.containsMouse ? Theme.accent : Theme.borderSubtle
                            border.width: Theme.borderWidth

                            Text {
                                anchors.centerIn: parent
                                text: "󰒭"
                                color: nextMa.containsMouse ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeNormal
                            }

                            MouseArea {
                                id: nextMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: MediaState.next()
                            }
                        }
                    }

                    // 5. Oynatıcı Ses Seviyesi
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Theme.spacingSmall

                        Text {
                            text: {
                                if (AudioState.muted) return "󰝟"
                                if (MediaState.playerVolume < 0.3) return "󰕿"
                                if (MediaState.playerVolume < 0.7) return "󰖀"
                                return "󰕾"
                            }
                            color: AudioState.muted ? Theme.danger : Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            Layout.alignment: Qt.AlignVCenter
                        }

                        EnyxmaSlider {
                            Layout.fillWidth: true
                            value: MediaState.playerVolume
                            accentColor: Theme.textSecondary
                            onMoved: (v) => MediaState.setPlayerVolume(v)
                        }

                        Text {
                            text: Math.round(MediaState.playerVolume * 100) + "%"
                            color: Theme.textSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall - 1
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}
