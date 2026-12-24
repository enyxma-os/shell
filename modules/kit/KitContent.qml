import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "../../services"
import "../../widgets"

/**
 * KitContent — Enyxma Kit (SUPER + K) ana arayuzu.
 *
 * Solid ve Glass yüzey profillerine tam uyumlu,
 * 3 sekmeli (Kisayollar, Komutlar, Hizli Araclar) hafif arac kutusu.
 */
FocusScope {
    id: root
    focus: true

    // ── Araclar sekmesi durumu (saf JS, sifir harici bagimlilik) ──────
    property int pwdLength: 20
    property bool pwdUpper: true
    property bool pwdLower: true
    property bool pwdDigits: true
    property bool pwdSymbols: true
    property bool pwdNoAmbiguous: true
    property string pwdOutput: ""

    property bool uuidUpper: false
    property bool uuidHyphens: true
    property string uuidOutput: ""

    property string jsonInput: '{"name":"Enyxma OS","styleProfile":"solid","modules":["shell","hyprland","record"]}'
    property string jsonOutput: ""
    property string jsonStatus: ""
    property bool jsonValid: true

    property string codecMode: "base64"     // "base64" | "url"
    property string codecInput: "Enyxma Shell // Hyprland"
    property string codecOutput: ""
    property string codecError: ""

    property string hexInput: String(Theme.accent)
    property string chmodInput: "755"

    // ── Yardimci arac fonksiyonlari (/dev/urandom kriptografik kaynak) ─
    Process {
        id: urandomPwdProc
        running: false
        property string _charset: ""
        stdout: StdioCollector { id: urandomPwdOut }
        onExited: (code) => {
            var chars = urandomPwdProc._charset
            if (chars.length === 0) chars = "abcdefghijkmnopqrstuvwxyz23456789"
            var nums = (code === 0 ? (urandomPwdOut.text || "").trim().split(/\s+/) : [])
            var out = ""
            for (var i = 0; i < root.pwdLength; i++) {
                var b = (i < nums.length && nums[i] !== "") ? parseInt(nums[i], 10) : Math.floor(Math.random() * 256)
                out += chars.charAt(b % chars.length)
            }
            root.pwdOutput = out
        }
    }

    function generatePassword() {
        var chars = ""
        if (root.pwdUpper) chars += root.pwdNoAmbiguous ? "ABCDEFGHJKLMNPQRSTUVWXYZ" : "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        if (root.pwdLower) chars += root.pwdNoAmbiguous ? "abcdefghijkmnopqrstuvwxyz" : "abcdefghijklmnopqrstuvwxyz"
        if (root.pwdDigits) chars += root.pwdNoAmbiguous ? "23456789" : "0123456789"
        if (root.pwdSymbols) chars += "!@#$%^&*-_=+?"
        if (chars.length === 0) chars = "abcdefghijkmnopqrstuvwxyz23456789"
        urandomPwdProc._charset = chars
        urandomPwdProc.running = false
        urandomPwdProc.command = ["od", "-An", "-tu1", "-N", String(Math.max(root.pwdLength, 32)), "/dev/urandom"]
        urandomPwdProc.running = true
    }

    function generateUuid() {
        var hex = "0123456789abcdef"
        var parts = [8, 4, 4, 4, 12]
        var segs = []
        for (var p = 0; p < parts.length; p++) {
            var s = ""
            for (var i = 0; i < parts[p]; i++) {
                if (p === 2 && i === 0) s += "4"
                else if (p === 3 && i === 0) s += hex.charAt(8 + Math.floor(Math.random() * 4))
                else s += hex.charAt(Math.floor(Math.random() * 16))
            }
            segs.push(s)
        }
        var res = segs.join(root.uuidHyphens ? "-" : "")
        root.uuidOutput = root.uuidUpper ? res.toUpperCase() : res
    }

    function formatJson(minify) {
        try {
            var obj = JSON.parse(root.jsonInput)
            root.jsonOutput = minify ? JSON.stringify(obj) : JSON.stringify(obj, null, 2)
            root.jsonValid = true
            root.jsonStatus = I18n.t("Geçerli JSON", "Valid JSON")
        } catch (e) {
            root.jsonValid = false
            root.jsonStatus = String(e)
            root.jsonOutput = ""
        }
    }

    function base64EncodeUtf8(str) {
        var utf8 = unescape(encodeURIComponent(str))
        var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        var out = ""
        var i = 0
        while (i < utf8.length) {
            var c1 = utf8.charCodeAt(i++)
            var has2 = i < utf8.length
            var c2 = has2 ? utf8.charCodeAt(i++) : 0
            var has3 = i < utf8.length
            var c3 = has3 ? utf8.charCodeAt(i++) : 0
            var e1 = c1 >> 2
            var e2 = ((c1 & 3) << 4) | (c2 >> 4)
            var e3 = ((c2 & 15) << 2) | (c3 >> 6)
            var e4 = c3 & 63
            out += chars.charAt(e1) + chars.charAt(e2) + (has2 ? chars.charAt(e3) : "=") + (has3 ? chars.charAt(e4) : "=")
        }
        return out
    }

    function base64DecodeUtf8(str) {
        var clean = String(str || "").replace(/[^A-Za-z0-9+/=]/g, "")
        var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        var bytes = ""
        var i = 0
        while (i < clean.length) {
            var e1 = chars.indexOf(clean.charAt(i++))
            var e2 = chars.indexOf(clean.charAt(i++))
            var c3 = clean.charAt(i++)
            var c4 = clean.charAt(i++)
            var e3 = c3 === "=" ? -1 : chars.indexOf(c3)
            var e4 = c4 === "=" ? -1 : chars.indexOf(c4)
            if (e1 < 0 || e2 < 0) throw new Error(I18n.t("Geçersiz Base64 verisi", "Invalid Base64 input"))
            bytes += String.fromCharCode((e1 << 2) | (e2 >> 4))
            if (e3 >= 0) bytes += String.fromCharCode(((e2 & 15) << 4) | (e3 >> 2))
            if (e4 >= 0) bytes += String.fromCharCode(((e3 & 3) << 6) | e4)
        }
        return decodeURIComponent(escape(bytes))
    }

    function runCodec(decode) {
        root.codecError = ""
        try {
            if (root.codecMode === "base64") {
                root.codecOutput = decode ? root.base64DecodeUtf8(root.codecInput) : root.base64EncodeUtf8(root.codecInput)
            } else {
                root.codecOutput = decode ? decodeURIComponent(root.codecInput) : encodeURIComponent(root.codecInput)
            }
        } catch (e) {
            root.codecError = String(e)
            root.codecOutput = ""
        }
    }

    readonly property var parsedColor: {
        var raw = String(root.hexInput || "").trim()
        if (raw.indexOf("#") === 0) raw = raw.slice(1)
        if (raw.length === 3) raw = raw[0] + raw[0] + raw[1] + raw[1] + raw[2] + raw[2]
        if (!/^[0-9a-fA-F]{6}$/.test(raw)) return null
        var r = parseInt(raw.slice(0, 2), 16)
        var g = parseInt(raw.slice(2, 4), 16)
        var b = parseInt(raw.slice(4, 6), 16)
        var rn = r / 255, gn = g / 255, bn = b / 255
        var max = Math.max(rn, gn, bn), min = Math.min(rn, gn, bn)
        var h = 0, s = 0, l = (max + min) / 2
        if (max !== min) {
            var d = max - min
            s = l > 0.5 ? d / (2 - max - min) : d / (max + min)
            if (max === rn) h = (gn - bn) / d + (gn < bn ? 6 : 0)
            else if (max === gn) h = (bn - rn) / d + 2
            else h = (rn - gn) / d + 4
            h = Math.round(h * 60)
        }
        return {
            hex: "#" + raw.toUpperCase(),
            rgb: "rgb(" + r + ", " + g + ", " + b + ")",
            hsl: "hsl(" + h + ", " + Math.round(s * 100) + "%, " + Math.round(l * 100) + "%)"
        }
    }

    readonly property var parsedChmod: {
        var raw = String(root.chmodInput || "").trim()
        if (!/^[0-7]{3,4}$/.test(raw)) return null
        var digits = raw.length === 4 ? raw.slice(1) : raw
        var special = raw.length === 4 ? parseInt(raw[0], 8) : 0
        function sym(n) {
            return ((n & 4) ? "r" : "-") + ((n & 2) ? "w" : "-") + ((n & 1) ? "x" : "-")
        }
        function desc(n) {
            var parts = []
            if (n & 4) parts.push(I18n.t("oku", "read"))
            if (n & 2) parts.push(I18n.t("yaz", "write"))
            if (n & 1) parts.push(I18n.t("çalıştır", "exec"))
            return parts.length > 0 ? parts.join(", ") : I18n.t("yok", "none")
        }
        var u = parseInt(digits[0], 8)
        var g = parseInt(digits[1], 8)
        var o = parseInt(digits[2], 8)
        return {
            octal: raw,
            symbolic: sym(u) + sym(g) + sym(o),
            owner: desc(u),
            group: desc(g),
            others: desc(o),
            specialBits: special > 0 ? String(special) : I18n.t("yok", "none"),
            cmd: "chmod " + raw + " <file>"
        }
    }

    // ── Filtrelenmis listeler ─────────────────────────────────────────
    readonly property var filteredShortcuts: {
        var q = KitState.searchQuery.trim().toLowerCase()
        var cat = KitState.activeKeyCategory
        var list = KitState.shortcuts || []
        var out = []
        for (var i = 0; i < list.length; i++) {
            var item = list[i]
            if (q === "" && cat !== "all" && item.category !== cat) continue
            if (q !== "") {
                var hay = (item.keys + " " + item.action).toLowerCase()
                if (hay.indexOf(q) < 0) continue
            }
            out.push(item)
        }
        return out
    }

    readonly property var filteredCommands: {
        var q = KitState.searchQuery.trim().toLowerCase()
        var cat = KitState.activeCmdCategory
        var list = KitState.commands || []
        var stars = KitState.starredIds || []
        var out = []
        for (var i = 0; i < list.length; i++) {
            var item = list[i]
            var starred = stars.indexOf(item.id) >= 0
            if (q === "") {
                if (cat === "starred" && !starred) continue
                if (cat !== "all" && cat !== "starred" && item.category !== cat) continue
            } else {
                var hay = (item.title + " " + item.cmd + " " + item.desc + " " + item.category).toLowerCase()
                if (hay.indexOf(q) < 0) continue
            }
            out.push(item)
        }
        return out
    }

    readonly property var toolItems: {
        var _l = I18n.lang
        return [
            { id: "downloader", icon: "󰇚", label: I18n.t("Medya İndirici", "Media Downloader") },
            { id: "password",   icon: "󰌋", label: I18n.t("Şifre Üretici", "Password Generator") },
            { id: "uuid",       icon: "󰕥", label: I18n.t("UUID Üretici", "UUID Generator") },
            { id: "json",       icon: "󰘦", label: I18n.t("JSON Biçimlendirici", "JSON Formatter") },
            { id: "codec",      icon: "󰌠", label: "Base64 & URL" },
            { id: "colorchmod", icon: "󰏘", label: I18n.t("Renk & chmod", "Color & chmod") }
        ]
    }

    function countKeyCategory(catId) {
        var list = KitState.shortcuts || []
        if (catId === "all") return list.length
        var c = 0
        for (var i = 0; i < list.length; i++) if (list[i].category === catId) c++
        return c
    }

    function countCmdCategory(catId) {
        var list = KitState.commands || []
        if (catId === "all") return list.length
        if (catId === "starred") return (KitState.starredIds || []).length
        var c = 0
        for (var i = 0; i < list.length; i++) if (list[i].category === catId) c++
        return c
    }

    function switchTab(tabId) {
        KitState.activeTab = tabId
        KitState.saveState()
    }

    function cycleTab() {
        var order = ["keys", "commands", "tools"]
        var idx = order.indexOf(KitState.activeTab)
        root.switchTab(order[(idx + 1) % order.length])
    }

    Component.onCompleted: {
        root.generatePassword()
        root.generateUuid()
        root.formatJson(false)
        root.runCodec(false)
        Qt.callLater(() => searchInput.forceActiveFocus())
    }

    Keys.onPressed: (event) => {
        if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_1) {
            root.switchTab("keys"); event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_2) {
            root.switchTab("commands"); event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_3) {
            root.switchTab("tools"); event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_Tab) {
            root.cycleTab(); event.accepted = true
        } else if ((event.modifiers & Qt.ControlModifier) && event.key === Qt.Key_F) {
            searchInput.forceActiveFocus(); searchInput.selectAll(); event.accepted = true
        } else if (event.key === Qt.Key_Escape) {
            if (KitState.searchQuery !== "") {
                KitState.searchQuery = ""
                searchInput.text = ""
                event.accepted = true
            } else {
                KitState.close()
                event.accepted = true
            }
        }
    }

    // ── Ana Cerceve ───────────────────────────────────────────────────
    Rectangle {
        id: frame
        anchors.centerIn: parent
        width: Math.min(parent.width - 80, 1040)
        height: Math.min(parent.height - 80, 680)
        radius: Theme.radiusPanel
        color: Theme.bgPanel
        border.width: Theme.borderWidth
        border.color: StyleTokens.isSolid ? Theme.accent : Theme.borderSubtle
        clip: true

        // Iceriye tiklamalar overlay'i kapatmasin
        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        // Solid ust vurgu seridi
        Rectangle {
            visible: StyleTokens.isSolid
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 2
            color: Theme.accent
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 18
            spacing: 12

            // ── Ust Baslik ────────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                Text {
                    text: StyleTokens.isSolid ? "ENYXMA // KIT" : "✦ Enyxma Kit"
                    color: Theme.accent
                    font.family: Theme.fontDisplay
                    font.pixelSize: Theme.fontSizeLarge
                    font.bold: true
                    font.letterSpacing: StyleTokens.isSolid ? 2.0 : 0.4
                }

                Text {
                    text: I18n.t("Kısayollar, komutlar ve hızlı araçlar", "Shortcuts, commands, and quick tools")
                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSizeSmall
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                // Kapat butonu
                Rectangle {
                    width: 28; height: 28
                    radius: Theme.radiusSmall
                    color: closeMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: Theme.textPrimary
                        font.pixelSize: Theme.fontSizeSmall
                    }
                    MouseArea {
                        id: closeMa
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: KitState.close()
                    }
                }
            }

            // ── Arama Cubugu ──────────────────────────────────────────
            Rectangle {
                Layout.fillWidth: true
                height: 38
                radius: Theme.radiusSmall
                color: Theme.surface1
                border.width: 1
                border.color: searchInput.activeFocus ? Theme.borderFocus : Theme.borderSubtle

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: "󰍉"
                        color: Theme.textSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: Theme.fontPx(14)
                    }

                    TextInput {
                        id: searchInput
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontSizeNormal
                        selectByMouse: true
                        text: KitState.searchQuery
                        onTextChanged: KitState.searchQuery = text

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: searchInput.text === ""
                            text: KitState.activeTab === "keys"
                                ? I18n.t("Kısayol ara... (örn: kayıt, workspace, terminal)", "Search shortcuts... (e.g. record, workspace, terminal)")
                                : (KitState.activeTab === "commands"
                                    ? (SettingsState.isNixos
                                        ? I18n.t("Komut ara... (örn: nh, hyprctl, journalctl)", "Search commands... (e.g. nh, hyprctl, journalctl)")
                                        : I18n.t("Komut ara... (örn: hyprctl, journalctl, df)", "Search commands... (e.g. hyprctl, journalctl, df)"))
                                    : I18n.t("Araçlar aktif — sekme değiştirmek için Ctrl+1..3", "Tools active — press Ctrl+1..3 to switch tabs"))
                            color: Theme.textSecondary
                            opacity: 0.72
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeNormal
                        }
                    }

                    Text {
                        visible: KitState.searchQuery !== ""
                        text: "✕"
                        color: Theme.textSecondary
                        font.pixelSize: Theme.fontSizeSmall
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                KitState.searchQuery = ""
                                searchInput.text = ""
                                searchInput.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            // ── 3 Ana Sekme ───────────────────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: [
                        { id: "keys",     shortcut: "Ctrl+1", label: I18n.t("KISAYOLLAR", "SHORTCUTS") },
                        { id: "commands", shortcut: "Ctrl+2", label: I18n.t("KOMUTLAR", "COMMANDS") },
                        { id: "tools",    shortcut: "Ctrl+3", label: I18n.t("ARAÇLAR", "TOOLS") }
                    ]

                    Rectangle {
                        required property var modelData
                        readonly property bool active: KitState.activeTab === modelData.id
                        Layout.fillWidth: true
                        height: 34
                        radius: Theme.radiusSmall
                        color: active ? Theme.accent : (tabMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                        border.width: 1
                        border.color: active ? Theme.accent : Theme.borderSubtle

                        RowLayout {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                text: modelData.label
                                color: active ? Theme.accentOn : Theme.textPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeSmall
                                font.bold: true
                                font.letterSpacing: 1.0
                            }
                            Text {
                                text: modelData.shortcut
                                color: active ? Theme.accentOn : Theme.textMuted
                                opacity: active ? 0.78 : 1.0
                                font.family: Theme.fontMono
                                font.pixelSize: Theme.fontSizeXS
                            }
                        }

                        MouseArea {
                            id: tabMa
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.switchTab(modelData.id)
                        }
                    }
                }
            }

            // ── Ana Icerik Alani (Sol Kategori + Sag Liste/Arac) ──────
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 12

                // SOL PANEL: Kategoriler / Arac Listesi
                Rectangle {
                    Layout.preferredWidth: 215
                    Layout.fillHeight: true
                    radius: Theme.radiusWidget
                    color: Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle

                    Flickable {
                        anchors.fill: parent
                        anchors.margins: 8
                        contentHeight: leftCol.implicitHeight
                        clip: true

                        Column {
                            id: leftCol
                            width: parent.width
                            spacing: 4

                            // KISAYOL KATEGORILERI
                            Repeater {
                                model: KitState.activeTab === "keys" ? KitState.keyCategories : []
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool active: KitState.activeKeyCategory === modelData.id
                                    width: leftCol.width
                                    height: 34
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (kcMa.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.width: active ? 1 : 0
                                    border.color: Theme.borderFocus

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10

                                        Text {
                                            text: modelData.label
                                            color: active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: active
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            text: String(root.countKeyCategory(modelData.id))
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }

                                    MouseArea {
                                        id: kcMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: KitState.activeKeyCategory = modelData.id
                                    }
                                }
                            }

                            // KOMUT KATEGORILERI
                            Repeater {
                                model: KitState.activeTab === "commands" ? KitState.cmdCategories : []
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool active: KitState.activeCmdCategory === modelData.id
                                    width: leftCol.width
                                    height: 34
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (ccMa.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.width: active ? 1 : 0
                                    border.color: Theme.borderFocus

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10

                                        Text {
                                            text: modelData.label
                                            color: active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: active
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            text: String(root.countCmdCategory(modelData.id))
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeXS
                                        }
                                    }

                                    MouseArea {
                                        id: ccMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: KitState.activeCmdCategory = modelData.id
                                    }
                                }
                            }

                            // ARAC LISTESI
                            Repeater {
                                model: KitState.activeTab === "tools" ? root.toolItems : []
                                delegate: Rectangle {
                                    required property var modelData
                                    readonly property bool active: KitState.activeTool === modelData.id
                                    width: leftCol.width
                                    height: 36
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.surfaceActive : (tlMa.containsMouse ? Theme.surfaceHover : "transparent")
                                    border.width: active ? 1 : 0
                                    border.color: Theme.borderFocus

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
                                        spacing: 8

                                        Text {
                                            text: modelData.icon
                                            color: active ? Theme.accent : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.fontSizeNormal
                                        }
                                        Text {
                                            text: modelData.label
                                            color: active ? Theme.accent : Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: active
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                    }

                                    MouseArea {
                                        id: tlMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: KitState.activeTool = modelData.id
                                    }
                                }
                            }
                        }
                    }
                }

                // SAG PANEL: Sekme Icerigi
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: Theme.radiusWidget
                    color: Theme.surface1
                    border.width: 1
                    border.color: Theme.borderSubtle
                    clip: true

                    // ── 1. KISAYOLLAR LISTESI ─────────────────────────
                    ListView {
                        visible: KitState.activeTab === "keys"
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 6
                        clip: true
                        model: root.filteredShortcuts

                        delegate: Rectangle {
                            required property var modelData
                            width: ListView.view.width
                            height: 40
                            radius: Theme.radiusSmall
                            color: keyRowMa.containsMouse ? Theme.surfaceHover : "transparent"
                            border.width: 1
                            border.color: keyRowMa.containsMouse ? Theme.borderSubtle : "transparent"

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 10
                                anchors.rightMargin: 10
                                spacing: 10

                                Text {
                                    text: modelData.action
                                    color: Theme.textPrimary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeNormal
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }

                                Row {
                                    spacing: 4
                                    Repeater {
                                        model: String(modelData.keys || "").split("+")
                                        delegate: Rectangle {
                                            required property var modelData
                                            readonly property string keyText: String(modelData).trim()
                                            width: keyCapTxt.implicitWidth + 14
                                            height: 24
                                            radius: Theme.radiusSmall
                                            color: Theme.surface2
                                            border.width: 1
                                            border.color: Theme.borderSubtle

                                            Text {
                                                id: keyCapTxt
                                                anchors.centerIn: parent
                                                text: keyText
                                                color: Theme.accent
                                                font.family: Theme.fontMono
                                                font.pixelSize: Theme.fontSizeXS
                                                font.bold: true
                                            }
                                        }
                                    }
                                }
                            }

                            MouseArea {
                                id: keyRowMa
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: KitState.copyText(modelData.keys + " — " + modelData.action)
                            }
                        }
                    }

                    // ── 2. KOMUT KATALOGU ─────────────────────────────
                    ListView {
                        visible: KitState.activeTab === "commands"
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        clip: true
                        model: root.filteredCommands

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool starred: KitState.isStarred(modelData.id)
                            width: ListView.view.width
                            implicitHeight: cmdCardCol.implicitHeight + 20
                            height: implicitHeight
                            radius: Theme.radiusSmall
                            color: Theme.surface2
                            border.width: 1
                            border.color: Theme.borderSubtle

                            ColumnLayout {
                                id: cmdCardCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 10
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Text {
                                        text: modelData.title
                                        color: Theme.textPrimary
                                        font.family: Theme.fontFamily
                                        font.pixelSize: Theme.fontSizeNormal
                                        font.bold: true
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }

                                    // KOPYALA
                                    Rectangle {
                                        width: copyTxt.implicitWidth + 16; height: 24
                                        radius: Theme.radiusSmall
                                        color: cpMa.containsMouse ? Theme.surfaceHover : Theme.surface1
                                        border.width: 1; border.color: Theme.borderSubtle
                                        Text {
                                            id: copyTxt; anchors.centerIn: parent
                                            text: I18n.t("KOPYALA", "COPY")
                                            color: Theme.textPrimary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                                        }
                                        MouseArea {
                                            id: cpMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: KitState.copyText(modelData.cmd)
                                        }
                                    }

                                    // YILDIZLA
                                    Rectangle {
                                        width: 28; height: 24
                                        radius: Theme.radiusSmall
                                        color: starred ? Theme.accent : (stMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                        border.width: 1; border.color: starred ? Theme.accent : Theme.borderSubtle
                                        Text {
                                            anchors.centerIn: parent
                                            text: starred ? "★" : "☆"
                                            color: starred ? Theme.accentOn : Theme.textSecondary
                                            font.pixelSize: Theme.fontSizeSmall
                                        }
                                        MouseArea {
                                            id: stMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: KitState.toggleStar(modelData.id)
                                        }
                                    }

                                    // CALISTIR
                                    Rectangle {
                                        width: runTxt.implicitWidth + 16; height: 24
                                        radius: Theme.radiusSmall
                                        color: rnMa.containsMouse ? Theme.accent : Theme.surface1
                                        border.width: 1; border.color: Theme.borderFocus
                                        Text {
                                            id: runTxt; anchors.centerIn: parent
                                            text: I18n.t("ÇALIŞTIR", "RUN")
                                            color: rnMa.containsMouse ? Theme.accentOn : Theme.accent
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                                        }
                                        MouseArea {
                                            id: rnMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                            onClicked: KitState.runCommand(modelData.cmd, modelData.inTerminal)
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 28
                                    radius: Theme.radiusSmall
                                    color: Theme.bgDark
                                    border.width: 1
                                    border.color: Theme.borderSubtle

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.margins: 8
                                        text: modelData.cmd
                                        color: Theme.accent
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.fontSizeSmall
                                        elide: Text.ElideRight
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.desc
                                    color: Theme.textSecondary
                                    font.family: Theme.fontFamily
                                    font.pixelSize: Theme.fontSizeSmall
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // ── 3. HIZLI ARACLAR (SAF JS) ─────────────────────
                    Flickable {
                        visible: KitState.activeTab === "tools"
                        anchors.fill: parent
                        anchors.margins: 16
                        contentHeight: toolsCol.implicitHeight
                        clip: true

                        ColumnLayout {
                            id: toolsCol
                            width: parent.width
                            spacing: 12

                            // ── ARAC 0: MEDYA INDIRICI (YT-DLP) ───────
                            MediaDownloaderTool {
                                visible: KitState.activeTool === "downloader"
                                Layout.fillWidth: true
                            }

                            // ── ARAC 1: SIFRE URETICI ─────────────────
                            ColumnLayout {
                                visible: KitState.activeTool === "password"
                                Layout.fillWidth: true
                                spacing: 12

                                Text {
                                    text: I18n.t("ŞİFRE ÜRETİCİ", "PASSWORD GENERATOR")
                                    color: Theme.textPrimary
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: Theme.iconSm
                                    font.bold: true
                                }

                                RowLayout {
                                    spacing: 6
                                    Text {
                                        text: I18n.t("Uzunluk:", "Length:")
                                        color: Theme.textSecondary
                                        font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall
                                    }
                                    Repeater {
                                        model: [12, 16, 20, 24, 32]
                                        delegate: Rectangle {
                                            required property int modelData
                                            readonly property bool sel: root.pwdLength === modelData
                                            width: 40; height: 28; radius: Theme.radiusSmall
                                            color: sel ? Theme.accent : Theme.surface2
                                            border.width: 1; border.color: sel ? Theme.accent : Theme.borderSubtle
                                            Text {
                                                anchors.centerIn: parent; text: String(modelData)
                                                color: sel ? Theme.accentOn : Theme.textPrimary
                                                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: sel
                                            }
                                            MouseArea {
                                                anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                                onClicked: { root.pwdLength = modelData; root.generatePassword() }
                                            }
                                        }
                                    }
                                }

                                GridLayout {
                                    columns: 2
                                    rowSpacing: 8; columnSpacing: 14
                                    Layout.fillWidth: true

                                    RowLayout {
                                        Text { text: "A-Z"; color: Theme.textPrimary; font.family: Theme.fontMono; Layout.fillWidth: true }
                                        EnyxmaSwitch {
                                            checked: root.pwdUpper
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.pwdUpper = !root.pwdUpper; root.generatePassword() } }
                                        }
                                    }
                                    RowLayout {
                                        Text { text: "a-z"; color: Theme.textPrimary; font.family: Theme.fontMono; Layout.fillWidth: true }
                                        EnyxmaSwitch {
                                            checked: root.pwdLower
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.pwdLower = !root.pwdLower; root.generatePassword() } }
                                        }
                                    }
                                    RowLayout {
                                        Text { text: "0-9"; color: Theme.textPrimary; font.family: Theme.fontMono; Layout.fillWidth: true }
                                        EnyxmaSwitch {
                                            checked: root.pwdDigits
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.pwdDigits = !root.pwdDigits; root.generatePassword() } }
                                        }
                                    }
                                    RowLayout {
                                        Text { text: "!@#$%&*"; color: Theme.textPrimary; font.family: Theme.fontMono; Layout.fillWidth: true }
                                        EnyxmaSwitch {
                                            checked: root.pwdSymbols
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.pwdSymbols = !root.pwdSymbols; root.generatePassword() } }
                                        }
                                    }
                                    RowLayout {
                                        Layout.columnSpan: 2
                                        Text { text: I18n.t("Benzer karakterleri hariç tut (0, O, l, I, 1)", "Avoid ambiguous characters (0, O, l, I, 1)"); color: Theme.textSecondary; font.pixelSize: Theme.fontSizeSmall; Layout.fillWidth: true }
                                        EnyxmaSwitch {
                                            checked: root.pwdNoAmbiguous
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.pwdNoAmbiguous = !root.pwdNoAmbiguous; root.generatePassword() } }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true; height: 48; radius: Theme.radiusSmall
                                    color: Theme.bgDark; border.width: 1; border.color: Theme.borderFocus
                                    Text {
                                        anchors.centerIn: parent; width: parent.width - 20
                                        text: root.pwdOutput; color: Theme.accent
                                        font.family: Theme.fontMono; font.pixelSize: Theme.iconSm; font.bold: true
                                        horizontalAlignment: Text.AlignHCenter; elide: Text.ElideMiddle
                                    }
                                }

                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 110; height: 32; radius: Theme.radiusSmall
                                        color: Theme.accent
                                        Text { anchors.centerIn: parent; text: I18n.t("YENİ ÜRET", "GENERATE"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.generatePassword() }
                                    }
                                    Rectangle {
                                        width: 110; height: 32; radius: Theme.radiusSmall
                                        color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.pwdOutput) }
                                    }
                                }
                            }

                            // ── ARAC 2: UUID URETICI ──────────────────
                            ColumnLayout {
                                visible: KitState.activeTool === "uuid"
                                Layout.fillWidth: true
                                spacing: 12

                                Text {
                                    text: I18n.t("UUID v4 ÜRETİCİ", "UUID v4 GENERATOR")
                                    color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.iconSm; font.bold: true
                                }

                                RowLayout {
                                    spacing: 20
                                    RowLayout {
                                        spacing: 8
                                        Text { text: I18n.t("Büyük harf", "Uppercase"); color: Theme.textPrimary; font.pixelSize: Theme.fontSizeSmall }
                                        EnyxmaSwitch {
                                            checked: root.uuidUpper
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.uuidUpper = !root.uuidUpper; root.generateUuid() } }
                                        }
                                    }
                                    RowLayout {
                                        spacing: 8
                                        Text { text: I18n.t("Tireli", "Hyphens"); color: Theme.textPrimary; font.pixelSize: Theme.fontSizeSmall }
                                        EnyxmaSwitch {
                                            checked: root.uuidHyphens
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.uuidHyphens = !root.uuidHyphens; root.generateUuid() } }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true; height: 48; radius: Theme.radiusSmall
                                    color: Theme.bgDark; border.width: 1; border.color: Theme.borderFocus
                                    Text {
                                        anchors.centerIn: parent; text: root.uuidOutput
                                        color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.iconSm; font.bold: true
                                    }
                                }

                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 110; height: 32; radius: Theme.radiusSmall; color: Theme.accent
                                        Text { anchors.centerIn: parent; text: I18n.t("YENİ ÜRET", "GENERATE"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.generateUuid() }
                                    }
                                    Rectangle {
                                        width: 110; height: 32; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.uuidOutput) }
                                    }
                                }
                            }

                            // ── ARAC 3: JSON BICIMLENDIRICI ───────────
                            ColumnLayout {
                                visible: KitState.activeTool === "json"
                                Layout.fillWidth: true
                                spacing: 10

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.bottomMargin: 4
                                    spacing: 12
                                    Text {
                                        text: I18n.t("JSON BİÇİMLENDİRİCİ", "JSON FORMATTER")
                                        color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.iconSm; font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: root.jsonStatus
                                        color: root.jsonValid ? Theme.success : Theme.danger
                                        font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true
                                    }
                                }

                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 110; height: 28; radius: Theme.radiusSmall; color: Theme.accent
                                        Text { anchors.centerIn: parent; text: I18n.t("BİÇİMLENDİR", "FORMAT"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.formatJson(false) }
                                    }
                                    Rectangle {
                                        width: 96; height: 28; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("SIKIŞTIR", "MINIFY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.formatJson(true) }
                                    }
                                    Rectangle {
                                        width: 96; height: 28; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.jsonOutput) }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 10

                                    Rectangle {
                                        Layout.fillWidth: true; height: 280; radius: Theme.radiusSmall
                                        color: Theme.bgDark; border.width: 1; border.color: Theme.borderSubtle; clip: true
                                        Flickable {
                                            anchors.fill: parent; anchors.margins: 8
                                            contentHeight: jsonInEdit.paintedHeight
                                            TextEdit {
                                                id: jsonInEdit; width: parent.width
                                                text: root.jsonInput; color: Theme.textPrimary
                                                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                                wrapMode: TextEdit.Wrap; selectByMouse: true
                                                onTextChanged: root.jsonInput = text
                                            }
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true; height: 280; radius: Theme.radiusSmall
                                        color: Theme.bgDark; border.width: 1; border.color: Theme.borderSubtle; clip: true
                                        Flickable {
                                            anchors.fill: parent; anchors.margins: 8
                                            contentHeight: jsonOutTxt.implicitHeight
                                            Text {
                                                id: jsonOutTxt; width: parent.width
                                                text: root.jsonOutput; color: Theme.accent
                                                font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                                wrapMode: Text.Wrap
                                            }
                                        }
                                    }
                                }
                            }

                            // ── ARAC 4: BASE64 & URL ──────────────────
                            ColumnLayout {
                                visible: KitState.activeTool === "codec"
                                Layout.fillWidth: true
                                spacing: 10

                                RowLayout {
                                    spacing: 8
                                    Text {
                                        text: "BASE64 & URL"
                                        color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.iconSm; font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Repeater {
                                        model: [ { id: "base64", label: "Base64" }, { id: "url", label: "URL" } ]
                                        delegate: Rectangle {
                                            required property var modelData
                                            readonly property bool sel: root.codecMode === modelData.id
                                            width: 72; height: 26; radius: Theme.radiusSmall
                                            color: sel ? Theme.accent : Theme.surface2
                                            border.width: 1; border.color: sel ? Theme.accent : Theme.borderSubtle
                                            Text { anchors.centerIn: parent; text: modelData.label; color: sel ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: sel }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.codecMode = modelData.id; root.runCodec(false) } }
                                        }
                                    }
                                }

                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 96; height: 28; radius: Theme.radiusSmall; color: Theme.accent
                                        Text { anchors.centerIn: parent; text: I18n.t("KODLA", "ENCODE"); color: Theme.accentOn; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCodec(false) }
                                    }
                                    Rectangle {
                                        width: 96; height: 28; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderFocus
                                        Text { anchors.centerIn: parent; text: I18n.t("ÇÖZ", "DECODE"); color: Theme.accent; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.runCodec(true) }
                                    }
                                    Rectangle {
                                        width: 112; height: 28; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("↑ GİRDİ YAP", "↑ USE INPUT"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea {
                                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                                            onClicked: {
                                                if (root.codecOutput !== "") {
                                                    root.codecInput = root.codecOutput
                                                    root.codecOutput = ""
                                                    root.codecError = ""
                                                }
                                            }
                                        }
                                    }
                                    Rectangle {
                                        width: 96; height: 28; radius: Theme.radiusSmall; color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.codecOutput) }
                                    }
                                }

                                Text {
                                    visible: root.codecError !== ""
                                    text: root.codecError; color: Theme.danger
                                    font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS
                                }

                                Rectangle {
                                    Layout.fillWidth: true; height: 110; radius: Theme.radiusSmall
                                    color: Theme.bgDark; border.width: 1; border.color: Theme.borderSubtle; clip: true
                                    TextEdit {
                                        anchors.fill: parent; anchors.margins: 8
                                        text: root.codecInput; color: Theme.textPrimary
                                        font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                        wrapMode: TextEdit.Wrap; selectByMouse: true
                                        onTextChanged: root.codecInput = text
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true; height: 110; radius: Theme.radiusSmall
                                    color: Theme.bgDark; border.width: 1; border.color: Theme.borderSubtle; clip: true
                                    Text {
                                        anchors.fill: parent; anchors.margins: 8
                                        text: root.codecOutput; color: Theme.accent
                                        font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                        wrapMode: Text.WrapAnywhere
                                    }
                                }
                            }

                            // ── ARAC 5: RENK & CHMOD DONUSTURUCU ──────
                            ColumnLayout {
                                visible: KitState.activeTool === "colorchmod"
                                Layout.fillWidth: true
                                spacing: 14

                                Text {
                                    text: I18n.t("RENK DÖNÜŞTÜRÜCÜ", "COLOR CONVERTER")
                                    color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(14); font.bold: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true; spacing: 10

                                    Rectangle {
                                        width: 44; height: 44; radius: Theme.radiusSmall
                                        color: root.parsedColor ? root.parsedColor.hex : Theme.surface2
                                        border.width: 1; border.color: Theme.borderSubtle
                                    }

                                    Rectangle {
                                        width: 120; height: 36; radius: Theme.radiusSmall
                                        color: Theme.bgDark; border.width: 1; border.color: Theme.borderFocus
                                        TextInput {
                                            anchors.fill: parent; anchors.margins: 8
                                            text: root.hexInput; color: Theme.textPrimary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal
                                            selectByMouse: true
                                            onTextChanged: root.hexInput = text
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true; spacing: 2
                                        Text {
                                            text: root.parsedColor ? (root.parsedColor.hex + "  ·  " + root.parsedColor.rgb) : I18n.t("Geçersiz HEX kodu", "Invalid HEX code")
                                            color: root.parsedColor ? Theme.accent : Theme.danger
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                        }
                                        Text {
                                            text: root.parsedColor ? root.parsedColor.hsl : ""
                                            color: Theme.textSecondary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall
                                        }
                                    }

                                    Rectangle {
                                        visible: root.parsedColor !== null
                                        width: 82; height: 28; radius: Theme.radiusSmall
                                        color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                        Text { anchors.centerIn: parent; text: I18n.t("KOPYALA", "COPY"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.parsedColor.hex + " / " + root.parsedColor.rgb + " / " + root.parsedColor.hsl) }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                                Text {
                                    text: I18n.t("CHMOD HESAPLAYICI", "CHMOD CALCULATOR")
                                    color: Theme.textPrimary; font.family: Theme.fontDisplay; font.pixelSize: Theme.fontPx(14); font.bold: true
                                }

                                RowLayout {
                                    spacing: 8
                                    Rectangle {
                                        width: 90; height: 34; radius: Theme.radiusSmall
                                        color: Theme.bgDark; border.width: 1; border.color: Theme.borderFocus
                                        TextInput {
                                            anchors.fill: parent; anchors.margins: 8
                                            text: root.chmodInput; color: Theme.textPrimary
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeNormal
                                            selectByMouse: true
                                            onTextChanged: root.chmodInput = text
                                        }
                                    }
                                    Repeater {
                                        model: ["600", "644", "755", "700", "4755"]
                                        delegate: Rectangle {
                                            required property string modelData
                                            width: 48; height: 28; radius: Theme.radiusSmall
                                            color: root.chmodInput === modelData ? Theme.accent : Theme.surface2
                                            border.width: 1; border.color: Theme.borderSubtle
                                            Text { anchors.centerIn: parent; text: modelData; color: root.chmodInput === modelData ? Theme.accentOn : Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS }
                                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.chmodInput = modelData }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true; implicitHeight: chmodCol.implicitHeight + 16; height: implicitHeight
                                    radius: Theme.radiusSmall; color: Theme.bgDark; border.width: 1; border.color: Theme.borderSubtle

                                    ColumnLayout {
                                        id: chmodCol
                                        anchors.fill: parent; anchors.margins: 10; spacing: 4

                                        Text {
                                            text: root.parsedChmod
                                                ? (root.parsedChmod.octal + "   →   " + root.parsedChmod.symbolic + "   (" + root.parsedChmod.cmd + ")")
                                                : I18n.t("3 veya 4 basamaklı 0-7 oktal değer girin", "Enter a 3 or 4 digit octal value (0-7)")
                                            color: root.parsedChmod ? Theme.accent : Theme.danger
                                            font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeSmall; font.bold: true
                                        }
                                        Text {
                                            visible: root.parsedChmod !== null
                                            text: root.parsedChmod
                                                ? (I18n.t("Sahip: ", "Owner: ") + root.parsedChmod.owner + "  ·  " + I18n.t("Grup: ", "Group: ") + root.parsedChmod.group + "  ·  " + I18n.t("Diğer: ", "Others: ") + root.parsedChmod.others)
                                                : ""
                                            color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontSizeSmall
                                        }
                                    }
                                }

                                Rectangle {
                                    visible: root.parsedChmod !== null
                                    width: 140; height: 30; radius: Theme.radiusSmall
                                    color: Theme.surface2; border.width: 1; border.color: Theme.borderSubtle
                                    Text { anchors.centerIn: parent; text: I18n.t("KOMUTU KOPYALA", "COPY COMMAND"); color: Theme.textPrimary; font.family: Theme.fontMono; font.pixelSize: Theme.fontSizeXS; font.bold: true }
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: KitState.copyText(root.parsedChmod.cmd) }
                                }
                            }
                        }
                    }
                }
            }

            // ── Alt Bilgi ve Toast Seridi ─────────────────────────────
            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                Text {
                    text: I18n.t("Ctrl+1..3 Sekme  ·  Ctrl+Tab Geçiş  ·  Ctrl+F Ara  ·  Esc Temizle / Kapat", "Ctrl+1..3 Tabs  ·  Ctrl+Tab Cycle  ·  Ctrl+F Search  ·  Esc Clear / Close")
                    color: Theme.textMuted
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    Layout.fillWidth: true
                }

                Text {
                    visible: KitState.toastText !== ""
                    text: "✓ " + KitState.toastText
                    color: Theme.success
                    font.family: Theme.fontMono
                    font.pixelSize: Theme.fontSizeXS
                    font.bold: true
                }
            }
        }
    }
}
