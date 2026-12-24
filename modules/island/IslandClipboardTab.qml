import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import "../../services"

/**
 * IslandClipboardTab — Akilli cliphist pano gecmisi sekmesi.
 *
 * - Yalnizca Pano sekmesi acildiginda cliphist list okur (arka planda sifir tarama).
 * - Enyxma Lens ile kopyalanan #HEX renkleri canli renk kutusuyla gosterir.
 * - Tumu / Renkler / Linkler filtreleri ve anlik arama destekler.
 */
ColumnLayout {
    id: root
    spacing: 8

    readonly property bool solid: StyleTokens.isSolid
    readonly property int r: solid ? 0 : Theme.radiusSmall

    property var allItems: []
    property string query: ""
    property string activeFilter: "all" // all | colors | links
    property string copiedId: ""
    property bool loading: false

    readonly property var filteredItems: {
        var q = String(root.query || "").trim().toLowerCase()
        var out = []
        for (var i = 0; i < root.allItems.length; i++) {
            var it = root.allItems[i]
            if (root.activeFilter === "colors" && !it.isColor) continue
            if (root.activeFilter === "links" && !it.isUrl) continue
            if (q.length > 0 && it.preview.toLowerCase().indexOf(q) < 0) continue
            out.push(it)
            if (out.length >= 40) break
        }
        return out
    }

    function refresh() {
        if (listProc.running) return
        root.loading = true
        listProc.running = true
    }

    function copyEntry(entry) {
        if (!entry || !entry.id) return
        root.copiedId = entry.id
        copiedReset.restart()
        Quickshell.execDetached(["enyxma-cliphist", "copy", String(entry.id)])
    }

    function wipeAll() {
        Quickshell.execDetached(["cliphist", "wipe"])
        root.allItems = []
    }

    onVisibleChanged: {
        if (visible) refresh()
    }
    Component.onCompleted: {
        if (visible) refresh()
    }

    Timer {
        id: copiedReset
        interval: 1500
        onTriggered: root.copiedId = ""
    }

    Process {
        id: listProc
        running: false
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false
                var lines = String(this.text || "").split("\n")
                var parsed = []
                var hexRe = /^#[0-9a-fA-F]{6}$/
                for (var i = 0; i < lines.length && parsed.length < 80; i++) {
                    var ln = lines[i]
                    if (!ln) continue
                    var tabIdx = ln.indexOf("\t")
                    if (tabIdx <= 0) continue
                    var id = ln.slice(0, tabIdx).trim()
                    var preview = ln.slice(tabIdx + 1).trim()
                    if (!id || !preview) continue
                    var isBinary = preview.indexOf("[[ binary data") === 0
                    var isColor = !isBinary && hexRe.test(preview)
                    var isUrl = !isBinary && (preview.indexOf("http://") === 0 || preview.indexOf("https://") === 0)
                    parsed.push({
                        id: id,
                        preview: preview,
                        isBinary: isBinary,
                        isColor: isColor,
                        isUrl: isUrl
                    })
                }
                root.allItems = parsed
            }
        }
        onExited: root.loading = false
    }

    // Ust arama + filtre + temizle cubugu
    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        // Arama kutusu
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 30
            radius: root.r
            color: Theme.bgDark
            border.width: 1
            border.color: searchInput.activeFocus ? Theme.accent : Theme.borderSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 8
                spacing: 6

                Text {
                    text: "󰍉"
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.iconSm
                }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeNormal
                    clip: true
                    selectByMouse: true
                    onTextChanged: root.query = text
                    Keys.onReturnPressed: {
                        if (root.filteredItems.length > 0) root.copyEntry(root.filteredItems[0])
                    }
                    Keys.onEnterPressed: {
                        if (root.filteredItems.length > 0) root.copyEntry(root.filteredItems[0])
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: searchInput.text.length === 0
                        text: I18n.t("Panoda ara...", "Search clipboard...")
                        color: Theme.textMuted
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                    }
                }
            }
        }

        // Filtre cipleri
        Repeater {
            model: [
                { id: "all",    label: I18n.t("Tümü", "All") },
                { id: "colors", label: I18n.t("Renkler", "Colors") },
                { id: "links",  label: I18n.t("Linkler", "Links") }
            ]
            delegate: Rectangle {
                id: fChip
                required property var modelData
                readonly property bool active: root.activeFilter === modelData.id
                implicitHeight: 30
                implicitWidth: fLbl.implicitWidth + 16
                radius: root.r
                color: active ? Theme.accent : (fMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                border.width: 0

                Text {
                    id: fLbl
                    anchors.centerIn: parent
                    text: fChip.modelData.label
                    color: fChip.active ? Theme.accentOn : Theme.textSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: fChip.active
                }

                MouseArea {
                    id: fMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.activeFilter = fChip.modelData.id
                }
            }
        }

        // Yenile
        Rectangle {
            implicitWidth: 30; implicitHeight: 30
            radius: root.r
            color: refMa.containsMouse ? Theme.surfaceHover : Theme.surface1
            border.width: 0
            Text { anchors.centerIn: parent; text: "󰑐"; color: Theme.textSecondary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal }
            MouseArea { id: refMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.refresh() }
        }

        // Temizle
        Rectangle {
            implicitWidth: clrTxt.implicitWidth + 14; implicitHeight: 30
            radius: root.r
            color: clrMa.containsMouse ? Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.22) : Theme.surface1
            border.width: 0
            Text {
                id: clrTxt
                anchors.centerIn: parent
                text: I18n.upper(I18n.t("Temizle", "Clear"))
                color: clrMa.containsMouse ? Theme.danger : Theme.textSecondary
                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
            }
            MouseArea { id: clrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.wipeAll() }
        }
    }

    // Pano listesi
    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: root.solid ? 0 : Theme.radiusCard
        color: Theme.bgDark
        border.width: 0
        clip: true

        Text {
            anchors.centerIn: parent
            visible: !root.loading && root.filteredItems.length === 0
            text: root.allItems.length === 0
                ? I18n.t("Pano geçmişi boş", "Clipboard history is empty")
                : I18n.t("Eşleşen kayıt bulunamadı", "No matching entries")
            color: Theme.textMuted
            font.family: Theme.fontMono
            font.pixelSize: Theme.fontSizeSmall
        }

        ListView {
            id: clipList
            anchors.fill: parent
            anchors.margins: 6
            spacing: 4
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.filteredItems

            delegate: Rectangle {
                id: rowItem
                required property var modelData
                readonly property bool justCopied: root.copiedId === modelData.id
                width: clipList.width
                height: Theme.scaled(36)
                radius: root.r
                color: justCopied
                    ? Qt.rgba(Theme.success.r, Theme.success.g, Theme.success.b, 0.18)
                    : (rowMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                border.width: 0

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    // Renk kutusu (Enyxma Lens #HEX kopyalari) veya tip ikonu
                    Rectangle {
                        visible: rowItem.modelData.isColor
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18
                        radius: root.solid ? 0 : 4
                        color: rowItem.modelData.isColor ? rowItem.modelData.preview : Theme.accent
                        border.width: 1
                        border.color: Theme.borderSubtle
                    }

                    Text {
                        visible: !rowItem.modelData.isColor
                        text: rowItem.modelData.isBinary ? "󰋩" : (rowItem.modelData.isUrl ? "󰌷" : "󰅌")
                        color: rowItem.modelData.isUrl ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.iconSm
                    }

                    Text {
                        Layout.fillWidth: true
                        text: rowItem.modelData.isBinary
                            ? I18n.t("Görsel / ikili pano kaydı", "Image / binary clipboard entry")
                            : rowItem.modelData.preview
                        color: rowItem.modelData.isUrl ? Theme.accent : Theme.textPrimary
                        font.family: (rowItem.modelData.isColor || rowItem.modelData.isUrl) ? Theme.fontMono : Theme.fontFamily
                        font.pixelSize: Theme.fontSizeSmall
                        font.bold: rowItem.modelData.isColor
                        elide: Text.ElideRight
                    }

                    Text {
                        text: rowItem.justCopied ? I18n.t("✓ KOPYALANDI", "✓ COPIED") : I18n.t("KOPYALA", "COPY")
                        color: rowItem.justCopied ? Theme.success : (rowMa.containsMouse ? Theme.accent : Theme.textMuted)
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontSizeXS
                        font.bold: true
                    }
                }

                MouseArea {
                    id: rowMa
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.copyEntry(rowItem.modelData)
                }
            }
        }
    }
}
