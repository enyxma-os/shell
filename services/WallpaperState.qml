pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * WallpaperState — duvar kağıdı, karartma ve matugen tema zinciri.
 *
 * P0 DÜZELTMELERİ:
 *  1. `dimLevel` ARTIK DİSKE YAZILMIYOR. Eski kod launcher/AI açıkken
 *     dimLevel=0.3'ü kaydediyordu; shell o anda çökerse sonraki oturum
 *     ekranı %30 siyah örtüyle açıyordu. Yeni oturum daima 0.0 ile başlar.
 *  2. `generateThemeFromImage/Color`: `bash -c` kaldırıldı → argüman dizisi.
 *     matugen yolu `ENYXMA_SHELL_DIR` (paket) veya geliştirme yolu.
 *  3. `scanWallpapers`: `bash -c` + brace expansion yerine `find` dizisi.
 *  4. Durum yükleme tek noktadan (`onLoaded`), çift yükleme yarışı yok.
 *  5. İlk bulunan duvar kağıdı artık körlemesine uygulanmıyor; yalnızca
 *     kullanıcı seçtiğinde tema üretilir (kurulumda gereksiz matugen yok).
 */
Singleton {
    id: root

    property string currentWallpaper: ""
    property string currentTheme: "dynamic"
    property string gothamTone: "amber"
    property var themeWallpapers: ({})
    property var favoriteWallpapers: []
    property string activePaletteId: "auto"
    property real dimLevel: 0.0
    property bool pickerVisible: false
    property var wallpapers: []
    property bool isScanning: false
    property string scannedTheme: ""
    property bool stateLoaded: false

    readonly property string home: Quickshell.env("HOME") || ""

    // Paketlenmiş kurulumda ENYXMA_SHELL_DIR, bağımsız kurulumda mevcut repo dizini kullanılır.
    readonly property string shellDir: {
        const env = Quickshell.env("ENYXMA_SHELL_DIR")
        if (env && env.length > 0) return env
        const resolved = String(Qt.resolvedUrl("..")).replace(/^file:\/\//, "").replace(/\/+$/, "")
        if (resolved && resolved.length > 0) return resolved
        return root.home + "/.config/quickshell"
    }

    readonly property string matugenConfig: root.shellDir + "/matugen.toml"
    readonly property string themeApplyBin: {
        const env = Quickshell.env("ENYXMA_SHELL_DIR")
        if (env && env.length > 0) return env + "/enyxma-theme-apply"
        return root.shellDir + "/bin/enyxma-theme-apply"
    }
    readonly property string defaultWallpaper: "file://" + root.shellDir + "/assets/wallpapers/enyxma-obsidian-monolith.jpg"
    readonly property string defaultGothamWallpaper: "file://" + root.shellDir + "/assets/wallpapers/gotham/gotham-dark-city.png"

    readonly property var gothamPalettes: [
        { id: "amber",   name: "Gotham Amber",   swatches: ["#0A0D12", "#141923", "#F59E0B", "#FBBF24", "#E2E8F0"] },
        { id: "crimson", name: "Gotham Crimson", swatches: ["#0A0B0F", "#171219", "#EF4444", "#F87171", "#F1F5F9"] },
        { id: "arkham",  name: "Gotham Arkham",  swatches: ["#090D11", "#111A22", "#38BDF8", "#7DD3FC", "#E2E8F0"] }
    ]

    readonly property var dynamicPalettes: [
        { id: "auto",       name: "Auto (Wallpaper)", seed: "",        swatches: ["#0B0F17", "#1E293B", "#38BDF8", "#818CF8", "#F2F4F8"] },
        { id: "catppuccin", name: "Catppuccin Mocha", seed: "#CBA6F7", swatches: ["#1E1E2E", "#313244", "#CBA6F7", "#89B4FA", "#CDD6F4"] },
        { id: "tokyonight", name: "Tokyo Night",      seed: "#7AA2F7", swatches: ["#1A1B26", "#24283B", "#7AA2F7", "#BB9AF7", "#C0CAF5"] },
        { id: "gruvbox",    name: "Gruvbox Dark",     seed: "#FABD2F", swatches: ["#282828", "#3C3836", "#FABD2F", "#FE8019", "#EBDBB2"] },
        { id: "dracula",    name: "Dracula",          seed: "#BD93F9", swatches: ["#282A36", "#44475A", "#BD93F9", "#FF79C6", "#F8F8F2"] },
        { id: "nord",       name: "Nord",             seed: "#88C0D0", swatches: ["#2E3440", "#3B4252", "#88C0D0", "#81A1C1", "#ECEFF4"] },
        { id: "kanagawa",   name: "Kanagawa Wave",    seed: "#7E9CD8", swatches: ["#1F1F28", "#2A2A37", "#7E9CD8", "#957FB8", "#DCD7BA"] }
    ]

    function isFavorite(path) {
        if (!path) return false
        var norm = root.normalizeWallpaperUrl(String(path))
        return (root.favoriteWallpapers || []).indexOf(norm) >= 0
    }

    function toggleFavorite(path) {
        if (!path) return
        var norm = root.normalizeWallpaperUrl(String(path))
        var next = (root.favoriteWallpapers || []).slice()
        var idx = next.indexOf(norm)
        if (idx >= 0) next.splice(idx, 1)
        else next.push(norm)
        root.favoriteWallpapers = next
        root.saveState()
    }

    function randomWallpaper() {
        var list = root.wallpapers || []
        if (list.length === 0) return
        var pool = []
        for (var i = 0; i < list.length; i++) {
            if (list[i].filePath !== root.currentWallpaper) pool.push(list[i])
        }
        if (pool.length === 0) pool = list
        var pick = pool[Math.floor(Math.random() * pool.length)]
        if (pick && pick.filePath) {
            root.setWallpaper(pick.filePath)
        }
    }

    function applyDynamicPalette(paletteId, seedHex) {
        root.activePaletteId = paletteId || "auto"
        root.saveState()
        if (root.currentTheme !== "dynamic") {
            root.setThemePreset("dynamic")
        }
        if (!seedHex || seedHex === "") {
            if (root.currentWallpaper) {
                root.generateThemeFromImage(String(root.currentWallpaper).replace(/^file:\/\//, ""))
            }
        } else {
            root.generateThemeFromColor(seedHex)
        }
    }

    function togglePicker() {
        if (pickerVisible) { pickerVisible = false; return }
        openPicker()
    }
    function openPicker() {
        pickerVisible = true
        if (wallpapers.length === 0 || scannedTheme !== currentTheme) scanWallpapers()
    }
    function closePicker() { pickerVisible = false }

    function formatLabel(fileName) {
        if (!fileName) return ""
        var name = String(fileName).replace(/\.[^/.]+$/, "")
        name = name.replace(/^enyxma[-_]/i, "")
        return name.replace(/[-_]+/g, " ").replace(/\b\w/g, function(m) { return m.toUpperCase() })
    }

    function setWallpaper(path) {
        if (!path || String(path).trim().length === 0) {
            currentWallpaper = ""
            saveState()
            return
        }
        var p = String(path).trim()
        if (!p.startsWith("file://") && !p.startsWith("http://") &&
            !p.startsWith("https://") && !p.startsWith("qrc:/")) {
            p = "file://" + p
        }
        currentWallpaper = p
        var map = Object.assign({}, root.themeWallpapers || {})
        map[root.currentTheme] = p
        root.themeWallpapers = map
        saveState()
        if (root.currentTheme === "dynamic") {
            generateThemeFromImage(p.replace(/^file:\/\//, ""))
        }
    }

    function setThemePreset(presetName) {
        var name = String(presetName || "").trim().toLowerCase()
        if (name !== "gotham") name = "dynamic"

        var prevTheme = root.currentTheme || "dynamic"
        var map = Object.assign({}, root.themeWallpapers || {})
        if (root.currentWallpaper && root.currentWallpaper.length > 0) {
            map[prevTheme] = root.currentWallpaper
        }

        root.currentTheme = name
        GeneratedColors.setPreset(name)
        SettingsState.onThemePresetChanged(name)
        var nextWp = map[name]
        if (!nextWp || String(nextWp).trim().length === 0) {
            nextWp = (name === "gotham") ? root.defaultGothamWallpaper : root.defaultWallpaper
        }
        map[name] = nextWp
        root.themeWallpapers = map
        root.currentWallpaper = nextWp
        root.saveState()
        root.scanWallpapers()

        if (name === "gotham") {
            runThemeApply([root.themeApplyBin, "preset", "gotham", root.gothamTone])
        } else {
            root.generateThemeFromImage(String(nextWp).replace(/^file:\/\//, ""))
        }
    }

    function setGothamTone(tone) {
        var t = String(tone || "").trim().toLowerCase()
        if (t !== "crimson" && t !== "arkham") t = "amber"
        root.gothamTone = t
        GeneratedColors.setGothamTone(t)
        root.saveState()
        if (root.currentTheme === "gotham") {
            runThemeApply([root.themeApplyBin, "preset", "gotham", t])
        }
    }

    function cycleTheme() {
        var next = (root.currentTheme === "gotham") ? "dynamic" : "gotham"
        var label = (next === "gotham")
            ? I18n.t("Gotham — Brutalist Mimari", "Gotham — Brutalist Architecture")
            : I18n.t("✦ Dinamik — Matugen", "✦ Dynamic — Matugen")
        setThemePreset(next)
        Quickshell.execDetached([
            "notify-send", "-a", "Enyxma", "-t", "2200",
            I18n.t("Enyxma Tema Motoru", "Enyxma Theme Engine"),
            label
        ])
    }

    function setDim(level) {
        dimLevel = Math.max(0.0, Math.min(1.0, level))
    }

    property var _pendingThemeArgs: null

    Process {
        id: themeApplyProc
        command: []
        environment: ({ ENYXMA_SHELL_DIR: root.shellDir })
        running: false
        onExited: (code) => {
            if (root._pendingThemeArgs !== null) {
                var nextArgs = root._pendingThemeArgs
                root._pendingThemeArgs = null
                themeApplyProc.exec(nextArgs)
            } else {
                GeneratedColors.reload()
            }
        }
    }

    function runThemeApply(args) {
        if (themeApplyProc.running) {
            root._pendingThemeArgs = args
        } else {
            themeApplyProc.exec(args)
        }
    }

    function generateThemeFromImage(rawPath) {
        if (!rawPath || rawPath.length === 0) return
        runThemeApply([
            root.themeApplyBin, "image", rawPath
        ])
    }

    function generateThemeFromColor(hexColor) {
        if (!hexColor || hexColor.length === 0) return
        var hex = String(hexColor).trim()
        if (!/^#?[0-9a-fA-F]{6}$/.test(hex)) return
        runThemeApply([
            root.themeApplyBin, "color", hex
        ])
    }

    function reloadTheme() {
        GeneratedColors.reload()
    }

    // ── Kalıcı durum: yalnızca duvar kağıdı ──────────────────────────
    FileView {
        id: stateFile
        path: Quickshell.statePath("wallpaper.json")
        printErrors: false
        onLoaded: root.loadState()
        onLoadFailed: root.loadState()
    }

    function normalizeWallpaperUrl(rawUrl) {
        var s = String(rawUrl || "").trim()
        if (!s) return ""
        var marker = "/assets/wallpapers/"
        var markerIdx = s.indexOf(marker)
        if (s.indexOf("/enyxma-shell/") !== -1 && markerIdx !== -1) {
            var rel = s.substring(markerIdx + marker.length)
            if (rel === "enyxma-dark-city.png") {
                rel = "gotham/gotham-dark-city.png"
            }
            s = "file://" + root.shellDir + marker + rel
        }
        return s
    }

    function loadState() {
        if (root.stateLoaded) return
        root.stateLoaded = true
        var migrated = false
        try {
            var raw = stateFile.text()
            if (raw && raw.trim().length > 0) {
                var data = JSON.parse(raw)
                if (data && typeof data === "object" &&
                    typeof data.wallpaper === "string" && data.wallpaper.trim().length > 0) {
                    var orig = data.wallpaper.trim()
                    var saved = root.normalizeWallpaperUrl(orig)
                    if (saved !== orig) migrated = true
                    root.currentWallpaper = saved
                }
                if (data && typeof data === "object" &&
                    typeof data.theme === "string" && data.theme.trim().length > 0) {
                    var loadedTheme = data.theme.trim().toLowerCase()
                    root.currentTheme = (loadedTheme === "gotham") ? "gotham" : "dynamic"
                }
                if (data && typeof data === "object" &&
                    typeof data.gothamTone === "string" && data.gothamTone.trim().length > 0) {
                    var loadedTone = data.gothamTone.trim().toLowerCase()
                    root.gothamTone = (loadedTone === "crimson" || loadedTone === "arkham") ? loadedTone : "amber"
                }
                if (data && typeof data === "object" &&
                    data.themeWallpapers && typeof data.themeWallpapers === "object") {
                    var normMap = {}
                    var keys = Object.keys(data.themeWallpapers)
                    for (var i = 0; i < keys.length; i++) {
                        var k = keys[i]
                        var v = data.themeWallpapers[k]
                        if (typeof v === "string" && v.trim().length > 0) {
                            var nv = root.normalizeWallpaperUrl(v)
                            if (nv !== v) migrated = true
                            normMap[k] = nv
                        }
                    }
                    root.themeWallpapers = normMap
                }
                if (data && typeof data === "object" && Array.isArray(data.favoriteWallpapers)) {
                    var favs = []
                    for (var f = 0; f < data.favoriteWallpapers.length; f++) {
                        var fv = String(data.favoriteWallpapers[f] || "").trim()
                        if (fv.length > 0) favs.push(root.normalizeWallpaperUrl(fv))
                    }
                    root.favoriteWallpapers = favs
                }
                if (data && typeof data === "object" && typeof data.activePaletteId === "string" && data.activePaletteId.length > 0) {
                    root.activePaletteId = data.activePaletteId
                }
            }
        } catch (e) {
            console.warn("WallpaperState: Durum yüklenemedi:", e)
        }
        if (!root.currentWallpaper || root.currentWallpaper.length === 0) {
            root.currentWallpaper = (root.currentTheme === "gotham")
                ? root.defaultGothamWallpaper
                : root.defaultWallpaper
        } else if (migrated) {
            root.saveState()
        }
        // dimLevel bilinçli olarak yüklenmez, kara ekran korumasıdır.
        root.dimLevel = 0.0
        GeneratedColors.setGothamTone(root.gothamTone)
        GeneratedColors.setPreset(root.currentTheme)
        if (root.scannedTheme !== root.currentTheme && !root.isScanning) {
            root.scanWallpapers()
        }
    }

    function saveState() {
        try {
            stateFile.setText(JSON.stringify({
                wallpaper: root.currentWallpaper,
                theme: root.currentTheme,
                gothamTone: root.gothamTone,
                themeWallpapers: root.themeWallpapers,
                favoriteWallpapers: root.favoriteWallpapers,
                activePaletteId: root.activePaletteId
            }, null, 2))
        } catch (e) {
            console.warn("WallpaperState: Durum kaydedilemedi:", e)
        }
    }

    // ── Tarama (kabuksuz find) ───────────────────────────────────────
    Process {
        id: scanProc
        command: []
        running: false
        stdout: StdioCollector { id: scanOut }
        onExited: (code) => {
            root.isScanning = false
            root.consumeScan(scanOut.text)
            if (root.scannedTheme !== root.currentTheme) {
                root.scanWallpapers()
            }
        }
    }

    function consumeScan(text) {
        var lines = String(text || "").split("\n")
        var list = []
        var seen = {}
        for (var i = 0; i < lines.length; i++) {
            var p = lines[i].trim()
            if (!p) continue
            var fileName = p.substring(p.lastIndexOf("/") + 1)
            if (seen[fileName]) continue
            seen[fileName] = true
            list.push({
                filePath: "file://" + p,
                rawPath: p,
                fileName: fileName,
                label: root.formatLabel(fileName)
            })
        }
        list.sort(function(a, b) {
            return String(a.label).localeCompare(String(b.label))
        })
        root.wallpapers = list
    }

    function scanWallpapers() {
        if (isScanning) return
        isScanning = true
        root.scannedTheme = root.currentTheme
        var dirs = (root.currentTheme === "gotham")
            ? [root.shellDir + "/assets/wallpapers/gotham"]
            : [
                root.shellDir + "/assets/wallpapers",
                root.home + "/Pictures/Wallpapers",
                root.home + "/.local/share/wallpapers"
            ]
        scanProc.exec(["find"].concat(dirs).concat([
            "-maxdepth", "1", "-type", "f", "(",
            "-iname", "*.jpg", "-o", "-iname", "*.jpeg", "-o",
            "-iname", "*.png", "-o", "-iname", "*.webp", ")",
            "-printf", "%p\n"
        ]))
    }

    IpcHandler {
        target: "wallpaper"
        function set(path: string): void { root.setWallpaper(path) }
        function dim(level: real): void { root.setDim(level) }
        function toggle(): void { root.togglePicker() }
        function picker(): void { root.togglePicker() }
        function color(hex: string): void { root.generateThemeFromColor(hex) }
        function preset(name: string): void { root.setThemePreset(name) }
        function cycle(): void { root.cycleTheme() }
        function random(): void { root.randomWallpaper() }
        function refresh(): void { root.scanWallpapers() }
    }

    Component.onCompleted: {
        // Yalnızca duvar kağıdı listesini hazırla; tema üretme.
        root.scanWallpapers()
    }
}
