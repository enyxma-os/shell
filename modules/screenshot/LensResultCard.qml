import QtQuick
import QtQuick.Layouts
import Quickshell
import "Singletons"

/**
 * LensResultCard — Enyxma Lens (OCR / QR / Renk) etkileşimli sonuç kartı.
 *
 * - OCR: düzenlenebilir/seçilebilir metin önizlemesi, karakter/kelime sayacı, otomatik pano kopyası
 * - QR: çözülen veri, URL ise tek tıkla tarayıcıda açma + pano kopyası
 * - Renk: büyük canlı örnek kutusu + HEX / RGB / HSL tek tık kopyalama çipleri
 */
Item {
    id: card

    property bool busy: false
    property string busyLabel: ""
    property var result: null
    property string copiedTag: ""
    property int selectedColorIndex: 0

    onResultChanged: selectedColorIndex = 0

    signal copyTextRequested(string text, string tag)
    signal openUrlRequested(string url)
    signal retryRequested()
    signal closeRequested()

    readonly property bool isOk: !!card.result && card.result.ok === true
    readonly property string kind: card.result ? String(card.result.kind || "") : ""
    readonly property string resultText: card.result ? String(card.result.text || "") : ""
    readonly property string errorText: card.result ? String(card.result.error || "") : ""
    readonly property var colorPalette: (card.result && card.kind === "color" && Array.isArray(card.result.palette) && card.result.palette.length > 0)
        ? card.result.palette
        : ((card.result && card.kind === "color" && card.result.hex)
            ? [{ hex: String(card.result.hex), rgb: String(card.result.rgb || ""), hsl: String(card.result.hsl || ""), pct: 100 }]
            : [])
    readonly property var activeColorObj: (colorPalette.length > 0)
        ? colorPalette[Math.max(0, Math.min(selectedColorIndex, colorPalette.length - 1))]
        : null

    implicitWidth: panel.implicitWidth
    implicitHeight: panel.implicitHeight

    Timer {
        id: copiedResetTimer
        interval: 1800
        onTriggered: card.copiedTag = ""
    }

    function triggerCopy(val, tag) {
        if (!val) return;
        card.copiedTag = tag || "text";
        copiedResetTimer.restart();
        card.copyTextRequested(val, card.copiedTag);
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: card.kind === "ocr" ? 560 : 460
        implicitWidth: width
        implicitHeight: Math.min(540, contentCol.implicitHeight + 36)
        radius: Theme.radiusPanel
        color: Theme.bgPanel
        border.width: 1
        border.color: card.busy ? Theme.borderFocus : (card.isOk ? Theme.borderFocus : Theme.danger)
        clip: true

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.ArrowCursor
            onClicked: {}
        }

        // Solid profil üst 2 px vurgu çizgisi
        Rectangle {
            visible: Theme.isSolid
            anchors { top: parent.top; left: parent.left; right: parent.right }
            height: 2
            color: (!card.busy && !card.isOk && card.result) ? Theme.danger : Theme.accent
        }

        ColumnLayout {
            id: contentCol
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                topMargin: 18
                leftMargin: 20
                rightMargin: 20
            }
            spacing: 14

            // Üst başlık
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: "✦"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                }

                Text {
                    Layout.fillWidth: true
                    text: {
                        if (card.busy) return Theme.t("ENYXMA LENS · TARANIYOR", "ENYXMA LENS · SCANNING");
                        if (card.kind === "ocr") return Theme.t("ENYXMA LENS · METİN", "ENYXMA LENS · TEXT");
                        if (card.kind === "qr") return Theme.t("ENYXMA LENS · QR / BARKOD", "ENYXMA LENS · QR / BARCODE");
                        if (card.kind === "color") {
                            return card.colorPalette.length > 1
                                ? Theme.t("ENYXMA LENS · RENK PALETİ", "ENYXMA LENS · COLOR PALETTE")
                                : Theme.t("ENYXMA LENS · RENK YAKALAYICI", "ENYXMA LENS · COLOR PICKER");
                        }
                        return "ENYXMA LENS";
                    }
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: Theme.isSolid ? 1.4 : 0.3
                }

                Rectangle {
                    visible: card.isOk && !card.busy
                    implicitWidth: autoCopiedTxt.implicitWidth + 12
                    implicitHeight: 22
                    radius: Theme.radiusSmall
                    color: Qt.rgba(Theme.success.r, Theme.success.g, Theme.success.b, 0.16)
                    border.width: 1
                    border.color: Theme.success

                    Text {
                        id: autoCopiedTxt
                        anchors.centerIn: parent
                        text: card.copiedTag !== ""
                            ? Theme.t("✓ KOPYALANDI", "✓ COPIED")
                            : Theme.t("✓ PANODA", "✓ IN CLIPBOARD")
                        color: Theme.success
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 26
                    Layout.preferredHeight: 26
                    radius: Theme.radiusSmall
                    color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        anchors.centerIn: parent
                        text: Theme.isSolid ? "×" : "✕"
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.bold: true
                    }

                    MouseArea {
                        id: closeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.closeRequested()
                    }
                }
            }

            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

            // Yükleniyor durumu
            Item {
                visible: card.busy
                Layout.fillWidth: true
                Layout.preferredHeight: 84

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: card.busyLabel || Theme.t("Seçili alan çözümleniyor...", "Analyzing selection...")
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Theme.t("Çevrimdışı motor çalışıyor — bulut bağlantısı yok", "Running offline engine — zero cloud calls")
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }
                }
            }

            // Hata durumu
            Rectangle {
                visible: !card.busy && !!card.result && !card.isOk
                Layout.fillWidth: true
                implicitHeight: errTxt.implicitHeight + 24
                radius: Theme.radiusSmall
                color: Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.12)
                border.width: 1
                border.color: Theme.danger

                Text {
                    id: errTxt
                    anchors.centerIn: parent
                    width: parent.width - 24
                    text: card.errorText || Theme.t("Sonuç bulunamadı", "No result found")
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            // ── OCR METİN SONUCU ──────────────────────────────────────
            ColumnLayout {
                visible: !card.busy && card.isOk && card.kind === "ocr"
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(110, Math.min(280, ocrEdit.contentHeight + 24))
                    radius: Theme.radiusSmall
                    color: Theme.bgDark
                    border.width: 1
                    border.color: Theme.borderSubtle
                    clip: true

                    Flickable {
                        anchors.fill: parent
                        anchors.margins: 10
                        contentWidth: width
                        contentHeight: ocrEdit.contentHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        HoverHandler { cursorShape: Qt.IBeamCursor }

                        TextEdit {
                            id: ocrEdit
                            width: parent.width
                            text: card.resultText
                            color: Theme.textPrimary
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.accentOn
                            font.family: Theme.fontMono
                            font.pixelSize: 12
                            wrapMode: TextEdit.Wrap
                            selectByMouse: true
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        readonly property int charCount: ocrEdit.text.length
                        readonly property int wordCount: ocrEdit.text.trim().length > 0 ? ocrEdit.text.trim().split(/\s+/).length : 0
                        text: wordCount + " " + Theme.t("kelime", "words") + "  ·  " + charCount + " " + Theme.t("karakter", "chars")
                        color: Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        visible: !!(card.result && card.result.engine)
                        text: (card.result && card.result.engine ? String(card.result.engine) : "")
                            + (card.result && card.result.confidence ? ("  ·  %" + card.result.confidence) : "")
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
            }

            // ── QR / BARKOD SONUCU ────────────────────────────────────
            ColumnLayout {
                visible: !card.busy && card.isOk && card.kind === "qr"
                Layout.fillWidth: true
                spacing: 10

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Math.min(180, qrTxt.implicitHeight + 24)
                    radius: Theme.radiusSmall
                    color: Theme.bgDark
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: qrTxt
                        anchors.fill: parent
                        anchors.margins: 12
                        text: card.resultText
                        color: (card.result && card.result.isUrl) ? Theme.accent : Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        wrapMode: Text.WrapAnywhere
                    }
                }
            }

            // ── RENK YAKALAYICI VE PALET SONUCU ───────────────────────
            ColumnLayout {
                visible: !card.busy && card.isOk && card.kind === "color"
                Layout.fillWidth: true
                spacing: 12

                // Alan seçildiyse çıkarılan en baskın 5 renk paleti
                RowLayout {
                    visible: card.colorPalette.length > 1
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: card.colorPalette

                        delegate: Rectangle {
                            id: swTile
                            required property var modelData
                            required property int index
                            readonly property bool selected: card.selectedColorIndex === index
                            Layout.fillWidth: true
                            implicitHeight: 54
                            radius: Theme.radiusSmall
                            color: Theme.bgDark
                            border.width: selected ? 2 : 1
                            border.color: selected ? Theme.accent : (swMa.containsMouse ? Theme.borderFocus : Theme.borderSubtle)

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 4
                                spacing: 3

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    radius: Theme.isSolid ? 0 : 3
                                    color: swTile.modelData.hex || Theme.accent
                                    border.width: 1
                                    border.color: Theme.borderSubtle
                                }

                                Text {
                                    Layout.fillWidth: true
                                    horizontalAlignment: Text.AlignHCenter
                                    text: swTile.modelData.hex || ""
                                    color: swTile.selected ? Theme.accent : Theme.textSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 9
                                    font.bold: swTile.selected
                                }
                            }

                            MouseArea {
                                id: swMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    card.selectedColorIndex = swTile.index;
                                    card.triggerCopy(swTile.modelData.hex, "HEX");
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 14

                    Rectangle {
                        Layout.preferredWidth: 88
                        Layout.preferredHeight: 88
                        radius: Theme.radiusSmall
                        color: (card.activeColorObj && card.activeColorObj.hex) ? card.activeColorObj.hex : Theme.accent
                        border.width: 1
                        border.color: Theme.borderSubtle
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: card.activeColorObj
                                ? [
                                    { tag: "HEX", val: String(card.activeColorObj.hex || "") },
                                    { tag: "RGB", val: String(card.activeColorObj.rgb || "") },
                                    { tag: "HSL", val: String(card.activeColorObj.hsl || "") }
                                ]
                                : []

                            delegate: Rectangle {
                                id: colRow
                                required property var modelData
                                readonly property bool copied: card.copiedTag === modelData.tag
                                Layout.fillWidth: true
                                implicitHeight: 28
                                radius: Theme.radiusSmall
                                color: colRow.copied
                                    ? Qt.rgba(Theme.success.r, Theme.success.g, Theme.success.b, 0.20)
                                    : (colMa.containsMouse ? Theme.surfaceHover : Theme.bgDark)
                                border.width: 1
                                border.color: colRow.copied ? Theme.success : (colMa.containsMouse ? Theme.accent : Theme.borderSubtle)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    Text {
                                        text: colRow.modelData.tag
                                        color: Theme.textMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        font.bold: true
                                        Layout.preferredWidth: 32
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: colRow.modelData.val
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    Text {
                                        text: colRow.copied ? "✓" : Theme.t("KOPYALA", "COPY")
                                        color: colRow.copied ? Theme.success : Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                }

                                MouseArea {
                                    id: colMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: card.triggerCopy(colRow.modelData.val, colRow.modelData.tag)
                                }
                            }
                        }
                    }
                }
            }

            // ── Alt Eylem Düğmeleri ───────────────────────────────────
            RowLayout {
                visible: !card.busy
                Layout.fillWidth: true
                spacing: 8

                Rectangle {
                    implicitWidth: retryTxt.implicitWidth + 20
                    implicitHeight: 34
                    radius: Theme.radiusSmall
                    color: retryMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: retryTxt
                        anchors.centerIn: parent
                        text: Theme.t("TEKRAR SEÇ", "SELECT AGAIN")
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: retryMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.retryRequested()
                    }
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    visible: card.isOk && card.kind === "qr" && !!(card.result && card.result.isUrl)
                    implicitWidth: urlTxt.implicitWidth + 20
                    implicitHeight: 34
                    radius: Theme.radiusSmall
                    color: urlMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                    border.width: 1
                    border.color: Theme.accent

                    Text {
                        id: urlTxt
                        anchors.centerIn: parent
                        text: Theme.t("BAĞLANTIYI AÇ", "OPEN URL")
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: urlMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.openUrlRequested(card.resultText)
                    }
                }

                Rectangle {
                    visible: card.isOk && card.kind !== "color"
                    implicitWidth: cpyTxt.implicitWidth + 22
                    implicitHeight: 34
                    radius: Theme.radiusSmall
                    color: cpyMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.90)
                    border.width: 1
                    border.color: Theme.accent

                    Text {
                        id: cpyTxt
                        anchors.centerIn: parent
                        text: Theme.t("KOPYALA VE KAPAT", "COPY & CLOSE")
                        color: Theme.accentOn
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: cpyMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var payload = card.kind === "ocr" ? ocrEdit.text : card.resultText;
                            card.triggerCopy(payload, "final");
                            card.closeRequested();
                        }
                    }
                }

                Rectangle {
                    visible: !card.isOk || card.kind === "color"
                    implicitWidth: doneTxt.implicitWidth + 22
                    implicitHeight: 34
                    radius: Theme.radiusSmall
                    color: doneMa.containsMouse ? Theme.accent : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.90)
                    border.width: 1
                    border.color: Theme.accent

                    Text {
                        id: doneTxt
                        anchors.centerIn: parent
                        text: Theme.t("TAMAM", "DONE")
                        color: Theme.accentOn
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: doneMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.closeRequested()
                    }
                }
            }
        }
    }
}
