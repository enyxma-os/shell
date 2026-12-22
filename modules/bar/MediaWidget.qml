import QtQuick
import QtQuick.Layouts
import "../../services"
import "../../widgets"

EnyxmaPill {
    id: root

    // Sadece müzik çalarken veya aktif medya varken görünür
    visible: MediaState.hasMedia
    opacity: MediaState.hasMedia ? 1.0 : 0.0

    Behavior on opacity {
        enabled: !Theme.reduceMotion
        NumberAnimation {
            duration: Theme.animNormal
            easing.type: Easing.OutQuint
        }
    }

    implicitHeight: 24
    implicitWidth: 44

    onClicked: MediaState.toggle()

    // Hover desteği (istemsiz hızlı mouse geçişlerini engellemek için 150ms debounce)
    Timer {
        id: hoverOpenTimer
        interval: 150
        repeat: false
        onTriggered: {
            if (mouseArea.containsMouse) {
                MediaState.setHovered(true)
            }
        }
    }

    mouseArea.hoverEnabled: true
    mouseArea.onEntered: hoverOpenTimer.restart()
    mouseArea.onExited: {
        hoverOpenTimer.stop()
        MediaState.setHovered(false)
    }

    RowLayout {
        spacing: Theme.spacingXS
        Layout.alignment: Qt.AlignVCenter

        // Mini Kapak veya Müzik İkonu
        Item {
            implicitWidth: 16
            implicitHeight: 16

            Rectangle {
                anchors.fill: parent
                radius: StyleTokens.isSolid ? 0 : 4
                color: Theme.surface2
                clip: true

                Image {
                    anchors.fill: parent
                    source: MediaState.artUrl
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    visible: status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    visible: MediaState.artUrl === ""
                    text: "󰝚"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }
            }
        }

        // Canlı Mini Ritim Dalgaları (sabit kutu — üst çubukta yatay/dikey kayma yapmaz)
        Item {
            implicitWidth: 10
            implicitHeight: 14
            width: 10
            height: 14
            Layout.alignment: Qt.AlignVCenter

            property int phase: 0

            Timer {
                interval: 120
                repeat: true
                running: root.visible && MediaState.isPlaying && !Theme.reduceMotion
                onTriggered: parent.phase = (parent.phase + 1) % 6
            }

            Repeater {
                model: 3
                delegate: Rectangle {
                    required property int index
                    x: index * 4
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 1
                    width: 2
                    radius: 1
                    color: Theme.accent
                    height: {
                        if (!MediaState.isPlaying) return 3
                        var p = (parent.phase + index * 2) % 6
                        return [3, 8, 12, 6, 10, 5][p]
                    }

                    Behavior on height {
                        enabled: !Theme.reduceMotion
                        NumberAnimation {
                            duration: 110
                            easing.type: Easing.OutQuad
                        }
                    }
                }
            }
        }
    }
}
