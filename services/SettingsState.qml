pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * SettingsState — Enyxma Shell merkezi kalici ayar ve sistem kontrol yoneticisi.
 *
 * Tek kaynak: ~/.config/enyxma/settings.json
 * Faz 3: Genel bakis, canli Hyprland pencere geometrisi, ekran/monitor,
 * klavye/fare ayarlari, global arama dizini ve tek tikla Geri Al destegi.
 */
Singleton {
    id: root

    property bool isOpen: false
    property string activeTab: "profile" // profile | appearance | bar | plugins | display | power | system
    property int requestedSystemSubTab: -1
    readonly property var validTabs: ["profile", "appearance", "bar", "plugins", "display", "power", "system"]

    function normalizeTab(tab) {
        var t = String(tab || "")
        if (root.validTabs.indexOf(t) >= 0) return t
        if (t === "overview") return "profile"
        if (t === "nixos") return "system"
        if (t === "input") return "display"
        if (t === "usage") return "plugins"
        return "profile"
    }

    readonly property string _sysLocale: String(Quickshell.env("LC_ALL") || Quickshell.env("LANG") || "en_US.UTF-8").toLowerCase()
    readonly property string defaultLanguage: _sysLocale.indexOf("tr") === 0 ? "tr" : "en"
    readonly property string defaultKbLayout: String(Quickshell.env("ENYXMA_KB_LAYOUT") || (_sysLocale.indexOf("tr") === 0 ? "tr" : "us"))

    // ── Gorunum, Stil Profili ve Bar ───────────────────────────────
    property int schemaVersion: 2
    property bool _needsThemeMigration: false
    property bool _dirReady: false
    property bool _pendingSave: false
    property string styleProfile: "glass"     // solid | glass
    property string colorSource: "wallpaper"  // wallpaper | palette
    property string paletteId: "auto"         // auto | amber | crimson | arkham | catppuccin | tokyonight | gruvbox | dracula | nord | kanagawa
    property string wallpaperStage: "carousel" // console | carousel
    property bool welcomeCompleted: true
    signal themeMigrationNeeded()
    signal themeApplyRequested()
    signal firstBootWelcomeNeeded()

    property string language: root.defaultLanguage // tr | en
    property real uiScale: 1.0 // 0.90 | 1.00 | 1.15 | 1.25
    property bool reduceMotion: false
    property bool barVisible: true
    property int barHeightOffset: 0
    property string brandMark: "tamga"            // tamga | tengri | spark
    property string workspaceLabelStyle: "tamga"  // tamga | numbers | dots

    function normalizeBrandMark(id) {
        var s = String(id || "").trim().toLowerCase()
        if (s === "tengri" || s === "spark") return s
        return "tamga"
    }

    function normalizeWorkspaceLabelStyle(id) {
        var s = String(id || "").trim().toLowerCase()
        if (s === "numbers" || s === "dots") return s
        return "tamga"
    }

    function normalizeStyleProfile(id) {
        var s = String(id || "").trim().toLowerCase()
        if (s === "solid" || s === "sharp" || s === "gotham") return "solid"
        return "glass"
    }

    function normalizeColorSource(src) {
        return (String(src || "").trim().toLowerCase() === "palette") ? "palette" : "wallpaper"
    }

    function normalizePaletteId(id) {
        var s = String(id || "").trim().toLowerCase()
        var valid = ["auto", "amber", "crimson", "arkham", "catppuccin", "tokyonight", "gruvbox", "dracula", "nord", "kanagawa"]
        return valid.indexOf(s) >= 0 ? s : "auto"
    }

    function normalizeWallpaperStage(id) {
        return (String(id || "").trim().toLowerCase() === "console") ? "console" : "carousel"
    }

    // ── Hyprland Pencere Geometrisi ──────────────────────────────────
    property bool customHyprStyle: false
    property bool customHyprRounding: false
    property int hyprRounding: 8
    property int hyprGapsIn: 4
    property int hyprGapsOut: 8
    property int hyprBorderSize: 2
    property bool hyprBlur: true
    property real hyprActiveOpacity: 1.0
    property real hyprInactiveOpacity: 0.95
    property bool hyprShadow: true
    property bool hyprAnimations: true
    property int hyprVrr: 0 // 0=Kapali, 1=Her Zaman, 2=Tam Ekran
    property bool hyprAutoHdr: false // false=cm_auto_hdr 0 (siyah ekran korumasi)
    property bool lowPowerMode: false

    // ── Canli Sistem & NixOS Kimligi (Evrensel) ──────────────────────
    property bool isNixos: false
    property bool hasNh: false
    property string nixosVersion: "—"
    property string nixosKernel: "—"
    property string nixosGeneration: "—"
    property string nixosHost: "—"
    property string nixosFlakePath: "/etc/nixos"
    property string detectedTerminal: ""
    property var availableTerminals: []
    property var availableFileManagers: []
    readonly property string resolvedTerminal: {
        if (root.detectedTerminal && root.detectedTerminal.length > 0) return root.detectedTerminal
        return (root.defaultTerminal === "foot") ? "foot" : "kitty"
    }
    property string copyFeedback: ""
    property string lastCopiedCmd: ""

    readonly property var maintenanceCommands: {
        var _l = I18n.lang
        var fp = root.nixosFlakePath || "/etc/nixos"
        if (root.isNixos) {
            if (root.hasNh) {
                return [
                    { label: I18n.t("Sistemi Uygula", "Switch System"), cmd: "nh os switch " + fp, argv: ["nh", "os", "switch", fp] },
                    { label: I18n.t("Sonraki Açılış İçin Derle", "Build for Boot"), cmd: "nh os boot " + fp, argv: ["nh", "os", "boot", fp] },
                    { label: I18n.t("Nesilleri Listele", "List Generations"), cmd: "nixos-rebuild list-generations", argv: ["nixos-rebuild", "list-generations"] },
                    { label: I18n.t("Eski Nesilleri Temizle", "Clean Generations"), cmd: "nh clean all --keep 5", argv: ["nh", "clean", "all", "--keep", "5"] }
                ]
            }
            return [
                { label: I18n.t("Sistemi Uygula", "Switch System"), cmd: "sudo nixos-rebuild switch --flake " + fp, argv: ["sudo", "nixos-rebuild", "switch", "--flake", fp] },
                { label: I18n.t("Sonraki Açılış İçin Derle", "Build for Boot"), cmd: "sudo nixos-rebuild boot --flake " + fp, argv: ["sudo", "nixos-rebuild", "boot", "--flake", fp] },
                { label: I18n.t("Nesilleri Listele", "List Generations"), cmd: "nixos-rebuild list-generations", argv: ["nixos-rebuild", "list-generations"] },
                { label: I18n.t("Eski Nesilleri Temizle", "Clean Generations"), cmd: "sudo nix-collect-garbage -d", argv: ["sudo", "nix-collect-garbage", "-d"] }
            ]
        }
        return [
            { label: I18n.t("Hyprland Yenile", "Reload Hyprland"), cmd: "hyprctl reload", argv: ["hyprctl", "reload"] },
            { label: I18n.t("Son Açılış Hata Günlükleri", "Boot Error Logs"), cmd: "journalctl -p 3 -xb", argv: ["journalctl", "-p", "3", "-xb"] },
            { label: I18n.t("Disk Kullanımı", "Disk Usage"), cmd: "df -h /", argv: ["df", "-h", "/"] },
            { label: I18n.t("Sistem Çalışma Süresi", "System Uptime"), cmd: "uptime -p", argv: ["uptime", "-p"] }
        ]
    }

    // ── Ekran, Gece Isigi ve Monitorler ──────────────────────────────
    property var monitors: []
    property bool nightLightEnabled: false
    property int nightLightTemp: 4500

    // ── Bildirim, Guc ve Varsayilan Uygulamalar ──────────────────────
    property int notifTimeoutSec: 5
    property string defaultTerminal: "kitty"
    property string defaultFileManager: "nautilus"
    property bool idleEnabled: true
    property int idleLockMin: 5
    property int idleScreenOffMin: 10
    property int idleSuspendMin: 0

    // ── Klavye ve Fare ───────────────────────────────────────────────
    property string kbLayout: root.defaultKbLayout
    property int kbRepeatRate: 35
    property int kbRepeatDelay: 250
    property real mouseSensitivity: 0.0
    property bool naturalScroll: false

    // ── Ust Cubuk Modulleri ──────────────────────────────────────────
    property bool showWorkspaces: true
    property bool showWindowTitle: true
    property bool showClock: true
    property bool showClockSeconds: false
    property bool clock24h: true
    property bool centerQuickShelf: true
    property bool enableIsland: true
    property bool enableAudioSpectrum: true
    property bool islandNotifications: true
    property bool keepAwake: false
    property bool showSystemStats: true
    property bool showNetwork: false
    property bool showVolume: true
    property bool showPower: true
    property bool unifiedSystemCapsule: true
    property bool showNotifications: true
    property bool showScreenTime: true
    property bool showTray: true
    readonly property var defaultBarRightOrder: ["systemStats", "screenTime", "plugins", "volume", "power", "tray", "notifications", "network", "focus", "containers"]
    property var barRightOrder: defaultBarRightOrder.slice()

    function barOrderIndex(key) {
        var list = root.barRightOrder || root.defaultBarRightOrder
        var idx = list.indexOf(String(key))
        if (idx >= 0) return idx
        var fb = root.defaultBarRightOrder.indexOf(String(key))
        return fb >= 0 ? fb : 99
    }

    function moveBarModule(key, delta) {
        var k = String(key || "")
        if (!k) return
        var list = (root.barRightOrder || root.defaultBarRightOrder).slice()
        for (var i = 0; i < root.defaultBarRightOrder.length; i++) {
            if (list.indexOf(root.defaultBarRightOrder[i]) < 0) list.push(root.defaultBarRightOrder[i])
        }
        var idx = list.indexOf(k)
        if (idx < 0) return
        var target = idx + (delta < 0 ? -1 : 1)
        while (target >= 0 && target < list.length && ["focus", "containers", "plugins"].indexOf(list[target]) >= 0) {
            target += (delta < 0 ? -1 : 1)
        }
        if (target < 0 || target >= list.length) return
        recordUndo(I18n.t("Üst çubuk sırası güncellendi", "Top bar order updated"))
        var tmp = list[idx]
        list[idx] = list[target]
        list[target] = tmp
        root.barRightOrder = list
        save()
    }

    function resetBarOrder() {
        recordUndo(I18n.t("Üst çubuk sırası sıfırlandı", "Top bar order reset"))
        root.barRightOrder = root.defaultBarRightOrder.slice()
        root.showNetwork = false
        root.centerQuickShelf = true
        save()
    }

    function setActiveTab(tab) {
        var t = root.normalizeTab(tab)
        if (root.activeTab === t) return
        root.activeTab = t
        root.saveQuiet()
    }

    // ── Yerlesik Eklenti Anahtarlari ─────────────────────────────────
    property bool enableAudioMixer: true
    property bool enableBluetoothPanel: true
    property bool enableWifiQr: true
    property bool enableFocusTimer: false
    property bool enableContainerMonitor: false
    property var enabledPlugins: []
    property var disabledPlugins: []
    property var _pendingDefaultPlugins: []

    // ── Geri Al / Undo ve Otomatik Kayit Göstergesi ──────────────────
    property string undoLabel: ""
    property var _undoSnapshot: null
    readonly property bool canUndo: _undoSnapshot !== null
    property bool justSaved: false

    Timer {
        id: savedTimer
        interval: 2200
        repeat: false
        onTriggered: root.justSaved = false
    }

    function dismissUndo() {
        root.undoLabel = ""
        root._undoSnapshot = null
    }

    // ── Global Ayar Arama Dizini ─────────────────────────────────────
    readonly property var searchEntries: root.language === "en" ? [
        { tab: "profile",    title: "Profile & System Dossier",      keywords: "profile overview user host cpu gpu ram uptime palette" },
        { tab: "appearance", title: "Surface Style & Color Palette", keywords: "theme style solid glass palette matugen gotham dynamic appearance colors" },
        { tab: "appearance", title: "UI Scale & Typography",         keywords: "ui scale font size zoom text icon readability 90 100 115 125" },
        { tab: "appearance", title: "Wallpaper Gallery",             keywords: "wallpaper background gallery" },
        { tab: "appearance", title: "Hyprland Window Geometry",      keywords: "rounding gaps border blur opacity shadow animations" },
        { tab: "appearance", title: "Low Power & Reduce Motion",     keywords: "animation reduce motion low power performance vm battery" },
        { tab: "bar",        title: "Top Bar Visibility & Height",   keywords: "top bar height visible hide show" },
        { tab: "bar",        title: "Brand Mark & Workspace Glyphs", keywords: "brand logo icon glyph tamga orkhon gokturk turkic runic tengri spark workspace numbers dots" },
        { tab: "bar",        title: "Top Bar Modules & Order",       keywords: "workspaces window title clock seconds quick shelf island notch cava spectrum notifications telemetry capsule network audio power screentime tray" },
        { tab: "display",    title: "Monitors, VRR & Night Light",   keywords: "resolution refresh rate hz scale monitor vrr adaptive sync hdr night light hyprsunset kelvin" },
        { tab: "display",    title: "Keyboard & Pointer",            keywords: "keyboard layout tr us de repeat rate delay mouse sensitivity natural scroll touchpad" },
        { tab: "power",      title: "Auto Lock, Screen Off & Sleep", keywords: "hypridle lock screen off suspend timeout idle power" },
        { tab: "power",      title: "Notifications & Do Not Disturb",keywords: "notification timeout dnd do not disturb alerts" },
        { tab: "plugins",    title: "Built-in Modules & Enyxma Time",keywords: "audio mixer bluetooth qr focus timer container monitor screentime" },
        { tab: "plugins",    title: "Local Plugin Slot",             keywords: "plugin record local slot folder" },
        { tab: "system",     title: "Hardware & System Overview",    keywords: "hardware cpu gpu ram disk network freshness update status" },
        { tab: "system",     title: "Language & Default Apps",       keywords: "language english turkish terminal kitty foot file manager nautilus yazi thunar" },
        { tab: "system",     title: "Health, Flake & Generations",   keywords: "nixos doctor health generation kernel nh clean switch boot rollback flake config settings.json welcome wizard" }
    ] : [
        { tab: "profile",    title: "Profil ve Sistem Dosyası",      keywords: "profil genel bakış kullanıcı host cpu gpu ram açık süre palet" },
        { tab: "appearance", title: "Yüzey Stili ve Renk Paleti",    keywords: "tema stil solid glass mat cam palet matugen gotham dinamik görünüm renk" },
        { tab: "appearance", title: "Arayüz Ölçeği ve Yazı Boyutu",  keywords: "arayüz ölçeği yazı boyutu ikon büyütme okunabilirlik font scale 90 100 115 125" },
        { tab: "appearance", title: "Duvar Kağıdı Galerisi",         keywords: "wallpaper duvar kağıdı arka plan" },
        { tab: "appearance", title: "Hyprland Pencere Geometrisi",   keywords: "köşe yuvarlaklık rounding boşluk gaps kenarlık border bulanıklık blur opaklık opacity gölge shadow animasyon" },
        { tab: "appearance", title: "Düşük Güç ve Hareket Azalt",    keywords: "animasyon reduce motion düşük güç performans vm pil" },
        { tab: "bar",        title: "Üst Çubuk Görünürlük ve Boyut", keywords: "üst çubuk yükseklik görünür gizle göster" },
        { tab: "bar",        title: "Marka Damgası ve Çalışma Alanı Simgeleri", keywords: "marka logo ikon simge damga tamga orhun göktürk tengri yıldız çalışma alanı rakam nokta" },
        { tab: "bar",        title: "Üst Çubuk Modülleri ve Sıra",   keywords: "çalışma alanları pencere adı saat saniye hızlı raf telemetri kapsül ağ ses güç ekran süresi bildirim tepsi" },
        { tab: "display",    title: "Monitör, VRR ve Gece Işığı",    keywords: "çözünürlük yenileme hızı hz ölçek scale monitör vrr adaptive sync hdr gece ışığı hyprsunset kelvin" },
        { tab: "display",    title: "Klavye ve Fare",                keywords: "klavye düzeni tr us de tekrar hızı gecikme fare hassasiyet doğal kaydırma" },
        { tab: "power",      title: "Otomatik Kilit ve Uyku",        keywords: "hypridle kilit ekran kapat uyku suspend timeout boşta güç" },
        { tab: "power",      title: "Bildirimler ve Rahatsız Etme",  keywords: "bildirim süresi dnd rahatsız etme uyarı" },
        { tab: "plugins",    title: "Yerleşik Modüller ve Enyxma Time", keywords: "ses karıştırıcı bluetooth qr odak konteyner ekran süresi" },
        { tab: "plugins",    title: "Yerel Eklenti Yuvası",          keywords: "eklenti plugin kayıt record klasör" },
        { tab: "system",     title: "Donanım ve Sistem Özeti",       keywords: "donanım cpu gpu ram disk ağ güncellik durum" },
        { tab: "system",     title: "Dil ve Varsayılan Uygulamalar", keywords: "dil türkçe ingilizce terminal kitty foot dosya yöneticisi nautilus yazi thunar" },
        { tab: "system",     title: "Sağlık, Flake ve Nesiller",     keywords: "nixos doctor sağlık nesil temizlik kernel nh switch boot rollback flake ayar settings.json sihirbaz hoş geldin" }
    ]

    // ── Kisayol Rehberi ──────────────────────────────────────────────
    property var shortcuts: defaultShortcuts()

    readonly property string homeDir: Quickshell.env("HOME") || ""
    readonly property string configDir: homeDir + "/.config/enyxma"
    readonly property string configPath: configDir + "/settings.json"
    readonly property string bindsPath: homeDir + "/.config/hypr/lua/wm/binds.lua"
    property bool _loaded: false

    function defaultShortcuts() {
        var en = root.language === "en"
        return [
            { keys: "SUPER + Return", action: en ? "Open terminal" : "Terminal aç" },
            { keys: "SUPER + Grave", action: en ? "Toggle special workspace" : "Özel çalışma alanını aç / kapat" },
            { keys: "SUPER + Space", action: en ? "App & command launcher" : "Uygulama ve komut başlatıcısı" },
            { keys: "SUPER + Tab", action: en ? "Workspace & window overview" : "Çalışma alanı ve pencere kuşbakışı" },
            { keys: "SUPER + I", action: en ? "Enyxma Settings window" : "Enyxma Ayarlar penceresi" },
            { keys: "SUPER + T", action: en ? "Switch surface style — Solid / Glass" : "Yüzey stilini değiştir — Solid / Glass" },
            { keys: "SUPER + SHIFT + T", action: en ? "Wallpaper gallery" : "Duvar kağıdı galerisi" },
            { keys: "SUPER + SHIFT + S", action: en ? "Screenshot & annotation studio" : "Ekran alıntısı ve çizim stüdyosu" },
            { keys: "SUPER + SHIFT + O", action: en ? "Enyxma Lens — OCR, Translate, QR & Color" : "Enyxma Lens — OCR, Çeviri, QR ve Renk" },
            { keys: "SUPER + ALT + T", action: en ? "Instant Screen Translate (Enyxma Lens)" : "Anlık Ekran Çevirisi (Enyxma Lens)" },
            { keys: "SUPER + ALT + S", action: en ? "Save full-screen capture" : "Tam ekran görüntüsü kaydet" },
            { keys: "SUPER + D", action: en ? "Control Center" : "Kontrol Merkezi" },
            { keys: "SUPER + N", action: en ? "Notification center" : "Bildirim merkezi" },
            { keys: "SUPER + SHIFT + V", action: en ? "Clipboard history" : "Pano geçmişi" },
            { keys: "SUPER + B", action: en ? "Toggle top bar" : "Üst çubuğu gizle / göster" },
            { keys: "SUPER + E", action: en ? "File manager" : "Dosya yöneticisi" },
            { keys: "SUPER + W", action: en ? "Web browser" : "Web tarayıcı" },
            { keys: "SUPER + L", action: en ? "Lock screen" : "Ekranı kilitle" },
            { keys: "SUPER + Q", action: en ? "Close active window" : "Aktif pencereyi kapat" },
            { keys: "SUPER + F", action: en ? "Toggle fullscreen" : "Tam ekran aç / kapat" },
            { keys: "SUPER + V", action: en ? "Toggle floating mode" : "Yüzen pencere modu" },
            { keys: "SUPER + G", action: en ? "Gaming Mode — Enyxma Scene" : "Oyun Modu — Enyxma Sahnesi" },
            { keys: "SUPER + ALT + G", action: en ? "Cycle Scene Mode (Work / Gaming / Focus / Cinema)" : "Sahne Modu Değiştir (Çalışma / Oyun / Odak / Sinema)" },
            { keys: "SUPER + ALT + R", action: en ? "Screen recording studio" : "Ekran kaydı stüdyosu" },
            { keys: "SUPER + CTRL + R", action: en ? "Quick start / stop recording" : "Hızlı ekran kaydı başlat / durdur" },
            { keys: "SUPER + CTRL + P", action: en ? "Pause / resume recording" : "Ekran kaydını duraklat / devam et" },
            { keys: "SUPER + ALT + BackSpace", action: en ? "Save recent moment clip" : "Son an klibini kaydet" },
            { keys: en ? "SUPER + CTRL + SHIFT + Arrows" : "SUPER + CTRL + SHIFT + Ok Tuşları", action: en ? "Resize active window" : "Aktif pencereyi boyutlandır" },
            { keys: en ? "SUPER + Arrows" : "SUPER + Ok Tuşları", action: en ? "Move window focus" : "Pencereler arası odak" },
            { keys: "SUPER + 1..0", action: en ? "Switch workspace" : "Çalışma alanına geç" }
        ]
    }

    function open(tab) {
        if (tab && String(tab).length > 0) activeTab = root.normalizeTab(tab)
        isOpen = true
        refreshMonitors()
        refreshNixosInfo()
    }

    function openTimeMachine() {
        root.requestedSystemSubTab = 2
        root.open("system")
    }

    function openHealth() {
        root.requestedSystemSubTab = 1
        root.open("system")
    }

    function toggle() {
        if (isOpen) close()
        else open("")
    }

    function close() {
        isOpen = false
    }

    // ── Undo Yardimcilari ────────────────────────────────────────────
    function snapshotPayload() {
        return {
            schemaVersion: 2,
            styleProfile: root.styleProfile,
            colorSource: root.colorSource,
            paletteId: root.paletteId,
            wallpaperStage: root.wallpaperStage,
            activeTab: root.activeTab,
            language: root.language,
            uiScale: root.uiScale,
            reduceMotion: root.reduceMotion,
            barVisible: root.barVisible,
            barHeightOffset: root.barHeightOffset,
            brandMark: root.brandMark,
            workspaceLabelStyle: root.workspaceLabelStyle,
            customHyprStyle: root.customHyprStyle,
            customHyprRounding: root.customHyprRounding,
            hyprRounding: root.hyprRounding,
            hyprGapsIn: root.hyprGapsIn,
            hyprGapsOut: root.hyprGapsOut,
            hyprBorderSize: root.hyprBorderSize,
            hyprBlur: root.hyprBlur,
            hyprActiveOpacity: root.hyprActiveOpacity,
            hyprInactiveOpacity: root.hyprInactiveOpacity,
            hyprShadow: root.hyprShadow,
            hyprAnimations: root.hyprAnimations,
            hyprVrr: root.hyprVrr,
            hyprAutoHdr: root.hyprAutoHdr,
            lowPowerMode: root.lowPowerMode,
            nightLightEnabled: root.nightLightEnabled,
            nightLightTemp: root.nightLightTemp,
            notifTimeoutSec: root.notifTimeoutSec,
            defaultTerminal: root.defaultTerminal,
            defaultFileManager: root.defaultFileManager,
            idleEnabled: root.idleEnabled,
            idleLockMin: root.idleLockMin,
            idleScreenOffMin: root.idleScreenOffMin,
            idleSuspendMin: root.idleSuspendMin,
            enabledPlugins: root.enabledPlugins,
            disabledPlugins: root.disabledPlugins,
            kbLayout: root.kbLayout,
            kbRepeatRate: root.kbRepeatRate,
            kbRepeatDelay: root.kbRepeatDelay,
            mouseSensitivity: root.mouseSensitivity,
            naturalScroll: root.naturalScroll,
            showWorkspaces: root.showWorkspaces,
            showWindowTitle: root.showWindowTitle,
            showClock: root.showClock,
            showClockSeconds: root.showClockSeconds,
            clock24h: root.clock24h,
            centerQuickShelf: root.centerQuickShelf,
            enableIsland: root.enableIsland,
            enableAudioSpectrum: root.enableAudioSpectrum,
            islandNotifications: root.islandNotifications,
            showSystemStats: root.showSystemStats,
            showNetwork: root.showNetwork,
            showVolume: root.showVolume,
            showPower: root.showPower,
            unifiedSystemCapsule: root.unifiedSystemCapsule,
            showNotifications: root.showNotifications,
            showScreenTime: root.showScreenTime,
            showTray: root.showTray,
            barRightOrder: root.barRightOrder,
            enableAudioMixer: root.enableAudioMixer,
            enableBluetoothPanel: root.enableBluetoothPanel,
            enableWifiQr: root.enableWifiQr,
            enableFocusTimer: root.enableFocusTimer,
            enableContainerMonitor: root.enableContainerMonitor,
            welcomeCompleted: root.welcomeCompleted
        }
    }

    function markWelcomeCompleted() {
        if (root.welcomeCompleted) return
        root.welcomeCompleted = true
        root.saveQuiet()
    }

    function recordUndo(label) {
        root._undoSnapshot = snapshotPayload()
        root.undoLabel = String(label || I18n.t("Ayar güncellendi", "Setting updated"))
    }

    function undoLast() {
        if (!root._undoSnapshot) return
        var snap = root._undoSnapshot
        root._undoSnapshot = null
        root.undoLabel = ""
        loadFromJson(JSON.stringify(snap))
        if (root.customHyprStyle) applyHyprStyle()
        else Quickshell.execDetached(["hyprctl", "reload"])
        applyInputSettings()
        root.themeApplyRequested()
        save()
    }

    // ── Ayar Degistirme Fonksiyonlari ────────────────────────────────
    function toggleBoolSetting(prop, label) {
        recordUndo(label)
        root[prop] = !root[prop]
        save()
    }

    function adjustBarHeight(delta) {
        var next = Math.max(-4, Math.min(8, root.barHeightOffset + delta))
        if (next !== root.barHeightOffset) {
            recordUndo(I18n.t("Üst çubuk yüksekliği değişti", "Top bar height changed"))
            root.barHeightOffset = next
            root.save()
        }
    }

    function setBrandMark(markId) {
        var next = root.normalizeBrandMark(markId)
        if (next === root.brandMark) return
        recordUndo(I18n.t("Marka damgası değişti", "Brand mark changed"))
        root.brandMark = next
        root.save()
    }

    function setWorkspaceLabelStyle(styleId) {
        var next = root.normalizeWorkspaceLabelStyle(styleId)
        if (next === root.workspaceLabelStyle) return
        recordUndo(I18n.t("Çalışma alanı stili değişti", "Workspace style changed"))
        root.workspaceLabelStyle = next
        root.save()
    }

    function setUiScale(scaleVal) {
        var clamped = Math.max(0.85, Math.min(1.35, Math.round(Number(scaleVal) * 100) / 100))
        if (Math.abs(clamped - root.uiScale) < 0.005) return
        recordUndo(I18n.t("Arayüz ölçeği değişti: %", "UI scale changed: ") + Math.round(clamped * 100) + (I18n.isEn ? "%" : ""))
        root.uiScale = clamped
        root.save()
    }

    function setHyprSetting(prop, value, label) {
        recordUndo(label)
        root.customHyprStyle = true
        if (prop === "hyprRounding") root.customHyprRounding = true
        root[prop] = value
        applyHyprStyle()
        save()
    }

    function setStyleProfile(profileId, skipUndo) {
        var next = root.normalizeStyleProfile(profileId)
        if (!skipUndo && next !== root.styleProfile) {
            recordUndo(I18n.t("Stil profili değişti", "Style profile changed"))
        }
        root.styleProfile = next
        root.customHyprRounding = false
        root.hyprRounding = (next === "solid") ? 0 : 8
        if (root.customHyprStyle) applyHyprStyle()
        if (root._loaded) save()
    }

    function setColorPalette(source, palId, skipUndo) {
        var nextId = root.normalizePaletteId(palId)
        var nextSrc = (nextId === "auto") ? "wallpaper" : root.normalizeColorSource(source)
        if (!skipUndo && (nextSrc !== root.colorSource || nextId !== root.paletteId)) {
            recordUndo(I18n.t("Renk paleti değişti", "Color palette changed"))
        }
        root.colorSource = nextSrc
        root.paletteId = nextId
        if (root._loaded) save()
    }

    function setWallpaperStage(stageId) {
        var next = root.normalizeWallpaperStage(stageId)
        if (next === root.wallpaperStage) return
        recordUndo(I18n.t("Duvar kağıdı görünümü değişti", "Wallpaper stage changed"))
        root.wallpaperStage = next
        save()
    }

    function migrateLegacyTheme(legacyTheme, legacyTone, legacyPaletteId) {
        if (!root._needsThemeMigration) return
        var isLegacySharp = (String(legacyTheme || "").trim().toLowerCase() === "gotham")
        if (isLegacySharp) {
            root.styleProfile = "solid"
            root.colorSource = "palette"
            var tone = String(legacyTone || "").trim().toLowerCase()
            root.paletteId = (tone === "crimson" || tone === "arkham") ? tone : "amber"
            root.wallpaperStage = "console"
            if (!root.customHyprRounding) root.hyprRounding = 0
        } else {
            root.styleProfile = "glass"
            root.wallpaperStage = "carousel"
            var normPal = root.normalizePaletteId(legacyPaletteId)
            if (normPal !== "auto") {
                root.colorSource = "palette"
                root.paletteId = normPal
            } else {
                root.colorSource = "wallpaper"
                root.paletteId = "auto"
            }
        }
        root.schemaVersion = 2
        root._needsThemeMigration = false
        root.saveQuiet()
    }

    function onThemePresetChanged(presetName) {
        root.setStyleProfile(presetName, true)
    }

    function escapeLuaStr(s) {
        return String(s || "").replace(/\\/g, "\\\\").replace(/"/g, "\\\"")
    }

    Process {
        id: hyprStyleProc
        running: false
        property string fallbackBatch: ""
        stdout: StdioCollector { id: hyprStyleOut }
        onExited: (code) => {
            if (code === 0 && (hyprStyleOut.text || "").trim() === "ok") return
            if (fallbackBatch !== "") {
                Quickshell.execDetached(["hyprctl", "--batch", fallbackBatch])
            }
        }
    }

    function applyHyprStyle() {
        if (!root.customHyprStyle) return
        var actOp = Number(root.hyprActiveOpacity).toFixed(2)
        var inactOp = Number(root.hyprInactiveOpacity).toFixed(2)
        var effRounding = (root.styleProfile === "solid" && !root.customHyprRounding) ? 0 : root.hyprRounding
        var luaExpr = "hl.config({ general = { gaps_in = " + root.hyprGapsIn
            + ", gaps_out = " + root.hyprGapsOut
            + ", border_size = " + root.hyprBorderSize
            + " }, decoration = { rounding = " + effRounding
            + ", active_opacity = " + actOp
            + ", inactive_opacity = " + inactOp
            + ", shadow = { enabled = " + (root.hyprShadow ? "true" : "false")
            + " }, blur = { enabled = " + (root.hyprBlur ? "true" : "false")
            + " } }, animations = { enabled = " + (root.hyprAnimations ? "true" : "false")
            + " }, misc = { vrr = " + root.hyprVrr + " } })"
        var cmds = [
            "keyword decoration:rounding " + effRounding,
            "keyword general:gaps_in " + root.hyprGapsIn,
            "keyword general:gaps_out " + root.hyprGapsOut,
            "keyword general:border_size " + root.hyprBorderSize,
            "keyword decoration:active_opacity " + actOp,
            "keyword decoration:inactive_opacity " + inactOp,
            "keyword decoration:shadow:enabled " + (root.hyprShadow ? "true" : "false"),
            "keyword decoration:blur:enabled " + (root.hyprBlur ? "true" : "false"),
            "keyword animations:enabled " + (root.hyprAnimations ? "true" : "false"),
            "keyword misc:vrr " + root.hyprVrr,
            "keyword render:cm_auto_hdr " + (root.hyprAutoHdr ? "1" : "0")
        ]
        hyprStyleProc.fallbackBatch = cmds.join(" ; ")
        hyprStyleProc.command = ["hyprctl", "eval", luaExpr]
        hyprStyleProc.running = false
        hyprStyleProc.running = true
    }

    Process {
        id: hyprVrrProc
        running: false
        property int fallbackMode: 0
        stdout: StdioCollector { id: hyprVrrOut }
        onExited: (code) => {
            if (code === 0 && (hyprVrrOut.text || "").trim() === "ok") return
            Quickshell.execDetached(["hyprctl", "keyword", "misc:vrr", String(fallbackMode)])
        }
    }

    function applyVrr(mode) {
        var next = Math.max(0, Math.min(2, Math.round(mode)))
        recordUndo(I18n.t("VRR modu güncellendi", "VRR mode updated"))
        root.hyprVrr = next
        save()
        hyprVrrProc.fallbackMode = next
        hyprVrrProc.command = ["hyprctl", "eval", "hl.config({ misc = { vrr = " + next + " } })"]
        hyprVrrProc.running = false
        hyprVrrProc.running = true
    }

    Process {
        id: nightLightKillProc
        running: false
        command: ["pkill", "-x", "hyprsunset"]
        onExited: {
            if (root.nightLightEnabled) {
                Quickshell.execDetached(["hyprsunset", "-t", String(root.nightLightTemp)])
            }
        }
    }

    function applyNightLight() {
        nightLightKillProc.running = false
        nightLightKillProc.running = true
    }

    function toggleNightLight() {
        recordUndo(root.nightLightEnabled ? I18n.t("Gece ışığı kapatıldı", "Night light disabled") : I18n.t("Gece ışığı açıldı", "Night light enabled"))
        root.nightLightEnabled = !root.nightLightEnabled
        applyNightLight()
        save()
    }

    function setNightLightTemp(kelvin) {
        var next = Math.max(3000, Math.min(6000, Math.round(kelvin)))
        recordUndo(I18n.t("Gece ışığı sıcaklığı güncellendi", "Night light temperature updated"))
        root.nightLightTemp = next
        if (!root.nightLightEnabled) root.nightLightEnabled = true
        applyNightLight()
        save()
    }

    function setNotifTimeout(sec) {
        recordUndo(I18n.t("Bildirim süresi güncellendi", "Notification timeout updated"))
        root.notifTimeoutSec = Math.max(2, Math.min(20, Math.round(sec)))
        save()
    }

    function setDefaultApp(prop, value, label) {
        recordUndo(label)
        root[prop] = String(value)
        save()
    }

    function isPluginEnabled(id) {
        var list = root.enabledPlugins || []
        return list.indexOf(String(id)) >= 0
    }

    function registerDefaultPlugin(id) {
        var pid = String(id || "")
        if (pid === "") return
        if (!root._loaded) {
            if (root._pendingDefaultPlugins.indexOf(pid) < 0) {
                root._pendingDefaultPlugins.push(pid)
            }
            return
        }
        var enList = (root.enabledPlugins || []).slice()
        var disList = root.disabledPlugins || []
        if (enList.indexOf(pid) < 0 && disList.indexOf(pid) < 0) {
            enList.push(pid)
            root.enabledPlugins = enList
            save()
        }
    }

    function togglePluginEnabled(id, title) {
        var pid = String(id || "")
        if (pid === "") return
        recordUndo((title || pid) + I18n.t(" eklentisi güncellendi", " plugin updated"))
        var list = (root.enabledPlugins || []).slice()
        var disList = (root.disabledPlugins || []).slice()
        var idx = list.indexOf(pid)
        if (idx >= 0) {
            list.splice(idx, 1)
            if (disList.indexOf(pid) < 0) disList.push(pid)
        } else {
            list.push(pid)
            var dIdx = disList.indexOf(pid)
            if (dIdx >= 0) disList.splice(dIdx, 1)
        }
        root.enabledPlugins = list
        root.disabledPlugins = disList
        save()
    }

    // ── Hypridle Canli Guc ve Otomatik Kilit ─────────────────────────
    FileView {
        id: hypridleFile
        path: root.configDir + "/hypridle.conf"
        printErrors: false
        blockLoading: false
    }

    function buildHypridleConf() {
        var lines = [
            "# Enyxma OS — Otomatik uretilen hypridle yapilandirmasi",
            "general {",
            "    lock_cmd = enyxma-lock",
            "    before_sleep_cmd = loginctl lock-session",
            "    after_sleep_cmd = hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'",
            "    ignore_dbus_inhibit = false",
            "}",
            ""
        ]
        if (root.idleLockMin > 0) {
            lines.push("listener {")
            lines.push("    timeout = " + (root.idleLockMin * 60))
            lines.push("    on-timeout = loginctl lock-session")
            lines.push("}")
            lines.push("")
        }
        if (root.idleScreenOffMin > 0) {
            lines.push("listener {")
            lines.push("    timeout = " + (root.idleScreenOffMin * 60))
            lines.push("    on-timeout = hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'")
            lines.push("    on-resume = hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'")
            lines.push("}")
            lines.push("")
        }
        if (root.idleSuspendMin > 0) {
            lines.push("listener {")
            lines.push("    timeout = " + (root.idleSuspendMin * 60))
            lines.push("    on-timeout = systemctl suspend")
            lines.push("}")
            lines.push("")
        }
        return lines.join("\n")
    }

    Process {
        id: idleKillProc
        running: false
        command: ["pkill", "-x", "hypridle"]
        onExited: {
            if (root.idleEnabled) {
                Quickshell.execDetached(["hypridle", "-c", root.configDir + "/hypridle.conf"])
            }
        }
    }

    function setKeepAwake(enabled) {
        var next = !!enabled
        if (root.keepAwake === next) return
        root.keepAwake = next
        if (root.keepAwake) {
            Quickshell.execDetached(["pkill", "-x", "hypridle"])
        } else {
            root.applyIdleSettings()
        }
    }

    function toggleKeepAwake() {
        root.setKeepAwake(!root.keepAwake)
    }

    function applyIdleSettings() {
        try {
            hypridleFile.setText(buildHypridleConf())
        } catch (e) {
            console.warn("SettingsState: hypridle.conf yazilamadi:", e)
        }
        idleKillProc.running = false
        idleKillProc.running = true
    }

    function setIdleSetting(prop, value, label) {
        recordUndo(label)
        root[prop] = value
        applyIdleSettings()
        save()
    }

    function resetHyprStyle() {
        recordUndo(I18n.t("Pencere stili tema varsayılanına döndü", "Window style reset to theme default"))
        root.customHyprStyle = false
        save()
        Quickshell.execDetached(["hyprctl", "reload"])
    }

    function setInputSetting(prop, value, label) {
        recordUndo(label)
        root[prop] = value
        applyInputSettings()
        save()
    }

    Process {
        id: hyprInputProc
        running: false
        property string fallbackBatch: ""
        stdout: StdioCollector { id: hyprInputOut }
        onExited: (code) => {
            if (code === 0 && (hyprInputOut.text || "").trim() === "ok") return
            if (fallbackBatch !== "") {
                Quickshell.execDetached(["hyprctl", "--batch", fallbackBatch])
            }
        }
    }

    function applyInputSettings() {
        var sens = Number(root.mouseSensitivity).toFixed(2)
        var luaExpr = "hl.config({ input = { kb_layout = \"" + escapeLuaStr(root.kbLayout)
            + "\", repeat_rate = " + root.kbRepeatRate
            + ", repeat_delay = " + root.kbRepeatDelay
            + ", sensitivity = " + sens
            + ", touchpad = { natural_scroll = " + (root.naturalScroll ? "true" : "false") + " } } })"
        var cmds = [
            "keyword input:kb_layout " + root.kbLayout,
            "keyword input:repeat_rate " + root.kbRepeatRate,
            "keyword input:repeat_delay " + root.kbRepeatDelay,
            "keyword input:sensitivity " + sens,
            "keyword input:touchpad:natural_scroll " + (root.naturalScroll ? "true" : "false")
        ]
        hyprInputProc.fallbackBatch = cmds.join(" ; ")
        hyprInputProc.command = ["hyprctl", "eval", luaExpr]
        hyprInputProc.running = false
        hyprInputProc.running = true
    }

    // ── Ekran ve Monitor Yonetimi ────────────────────────────────────
    function refreshMonitors() {
        if (monitorsProc.running) return
        monitorsProc.running = true
    }

    Timer {
        id: monitorRefreshDelay
        interval: 350
        repeat: false
        onTriggered: root.refreshMonitors()
    }

    Process {
        id: hyprMonitorProc
        running: false
        property string fallbackSpec: ""
        stdout: StdioCollector { id: hyprMonitorOut }
        onExited: (code) => {
            if (!(code === 0 && (hyprMonitorOut.text || "").trim() === "ok") && fallbackSpec !== "") {
                Quickshell.execDetached(["hyprctl", "keyword", "monitor", fallbackSpec])
            }
            monitorRefreshDelay.restart()
        }
    }

    function applyMonitorMode(name, modeSpec, posX, posY, scaleVal) {
        var scaleStr = Number(scaleVal).toFixed(2)
        var posStr = posX + "x" + posY
        var luaExpr = "hl.monitor({ output = \"" + escapeLuaStr(name)
            + "\", mode = \"" + escapeLuaStr(modeSpec)
            + "\", position = \"" + posStr
            + "\", scale = " + scaleStr + " })"
        hyprMonitorProc.fallbackSpec = name + "," + modeSpec + "," + posStr + "," + scaleStr
        hyprMonitorProc.command = ["hyprctl", "eval", luaExpr]
        hyprMonitorProc.running = false
        hyprMonitorProc.running = true
    }

    function setMonitorScale(name, width, height, hz, posX, posY, scaleVal) {
        applyMonitorMode(name, width + "x" + height + "@" + Math.round(hz), posX, posY, scaleVal)
    }

    Process {
        id: monitorsProc
        running: false
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { id: monitorsOut }
        onExited: (code) => {
            if (code !== 0) return
            try {
                var arr = JSON.parse(monitorsOut.text || "[]")
                if (!Array.isArray(arr)) return
                var out = []
                for (var i = 0; i < arr.length; i++) {
                    var m = arr[i]
                    var rawModes = Array.isArray(m.availableModes) ? m.availableModes : []
                    var seenModes = {}
                    var topModes = []
                    for (var j = 0; j < rawModes.length; j++) {
                        var raw = String(rawModes[j])
                        var pm = raw.match(/^(\d+x\d+)@([0-9.]+)Hz$/)
                        if (!pm) continue
                        var label = pm[1] + " @ " + Math.round(parseFloat(pm[2])) + "Hz"
                        var spec = pm[1] + "@" + Math.round(parseFloat(pm[2]))
                        if (seenModes[spec]) continue
                        seenModes[spec] = true
                        topModes.push({ label: label, spec: spec })
                        if (topModes.length >= 6) break
                    }
                    out.push({
                        name: m.name || "",
                        model: m.model || m.description || "",
                        width: m.width || 1920,
                        height: m.height || 1080,
                        refreshRate: m.refreshRate || 60,
                        scale: m.scale || 1.0,
                        x: m.x || 0,
                        y: m.y || 0,
                        modes: topModes
                    })
                }
                root.monitors = out
            } catch (e) {
                console.warn("SettingsState: monitor JSON okunamadi:", e)
            }
        }
    }

    function setLanguage(code) {
        var next = (String(code || "").toLowerCase() === "en") ? "en" : "tr"
        if (next === root.language) return
        recordUndo(next === "en" ? "Language: English" : "Arayüz dili: Türkçe")
        root.language = next
        root.shortcuts = defaultShortcuts()
        bindsFile.reload()
        save()
    }

    function resetDefaults() {
        recordUndo(root.language === "en" ? "Reset to defaults" : "Varsayılan ayarlara dönüldü")
        language = root.defaultLanguage
        uiScale = 1.0
        styleProfile = "glass"
        colorSource = "wallpaper"
        paletteId = "auto"
        wallpaperStage = "carousel"
        reduceMotion = false
        barVisible = true
        barHeightOffset = 0
        customHyprStyle = false
        hyprRounding = 8
        hyprGapsIn = 4
        hyprGapsOut = 8
        hyprBorderSize = 2
        hyprBlur = true
        hyprActiveOpacity = 1.0
        hyprInactiveOpacity = 0.95
        hyprShadow = true
        hyprAnimations = true
        hyprVrr = 0
        hyprAutoHdr = false
        lowPowerMode = false
        nightLightEnabled = false
        nightLightTemp = 4500
        notifTimeoutSec = 5
        defaultTerminal = "kitty"
        defaultFileManager = "nautilus"
        idleEnabled = true
        idleLockMin = 5
        idleScreenOffMin = 10
        idleSuspendMin = 0
        kbLayout = root.defaultKbLayout
        kbRepeatRate = 35
        kbRepeatDelay = 250
        mouseSensitivity = 0.0
        naturalScroll = false
        customHyprRounding = false
        showWorkspaces = true
        showWindowTitle = true
        showClock = true
        showClockSeconds = false
        clock24h = true
        centerQuickShelf = true
        enableIsland = true
        enableAudioSpectrum = true
        islandNotifications = true
        showSystemStats = true
        showNetwork = false
        showVolume = true
        showPower = true
        unifiedSystemCapsule = true
        showNotifications = true
        showScreenTime = true
        showTray = true
        barRightOrder = defaultBarRightOrder.slice()
        enableAudioMixer = true
        enableBluetoothPanel = true
        enableWifiQr = true
        enableFocusTimer = false
        enableContainerMonitor = false
        enabledPlugins = []
        disabledPlugins = []
        applyInputSettings()
        Quickshell.execDetached(["hyprctl", "reload"])
        root.themeApplyRequested()
        save()
    }

    function openConfigFile() {
        save()
        Quickshell.execDetached(["enyxma-launch", "xdg-open", root.configPath])
    }

    // Kurulu terminal ve dosya yoneticilerini otomatik algila (evrensel: NixOS/Fedora/Arch)
    Process {
        id: detectAppsProc
        command: ["which", "kitty", "foot", "alacritty", "wezterm", "ghostty", "dolphin", "nautilus", "thunar", "nemo", "yazi"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                var termSet = ["kitty", "foot", "alacritty", "wezterm", "ghostty"]
                var fmSet = ["dolphin", "nautilus", "thunar", "nemo", "yazi"]
                var terms = []
                var fms = []
                var lines = String(text || "").split("\n")
                for (var i = 0; i < lines.length; i++) {
                    var l = lines[i].trim()
                    if (!l || l.indexOf("/") !== 0) continue
                    var base = l.slice(l.lastIndexOf("/") + 1)
                    if (termSet.indexOf(base) >= 0 && terms.indexOf(base) < 0) terms.push(base)
                    else if (fmSet.indexOf(base) >= 0 && fms.indexOf(base) < 0) fms.push(base)
                }
                root.availableTerminals = terms
                root.availableFileManagers = fms
            }
        }
    }

    // Dizin hazirligi
    Process {
        id: mkdirProc
        command: ["mkdir", "-p", root.configDir]
        running: true
        onExited: (code) => {
            root._dirReady = true
            if (root._pendingSave) {
                root._pendingSave = false
                root.saveQuiet()
            }
            if (!root._loaded) {
                settingsFile.reload()
            }
            bindsFile.reload()
        }
    }

    FileView {
        id: settingsFile
        path: root.configPath
        printErrors: false
        blockLoading: false
        onLoaded: root.loadFromJson(settingsFile.text())
        onLoadFailed: {
            if (root._dirReady && !root._loaded) {
                root._loaded = true
                root.welcomeCompleted = false
                root._needsThemeMigration = true
                root.themeMigrationNeeded()
                root.saveQuiet()
                root.firstBootWelcomeNeeded()
            }
        }
    }

    function loadFromJson(raw) {
        root._loaded = true
        try {
            var s = String(raw || "").trim()
            if (!s) {
                root._needsThemeMigration = true
                root.themeMigrationNeeded()
                root.saveQuiet()
                return
            }
            var d = JSON.parse(s)
            if (!d || typeof d !== "object") return
            var loadedVer = (typeof d.schemaVersion === "number") ? Math.round(d.schemaVersion) : 1
            if (loadedVer >= 2 && typeof d.styleProfile === "string") {
                root.schemaVersion = loadedVer
                root.styleProfile = root.normalizeStyleProfile(d.styleProfile)
                root.colorSource = root.normalizeColorSource(d.colorSource)
                root.paletteId = root.normalizePaletteId(d.paletteId)
                if (root.paletteId === "auto") root.colorSource = "wallpaper"
                if (typeof d.wallpaperStage === "string") root.wallpaperStage = root.normalizeWallpaperStage(d.wallpaperStage)
                root._needsThemeMigration = false
            } else {
                root._needsThemeMigration = true
                root.themeMigrationNeeded()
            }
            if (typeof d.activeTab === "string" && d.activeTab.length > 0) {
                root.activeTab = root.normalizeTab(d.activeTab)
            }
            if (d.language === "en" || d.language === "tr") root.language = d.language
            if (typeof d.uiScale === "number" && !isNaN(d.uiScale)) {
                root.uiScale = Math.max(0.85, Math.min(1.35, Math.round(d.uiScale * 100) / 100))
            }
            if (typeof d.reduceMotion === "boolean") root.reduceMotion = d.reduceMotion
            if (typeof d.barVisible === "boolean") root.barVisible = d.barVisible
            if (typeof d.barHeightOffset === "number") root.barHeightOffset = Math.max(-4, Math.min(8, Math.round(d.barHeightOffset)))
            if (typeof d.brandMark === "string") root.brandMark = root.normalizeBrandMark(d.brandMark)
            if (typeof d.workspaceLabelStyle === "string") root.workspaceLabelStyle = root.normalizeWorkspaceLabelStyle(d.workspaceLabelStyle)
            if (typeof d.customHyprStyle === "boolean") root.customHyprStyle = d.customHyprStyle
            if (typeof d.customHyprRounding === "boolean") root.customHyprRounding = d.customHyprRounding
            if (typeof d.hyprRounding === "number") root.hyprRounding = Math.max(0, Math.min(24, Math.round(d.hyprRounding)))
            if (typeof d.hyprGapsIn === "number") root.hyprGapsIn = Math.max(0, Math.min(24, Math.round(d.hyprGapsIn)))
            if (typeof d.hyprGapsOut === "number") root.hyprGapsOut = Math.max(0, Math.min(32, Math.round(d.hyprGapsOut)))
            if (typeof d.hyprBorderSize === "number") root.hyprBorderSize = Math.max(0, Math.min(6, Math.round(d.hyprBorderSize)))
            if (typeof d.hyprBlur === "boolean") root.hyprBlur = d.hyprBlur
            if (typeof d.hyprActiveOpacity === "number") root.hyprActiveOpacity = Math.max(0.70, Math.min(1.0, d.hyprActiveOpacity))
            if (typeof d.hyprInactiveOpacity === "number") root.hyprInactiveOpacity = Math.max(0.65, Math.min(1.0, d.hyprInactiveOpacity))
            if (typeof d.hyprShadow === "boolean") root.hyprShadow = d.hyprShadow
            if (typeof d.hyprAnimations === "boolean") root.hyprAnimations = d.hyprAnimations
            if (typeof d.hyprVrr === "number") root.hyprVrr = Math.max(0, Math.min(2, Math.round(d.hyprVrr)))
            if (typeof d.hyprAutoHdr === "boolean") root.hyprAutoHdr = d.hyprAutoHdr
            if (typeof d.lowPowerMode === "boolean") root.lowPowerMode = d.lowPowerMode
            if (typeof d.nightLightEnabled === "boolean") root.nightLightEnabled = d.nightLightEnabled
            if (typeof d.nightLightTemp === "number") root.nightLightTemp = Math.max(3000, Math.min(6000, Math.round(d.nightLightTemp)))
            if (typeof d.notifTimeoutSec === "number") root.notifTimeoutSec = Math.max(2, Math.min(20, Math.round(d.notifTimeoutSec)))
            if (typeof d.defaultTerminal === "string" && d.defaultTerminal.length > 0) root.defaultTerminal = d.defaultTerminal
            if (typeof d.defaultFileManager === "string" && d.defaultFileManager.length > 0) root.defaultFileManager = d.defaultFileManager
            if (typeof d.idleEnabled === "boolean") root.idleEnabled = d.idleEnabled
            if (typeof d.idleLockMin === "number") root.idleLockMin = Math.max(0, Math.min(60, Math.round(d.idleLockMin)))
            if (typeof d.idleScreenOffMin === "number") root.idleScreenOffMin = Math.max(0, Math.min(120, Math.round(d.idleScreenOffMin)))
            if (typeof d.idleSuspendMin === "number") root.idleSuspendMin = Math.max(0, Math.min(240, Math.round(d.idleSuspendMin)))
            if (typeof d.kbLayout === "string" && d.kbLayout.length > 0) root.kbLayout = d.kbLayout
            if (typeof d.kbRepeatRate === "number") root.kbRepeatRate = Math.max(15, Math.min(80, Math.round(d.kbRepeatRate)))
            if (typeof d.kbRepeatDelay === "number") root.kbRepeatDelay = Math.max(150, Math.min(600, Math.round(d.kbRepeatDelay)))
            if (typeof d.mouseSensitivity === "number") root.mouseSensitivity = Math.max(-0.8, Math.min(0.8, d.mouseSensitivity))
            if (typeof d.naturalScroll === "boolean") root.naturalScroll = d.naturalScroll
            if (typeof d.showWorkspaces === "boolean") root.showWorkspaces = d.showWorkspaces
            if (typeof d.showWindowTitle === "boolean") root.showWindowTitle = d.showWindowTitle
            if (typeof d.showClock === "boolean") root.showClock = d.showClock
            if (typeof d.showClockSeconds === "boolean") root.showClockSeconds = d.showClockSeconds
            if (typeof d.clock24h === "boolean") root.clock24h = d.clock24h
            if (typeof d.centerQuickShelf === "boolean") root.centerQuickShelf = d.centerQuickShelf
            if (typeof d.enableIsland === "boolean") root.enableIsland = d.enableIsland
            if (typeof d.enableAudioSpectrum === "boolean") root.enableAudioSpectrum = d.enableAudioSpectrum
            if (typeof d.islandNotifications === "boolean") root.islandNotifications = d.islandNotifications
            if (typeof d.showSystemStats === "boolean") root.showSystemStats = d.showSystemStats
            if (typeof d.showNetwork === "boolean") root.showNetwork = d.showNetwork
            if (typeof d.showVolume === "boolean") root.showVolume = d.showVolume
            if (typeof d.showPower === "boolean") root.showPower = d.showPower
            if (typeof d.unifiedSystemCapsule === "boolean") root.unifiedSystemCapsule = d.unifiedSystemCapsule
            if (typeof d.showNotifications === "boolean") root.showNotifications = d.showNotifications
            if (typeof d.showScreenTime === "boolean") root.showScreenTime = d.showScreenTime
            if (typeof d.showTray === "boolean") root.showTray = d.showTray
            if (Array.isArray(d.barRightOrder) && d.barRightOrder.length > 0) {
                var cleanOrder = []
                for (var oi = 0; oi < d.barRightOrder.length; oi++) {
                    var okKey = String(d.barRightOrder[oi])
                    if (root.defaultBarRightOrder.indexOf(okKey) >= 0 && cleanOrder.indexOf(okKey) < 0) {
                        cleanOrder.push(okKey)
                    }
                }
                for (var oj = 0; oj < root.defaultBarRightOrder.length; oj++) {
                    if (cleanOrder.indexOf(root.defaultBarRightOrder[oj]) < 0) {
                        cleanOrder.push(root.defaultBarRightOrder[oj])
                    }
                }
                root.barRightOrder = cleanOrder
            }
            if (typeof d.enableAudioMixer === "boolean") root.enableAudioMixer = d.enableAudioMixer
            if (typeof d.enableBluetoothPanel === "boolean") root.enableBluetoothPanel = d.enableBluetoothPanel
            if (typeof d.enableWifiQr === "boolean") root.enableWifiQr = d.enableWifiQr
            if (typeof d.enableFocusTimer === "boolean") root.enableFocusTimer = d.enableFocusTimer
            if (typeof d.enableContainerMonitor === "boolean") root.enableContainerMonitor = d.enableContainerMonitor
            if (typeof d.welcomeCompleted === "boolean") root.welcomeCompleted = d.welcomeCompleted
            else root.welcomeCompleted = true
            if (Array.isArray(d.enabledPlugins)) root.enabledPlugins = d.enabledPlugins
            if (Array.isArray(d.disabledPlugins)) root.disabledPlugins = d.disabledPlugins
            while (root._pendingDefaultPlugins.length > 0) {
                root.registerDefaultPlugin(root._pendingDefaultPlugins.shift())
            }
            if (root.customHyprStyle) root.applyHyprStyle()
            root.applyInputSettings()
            if (root.nightLightEnabled) root.applyNightLight()
            root.applyIdleSettings()
        } catch (e) {
            console.warn("SettingsState: JSON okunamadi:", e)
        }
    }

    function saveQuiet() {
        if (!root._dirReady) {
            root._pendingSave = true
            return
        }
        try {
            settingsFile.setText(JSON.stringify(snapshotPayload(), null, 2))
        } catch (e) {
            console.warn("SettingsState: JSON yazilamadi:", e)
        }
    }

    function save() {
        if (!root._dirReady) {
            root._pendingSave = true
            return
        }
        try {
            settingsFile.setText(JSON.stringify(snapshotPayload(), null, 2))
            if (root._loaded) {
                root.justSaved = true
                savedTimer.restart()
            }
        } catch (e) {
            console.warn("SettingsState: JSON yazilamadi:", e)
        }
    }

    // Canli binds.lua okuyucu
    FileView {
        id: bindsFile
        path: root.bindsPath
        printErrors: false
        blockLoading: false
        onLoaded: root.parseBindsLua(bindsFile.text())
    }

    function describeBindAction(rhs) {
        var s = String(rhs || "")
        var en = root.language === "en"
        if (s.indexOf("terminal") >= 0) return en ? "Open terminal" : "Terminal aç"
        if (s.indexOf("app_launcher") >= 0 || s.indexOf("\"launcher\", \"toggle\"") >= 0) return en ? "App & command launcher" : "Uygulama ve komut başlatıcısı"
        if (s.indexOf("\"launcher\", \"menu\"") >= 0) return en ? "Command palette" : "Komut paleti"
        if (s.indexOf("clipboard") >= 0) return en ? "Clipboard history" : "Pano geçmişi"
        if (s.indexOf("\"settings\"") >= 0) return en ? "Enyxma Settings window" : "Enyxma Ayarlar penceresi"
        if (s.indexOf("\"kit\"") >= 0) return en ? "Enyxma Kit — Shortcuts, Commands, Tools" : "Enyxma Kit — Kısayollar, Komutlar, Araçlar"
        if (s.indexOf("\"wallpaper\", \"cycle\"") >= 0 || s.indexOf("\"theme\", \"cycleProfile\"") >= 0) return en ? "Cycle surface style — Solid / Glass" : "Yüzey stilini değiştir — Solid / Glass"
        if (s.indexOf("\"wallpaper\", \"toggle\"") >= 0) return en ? "Wallpaper gallery" : "Duvar kağıdı galerisi"
        if (s.indexOf("screenshot_studio") >= 0) return en ? "Screenshot & annotation studio" : "Ekran alıntısı ve çizim stüdyosu"
        if (s.indexOf("lens_translate") >= 0) return en ? "Instant Screen Translate (Enyxma Lens)" : "Anlık Ekran Çevirisi (Enyxma Lens)"
        if (s.indexOf("lens_studio") >= 0) return en ? "Enyxma Lens — OCR, Translate, QR & Color" : "Enyxma Lens — OCR, Çeviri, QR ve Renk"
        if (s.indexOf("screenshot_save_full") >= 0) return en ? "Save full-screen capture" : "Tam ekran görüntüsü kaydet"
        if (s.indexOf("screenshot_screen") >= 0) return en ? "Copy full-screen capture" : "Tam ekran görüntüsü panoya"
        if (s.indexOf("file_manager") >= 0) return en ? "File manager" : "Dosya yöneticisi"
        if (s.indexOf("tui_file_manager") >= 0) return en ? "Yazi file manager" : "Yazi dosya yöneticisi"
        if (s.indexOf("web_browser") >= 0) return en ? "Web browser" : "Web tarayıcı"
        if (s.indexOf("screen_lock") >= 0) return en ? "Lock screen" : "Ekranı kilitle"
        if (s.indexOf("\"dashboard\"") >= 0) return en ? "Control Center" : "Kontrol Merkezi"
        if (s.indexOf("\"notifications\"") >= 0) return en ? "Notification center" : "Bildirim merkezi"
        if (s.indexOf("\"bar\"") >= 0) return en ? "Toggle top bar" : "Üst çubuğu gizle / göster"
        if (s.indexOf("window.close") >= 0) return en ? "Close active window" : "Aktif pencereyi kapat"
        if (s.indexOf("window.kill") >= 0) return en ? "Force-kill active window" : "Aktif pencereyi zorla sonlandır"
        if (s.indexOf("fullscreen") >= 0 && s.indexOf("maximized") >= 0) return en ? "Maximize window" : "Pencereyi büyüt"
        if (s.indexOf("fullscreen") >= 0) return en ? "Toggle fullscreen" : "Tam ekran aç / kapat"
        if (s.indexOf("float") >= 0) return en ? "Toggle floating mode" : "Yüzen pencere modu"
        if (s.indexOf("window.pin") >= 0) return en ? "Pin window" : "Pencereyi sabitle"
        if (s.indexOf("window.center") >= 0) return en ? "Center floating window" : "Yüzen pencereyi ortala"
        if (s.indexOf("scene") >= 0 && s.indexOf("cycle") >= 0) return en ? "Cycle Scene Mode (Work / Gaming / Focus / Cinema)" : "Sahne Modu Değiştir (Çalışma / Oyun / Odak / Sinema)"
        if (s.indexOf("GamingMode") >= 0 || (s.indexOf("scene") >= 0 && s.indexOf("gaming") >= 0)) return en ? "Gaming Mode — Enyxma Scene" : "Oyun Modu — Enyxma Sahnesi"
        if (s.indexOf("enyxma-record panel") >= 0) return en ? "Screen recording studio" : "Ekran kaydı stüdyosu"
        if (s.indexOf("enyxma-record pause") >= 0) return en ? "Pause / resume recording" : "Ekran kaydını duraklat / devam et"
        if (s.indexOf("enyxma-record replay save") >= 0) return en ? "Save recent moment clip" : "Son an klibini kaydet"
        if (s.indexOf("enyxma-record") >= 0) return en ? "Quick start / stop recording" : "Hızlı ekran kaydı başlat / durdur"
        if (s.indexOf("hyprctl reload") >= 0) return en ? "Reload Hyprland config" : "Hyprland yapılandırmasını yenile"
        if (s.indexOf("hyprshutdown") >= 0) return en ? "Exit session" : "Oturumu kapat"
        if (s.indexOf("togglesplit") >= 0) return en ? "Toggle split direction" : "Bölme yönünü değiştir"
        if (s.indexOf("group.toggle") >= 0) return en ? "Tabbed window group" : "Sekmeli pencere grubu"
        if (s.indexOf("toggle_special") >= 0) return en ? "Toggle special workspace" : "Özel çalışma alanını aç / kapat"
        return ""
    }

    function parseBindsLua(text) {
        var lines = String(text || "").split("\n")
        var parsed = []
        var seen = {}
        for (var i = 0; i < lines.length; i++) {
            var l = lines[i].trim()
            if (l.indexOf("hl.bind(") !== 0) continue
            var m = l.match(/^hl\.bind\((.+?),\s*(.+)\)$/)
            if (!m) continue
            var rawKey = m[1].replace(/MOD\s*\.\.\s*"\s*/g, "SUPER ").replace(/"/g, "").replace(/\s+/g, " ").trim()
            if (rawKey.indexOf("idotless") >= 0) continue
            var desc = root.describeBindAction(m[2])
            if (desc === "" || seen[rawKey]) continue
            seen[rawKey] = true
            parsed.push({ keys: rawKey, action: desc })
        }
        if (parsed.length >= 8) {
            root.shortcuts = parsed
        }
    }

    function applyAutoHdr(enabled) {
        var next = !!enabled
        recordUndo(I18n.t("Tam ekran HDR geçişi güncellendi", "Fullscreen HDR switch updated"))
        root.hyprAutoHdr = next
        Quickshell.execDetached(["hyprctl", "keyword", "render:cm_auto_hdr", next ? "1" : "0"])
        save()
    }

    function toggleLowPowerMode() {
        var next = !root.lowPowerMode
        recordUndo(next
            ? I18n.t("Düşük güç modu açıldı", "Low power mode enabled")
            : I18n.t("Düşük güç modu kapatıldı", "Low power mode disabled"))
        root.lowPowerMode = next
        root.customHyprStyle = true
        if (next) {
            root.hyprBlur = false
            root.hyprShadow = false
            root.hyprAnimations = false
            root.reduceMotion = true
        } else {
            root.hyprBlur = true
            root.hyprShadow = true
            root.hyprAnimations = true
            root.reduceMotion = false
        }
        applyHyprStyle()
        save()
    }

    function copyCommand(cmd) {
        var payload = String(cmd || "").trim()
        if (payload === "") return
        try {
            Quickshell.clipboardText = payload
        } catch (e) {}
        Quickshell.execDetached(["wl-copy", "--", payload])
        root.lastCopiedCmd = payload
        root.copyFeedback = I18n.t("Panoya kopyalandı", "Copied to clipboard")
        copyFeedbackTimer.restart()
    }

    function runMaintenanceArgv(argv) {
        if (!Array.isArray(argv) || argv.length === 0) return
        var term = root.resolvedTerminal
        var launch = ["enyxma-launch", term]
        if (term === "kitty") launch.push("--hold")
        else if (term === "foot") launch.push("--hold")
        launch.push("-e")
        for (var i = 0; i < argv.length; i++) launch.push(String(argv[i]))
        Quickshell.execDetached(launch)
    }

    function refreshNixosInfo() {
        if (nixosInfoProc.running) return
        nixosInfoProc.running = true
    }

    Timer {
        id: copyFeedbackTimer
        interval: 2200
        onTriggered: {
            root.copyFeedback = ""
            root.lastCopiedCmd = ""
        }
    }

    Process {
        id: nixosInfoProc
        running: false
        command: ["enyxma-sysinfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                var parts = (this.text || "").trim().split("|")
                if (parts.length >= 7) {
                    root.isNixos = parts[0] === "1"
                    root.hasNh = parts[1] === "1"
                    root.nixosVersion = parts[2] || "—"
                    root.nixosKernel = parts[3] || "—"
                    root.nixosGeneration = parts[4] || "—"
                    root.nixosHost = parts[5] || "—"
                    root.nixosFlakePath = parts[6] || "/etc/nixos"
                    if (parts.length >= 8 && parts[7]) root.detectedTerminal = parts[7]
                }
            }
        }
    }

    IpcHandler {
        target: "settings"

        function toggle(): void { root.toggle() }
        function open(): void { root.open("") }
        function openTimeMachine(): void { root.openTimeMachine() }
        function close(): void { root.close() }
        function reset(): void { root.resetDefaults() }
        function setLanguage(code: string): void { root.setLanguage(code) }
        function setUiScale(scale: real): void { root.setUiScale(scale) }
        function setStyleProfile(id: string): void { root.setStyleProfile(id, false); root.themeApplyRequested() }
        function setWallpaperStage(id: string): void { root.setWallpaperStage(id) }
    }
}
