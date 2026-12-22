pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * ColorPalette — geometri bilgisinden bağımsız tek renk kaynağı ve palet kataloğu.
 *
 * İki renk kaynağı desteklenir:
 *   - "wallpaper": ~/.config/enyxma/colors.json dosyasından canlı matugen renkleri
 *   - "palette"  : birleşik katalogdan sabit küratörlü paletler
 *
 * Tüm hex değerleri yüklenirken regex ile doğrulanır; yarım yazılmış dosya
 * oturumu veya arayüzü karartamaz.
 */
Singleton {
    id: root

    readonly property string colorSource: (SettingsState.colorSource === "palette") ? "palette" : "wallpaper"
    readonly property string paletteId: SettingsState.paletteId || "auto"

    // ── Birleşik Palet Kataloğu ──────────────────────────────────────
    readonly property var curatedPalettes: [
        { id: "auto",       name: "Auto (Wallpaper)", group: "wallpaper", seed: "",        swatches: ["#0B0F17", "#1E293B", "#38BDF8", "#818CF8", "#F2F4F8"] },
        { id: "amber",      name: "Amber Noir",       group: "technical", seed: "#F0B429", swatches: ["#07080B", "#11141C", "#F0B429", "#FCD34D", "#E2E8F0"] },
        { id: "crimson",    name: "Crimson Noir",     group: "technical", seed: "#DC2626", swatches: ["#07080B", "#171219", "#DC2626", "#FCA5A5", "#F1F5F9"] },
        { id: "arkham",     name: "Arkham Slate",     group: "technical", seed: "#5AA9E6", swatches: ["#07080B", "#111A22", "#5AA9E6", "#B9E8FD", "#E2E8F0"] },
        { id: "catppuccin", name: "Catppuccin Mocha", group: "classic",   seed: "#CBA6F7", swatches: ["#1E1E2E", "#313244", "#CBA6F7", "#89B4FA", "#CDD6F4"] },
        { id: "tokyonight", name: "Tokyo Night",      group: "classic",   seed: "#7AA2F7", swatches: ["#1A1B26", "#24283B", "#7AA2F7", "#BB9AF7", "#C0CAF5"] },
        { id: "gruvbox",    name: "Gruvbox Dark",     group: "classic",   seed: "#FABD2F", swatches: ["#282828", "#3C3836", "#FABD2F", "#FE8019", "#EBDBB2"] },
        { id: "dracula",    name: "Dracula",          group: "classic",   seed: "#BD93F9", swatches: ["#282A36", "#44475A", "#BD93F9", "#FF79C6", "#F8F8F2"] },
        { id: "nord",       name: "Nord",             group: "classic",   seed: "#88C0D0", swatches: ["#2E3440", "#3B4252", "#88C0D0", "#81A1C1", "#ECEFF4"] },
        { id: "kanagawa",   name: "Kanagawa Wave",    group: "classic",   seed: "#7E9CD8", swatches: ["#1F1F28", "#2A2A37", "#7E9CD8", "#957FB8", "#DCD7BA"] }
    ]

    // Geriye dönük uyumluluk görünümleri (Faz 3'te Ayarlar yenilendiğinde sadeleşir)
    readonly property var technicalPalettes: [
        { id: "amber",   name: "Amber Noir",   swatches: ["#07080B", "#11141C", "#F0B429", "#FCD34D", "#E2E8F0"] },
        { id: "crimson", name: "Crimson Noir", swatches: ["#07080B", "#171219", "#DC2626", "#FCA5A5", "#F1F5F9"] },
        { id: "arkham",  name: "Arkham Slate", swatches: ["#07080B", "#111A22", "#5AA9E6", "#B9E8FD", "#E2E8F0"] }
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

    // Anında 0 ms geçişli yüksek kontrastlı sabit palet tanımları
    readonly property var _fixedMap: ({
        amber: {
            primary: "#f0b429", primaryFg: "#07080b", primaryContainer: "#241e0a", primaryContainerFg: "#fcd34d",
            secondary: "#64748b", secondaryFg: "#07080b", tertiary: "#94a3b8", tertiaryFg: "#07080b",
            background: "#07080b", backgroundFg: "#e2e8f0", surface: "#0b0d12", surfaceFg: "#e2e8f0",
            surfaceContainer: "#11141c", surfaceContainerHigh: "#171b26", surfaceVariantFg: "#94a3b8",
            outline: "#333c4d", outlineVariant: "#222834", danger: "#e11d48", dangerFg: "#07080b"
        },
        crimson: {
            primary: "#dc2626", primaryFg: "#f8fafc", primaryContainer: "#2b090d", primaryContainerFg: "#fca5a5",
            secondary: "#64748b", secondaryFg: "#07080b", tertiary: "#94a3b8", tertiaryFg: "#07080b",
            background: "#07080b", backgroundFg: "#e2e8f0", surface: "#0b0d12", surfaceFg: "#e2e8f0",
            surfaceContainer: "#11141c", surfaceContainerHigh: "#171b26", surfaceVariantFg: "#94a3b8",
            outline: "#333c4d", outlineVariant: "#222834", danger: "#e11d48", dangerFg: "#07080b"
        },
        arkham: {
            primary: "#5aa9e6", primaryFg: "#07080b", primaryContainer: "#0f2233", primaryContainerFg: "#b9e8fd",
            secondary: "#64748b", secondaryFg: "#07080b", tertiary: "#94a3b8", tertiaryFg: "#07080b",
            background: "#07080b", backgroundFg: "#e2e8f0", surface: "#0b0d12", surfaceFg: "#e2e8f0",
            surfaceContainer: "#11141c", surfaceContainerHigh: "#171b26", surfaceVariantFg: "#94a3b8",
            outline: "#333c4d", outlineVariant: "#222834", danger: "#e11d48", dangerFg: "#07080b"
        }
    })

    // Canlı ~/.config/enyxma/colors.json renkleri
    property color _livePrimary: "#38bdf8"
    property color _livePrimaryFg: "#00344a"
    property color _livePrimaryContainer: "#0c4a6e"
    property color _livePrimaryContainerFg: "#bae6fd"
    property color _liveSecondary: "#818cf8"
    property color _liveSecondaryFg: "#0b0f17"
    property color _liveTertiary: "#c4b5fd"
    property color _liveTertiaryFg: "#1a1033"
    property color _liveBackground: "#0b0f17"
    property color _liveBackgroundFg: "#e6e9f0"
    property color _liveSurface: "#0f1420"
    property color _liveSurfaceFg: "#e6e9f0"
    property color _liveSurfaceContainer: "#151b28"
    property color _liveSurfaceContainerHigh: "#1c2333"
    property color _liveSurfaceVariantFg: "#a7b0c0"
    property color _liveOutline: "#3a4356"
    property color _liveOutlineVariant: "#242c3b"
    property color _liveDanger: "#f43f5e"
    property color _liveDangerFg: "#3d0011"

    readonly property var _fixed: (root.colorSource === "palette" && root._fixedMap[root.paletteId])
        ? root._fixedMap[root.paletteId]
        : null

    // ── Dışa Açık Semantik Renk Rolleri ──────────────────────────────
    readonly property color primary: root._fixed ? root._fixed.primary : root._livePrimary
    readonly property color primaryFg: root._fixed ? root._fixed.primaryFg : root._livePrimaryFg
    readonly property color primaryContainer: root._fixed ? root._fixed.primaryContainer : root._livePrimaryContainer
    readonly property color primaryContainerFg: root._fixed ? root._fixed.primaryContainerFg : root._livePrimaryContainerFg

    readonly property color secondary: root._fixed ? root._fixed.secondary : root._liveSecondary
    readonly property color secondaryFg: root._fixed ? root._fixed.secondaryFg : root._liveSecondaryFg
    readonly property color tertiary: root._fixed ? root._fixed.tertiary : root._liveTertiary
    readonly property color tertiaryFg: root._fixed ? root._fixed.tertiaryFg : root._liveTertiaryFg

    readonly property color background: root._fixed ? root._fixed.background : root._liveBackground
    readonly property color backgroundFg: root._fixed ? root._fixed.backgroundFg : root._liveBackgroundFg
    readonly property color surface: root._fixed ? root._fixed.surface : root._liveSurface
    readonly property color surfaceFg: root._fixed ? root._fixed.surfaceFg : root._liveSurfaceFg
    readonly property color surfaceContainer: root._fixed ? root._fixed.surfaceContainer : root._liveSurfaceContainer
    readonly property color surfaceContainerHigh: root._fixed ? root._fixed.surfaceContainerHigh : root._liveSurfaceContainerHigh
    readonly property color surfaceVariantFg: root._fixed ? root._fixed.surfaceVariantFg : root._liveSurfaceVariantFg

    readonly property color outline: root._fixed ? root._fixed.outline : root._liveOutline
    readonly property color outlineVariant: root._fixed ? root._fixed.outlineVariant : root._liveOutlineVariant

    readonly property color danger: root._fixed ? root._fixed.danger : root._liveDanger
    readonly property color dangerFg: root._fixed ? root._fixed.dangerFg : root._liveDangerFg

    // Solid profil için yüksek kontrastlı nötr koyu mat yüzey katmanları
    readonly property color solidBg: "#07080b"
    readonly property color solidSurface: "#0b0d12"
    readonly property color solidContainer: "#11141c"
    readonly property color solidContainerHigh: "#171b26"
    readonly property color solidOutline: "#222834"
    readonly property color solidFg: "#e2e8f0"
    readonly property color solidVariantFg: "#94a3b8"

    // Gelecek açık tema desteği için yüzey parlaklık ölçümü
    readonly property bool isLight: (0.299 * root.surface.r + 0.587 * root.surface.g + 0.114 * root.surface.b) > 0.5

    function activePaletteName(isEn) {
        if (root.colorSource === "wallpaper" || root.paletteId === "auto") {
            return isEn ? "Wallpaper Auto" : "Duvar Kağıdı"
        }
        var entry = root.paletteById(root.paletteId)
        return entry ? entry.name : root.paletteId
    }

    function paletteById(id) {
        var key = String(id || "").trim().toLowerCase()
        for (var i = 0; i < root.curatedPalettes.length; i++) {
            if (root.curatedPalettes[i].id === key) return root.curatedPalettes[i]
        }
        return root.curatedPalettes[0]
    }

    function isFixedTechnicalPalette(id) {
        var key = String(id || "").trim().toLowerCase()
        return !!root._fixedMap[key]
    }

    function accentForPalette(id) {
        var entry = root.paletteById(id)
        if (entry && entry.seed && entry.seed.length > 0) return entry.seed
        return "#38bdf8"
    }

    FileView {
        id: paletteFile
        path: (Quickshell.env("HOME") || "") + "/.config/enyxma/colors.json"
        printErrors: false
        blockLoading: false
        watchChanges: true
        onFileChanged: paletteFile.reload()
        onLoaded: root._applyJson(paletteFile.text())
    }

    function _applyJson(raw) {
        try {
            var s = String(raw || "").trim()
            if (!s) return
            var d = JSON.parse(s)
            if (!d || typeof d !== "object") return
            var re = /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/
            if (typeof d.primary === "string" && re.test(d.primary)) root._livePrimary = d.primary
            if (typeof d.primaryFg === "string" && re.test(d.primaryFg)) root._livePrimaryFg = d.primaryFg
            if (typeof d.primaryContainer === "string" && re.test(d.primaryContainer)) root._livePrimaryContainer = d.primaryContainer
            if (typeof d.primaryContainerFg === "string" && re.test(d.primaryContainerFg)) root._livePrimaryContainerFg = d.primaryContainerFg
            if (typeof d.secondary === "string" && re.test(d.secondary)) root._liveSecondary = d.secondary
            if (typeof d.secondaryFg === "string" && re.test(d.secondaryFg)) root._liveSecondaryFg = d.secondaryFg
            if (typeof d.tertiary === "string" && re.test(d.tertiary)) root._liveTertiary = d.tertiary
            if (typeof d.tertiaryFg === "string" && re.test(d.tertiaryFg)) root._liveTertiaryFg = d.tertiaryFg
            if (typeof d.background === "string" && re.test(d.background)) root._liveBackground = d.background
            if (typeof d.backgroundFg === "string" && re.test(d.backgroundFg)) root._liveBackgroundFg = d.backgroundFg
            if (typeof d.surface === "string" && re.test(d.surface)) root._liveSurface = d.surface
            if (typeof d.surfaceFg === "string" && re.test(d.surfaceFg)) root._liveSurfaceFg = d.surfaceFg
            if (typeof d.surfaceContainer === "string" && re.test(d.surfaceContainer)) root._liveSurfaceContainer = d.surfaceContainer
            if (typeof d.surfaceContainerHigh === "string" && re.test(d.surfaceContainerHigh)) root._liveSurfaceContainerHigh = d.surfaceContainerHigh
            if (typeof d.surfaceVariantFg === "string" && re.test(d.surfaceVariantFg)) root._liveSurfaceVariantFg = d.surfaceVariantFg
            if (typeof d.outline === "string" && re.test(d.outline)) root._liveOutline = d.outline
            if (typeof d.outlineVariant === "string" && re.test(d.outlineVariant)) root._liveOutlineVariant = d.outlineVariant
            if (typeof d.danger === "string" && re.test(d.danger)) root._liveDanger = d.danger
            if (typeof d.dangerFg === "string" && re.test(d.dangerFg)) root._liveDangerFg = d.dangerFg
        } catch (e) {
            console.warn("ColorPalette: colors.json okunamadı:", e)
        }
    }

    function reload() {
        paletteFile.reload()
    }
}
