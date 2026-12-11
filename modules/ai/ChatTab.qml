import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../services"

/**
 * ChatTab — Thornhill ana etkileşim yüzeyi.
 * - Canlı servis şeridi (Thornhill UDS · Ollama · Localmind · Bağlam)
 * - Thornhill S1 Refleks Aksiyon Çipleri (onay merdivenli)
 * - Akışlı yerel sohbet + tek tıkla kopyala / Localmind'a kaydet
 * - Kurulu CLI ajanları için güvenli terminal başlatıcı (izinsiz onay yok)
 */
Item {
    id: root

    readonly property real r: Theme.isGotham ? 0 : Theme.radiusWidget
    property bool modelPickerOpen: false

    Connections {
        target: AIState
        function onIsOpenChanged() {
            if (AIState.isOpen) {
                root.modelPickerOpen = false
                Qt.callLater(() => inputField.forceActiveFocus())
            }
        }
    }

    function submitInput() {
        const txt = inputField.text.trim()
        if (txt.length === 0) return
        inputField.text = ""
        AIState.sendMessage(txt)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // ── 1. Canlı Servis Durum Şeridi ─────────────────────────────
        Flow {
            Layout.fillWidth: true
            spacing: 6

            // Thornhill UDS / Konsol
            Rectangle {
                implicitWidth: thRow.implicitWidth + 14
                implicitHeight: 24
                radius: root.r > 0 ? 12 : 0
                color: AIState.thornhillConnected ? Theme.surfaceActive : Theme.surface1
                border.width: 1
                border.color: AIState.thornhillConnected ? Theme.accent : Theme.borderSubtle

                RowLayout {
                    id: thRow
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        color: AIState.thornhillConnected ? Theme.success : Theme.textMuted
                    }
                    Text {
                        text: AIState.thornhillConnected ? "Thornhill :9099" : "Thornhill"
                        color: AIState.thornhillConnected ? Theme.textPrimary : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: AIState.thornhillConnected
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: AIState.thornhillConnected ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: if (AIState.thornhillConnected) AIState.openThornhillConsole()
                }
            }

            // Ollama + Model Seçici
            Rectangle {
                implicitWidth: olRow.implicitWidth + 14
                implicitHeight: 24
                radius: root.r > 0 ? 12 : 0
                color: AIState.ollamaOnline ? Theme.surfaceActive : Theme.surface1
                border.width: 1
                border.color: AIState.ollamaOnline ? Theme.accent : Theme.borderSubtle

                RowLayout {
                    id: olRow
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 6; height: 6; radius: 3
                        color: AIState.ollamaOnline ? Theme.success : Theme.textMuted
                    }
                    Text {
                        text: AIState.ollamaOnline
                            ? (AIState.shortModelName(AIState.selectedModel) + (AIState.ollamaModels.length > 0 ? " ▾" : ""))
                            : "Ollama"
                        color: AIState.ollamaOnline ? Theme.textPrimary : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: AIState.ollamaOnline
                        elide: Text.ElideRight
                        Layout.maximumWidth: 210
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: AIState.ollamaOnline && AIState.ollamaModels.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (AIState.ollamaOnline && AIState.ollamaModels.length > 0) {
                            root.modelPickerOpen = !root.modelPickerOpen
                        }
                    }
                }
            }

            // Localmind (yalnızca çalışıyorsa görünür)
            Rectangle {
                visible: AIState.localmindOnline
                implicitWidth: lmRow.implicitWidth + 14
                implicitHeight: 24
                radius: root.r > 0 ? 12 : 0
                color: Theme.surfaceActive
                border.width: 1
                border.color: Theme.borderSubtle

                RowLayout {
                    id: lmRow
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle { width: 6; height: 6; radius: 3; color: Theme.success }
                    Text {
                        text: "Localmind · " + AIState.localmindMemories
                        color: Theme.textPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: AIState.openLocalmindConsole()
                }
            }

            // Salt Okunur Makine Bağlamı Anahtarı
            Rectangle {
                implicitWidth: ctxRow.implicitWidth + 14
                implicitHeight: 24
                radius: root.r > 0 ? 12 : 0
                color: AIState.includeSystemContext ? Theme.surface2 : Theme.surface1
                border.width: 1
                border.color: AIState.includeSystemContext ? Theme.borderFocus : Theme.borderSubtle

                RowLayout {
                    id: ctxRow
                    anchors.centerIn: parent
                    spacing: 5
                    Text {
                        text: "󰍛"
                        color: AIState.includeSystemContext ? Theme.accent : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                    Text {
                        text: I18n.t("Bağlam", "Context")
                        color: AIState.includeSystemContext ? Theme.textPrimary : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        AIState.includeSystemContext = !AIState.includeSystemContext
                        AIState.saveConfig()
                    }
                }
            }
        }

        // ── 1b. Açılır Ollama Model Seçici ───────────────────────────
        Rectangle {
            visible: root.modelPickerOpen && AIState.ollamaOnline && AIState.ollamaModels.length > 0
            Layout.fillWidth: true
            implicitHeight: modelPickerCol.implicitHeight + 12
            radius: root.r
            color: Theme.bgDark
            border.width: 1
            border.color: Theme.borderFocus

            ColumnLayout {
                id: modelPickerCol
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                Text {
                    text: I18n.t("OLLAMA MODELİ SEÇ", "SELECT OLLAMA MODEL")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.2
                    Layout.leftMargin: 4
                }

                Repeater {
                    model: AIState.ollamaModels
                    delegate: Rectangle {
                        id: mRow
                        required property string modelData
                        readonly property bool sel: AIState.selectedModel === modelData
                        Layout.fillWidth: true
                        implicitHeight: 28
                        radius: root.r > 0 ? 4 : 0
                        color: sel ? Theme.surfaceActive : (mMa.containsMouse ? Theme.surfaceHover : "transparent")
                        border.width: sel ? 1 : 0
                        border.color: sel ? Theme.accent : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 6

                            Text {
                                text: mRow.sel ? "●" : "○"
                                color: mRow.sel ? Theme.accent : Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 10
                            }

                            Text {
                                text: AIState.shortModelName(mRow.modelData)
                                color: mRow.sel ? Theme.textPrimary : Theme.textSecondary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                                font.bold: mRow.sel
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        MouseArea {
                            id: mMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                AIState.selectModel(mRow.modelData)
                                root.modelPickerOpen = false
                            }
                        }
                    }
                }
            }
        }

        // ── 2. Canlı Thornhill S1 Refleks Aksiyon Çipleri ────────────
        ColumnLayout {
            visible: AIState.thornhillChips.length > 0
            Layout.fillWidth: true
            spacing: 6

            Repeater {
                model: AIState.thornhillChips
                delegate: Rectangle {
                    id: chipCard
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: chipCol.implicitHeight + 16
                    radius: root.r
                    color: Theme.surface2
                    border.width: 1
                    border.color: Theme.accent

                    ColumnLayout {
                        id: chipCol
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Text {
                                text: "⚡ " + chipCard.modelData.title
                                color: Theme.accent
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: "✕"
                                color: Theme.textMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: AIState.dismissChip(chipCard.modelData.id)
                                }
                            }
                        }

                        Text {
                            visible: chipCard.modelData.why.length > 0
                            text: chipCard.modelData.why
                            color: Theme.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeXS
                            wrapMode: Text.Wrap
                            Layout.fillWidth: true
                        }

                        Text {
                            visible: chipCard.modelData.execCmd.length > 0
                            text: "$ " + chipCard.modelData.execCmd
                            color: Theme.textPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeXS
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6
                            Repeater {
                                model: chipCard.modelData.actions
                                delegate: Rectangle {
                                    required property var modelData
                                    implicitWidth: actLbl.implicitWidth + 14
                                    implicitHeight: 24
                                    radius: root.r > 0 ? 4 : 0
                                    color: Theme.surfaceActive
                                    border.width: 1
                                    border.color: Theme.accent
                                    Text {
                                        id: actLbl
                                        anchors.centerIn: parent
                                        text: modelData.label || I18n.t("Onayla", "Approve")
                                        color: Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: AIState.actOnChip(chipCard.modelData.id, modelData.label || "", true)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── 3. Mesaj Akışı veya Durum Ekranı ─────────────────────────
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Boş Durum Kartı
            ColumnLayout {
                visible: AIState.messages.length === 0
                anchors.centerIn: parent
                width: parent.width - 16
                spacing: 12

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: AIState.effectiveBackend === "none" ? "󰚩" : "󰧑"
                    color: AIState.effectiveBackend === "none" ? Theme.textMuted : Theme.accent
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                }

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    text: AIState.effectiveBackend === "none"
                        ? I18n.t("Yerel AI Motoru Bekleniyor", "Waiting for Local AI Engine")
                        : I18n.t("Thornhill Dinliyor", "Thornhill Ready")
                    color: Theme.textPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 13
                    font.bold: true
                }

                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    text: AIState.effectiveBackend === "none"
                        ? I18n.t(
                            "Tamamen yerel ve gizlilik odaklı çalışır. Başlatmak için `ollama serve` veya `thornhilld` çalıştırın ya da alttan kurulu bir CLI ajanını açın.",
                            "Runs 100% locally with zero telemetry. Start `ollama serve` or `thornhilld`, or launch an installed CLI agent below."
                        )
                        : I18n.t(
                            "Yalnızca 127.0.0.1 üzerinden konuşur. Soruların salt okunur makine özetiyle yanıtlanır.",
                            "Loopback-only 127.0.0.1. Questions are answered with read-only machine context."
                        )
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    lineHeight: 1.3
                }

                // Hızlı Soru Çipleri (motor bağlıysa)
                Flow {
                    visible: AIState.effectiveBackend !== "none"
                    Layout.fillWidth: true
                    spacing: 6

                    Repeater {
                        model: {
                            var _l = I18n.lang
                            return [
                                I18n.t("Sistem durumunu özetle", "Summarize system state"),
                                I18n.t("Aktif pencere için ipucu ver", "Tip for active window"),
                                I18n.t("NixOS bakım komutlarını hatırlat", "Remind maintenance commands")
                            ]
                        }
                        delegate: Rectangle {
                            required property string modelData
                            implicitWidth: qLbl.implicitWidth + 16
                            implicitHeight: 26
                            radius: root.r > 0 ? 13 : 0
                            color: qMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                            border.width: 1
                            border.color: Theme.borderSubtle

                            Text {
                                id: qLbl
                                anchors.centerIn: parent
                                text: modelData
                                color: Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeXS
                            }

                            MouseArea {
                                id: qMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: AIState.sendMessage(modelData)
                            }
                        }
                    }
                }
            }

            // Mesaj Listesi
            ListView {
                id: msgList
                visible: AIState.messages.length > 0
                anchors.fill: parent
                spacing: 10
                clip: true
                model: AIState.messages
                boundsBehavior: Flickable.StopAtBounds

                onCountChanged: Qt.callLater(() => msgList.positionViewAtEnd())
                onContentHeightChanged: {
                    if (AIState.isStreaming) {
                        Qt.callLater(() => msgList.positionViewAtEnd())
                    }
                }

                delegate: ColumnLayout {
                    id: msgWrap
                    required property var modelData
                    required property int index
                    readonly property bool isUser: modelData.role === "user"
                    width: msgList.width
                    spacing: 4

                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: msgText.implicitHeight + 18
                        radius: root.r
                        color: msgWrap.isUser ? Theme.surfaceActive : Theme.surface1
                        border.width: 1
                        border.color: msgWrap.isUser ? Theme.accent : Theme.borderSubtle

                        TextEdit {
                            id: msgText
                            anchors {
                                left: parent.left
                                right: parent.right
                                top: parent.top
                                margins: 10
                            }
                            text: msgWrap.modelData.content || (AIState.isStreaming && msgWrap.index === AIState.messages.length - 1
                                ? (AIState.isThinking ? I18n.t("Düşünüyor...", "Thinking...") : "▍")
                                : "")
                            textFormat: msgWrap.isUser ? TextEdit.PlainText : TextEdit.MarkdownText
                            color: Theme.textPrimary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            wrapMode: TextEdit.Wrap
                            readOnly: true
                            selectByMouse: true
                        }
                    }

                    // Asistan yanıtı eylemleri: Kopyala + Localmind'a Kaydet
                    RowLayout {
                        visible: !msgWrap.isUser && (msgWrap.modelData.content || "").length > 0
                        Layout.fillWidth: true
                        spacing: 10

                        Text {
                            text: I18n.t("Kopyala", "Copy")
                            color: cpMa.containsMouse ? Theme.accent : Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10

                            MouseArea {
                                id: cpMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Quickshell.execDetached(["wl-copy", msgWrap.modelData.content])
                                    AIState.showToast(I18n.t("Panoya kopyalandı", "Copied to clipboard"))
                                }
                            }
                        }

                        Text {
                            visible: AIState.localmindOnline
                            text: I18n.t("Localmind'a Kaydet", "Save to Localmind")
                            color: svMa.containsMouse ? Theme.accent : Theme.textMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10

                            MouseArea {
                                id: svMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const prev = msgWrap.index > 0 ? AIState.messages[msgWrap.index - 1].content : "Thornhill"
                                    AIState.saveToLocalmind(prev, msgWrap.modelData.content)
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }
            }
        }

        // ── 4. Toast Bildirimi ───────────────────────────────────────
        Text {
            visible: AIState.toastText !== ""
            text: (AIState.toastError ? "✕ " : "✓ ") + AIState.toastText
            color: AIState.toastError ? Theme.danger : Theme.success
            font.family: Theme.fontMono
            font.pixelSize: 10
            font.bold: true
            Layout.fillWidth: true
        }

        // ── 5. Girdi Kutusu + Gönder / Durdur ────────────────────────
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 40
            radius: root.r
            color: Theme.bgDark
            border.width: 1
            border.color: inputField.activeFocus ? Theme.borderFocus : Theme.borderSubtle

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 6
                spacing: 6

                TextInput {
                    id: inputField
                    Layout.fillWidth: true
                    color: Theme.textPrimary
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.accentOn
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    selectByMouse: true
                    clip: true

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: inputField.text.length === 0
                        text: AIState.effectiveBackend === "none"
                            ? I18n.t("Yerel servis kapalı...", "Local service offline...")
                            : I18n.t("Thornhill'e sor...", "Ask Thornhill...")
                        color: Theme.textMuted
                        font: inputField.font
                    }

                    onAccepted: root.submitInput()
                }

                Rectangle {
                    implicitWidth: sendLbl.implicitWidth + 16
                    implicitHeight: 28
                    radius: root.r > 0 ? 6 : 0
                    color: AIState.isStreaming ? Theme.danger
                        : (inputField.text.trim().length > 0 ? Theme.accent : Theme.surface2)

                    Text {
                        id: sendLbl
                        anchors.centerIn: parent
                        text: AIState.isStreaming ? I18n.t("DUR", "STOP") : I18n.t("SOR", "ASK")
                        color: (AIState.isStreaming || inputField.text.trim().length > 0) ? Theme.accentOn : Theme.textMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (AIState.isStreaming) AIState.cancelStream()
                            else root.submitInput()
                        }
                    }
                }
            }
        }

        // ── 6. Kurulu CLI Ajanları Alt Şeridi ────────────────────────
        RowLayout {
            visible: AIState.installedAgents.length > 0
            Layout.fillWidth: true
            spacing: 6

            Text {
                text: I18n.t("CLI:", "CLI:")
                color: Theme.textMuted
                font.family: Theme.fontMono
                font.pixelSize: 10
            }

            Repeater {
                model: AIState.installedAgents
                delegate: Rectangle {
                    required property string modelData
                    implicitWidth: agLbl.implicitWidth + 14
                    implicitHeight: 22
                    radius: root.r > 0 ? 4 : 0
                    color: agMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        id: agLbl
                        anchors.centerIn: parent
                        text: "󰆍 " + modelData
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }

                    MouseArea {
                        id: agMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: AIState.launchCliAgent(modelData)
                    }
                }
            }

            Item { Layout.fillWidth: true }
        }
    }
}
