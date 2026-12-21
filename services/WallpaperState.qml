pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * WallpaperState — duvar kağıdı galerisi, karartma ve tema motoru tetikleyicisi.
 *
 * Faz 1 Ayrıştırması:
 *  - Stil profili (`SettingsState.styleProfile`) ile renk paleti
 *    (`SettingsState.colorSource` / `SettingsState.paletteId`) artık
 *    tamamen bağımsızdır ve tek otorite olarak `settings.json` içinde saklanır.
 *  - `wallpaper.json` yalnızca duvar kağıdı ve favori yollarını tutar; eski
 *    `theme`/`gothamTone`/`activePaletteId` alanları açılışta tek seferlik
 *    otomatik göç ile `SettingsState`'e aktarılır.
 *  - Duvar kağıdı taraması artık stil profiline göre kullanıcı duvar
 *    kağıtlarını gizlemez; tüm dizinler her stilde erişilebilirdir.
 */
Singleton {
    id: root

    property string currentWallpaper: ""
    property var favoriteWallpapers: []
    property real dimLevel: 0.0
    property bool pickerVisible: false
    property var wallpapers: []
    property bool isScanning: false
    property bool stateLoaded: false

    // Eski wallpaper.json'dan okunan tek seferlik göç verileri
    property string _legacyTheme: "dynamic"
    property string _legacyTone: "amber"
    property string _legacyPaletteId: "auto"
    property string _lastTechnicalTone: "amber"

    // Geriye dönük uyumluluk salt-okunur köprüleri
    readonly property string currentTheme: (SettingsState.styleProfile === "sharp") ? "gotham" : "dynamic"
    readonly property string gothamTone: (SettingsState.paletteId === "crimson" || SettingsState.paletteId === "arkham" || SettingsState.paletteId === "amber")
        ? SettingsState.paletteId
        : root._lastTechnicalTone
    readonly property string activePaletteId: SettingsState.paletteId

    readonly property string home: Quickshell.env("HOME") || ""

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

    readonly property var curatedPalettes: ColorPalette.curatedPalettes
    readonly property var gothamPalettes: ColorPalette.technicalPalettes
    readonly property var dynamicPalettes: ColorPalette.dynamicPalettes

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

    function togglePicker() {
        if (pickerVisible) { pickerVisible = false; return }
        openPicker()
    }
    function openPicker() {
        pickerVisible = true
        if (wallpapers.length === 0) scanWallpapers()
    }
    function closePicker() { pickerVisible = false }

    function formatLabel(fileName) {
        if (!fileName) return ""
        var name = String(fileName).replace(/\.[^/.]+$/, "")
        name = name.replace(/^enyxma[-_]/i, "")
        return name.replace(/[-_]+/g, " ").replace(/\b\w/g, function(m) { return m.toUpperCase() })
    }

    function _rawWallpaperPath() {
        var wp = (root.currentWallpaper && root.currentWallpaper.length > 0)
            ? root.currentWallpaper
            : root.defaultWallpaper
        return String(wp).replace(/^file:\/\//, "")
    }

    // ── Kanonik Tema Motoru Tetikleyicisi ────────────────────────────
    function applyCurrentTheme() {
        var prof = SettingsState.styleProfile || "rounded"
        var src = SettingsState.colorSource || "wallpaper"
        var pal = SettingsState.paletteId || "auto"

        if (src === "palette" && pal !== "auto") {
            runThemeApply([root.themeApplyBin, "palette", pal, prof])
        } else {
            var raw = root._rawWallpaperPath()
            if (raw && raw.length > 0) {
                runThemeApply([root.themeApplyBin, "image", raw, prof])
            }
        }
    }

    function setStyleProfile(profileId) {
        var next = SettingsState.normalizeStyleProfile(profileId)
        SettingsState.setStyleProfile(next, false)
        root.applyCurrentTheme()
    }

    function setPalette(paletteId) {
        var id = SettingsState.normalizePaletteId(paletteId)
        if (id === "amber" || id === "crimson" || id === "arkham") {
            root._lastTechnicalTone = id
        }
        var src = (id === "auto") ? "wallpaper" : "palette"
        SettingsState.setColorPalette(src, id, false)
        root.applyCurrentTheme()
    }

    function cycleStyleProfile() {
        var next = (SettingsState.styleProfile === "sharp") ? "rounded" : "sharp"
        var label = (next === "sharp")
            ? I18n.t("Keskin Stil — Kenara Yaslı Mimari", "Sharp Style — Docked Architecture")
            : I18n.t("Yuvarlatılmış Stil — Yüzen Cam", "Rounded Style — Floating Glass")
        root.setStyleProfile(next)
        Quickshell.execDetached([
            "notify-send", "-a", "Enyxma", "-t", "2200",
            I18n.t("Enyxma Stil Motoru", "Enyxma Style Engine"),
            label
        ])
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
        saveState()
        if (SettingsState.colorSource === "wallpaper") {
            root.applyCurrentTheme()
        }
    }

    // ── Geriye Dönük Uyumluluk Metodları (Faz 2-3 boyunca korunur) ──
    function applyDynamicPalette(paletteId, seedHex) {
        var id = SettingsState.normalizePaletteId(paletteId || "auto")
        if (id !== "auto") {
            root.setPalette(id)
        } else if (seedHex && String(seedHex).trim().length > 0) {
            root.generateThemeFromColor(seedHex)
        } else {
            root.setPalette("auto")
        }
    }

    function setThemePreset(presetName) {
        var name = String(presetName || "").trim().toLowerCase()
        if (name === "gotham" || name === "sharp") {
            SettingsState.setStyleProfile("sharp", false)
            if (SettingsState.colorSource !== "palette" || !ColorPalette.isFixedTechnicalPalette(SettingsState.paletteId)) {
                SettingsState.setColorPalette("palette", root._lastTechnicalTone || "amber", true)
            }
            root.applyCurrentTheme()
        } else {
            SettingsState.setStyleProfile("rounded", false)
            SettingsState.setColorPalette("wallpaper", "auto", true)
            root.applyCurrentTheme()
        }
    }

    function setGothamTone(tone) {
        var t = String(tone || "").trim().toLowerCase()
        if (t !== "crimson" && t !== "arkham") t = "amber"
        root._lastTechnicalTone = t
        root.setPalette(t)
    }

    function cycleTheme() {
        root.cycleStyleProfile()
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
                ColorPalette.reload()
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
            root.themeApplyBin, "image", rawPath, SettingsState.styleProfile || "rounded"
        ])
    }

    function generateThemeFromColor(hexColor) {
        if (!hexColor || hexColor.length === 0) return
        var hex = String(hexColor).trim()
        if (!/^#?[0-9a-fA-F]{6}$/.test(hex)) return
        runThemeApply([
            root.themeApplyBin, "color", hex, SettingsState.styleProfile || "rounded", SettingsState.paletteId || "custom"
        ])
    }

    function reloadTheme() {
        ColorPalette.reload()
    }

    // ── Kalıcı durum: duvar kağıdı ve favoriler ──────────────────────
    FileView {
        id: stateFile
        path: Quickshell.statePath("wallpaper.json")
        printErrors: false
        onLoaded: root.loadState()
        onLoadFailed: root.loadState()
    }

    Connections {
        target: SettingsState
        function onThemeMigrationNeeded() {
            if (root.stateLoaded) {
                SettingsState.migrateLegacyTheme(root._legacyTheme, root._legacyTone, root._legacyPaletteId)
            }
        }
        function onThemeApplyRequested() {
            root.applyCurrentTheme()
        }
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
                    root._legacyTheme = data.theme.trim().toLowerCase()
                }
                if (data && typeof data === "object" &&
                    typeof data.gothamTone === "string" && data.gothamTone.trim().length > 0) {
                    var loadedTone = data.gothamTone.trim().toLowerCase()
                    if (loadedTone === "crimson" || loadedTone === "arkham" || loadedTone === "amber") {
                        root._legacyTone = loadedTone
                        root._lastTechnicalTone = loadedTone
                    }
                }
                if (data && typeof data === "object" && Array.isArray(data.favoriteWallpapers)) {
                    var favs = []
                    for (var f = 0; f < data.favoriteWallpapers.length; f++) {
                        var fv = String(data.favoriteWallpapers[f] || "").trim()
                        if (fv.length > 0) favs.push(root.normalizeWallpaperUrl(fv))
                    }
                    root.favoriteWallpapers = favs
                }
                if (data && typeof data === "object" &&
                    typeof data.activePaletteId === "string" && data.activePaletteId.length > 0) {
                    root._legacyPaletteId = data.activePaletteId
                }
            }
        } catch (e) {
            console.warn("WallpaperState: Durum yüklenemedi:", e)
        }

        SettingsState.migrateLegacyTheme(root._legacyTheme, root._legacyTone, root._legacyPaletteId)

        if (!root.currentWallpaper || root.currentWallpaper.length === 0) {
            root.currentWallpaper = (SettingsState.styleProfile === "sharp")
                ? root.defaultGothamWallpaper
                : root.defaultWallpaper
        } else if (migrated) {
            root.saveState()
        }
        // dimLevel bilinçli olarak yüklenmez, kara ekran korumasıdır.
        root.dimLevel = 0.0
        root.scanWallpapers()
    }

    function saveState() {
        try {
            stateFile.setText(JSON.stringify({
                wallpaper: root.currentWallpaper,
                favoriteWallpapers: root.favoriteWallpapers
            }, null, 2))
        } catch (e) {
            console.warn("WallpaperState: Durum kaydedilemedi:", e)
        }
    }

    // ── Tarama (tüm duvar kağıdı dizinleri, kabuksuz find) ───────────
    Process {
        id: scanProc
        command: []
        running: false
        stdout: StdioCollector { id: scanOut }
        onExited: (code) => {
            root.isScanning = false
            root.consumeScan(scanOut.text)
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
        var dirs = [
            root.shellDir + "/assets/wallpapers",
            root.shellDir + "/assets/wallpapers/gotham",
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

    IpcHandler {
        target: "theme"
        function setProfile(id: string): void { root.setStyleProfile(id) }
        function cycleProfile(): void { root.cycleStyleProfile() }
        function setPalette(id: string): void { root.setPalette(id) }
        function setWallpaperStage(id: string): void { SettingsState.setWallpaperStage(id) }
        function apply(): void { root.applyCurrentTheme() }
    }
}
