import QtQuick
import QtQuick.Layouts
import Quickshell
import "Singletons"

/**
 * LensResultCard — Enyxma Lens (OCR / Hibrit Çeviri / AI Açıklama / QR / Renk) sonuç kartı.
 *
 * - OCR + Hibrit Çeviri: Orijinal / Çeviri sekmeleri, Hızlı Çevrimiçi (TWP tarzı),
 *   %100 Çevrimdışı Argos Translate (tek tık dil paketi kurulumu) ve Yerel Ollama AI açıklaması.
 * - QR: çözülen veri, URL ise tek tıkla tarayıcıda açma + pano kopyası.
 * - Renk: büyük canlı örnek kutusu + 5 renkli palet + HEX / RGB / HSL tek tık kopyalama.
 */
Item {
    id: card

    property bool busy: false
    property string busyLabel: ""
    property bool translateBusy: false
    property string translateBusyLabel: ""
    property bool argosInstalling: false
    property string targetLang: "tr"
    property var result: null
    property string copiedTag: ""
    property int selectedColorIndex: 0
    property string textView: "original" // original | translated

    onResultChanged: {
        selectedColorIndex = 0;
        if (card.result && card.result.initialView === "translated" && card.result.translated) {
            textView = "translated";
        } else if (card.result && card.result.translateOk && card.result.translated) {
            textView = "translated";
        } else {
            textView = "original";
        }
    }

    signal copyTextRequested(string text, string tag)
    signal openUrlRequested(string url)
    signal translateRequested(string text, string engine, string targetLang)
    signal installArgosRequested(string text, string targetLang)
    signal targetLangToggled(string targetLang)
    signal retryRequested()
    signal closeRequested()

    readonly property bool isOk: !!card.result && card.result.ok === true
    readonly property string kind: card.result ? String(card.result.kind || "") : ""
    readonly property string resultText: card.result ? String(card.result.text || "") : ""
    readonly property string translatedText: (card.result && card.result.translated) ? String(card.result.translated) : ""
    readonly property bool hasTranslation: card.translatedText.length > 0
    readonly property string translateLabel: (card.result && card.result.translateLabel) ? String(card.result.translateLabel) : ""
    readonly property string translateError: (card.result && card.result.translateError) ? String(card.result.translateError) : ""
    readonly property bool needsArgosModel: !!(card.result && card.result.needsModel)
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
        width: card.kind === "ocr" ? Theme.scaled(720) : Theme.scaled(500)
        implicitWidth: width
        implicitHeight: Math.min(Theme.scaled(680), contentCol.implicitHeight + 36)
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
            spacing: 12

            // Üst başlık
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: (card.hasTranslation && card.textView === "translated") ? "󰗊" : "󰚀"
                    color: Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.iconMd
                }

                Text {
                    Layout.fillWidth: true
                    text: {
                        if (card.busy) return Theme.t("ENYXMA LENS · TARANIYOR", "ENYXMA LENS · SCANNING");
                        if (card.kind === "ocr") {
                            if (card.hasTranslation && card.textView === "translated") {
                                return Theme.t("ENYXMA LENS · ÇEVİRİ", "ENYXMA LENS · TRANSLATE");
                            }
                            return Theme.t("ENYXMA LENS · METİN", "ENYXMA LENS · TEXT");
                        }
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
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    font.letterSpacing: Theme.isSolid ? 1.2 : 0.3
                }

                Rectangle {
                    visible: card.isOk && !card.busy
                    implicitWidth: autoCopiedTxt.implicitWidth + 14
                    implicitHeight: 24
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
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 28
                    Layout.preferredHeight: 28
                    radius: Theme.radiusSmall
                    color: closeMa.containsMouse ? Theme.surfaceHover : "transparent"
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        anchors.centerIn: parent
                        text: Theme.isSolid ? "×" : "✕"
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeNormal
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
                Layout.preferredHeight: 90

                Column {
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: card.busyLabel || Theme.t("Seçili alan çözümleniyor...", "Analyzing selection...")
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                        font.bold: true
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Theme.t("PP-OCRv6 yerel metin motoru çalışıyor", "Running local PP-OCRv6 engine")
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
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
                    font.pixelSize: Theme.fontSizeNormal
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            // ── OCR METİN + HİBRİT ÇEVİRİ SONUCU ──────────────────────
            ColumnLayout {
                visible: !card.busy && card.isOk && card.kind === "ocr"
                Layout.fillWidth: true
                spacing: 10

                // Orijinal / Çeviri sekme seçici (çeviri varsa)
                RowLayout {
                    visible: card.hasTranslation
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: [
                            { id: "translated", label: card.targetLang === "en" ? Theme.t("İNGİLİZCE ÇEVİRİ", "ENGLISH TRANSLATION") : Theme.t("TÜRKÇE ÇEVİRİ", "TURKISH TRANSLATION") },
                            { id: "original",   label: Theme.t("ORİJİNAL METİN", "ORIGINAL TEXT") }
                        ]
                        delegate: Rectangle {
                            id: viewTab
                            required property var modelData
                            readonly property bool active: card.textView === modelData.id
                            implicitWidth: vtLbl.implicitWidth + 18
                            implicitHeight: 28
                            radius: Theme.radiusSmall
                            color: active ? Theme.accent : (vtMa.containsMouse ? Theme.surfaceHover : Theme.surface1)

                            Text {
                                id: vtLbl
                                anchors.centerIn: parent
                                text: viewTab.modelData.label
                                color: viewTab.active ? Theme.accentOn : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            MouseArea {
                                id: vtMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.textView = viewTab.modelData.id
                            }
                        }
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        visible: card.translateLabel.length > 0 && card.textView === "translated"
                        text: card.translateLabel
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }

                // Ana metin alanı
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.max(125, Math.min(280, activeEditorHeight + 24))
                    radius: Theme.radiusSmall
                    color: Theme.bgDark
                    border.width: 1
                    border.color: (card.hasTranslation && card.textView === "translated") ? Theme.accent : Theme.borderSubtle
                    clip: true

                    readonly property real activeEditorHeight: card.textView === "translated" && card.hasTranslation
                        ? transEdit.contentHeight
                        : ocrEdit.contentHeight

                    Flickable {
                        anchors.fill: parent
                        anchors.margins: 12
                        contentWidth: width
                        contentHeight: card.textView === "translated" && card.hasTranslation
                            ? transEdit.contentHeight
                            : ocrEdit.contentHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        HoverHandler { cursorShape: Qt.IBeamCursor }

                        TextEdit {
                            id: ocrEdit
                            visible: !(card.textView === "translated" && card.hasTranslation)
                            width: parent.width
                            text: card.resultText
                            color: Theme.textPrimary
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.accentOn
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeNormal
                            wrapMode: TextEdit.Wrap
                            selectByMouse: true
                        }

                        TextEdit {
                            id: transEdit
                            visible: card.textView === "translated" && card.hasTranslation
                            width: parent.width
                            text: card.translatedText
                            color: Theme.textPrimary
                            selectionColor: Theme.accent
                            selectedTextColor: Theme.accentOn
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontPx(15)
                            wrapMode: TextEdit.Wrap
                            selectByMouse: true
                        }
                    }
                }

                // Çeviri yükleniyor veya hata / Argos model indirme barı
                Rectangle {
                    visible: card.translateBusy || card.argosInstalling || card.translateError.length > 0
                    Layout.fillWidth: true
                    implicitHeight: trStatRow.implicitHeight + 16
                    radius: Theme.radiusSmall
                    color: card.translateError.length > 0
                        ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.14)
                        : Qt.rgba(Theme.accent.r, Theme.accent.g, Theme.accent.b, 0.14)
                    border.width: 1
                    border.color: card.translateError.length > 0 ? Theme.danger : Theme.accent

                    RowLayout {
                        id: trStatRow
                        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 12; rightMargin: 12 }
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            text: card.argosInstalling
                                ? Theme.t("Çevrimdışı Argos EN↔TR dil paketi indiriliyor (~50 MB)...", "Downloading offline Argos EN↔TR language pack (~50 MB)...")
                                : (card.translateBusy
                                    ? (card.translateBusyLabel || Theme.t("Çevriliyor...", "Translating..."))
                                    : card.translateError)
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            visible: card.needsArgosModel && !card.argosInstalling && !card.translateBusy
                            implicitWidth: dlArgosTxt.implicitWidth + 16
                            implicitHeight: 28
                            radius: Theme.radiusSmall
                            color: dlArgosMa.containsMouse ? Theme.accent : Theme.bgDark
                            border.width: 1
                            border.color: Theme.accent

                            Text {
                                id: dlArgosTxt
                                anchors.centerIn: parent
                                text: Theme.t("Paketi İndir (~50 MB)", "Download Pack (~50 MB)")
                                color: dlArgosMa.containsMouse ? Theme.accentOn : Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: true
                            }

                            MouseArea {
                                id: dlArgosMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: card.installArgosRequested(ocrEdit.text, card.targetLang)
                            }
                        }
                    }
                }

                // Hibrit Çeviri Motor Çubuğu: Hızlı Çevir (TWP) · Çevrimdışı (Argos) · AI Açıkla (Ollama) · TR/EN
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(36)
                        radius: Theme.radiusSmall
                        opacity: (card.translateBusy || card.argosInstalling) ? 0.55 : 1.0
                        color: onlMa.containsMouse ? Theme.accent : Theme.surface1
                        border.width: 1
                        border.color: Theme.accent

                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "󰗊"
                                color: onlMa.containsMouse ? Theme.accentOn : Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.iconSm
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Theme.t("Hızlı Çevir", "Quick Translate")
                                color: onlMa.containsMouse ? Theme.accentOn : Theme.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: onlMa
                            anchors.fill: parent
                            enabled: !card.translateBusy && !card.argosInstalling
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.translateRequested(ocrEdit.text, "online", card.targetLang)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(36)
                        radius: Theme.radiusSmall
                        opacity: (card.translateBusy || card.argosInstalling) ? 0.55 : 1.0
                        color: argMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.width: 1
                        border.color: Theme.borderSubtle

                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "󰖪"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.iconSm
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Theme.t("Çevrimdışı Argos", "Offline Argos")
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: argMa
                            anchors.fill: parent
                            enabled: !card.translateBusy && !card.argosInstalling
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.translateRequested(ocrEdit.text, "argos", card.targetLang)
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: Theme.scaled(36)
                        radius: Theme.radiusSmall
                        opacity: (card.translateBusy || card.argosInstalling) ? 0.55 : 1.0
                        color: olMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                        border.width: 1
                        border.color: Theme.borderSubtle

                        Row {
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "󰚩"
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.iconSm
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: Theme.t("AI İle Açıkla", "Explain w/ AI")
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: olMa
                            anchors.fill: parent
                            enabled: !card.translateBusy && !card.argosInstalling
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: card.translateRequested(ocrEdit.text, "ollama", card.targetLang)
                        }
                    }

                    // Hedef dil değiştirici (TR ↔ EN)
                    Rectangle {
                        implicitWidth: langFlipTxt.implicitWidth + 18
                        implicitHeight: Theme.scaled(36)
                        radius: Theme.radiusSmall
                        color: langFlipMa.containsMouse ? Theme.surfaceHover : Theme.bgDark
                        border.width: 1
                        border.color: Theme.borderSubtle

                        Text {
                            id: langFlipTxt
                            anchors.centerIn: parent
                            text: card.targetLang === "en" ? "→ EN" : "→ TR"
                            color: Theme.accent
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            font.bold: true
                        }

                        MouseArea {
                            id: langFlipMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var nextLang = card.targetLang === "en" ? "tr" : "en";
                                card.targetLangToggled(nextLang);
                            }
                        }
                    }
                }

                // Alt sayaçlar
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        readonly property string shownTxt: (card.textView === "translated" && card.hasTranslation) ? transEdit.text : ocrEdit.text
                        readonly property int charCount: shownTxt.length
                        readonly property int wordCount: shownTxt.trim().length > 0 ? shownTxt.trim().split(/\s+/).length : 0
                        text: wordCount + " " + Theme.t("kelime", "words") + "  ·  " + charCount + " " + Theme.t("karakter", "chars")
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        visible: !!(card.result && card.result.engine)
                        text: (card.result && card.result.engine ? String(card.result.engine) : "")
                            + (card.result && card.result.confidence ? ("  ·  %" + card.result.confidence) : "")
                        color: Theme.accent
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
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
                        font.pixelSize: Theme.fontSizeNormal
                        wrapMode: Text.WrapAnywhere
                    }
                }
            }

            // ── RENK YAKALAYICI VE PALET SONUCU ───────────────────────
            ColumnLayout {
                visible: !card.busy && card.isOk && card.kind === "color"
                Layout.fillWidth: true
                spacing: 12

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
                                    font.pixelSize: Theme.fontSizeXS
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
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                        Layout.preferredWidth: 32
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: colRow.modelData.val
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                        font.bold: true
                                    }

                                    Text {
                                        text: colRow.copied ? "✓" : Theme.t("KOPYALA", "COPY")
                                        color: colRow.copied ? Theme.success : Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeXS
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
                        font.pixelSize: Theme.fontSizeXS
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
                        font.pixelSize: Theme.fontSizeXS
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
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }

                    MouseArea {
                        id: cpyMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            var payload = card.kind === "ocr"
                                ? ((card.textView === "translated" && card.hasTranslation) ? transEdit.text : ocrEdit.text)
                                : card.resultText;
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
                        font.pixelSize: Theme.fontSizeXS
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
