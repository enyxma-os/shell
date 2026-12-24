import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandMediaTab — Tam genislikli Medya ve 24 Bantli Canli PipeWire CAVA Studyosu.
 */
Item {
    id: root

    readonly property bool solid: StyleTokens.isSolid
    readonly property int r: solid ? 0 : Theme.radiusCard

    // Aktif medya yoksa sade bos durum
    ColumnLayout {
        visible: !MediaState.hasMedia
        anchors.centerIn: parent
        spacing: 8

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "󰝚"
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontPx(36)
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: I18n.t("Şu an aktif medya oynatıcı yok", "No active media player")
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeNormal
            font.bold: true
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: I18n.t("Bir video veya müzik başlattığında 24 bantlı canlı spektrum otomatik devreye girer", "Start any music or video to activate the 24-band live spectrum")
            color: Theme.textMuted
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSizeSmall
        }
    }

    // Aktif medya varken: Sol kapak + Sag bilgi, 24 bant CAVA, ilerleme ve kontroller
    RowLayout {
        visible: MediaState.hasMedia
        anchors.fill: parent
        spacing: 16

        // Sol: Buyuk album kapagi + canli enerji halesi
        Item {
            Layout.preferredWidth: 144
            Layout.fillHeight: true

            Item {
                anchors.centerIn: parent
                width: 132
                height: 132

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -3
                    radius: root.solid ? 0 : (root.r + 3)
                    color: Theme.accent
                    opacity: MediaState.isPlaying ? Math.min(0.40, 0.12 + CavaState.energy * 0.45) : 0.06
                    Behavior on opacity { enabled: !Theme.reduceMotion; NumberAnimation { duration: 100 } }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: root.r
                    color: Theme.surface1
                    border.width: 0
                    clip: true

                    Image {
                        id: bigArt
                        anchors.fill: parent
                        source: MediaState.artUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        cache: true
                        visible: status === Image.Ready
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: MediaState.artUrl === "" || bigArt.status !== Image.Ready
                        text: "󰝚"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontPx(44)
                        opacity: 0.7
                    }
                }
            }
        }

        // Sag: Rozetler, baslik, 24 bant CAVA, scrubber ve kontroller
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 8

            // Oynatici ve cikis rozetleri
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitHeight: Theme.scaled(24)
                    implicitWidth: srcTxt.implicitWidth + 16
                    radius: root.solid ? 0 : Theme.scaled(12)
                    color: Theme.surface1
                    border.width: 0

                    Text {
                        id: srcTxt
                        anchors.centerIn: parent
                        text: "󰝚 " + (MediaState.identity || I18n.t("Medya", "Media"))
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }

                Rectangle {
                    implicitHeight: Theme.scaled(24)
                    implicitWidth: Math.min(Theme.scaled(200), sinkTxt.implicitWidth + 16)
                    radius: root.solid ? 0 : Theme.scaled(12)
                    color: Theme.surface1
                    border.width: 0

                    Text {
                        id: sinkTxt
                        anchors.centerIn: parent
                        width: parent.width - 12
                        text: "󰓃 " + AudioState.sinkName
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeXS
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: MediaState.isPlaying ? I18n.t("● CANLI", "● LIVE") : I18n.t("❚❚ DURAKLATILDI", "❚❚ PAUSED")
                    color: MediaState.isPlaying ? Theme.accent : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
            }

            // Parca ve sanatci
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: MediaState.trackTitle || MediaState.identity || I18n.t("Bilinmeyen Parça", "Unknown Track")
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: MediaState.artist || MediaState.album || ""
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                    elide: Text.ElideRight
                    visible: text.length > 0
                }
            }

            // 24 BANTLI TAM GENISLIK CANLI PIPEWIRE CAVA SPEKTRUMU
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 54
                radius: root.solid ? 0 : 10
                color: Theme.bgDark
                border.width: 0
                clip: true

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    anchors.topMargin: 6
                    anchors.bottomMargin: 6
                    spacing: 4

                    Repeater {
                        model: CavaState.barCount
                        delegate: Item {
                            required property int index
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                radius: root.solid ? 0 : 2
                                color: Theme.accent
                                readonly property real lvl: (MediaState.isPlaying && CavaState.active) ? CavaState.levelAt(index) : 0
                                opacity: 0.35 + (lvl / 100.0) * 0.65
                                height: Math.max(4, Math.round((lvl / 100.0) * parent.height))

                                Behavior on height {
                                    enabled: !Theme.reduceMotion
                                    NumberAnimation { duration: 60; easing.type: Easing.OutQuad }
                                }
                            }
                        }
                    }
                }
            }

            // Ilerleme cubugu (scrubber)
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: MediaState.formatTime(MediaState.shownPos)
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }

                Item {
                    id: seekBar
                    Layout.fillWidth: true
                    implicitHeight: 16

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: root.solid ? 0 : 2
                        color: Theme.surface2

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            color: Theme.accent
                            width: MediaState.curLen > 0
                                ? Math.max(0, Math.min(parent.width, (MediaState.shownPos / MediaState.curLen) * parent.width))
                                : 0
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: MediaState.canSeek ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: (m) => {
                            if (MediaState.canSeek && seekBar.width > 0) {
                                MediaState.seekToFraction(m.x / seekBar.width)
                            }
                        }
                    }
                }

                Text {
                    text: MediaState.formatTime(MediaState.curLen)
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }
            }

            // Oynatma ve ses kontrolleri
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitWidth: 34; implicitHeight: 34
                    radius: root.solid ? 0 : 17
                    color: pMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.width: 0
                    opacity: MediaState.canGoPrevious ? 1.0 : 0.4
                    Text { anchors.centerIn: parent; text: "󰒮"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                    MouseArea { id: pMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.previous() }
                }

                Rectangle {
                    implicitWidth: 44; implicitHeight: 34
                    radius: root.solid ? 0 : 17
                    color: ppMa.containsMouse ? Qt.lighter(Theme.accent, 1.1) : Theme.accent
                    Text { anchors.centerIn: parent; text: MediaState.isPlaying ? "󰏤" : "󰐊"; color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontPx(17); font.bold: true }
                    MouseArea { id: ppMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.togglePlayPause() }
                }

                Rectangle {
                    implicitWidth: 34; implicitHeight: 34
                    radius: root.solid ? 0 : 17
                    color: nMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.width: 0
                    opacity: MediaState.canGoNext ? 1.0 : 0.4
                    Text { anchors.centerIn: parent; text: "󰒭"; color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm }
                    MouseArea { id: nMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: MediaState.next() }
                }

                Item { Layout.fillWidth: true }

                // Sistem sesi kaydiricisi
                Text {
                    text: AudioState.muted ? "󰝟" : "󰕾"
                    color: AudioState.muted ? Theme.danger : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.iconSm
                }

                Item {
                    id: volBar
                    Layout.preferredWidth: 110
                    implicitHeight: 16

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: root.solid ? 0 : 2
                        color: Theme.surface2

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            color: AudioState.muted ? Theme.danger : Theme.accent
                            width: Math.max(0, Math.min(parent.width, AudioState.volume * parent.width))
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onPressed: (m) => AudioState.setVolume(Math.max(0, Math.min(1, m.x / volBar.width)))
                        onPositionChanged: (m) => { if (pressed) AudioState.setVolume(Math.max(0, Math.min(1, m.x / volBar.width))) }
                    }
                }

                Text {
                    text: Math.round(AudioState.volume * 100) + "%"
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    Layout.preferredWidth: Theme.scaled(38)
                    horizontalAlignment: Text.AlignRight
                }
            }
        }
    }
}
