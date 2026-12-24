import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * MediaBrowser — Enyxma Ekran Görüntüsü & Kayıt Stüdyosu Merkezi.
 *
 * Solid ve Glass yüzey profillerine tam uyumlu modern galeri.
 * Kapalıyken tembel Loader ile sıfır bellek ve sıfır küçük resim tüketimi.
 */
PanelWindow {
    id: root

    property var modelData
    screen: modelData

    WlrLayershell.namespace: "enyxma-media-browser"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: MediaBrowserState.isOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    visible: MediaBrowserState.isOpen || overlayHost.opacity > 0.0

    Item {
        id: overlayHost
        anchors.fill: parent
        opacity: MediaBrowserState.isOpen ? 1.0 : 0.0

        Behavior on opacity {
            enabled: !Theme.reduceMotion
            NumberAnimation {
                duration: Theme.animNormal
                easing.type: Easing.OutQuint
            }
        }

        Loader {
            id: browserLoader
            anchors.fill: parent
            active: MediaBrowserState.isOpen || overlayHost.opacity > 0.0
            sourceComponent: studioModalComponent
        }
    }

    Component {
        id: studioModalComponent

        Item {
            id: modalRoot
            anchors.fill: parent
            focus: true

            property string filterText: ""
            property int selectedIndex: 0
            property bool confirmDelete: false

            onSelectedIndexChanged: confirmDelete = false

            readonly property var filteredItems: {
                var all = MediaBrowserState.items || []
                var query = String(filterText || "").trim().toLowerCase()
                if (!query) return all
                var res = []
                for (var i = 0; i < all.length; i++) {
                    var item = all[i]
                    var l = String(item.label || "").toLowerCase()
                    var f = String(item.fileName || "").toLowerCase()
                    if (l.indexOf(query) !== -1 || f.indexOf(query) !== -1) {
                        res.push(item)
                    }
                }
                return res
            }

            readonly property var currentItem: (filteredItems.length > 0 && selectedIndex >= 0 && selectedIndex < filteredItems.length)
                ? filteredItems[selectedIndex]
                : null

            onFilteredItemsChanged: {
                if (filteredItems.length === 0) selectedIndex = 0
                else if (selectedIndex >= filteredItems.length) selectedIndex = filteredItems.length - 1
            }

            function moveSelection(delta) {
                if (filteredItems.length === 0) return
                var next = selectedIndex + delta
                if (next < 0) next = 0
                if (next >= filteredItems.length) next = filteredItems.length - 1
                selectedIndex = next
            }

            Component.onCompleted: {
                modalRoot.forceActiveFocus()
            }

            Connections {
                target: MediaBrowserState
                function onIsOpenChanged() {
                    if (MediaBrowserState.isOpen) {
                        modalRoot.filterText = ""
                        modalRoot.selectedIndex = 0
                        modalRoot.confirmDelete = false
                        modalRoot.forceActiveFocus()
                    }
                }
                function onModeChanged() {
                    modalRoot.selectedIndex = 0
                    modalRoot.confirmDelete = false
                }
            }

            Keys.onPressed: (event) => {
                if (event.key === Qt.Key_Escape) {
                    if (modalRoot.confirmDelete) modalRoot.confirmDelete = false
                    else if (modalRoot.filterText.length > 0) modalRoot.filterText = ""
                    else MediaBrowserState.close()
                    event.accepted = true
                } else if (event.key === Qt.Key_Delete) {
                    if (modalRoot.confirmDelete) {
                        if (modalRoot.currentItem) MediaBrowserState.deleteItem(modalRoot.currentItem.rawPath)
                        modalRoot.confirmDelete = false
                    } else if (modalRoot.currentItem) {
                        modalRoot.confirmDelete = true
                    }
                    event.accepted = true
                } else if (event.key === Qt.Key_B && (event.modifiers & Qt.ControlModifier)) {
                    if (modalRoot.currentItem && !modalRoot.currentItem.isVideo) {
                        MediaBrowserState.openInMockupStudio(modalRoot.currentItem.rawPath)
                    }
                    event.accepted = true
                } else if (event.key === Qt.Key_C && (event.modifiers & Qt.ControlModifier)) {
                    if (modalRoot.currentItem) {
                        MediaBrowserState.copyItem(modalRoot.currentItem.rawPath, modalRoot.currentItem.isVideo)
                    }
                    event.accepted = true
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (modalRoot.currentItem) MediaBrowserState.openItem(modalRoot.currentItem.rawPath)
                    event.accepted = true
                } else if (event.key === Qt.Key_Backspace) {
                    if (modalRoot.filterText.length > 0) modalRoot.filterText = modalRoot.filterText.slice(0, -1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
                    modalRoot.moveSelection(-1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
                    modalRoot.moveSelection(1)
                    event.accepted = true
                } else if (event.key === Qt.Key_Tab) {
                    MediaBrowserState.setMode(MediaBrowserState.mode === "videos" ? "screenshots" : "videos")
                    event.accepted = true
                } else if (event.text && event.text.length === 1
                           && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127
                           && !(event.modifiers & Qt.ControlModifier)
                           && !(event.modifiers & Qt.AltModifier)) {
                    modalRoot.filterText += event.text
                    event.accepted = true
                }
            }

            // Karartma Scrim
            Rectangle {
                anchors.fill: parent
                color: Theme.scrim
                opacity: 0.62

                MouseArea {
                    anchors.fill: parent
                    onClicked: MediaBrowserState.close()
                }
            }

            // Ana Stüdyo Kartı
            Rectangle {
                id: studioCard
                anchors.centerIn: parent
                width: Math.min(parent.width - 80, 980)
                height: Math.min(parent.height - 96, 650)
                radius: StyleTokens.isSolid ? 0 : Theme.radiusPanel
                color: Theme.bgPanel
                border.color: Theme.borderSubtle
                border.width: 1
                clip: true

                // Solid üst 2px vurgu çizgisi
                Rectangle {
                    visible: StyleTokens.isSolid
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 2
                    color: Theme.accent
                    z: 5
                }

                // Tıklamaların scrim'e düşmesini engelle
                MouseArea {
                    anchors.fill: parent
                    onWheel: (wheel) => modalRoot.moveSelection(wheel.angleDelta.y < 0 ? 1 : -1)
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 0

                    // ── 1. ÜST BAŞLIK & SEKME ÇUBUĞU ──────────────────────
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 56
                        color: Theme.bgDark

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 18
                            anchors.rightMargin: 16
                            spacing: 10

                            Text {
                                text: StyleTokens.isSolid ? "ENYXMA // MEDYA" : I18n.t("Medya Stüdyosu", "Media Studio")
                                color: StyleTokens.isSolid ? Theme.accent : Theme.textPrimary
                                font.family: Theme.fontDisplay
                                font.pixelSize: Theme.fontSizeNormal
                                font.bold: true
                                font.letterSpacing: StyleTokens.isSolid ? 1.5 : 0.4
                            }

                            // Sekme Geçişi: Ekran Görüntüleri | Ekran Kayıtları
                            RowLayout {
                                spacing: 4

                                Rectangle {
                                    implicitWidth: ssTabTxt.implicitWidth + 20
                                    implicitHeight: 28
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: MediaBrowserState.mode === "screenshots" ? Theme.surfaceActive : (ssTabMa.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.color: MediaBrowserState.mode === "screenshots" ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: ssTabTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("EKRAN GÖRÜNTÜLERİ", "SCREENSHOTS")
                                        color: MediaBrowserState.mode === "screenshots" ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: MediaBrowserState.mode === "screenshots"
                                    }

                                    MouseArea {
                                        id: ssTabMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: MediaBrowserState.setMode("screenshots")
                                    }
                                }

                                Rectangle {
                                    implicitWidth: vidTabTxt.implicitWidth + 20
                                    implicitHeight: 28
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: MediaBrowserState.mode === "videos" ? Theme.surfaceActive : (vidTabMa.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.color: MediaBrowserState.mode === "videos" ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: vidTabTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("KAYITLAR", "RECORDINGS")
                                        color: MediaBrowserState.mode === "videos" ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: MediaBrowserState.mode === "videos"
                                    }

                                    MouseArea {
                                        id: vidTabMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: MediaBrowserState.setMode("videos")
                                    }
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Canlı Filtre Rozeti
                            Rectangle {
                                visible: modalRoot.filterText.length > 0
                                implicitWidth: fltTxt.implicitWidth + 16
                                implicitHeight: 26
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                                color: Theme.surface1
                                border.color: Theme.accent
                                border.width: 1

                                Text {
                                    id: fltTxt
                                    anchors.centerIn: parent
                                    text: "󰍉 " + modalRoot.filterText
                                    color: Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }
                            }

                            // Hızlı Eylemler: Yeni Ekran Alıntısı & Kayıt Stüdyosu
                            Rectangle {
                                implicitWidth: newShotTxt.implicitWidth + 18
                                implicitHeight: 28
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                color: newShotMa.containsMouse ? Theme.accent : Theme.surface1
                                border.color: Theme.accent
                                border.width: 1

                                Text {
                                    id: newShotTxt
                                    anchors.centerIn: parent
                                    text: I18n.t("+ YENİ ALINTI", "+ NEW SHOT")
                                    color: newShotMa.containsMouse ? Theme.accentOn : Theme.accent
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: newShotMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: MediaBrowserState.newScreenshot()
                                }
                            }

                            Rectangle {
                                implicitWidth: recBtnTxt.implicitWidth + 18
                                implicitHeight: 28
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                color: recBtnMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: recBtnMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                border.width: 1

                                Text {
                                    id: recBtnTxt
                                    anchors.centerIn: parent
                                    text: I18n.t("● KAYIT", "● RECORD")
                                    color: recBtnMa.containsMouse ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeXS
                                    font.bold: true
                                }

                                MouseArea {
                                    id: recBtnMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: MediaBrowserState.openRecordStudio()
                                }
                            }

                            // Kapat Düğmesi
                            Rectangle {
                                width: 28
                                height: 28
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                border.color: closeMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "×"
                                    color: closeMa.containsMouse ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.iconSm
                                }

                                MouseArea {
                                    id: closeMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: MediaBrowserState.close()
                                }
                            }
                        }

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 1
                            color: Theme.borderSubtle
                        }
                    }

                    // ── 2. ANA ÖNİZLEME SAHNESİ ───────────────────────────
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        // Boş Durum
                        ColumnLayout {
                            anchors.centerIn: parent
                            spacing: 10
                            visible: modalRoot.filteredItems.length === 0

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: MediaBrowserState.mode === "videos" ? "󰕧" : "󰄀"
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontPx(36)
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: modalRoot.filterText.length > 0
                                    ? (I18n.t("Eşleşen dosya yok: ", "No matching files: ") + modalRoot.filterText)
                                    : (MediaBrowserState.mode === "videos"
                                       ? I18n.t("Henüz ekran kaydı yok — ~/Videos/Recordings", "No recordings yet — ~/Videos/Recordings")
                                       : I18n.t("Henüz ekran görüntüsü yok — ~/Pictures/Screenshots", "No screenshots yet — ~/Pictures/Screenshots"))
                                color: Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                            }
                        }

                        // Önizleme + Eylem Çubuğu
                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 18
                            spacing: 12
                            visible: modalRoot.currentItem !== null

                            // Büyük Önizleme Çerçevesi
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusWidget
                                color: Theme.bgDark
                                border.color: modalRoot.confirmDelete ? Theme.danger : Theme.borderSubtle
                                border.width: 1
                                clip: true

                                Image {
                                    id: mainPreview
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    visible: modalRoot.currentItem && !modalRoot.currentItem.isVideo
                                    source: (modalRoot.currentItem && !modalRoot.currentItem.isVideo) ? modalRoot.currentItem.filePath : ""
                                    fillMode: Image.PreserveAspectFit
                                    asynchronous: true
                                    cache: true
                                    smooth: true
                                }

                                // Video Kartı (video dosyaları için temiz önizleme yüzeyi)
                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: 10
                                    visible: modalRoot.currentItem && modalRoot.currentItem.isVideo

                                    Rectangle {
                                        Layout.alignment: Qt.AlignHCenter
                                        width: 64
                                        height: 64
                                        radius: StyleTokens.isSolid ? 0 : 32
                                        color: Theme.surface1
                                        border.color: Theme.accent
                                        border.width: 1

                                        Text {
                                            anchors.centerIn: parent
                                            text: "▶"
                                            color: Theme.accent
                                            font.pixelSize: Theme.fontPx(22)
                                        }
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: modalRoot.currentItem ? modalRoot.currentItem.fileName : ""
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontPx(14)
                                        font.bold: true
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: I18n.t("Oynatmak için Enter veya tıkla", "Press Enter or click to play")
                                        color: Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (modalRoot.currentItem) MediaBrowserState.openItem(modalRoot.currentItem.rawPath)
                                    }
                                }

                                // Toast Geri Bildirimi
                                Rectangle {
                                    visible: MediaBrowserState.toastText.length > 0
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 12
                                    implicitWidth: toastTxt.implicitWidth + 20
                                    implicitHeight: 28
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: Theme.bgPanel
                                    border.color: Theme.accent
                                    border.width: 1

                                    Text {
                                        id: toastTxt
                                        anchors.centerIn: parent
                                        text: MediaBrowserState.toastText
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }
                                }
                            }

                            // Dosya Bilgisi + Tek Tık Eylem Düğmeleri
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        text: modalRoot.currentItem ? modalRoot.currentItem.fileName : ""
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: modalRoot.currentItem
                                            ? (modalRoot.currentItem.label + "  ·  " + modalRoot.currentItem.sizeText + "  ·  " + (modalRoot.selectedIndex + 1) + "/" + modalRoot.filteredItems.length)
                                            : ""
                                        color: Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }
                                }

                                // Kopyala (Ctrl+C)
                                Rectangle {
                                    implicitWidth: cpTxt.implicitWidth + 18
                                    implicitHeight: 30
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: cpMa.containsMouse ? Theme.accent : Theme.surface1
                                    border.color: cpMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: cpTxt
                                        anchors.centerIn: parent
                                        text: (modalRoot.currentItem && modalRoot.currentItem.isVideo)
                                            ? I18n.t("YOLU KOPYALA", "COPY PATH")
                                            : I18n.t("GÖRSELİ KOPYALA", "COPY IMAGE")
                                        color: cpMa.containsMouse ? Theme.accentOn : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: cpMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: if (modalRoot.currentItem) MediaBrowserState.copyItem(modalRoot.currentItem.rawPath, modalRoot.currentItem.isVideo)
                                    }
                                }

                                // Stüdyoda Düzenle (Ctrl+B — yalnızca görseller)
                                Rectangle {
                                    visible: modalRoot.currentItem && !modalRoot.currentItem.isVideo
                                    implicitWidth: edTxt.implicitWidth + 18
                                    implicitHeight: 30
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: edMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                    border.color: edMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: edTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("DÜZENLE", "ANNOTATE")
                                        color: edMa.containsMouse ? Theme.accent : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: edMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: if (modalRoot.currentItem) MediaBrowserState.openInMockupStudio(modalRoot.currentItem.rawPath)
                                    }
                                }

                                // Klasörü Aç
                                Rectangle {
                                    implicitWidth: dirTxt.implicitWidth + 16
                                    implicitHeight: 30
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: dirMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                    border.color: dirMa.containsMouse ? Theme.accent : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: dirTxt
                                        anchors.centerIn: parent
                                        text: I18n.t("KLASÖR", "FOLDER")
                                        color: dirMa.containsMouse ? Theme.accent : Theme.textSecondary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                    }

                                    MouseArea {
                                        id: dirMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: MediaBrowserState.openFolder()
                                    }
                                }

                                // 2 Aşamalı Silme (Del)
                                Rectangle {
                                    implicitWidth: delTxt.implicitWidth + 16
                                    implicitHeight: 30
                                    radius: StyleTokens.isSolid ? 0 : Theme.radiusButton
                                    color: modalRoot.confirmDelete ? Theme.danger : (delMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.color: (modalRoot.confirmDelete || delMa.containsMouse) ? Theme.danger : Theme.borderSubtle
                                    border.width: 1

                                    Text {
                                        id: delTxt
                                        anchors.centerIn: parent
                                        text: modalRoot.confirmDelete ? I18n.t("EMİN MİSİN?", "CONFIRM?") : I18n.t("SİL", "TRASH")
                                        color: modalRoot.confirmDelete ? Theme.textPrimary : (delMa.containsMouse ? Theme.danger : Theme.textSecondary)
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: modalRoot.confirmDelete
                                    }

                                    MouseArea {
                                        id: delMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (modalRoot.confirmDelete) {
                                                if (modalRoot.currentItem) MediaBrowserState.deleteItem(modalRoot.currentItem.rawPath)
                                                modalRoot.confirmDelete = false
                                            } else {
                                                modalRoot.confirmDelete = true
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // ── 3. ALT FİLM ŞERİDİ (EN YENİDEN EN ESKİYE) ────────
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 112
                        color: Theme.bgDark
                        visible: modalRoot.filteredItems.length > 0

                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 1
                            color: Theme.borderSubtle
                        }

                        ListView {
                            id: thumbStrip
                            anchors.fill: parent
                            anchors.margins: 12
                            orientation: ListView.Horizontal
                            spacing: 10
                            clip: true
                            model: modalRoot.filteredItems
                            currentIndex: modalRoot.selectedIndex

                            onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                            delegate: Rectangle {
                                id: thumbCard
                                required property var modelData
                                required property int index
                                readonly property bool selected: modalRoot.selectedIndex === thumbCard.index

                                width: 136
                                height: thumbStrip.height
                                radius: StyleTokens.isSolid ? 0 : Theme.radiusSmall
                                color: Theme.surface1
                                border.width: thumbCard.selected ? 2 : 1
                                border.color: thumbCard.selected ? Theme.accent : (thumbMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle)
                                clip: true

                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 2
                                    visible: !thumbCard.modelData.isVideo
                                    source: !thumbCard.modelData.isVideo ? thumbCard.modelData.filePath : ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: true
                                    sourceSize.width: 160
                                    sourceSize.height: 96
                                }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    width: parent.width - 12
                                    spacing: 4
                                    visible: thumbCard.modelData.isVideo

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: "▶"
                                        color: thumbCard.selected ? Theme.accent : Theme.textSecondary
                                        font.pixelSize: Theme.fontSizeLarge
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignHCenter
                                        text: thumbCard.modelData.fileName
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
                                        elide: Text.ElideMiddle
                                    }
                                }

                                MouseArea {
                                    id: thumbMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: modalRoot.selectedIndex = thumbCard.index
                                    onDoubleClicked: MediaBrowserState.openItem(thumbCard.modelData.rawPath)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
