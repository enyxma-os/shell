import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * MediaDownloaderTool — Enyxma Kit > Araçlar > Medya İndirici.
 * yt-dlp ile canlı ilerleme, kalite seçimi, panodan yapıştırma ve ffmpeg sıkıştırma.
 */
ColumnLayout {
    id: root
    spacing: 12

    onVisibleChanged: {
        if (visible) ToolsState.refreshRecent()
    }

    // ── Başlık ve Hızlı Eylemler ─────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                text: I18n.t("MEDYA İNDİRİCİ", "MEDIA DOWNLOADER")
                color: Theme.textPrimary
                font.family: StyleTokens.isSolid ? Theme.fontMono : Theme.fontDisplay
                font.pixelSize: Theme.iconSm
                font.bold: true
            }

            Text {
                text: I18n.t("yt-dlp motoru · 1000+ site · ~/Downloads/Enyxma", "yt-dlp engine · 1000+ sites · ~/Downloads/Enyxma")
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
            }
        }

        // Video Sıkıştır (ffmpeg)
        Rectangle {
            implicitWidth: compressRow.implicitWidth + 16
            implicitHeight: 28
            radius: Theme.radiusSmall
            color: ToolsState.isCompressing ? Theme.surfaceActive : (compressMa.containsMouse ? Theme.surfaceHover : Theme.surface2)
            border.width: 1
            border.color: ToolsState.isCompressing ? Theme.accent : Theme.borderSubtle

            RowLayout {
                id: compressRow
                anchors.centerIn: parent
                spacing: 6

                Text {
                    text: "󰈰"
                    color: ToolsState.isCompressing ? Theme.accent : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: ToolsState.isCompressing
                        ? I18n.t("Sıkıştırılıyor...", "Compressing...")
                        : I18n.t("Video Sıkıştır", "Compress Video")
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
            }

            MouseArea {
                id: compressMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: ToolsState.isCompressing ? Qt.ArrowCursor : Qt.PointingHandCursor
                onClicked: ToolsState.compressVideo()
            }
        }

        // Klasörü Aç
        Rectangle {
            implicitWidth: folderRow.implicitWidth + 16
            implicitHeight: 28
            radius: Theme.radiusSmall
            color: folderMa.containsMouse ? Theme.surfaceHover : Theme.surface2
            border.width: 1
            border.color: Theme.borderSubtle

            RowLayout {
                id: folderRow
                anchors.centerIn: parent
                spacing: 6

                Text {
                    text: "󰉋"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                }

                Text {
                    text: I18n.t("Klasör", "Folder")
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
            }

            MouseArea {
                id: folderMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ToolsState.openDownloadsDir()
            }
        }
    }

    // ── URL Giriş Alanı + Panodan Yapıştır ───────────────────────────
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 38
        radius: Theme.radiusSmall
        color: Theme.bgDark
        border.width: 1
        border.color: urlInput.activeFocus ? Theme.borderFocus : Theme.borderSubtle

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 6
            spacing: 8

            Text {
                text: "󰌷"
                color: urlInput.activeFocus ? Theme.accent : Theme.textSecondary
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontPx(14)
            }

            TextInput {
                id: urlInput
                Layout.fillWidth: true
                text: ToolsState.urlText
                onTextChanged: {
                    if (ToolsState.urlText !== text) ToolsState.urlText = text
                }
                color: Theme.textPrimary
                selectionColor: Theme.accent
                selectedTextColor: Theme.accentOn
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                selectByMouse: true
                clip: true

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: urlInput.text.length === 0
                    text: I18n.t("YouTube, X, Reddit, TikTok bağlantısı yapıştır...", "Paste YouTube, X, Reddit, TikTok link...")
                    color: Theme.textMuted
                    font: urlInput.font
                }

                onAccepted: ToolsState.startDownload()
            }

            // Temizle
            Rectangle {
                visible: ToolsState.urlText.length > 0
                width: 24
                height: 24
                radius: Theme.radiusSmall
                color: clearMa.containsMouse ? Theme.surfaceHover : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                }

                MouseArea {
                    id: clearMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ToolsState.urlText = ""
                }
            }

            // Panodan Yapıştır
            Rectangle {
                implicitWidth: pasteLbl.implicitWidth + 16
                implicitHeight: 26
                radius: Theme.radiusSmall
                color: pasteMa.containsMouse ? Theme.surfaceHover : Theme.surface2
                border.width: 1
                border.color: Theme.borderSubtle

                Text {
                    id: pasteLbl
                    anchors.centerIn: parent
                    text: I18n.t("YAPIŞTIR", "PASTE")
                    color: Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }

                MouseArea {
                    id: pasteMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ToolsState.pasteUrl()
                }
            }
        }
    }

    // ── Mod ve Kalite Seçiciler ──────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        // Mod: Video | Ses MP3 | Sessiz
        RowLayout {
            spacing: 6

            Text {
                text: I18n.t("Biçim:", "Mode:")
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            Repeater {
                model: {
                    var _l = I18n.lang
                    return [
                        { id: "auto",  label: I18n.t("Video", "Video") },
                        { id: "audio", label: I18n.t("Ses MP3", "Audio MP3") },
                        { id: "mute",  label: I18n.t("Sessiz", "Mute") }
                    ]
                }

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool sel: ToolsState.dlMode === modelData.id
                    implicitWidth: modeLbl.implicitWidth + 16
                    implicitHeight: 28
                    radius: Theme.radiusSmall
                    color: sel ? Theme.accent : Theme.surface2
                    border.width: 1
                    border.color: sel ? Theme.accent : Theme.borderSubtle

                    Text {
                        id: modeLbl
                        anchors.centerIn: parent
                        text: modelData.label
                        color: sel ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: sel
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ToolsState.dlMode = modelData.id
                    }
                }
            }
        }

        // Kalite: En İyi | 1080p | 720p | 480p
        RowLayout {
            visible: ToolsState.dlMode !== "audio"
            spacing: 6

            Text {
                text: I18n.t("Kalite:", "Quality:")
                color: Theme.textSecondary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
            }

            Repeater {
                model: {
                    var _l = I18n.lang
                    return [
                        { id: "best", label: I18n.t("En İyi", "Best") },
                        { id: "1080", label: "1080p" },
                        { id: "720",  label: "720p" },
                        { id: "480",  label: "480p" }
                    ]
                }

                delegate: Rectangle {
                    required property var modelData
                    readonly property bool sel: ToolsState.dlQuality === modelData.id
                    implicitWidth: qualLbl.implicitWidth + 14
                    implicitHeight: 28
                    radius: Theme.radiusSmall
                    color: sel ? Theme.accent : Theme.surface2
                    border.width: 1
                    border.color: sel ? Theme.accent : Theme.borderSubtle

                    Text {
                        id: qualLbl
                        anchors.centerIn: parent
                        text: modelData.label
                        color: sel ? Theme.accentOn : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: sel
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ToolsState.dlQuality = modelData.id
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }
    }

    // ── İndir / İptal Düğmeleri ──────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Rectangle {
            id: dlBtn
            Layout.fillWidth: true
            implicitHeight: 34
            radius: Theme.radiusSmall
            readonly property bool canStart: ToolsState.urlText.trim().length > 0 && !ToolsState.isDownloading
            color: canStart ? (dlBtnMa.containsMouse ? Theme.accent : Theme.surfaceActive) : Theme.surface2
            border.width: 1
            border.color: canStart ? Theme.accent : Theme.borderSubtle

            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                Text {
                    text: "󰇚"
                    color: dlBtn.canStart ? (dlBtnMa.containsMouse ? Theme.accentOn : Theme.accent) : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontPx(14)
                }

                Text {
                    text: ToolsState.isDownloading
                        ? I18n.t("İNDİRİLİYOR...", "DOWNLOADING...")
                        : I18n.t("İNDİRMEYİ BAŞLAT", "START DOWNLOAD")
                    color: dlBtn.canStart ? (dlBtnMa.containsMouse ? Theme.accentOn : Theme.textPrimary) : Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                    font.letterSpacing: 1
                }
            }

            MouseArea {
                id: dlBtnMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: dlBtn.canStart ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: if (dlBtn.canStart) ToolsState.startDownload()
            }
        }

        Rectangle {
            visible: ToolsState.isDownloading
            implicitWidth: 92
            implicitHeight: 34
            radius: Theme.radiusSmall
            color: cancelMa.containsMouse ? Theme.danger : Theme.surface2
            border.width: 1
            border.color: Theme.danger

            Text {
                anchors.centerIn: parent
                text: I18n.t("İPTAL", "CANCEL")
                color: cancelMa.containsMouse ? Theme.accentOn : Theme.danger
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeXS
                font.bold: true
            }

            MouseArea {
                id: cancelMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ToolsState.cancelDownload()
            }
        }
    }

    // ── Canlı İlerleme ve Durum Kartı ────────────────────────────────
    Rectangle {
        visible: ToolsState.isDownloading || ToolsState.downloadStatus !== ""
        Layout.fillWidth: true
        implicitHeight: progCol.implicitHeight + 16
        radius: Theme.radiusSmall
        color: Theme.bgDark
        border.width: 1
        border.color: ToolsState.isDownloading ? Theme.accent : Theme.borderSubtle

        ColumnLayout {
            id: progCol
            anchors.fill: parent
            anchors.margins: 8
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: ToolsState.downloadStatus
                    color: ToolsState.isDownloading ? Theme.accent : Theme.textPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeSmall
                    font.bold: true
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    visible: ToolsState.downloadDetail !== ""
                    text: ToolsState.downloadDetail
                    color: Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    elide: Text.ElideMiddle
                    Layout.maximumWidth: 260
                }
            }

            Rectangle {
                visible: ToolsState.isDownloading || ToolsState.downloadProgress > 0
                Layout.fillWidth: true
                height: 5
                radius: Theme.radiusSmall
                color: Theme.surface2
                clip: true

                Rectangle {
                    height: parent.height
                    width: Math.max(4, parent.width * ToolsState.downloadProgress)
                    radius: Theme.radiusSmall
                    color: Theme.accent

                    Behavior on width {
                        enabled: !Theme.reduceMotion
                        NumberAnimation { duration: Theme.animFast }
                    }
                }
            }
        }
    }

    // ── Son İndirilenler ─────────────────────────────────────────────
    RowLayout {
        Layout.fillWidth: true
        Layout.topMargin: 4

        Text {
            text: I18n.t("SON İNDİRİLENLER", "RECENT DOWNLOADS")
            color: Theme.textSecondary
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXS
            font.bold: true
            font.letterSpacing: 1.4
            Layout.fillWidth: true
        }

        Text {
            text: I18n.t("YENİLE", "REFRESH")
            color: refreshMa.containsMouse ? Theme.accent : Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeXS
            font.bold: true

            MouseArea {
                id: refreshMa
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: ToolsState.refreshRecent()
            }
        }
    }

    Text {
        visible: ToolsState.recentDownloads.length === 0
        text: I18n.t("Henüz dosya yok. İndirdiğin medya dosyaları burada listelenir.", "No files yet. Downloaded media files appear here.")
        color: Theme.textMuted
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSizeSmall
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 4

        Repeater {
            model: ToolsState.recentDownloads
            delegate: Rectangle {
                id: fileRow
                required property var modelData
                Layout.fillWidth: true
                implicitHeight: 32
                radius: Theme.radiusSmall
                color: fileMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                border.width: 1
                border.color: Theme.borderSubtle

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    spacing: 8

                    Text {
                        text: "󰈙"
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                    }

                    Text {
                        text: fileRow.modelData.name
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeSmall
                        elide: Text.ElideMiddle
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        width: 22
                        height: 22
                        radius: Theme.radiusSmall
                        color: rmMa.containsMouse ? Theme.surfaceActive : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: "✕"
                            color: rmMa.containsMouse ? Theme.danger : Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                        }

                        MouseArea {
                            id: rmMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: ToolsState.removeFile(fileRow.modelData.path)
                        }
                    }
                }

                MouseArea {
                    id: fileMa
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                        right: parent.right
                        rightMargin: 32
                    }
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: ToolsState.openFile(fileRow.modelData.path)
                }
            }
        }
    }
}
