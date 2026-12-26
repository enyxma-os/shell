pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

Singleton {
    id: root

    property bool isOpen: false
    property string searchText: ""
    property string activeMode: "apps" // apps | actions | clipboard
    property var clipboardItems: []
    property bool clipboardLoading: false
    property string pendingClipId: ""

    readonly property var modes: {
        var _l = I18n.lang
        return [
            { id: "apps",      label: I18n.t("Uygulamalar", "Apps"),     icon: "󰀻" },
            { id: "actions",   label: I18n.t("Komutlar", "Commands"),    icon: "󰘳" },
            { id: "clipboard", label: I18n.t("Pano", "Clipboard"),       icon: "󰅍" }
        ]
    }

    readonly property var systemActions: {
        var _l = I18n.lang
        var actions = [
            { id: "overview",          title: I18n.t("Çalışma Alanı Kuşbakışı", "Workspace Overview"),                             subtitle: I18n.t("Tüm çalışma alanlarını ve canlı pencere önizlemelerini gösterir", "Shows all workspaces with live window previews"),                      icon: "󰕰", badge: "SUPER + TAB" },
            { id: "welcome-wizard",    title: I18n.t("Enyxma Hoş Geldin Sihirbazı", "Enyxma Welcome Wizard"),                      subtitle: I18n.t("4 adımlı kurulum, görünüm, ekran ölçeği ve kısayol rehberi", "4-step setup for language, appearance, display scale, and shortcuts"),       icon: "✦", badge: I18n.t("REHBER", "GUIDE") },
            { id: "theme-cycle",       title: I18n.t("Yüzey Stilini Değiştir — Solid / Glass", "Switch Surface Style — Solid / Glass"), subtitle: I18n.t("Aktif yüzey profilini Solid ve Glass arasında değiştirir", "Switches active surface profile between Solid and Glass"),         icon: "󰏘", badge: "SUPER + T" },
            { id: "wallpaper-picker",  title: I18n.t("Duvar Kağıdı Koleksiyonu", "Wallpaper Collection"),                            subtitle: I18n.t("Duvar kağıdı ve renk paleti galerisini açar", "Opens wallpaper and color palette gallery"),                                      icon: "󰸉", badge: "SUPER + SHIFT + T" },
            { id: "screenshot-studio", title: I18n.t("Ekran Alıntısı ve Çizim Stüdyosu", "Screenshot & Annotation Studio"),          subtitle: I18n.t("Bölge seçimi, ok, kutu, sansür ve çerçeveleme aracı", "Region selection, arrows, boxes, redaction, and framing tool"),          icon: "󰄀", badge: "SUPER + SHIFT + S" },
            { id: "enyxma-translate",  title: I18n.t("Anlık Ekran Çevirisi — Enyxma Lens", "Instant Screen Translate — Enyxma Lens"),  subtitle: I18n.t("Ekrandan seçtiğin metni tek adımda Türkçeye çevirir (Çevrimiçi / Argos / Ollama)", "Drag any screen text to translate immediately (Online / Argos / Ollama)"), icon: "󰗊", badge: "SUPER + ALT + T" },
            { id: "enyxma-lens",       title: I18n.t("Enyxma Lens — OCR, Çeviri, QR ve Renk", "Enyxma Lens — OCR, Translate, QR & Color"), subtitle: I18n.t("Seçili alandan metin oku, Türkçeye çevir, QR çöz veya HEX renk yakala", "OCR text extract, hybrid translate, QR decode, or HEX color picker"), icon: "󰚀", badge: "SUPER + SHIFT + O" },
            { id: "control-center",    title: I18n.t("Kontrol Merkezi", "Control Center"),                                           subtitle: I18n.t("Ses, parlaklık, gece ışığı, Bluetooth ve hızlı ayarlar", "Volume, brightness, night light, Bluetooth, and quick settings"),       icon: "󰒓", badge: "SUPER + D" },
            { id: "scene-gaming",      title: I18n.t("Sahne: Oyun Modu", "Scene: Gaming Mode"),                                      subtitle: I18n.t("Düşük gecikme, VRR, Performans güç profili, sessiz ve uyanık tut", "Low latency, VRR, Performance power, DND, and keep awake"),       icon: "󰊗", badge: "SUPER + G" },
            { id: "scene-focus",       title: I18n.t("Sahne: Odak Modu", "Scene: Focus Mode"),                                       subtitle: I18n.t("Pomodoro sayacını başlatır, bildirimleri susturur ve aktif pencereyi öne çıkarır", "Starts Pomodoro, enables DND, and softly dims inactive windows"), icon: "󰔟", badge: I18n.t("SAHNE", "SCENE") },
            { id: "scene-cinema",      title: I18n.t("Sahne: Sinema Modu", "Scene: Cinema Mode"),                                    subtitle: I18n.t("Ekran kararmasını ve bildirimleri durdurur, pasif pencereleri karartır", "Stops idle blanking & popups, dims inactive windows for viewing"), icon: "󰿎", badge: I18n.t("SAHNE", "SCENE") },
            { id: "scene-work",        title: I18n.t("Sahne: Çalışma Modu (Varsayılan)", "Scene: Work Mode (Default)"),              subtitle: I18n.t("Aktif sahneden çıkıp tüm masaüstü ayarlarını eski haline döndürür", "Exits active scene and restores normal desktop settings"),        icon: "󰌢", badge: "SUPER + ALT + G" },
            { id: "enyxma-settings",   title: I18n.t("Enyxma Ayarlar", "Enyxma Settings"),                                           subtitle: I18n.t("Görünüm, üst çubuk modülleri, kısayollar ve sistem tercihleri", "Appearance, top bar modules, shortcuts, and system preferences"),   icon: "󰒓", badge: "SUPER + I" },
            { id: "performance-panel", title: I18n.t("Sistem Performans ve Telemetri Paneli", "System Performance & Telemetry"),     subtitle: I18n.t("Canlı CPU, RAM ve süreç kaynak kullanımı", "Live CPU, RAM, and process resource usage"),                                       icon: "󰍛", badge: I18n.t("TELEMETRİ", "TELEMETRY") },
            { id: "network-panel",     title: I18n.t("Ağ ve Bağlantı Yönetimi", "Network & Connection Manager"),                     subtitle: I18n.t("Wi-Fi, Ethernet ve veri akışı bilgileri", "Wi-Fi, Ethernet, and data flow details"),                                         icon: "󰤨", badge: I18n.t("AĞ", "NETWORK") },
            { id: "storage-panel",     title: I18n.t("Depolama ve Disk Durumu", "Storage & Disk Status"),                            subtitle: I18n.t("Disk bölümleri ve doluluk analizi", "Disk partitions and usage analysis"),                                                   icon: "󰋊", badge: I18n.t("DİSK", "STORAGE") },
            { id: "media-gallery",     title: I18n.t("Ekran Görüntüsü ve Medya Galerisi", "Screenshot & Media Gallery"),             subtitle: I18n.t("Kaydedilen ekran alıntılarını ve videoları görüntüler", "Views saved screenshots and videos"),                                       icon: "󰋩", badge: I18n.t("GALERİ", "GALLERY") }
        ]
        if (SettingsState.isNixos) {
            actions.push(
                { id: "time-machine",  title: I18n.t("Enyxma Zaman Makinesi — NixOS Nesiller", "Enyxma Time Machine — NixOS Generations"), subtitle: I18n.t("NixOS nesil geçmişini, nvd paket farklarını ve güvenli geri almayı açar", "Opens NixOS generation timeline, nvd package diffs, and safe rollback"), icon: "󰁯", badge: "NIXOS" },
                { id: "system-update", title: I18n.t("Enyxma OS Sistem Güncellemesi", "Enyxma OS System Update"), subtitle: I18n.t("Uzak depodan son değişiklikleri çeker ve sistemi yeni nesle yükseltir", "Pulls latest changes from remote and upgrades the system"), icon: "󰚰", badge: "enyxma update" }
            )
        }
        actions.push(
            { id: "clipboard-wipe",    title: I18n.t("Pano Geçmişini Temizle", "Clear Clipboard History"),                           subtitle: I18n.t("Kaydedilen tüm cliphist pano kayıtlarını sıfırlar", "Resets all saved cliphist clipboard entries"),                                icon: "󰃢", badge: I18n.t("TEMİZLE", "CLEAR") },
            { id: "lock-screen",       title: I18n.t("Ekranı Kilitle", "Lock Screen"),                                               subtitle: I18n.t("Hyprlock ile oturumu güvenli şekilde kilitler", "Securely locks the session with Hyprlock"),                                       icon: "󰌾", badge: "SUPER + L" },
            { id: "suspend-system",    title: I18n.t("Uyku Moduna Geç", "Suspend System"),                                           subtitle: I18n.t("Sistemi düşük güç tüketimli askı durumuna alır", "Puts the system into low-power suspend state"),                                   icon: "󰒲", badge: I18n.t("UYKU", "SUSPEND") },
            { id: "reboot-system",     title: I18n.t("Sistemi Yeniden Başlat", "Reboot System"),                                     subtitle: I18n.t("Bilgisayarı güvenli biçimde yeniden başlatır", "Safely reboots the computer"),                                                      icon: "󰑓", badge: "REBOOT" },
            { id: "poweroff-system",   title: I18n.t("Sistemi Kapat", "Power Off System"),                                           subtitle: I18n.t("Tüm servisleri durdurup bilgisayarı kapatır", "Stops all services and powers off the computer"),                                     icon: "⏻", badge: I18n.t("KAPAT", "POWER OFF") }
        )
        return actions
    }

    onIsOpenChanged: {
        WallpaperState.dimLevel = isOpen ? 0.3 : 0.0
    }

    function normalizeMode(mode) {
        if (mode === "actions" || mode === "clipboard") return mode
        return "apps"
    }

    function toggle() {
        if (isOpen) {
            close()
        } else {
            open("apps")
        }
    }

    function open(mode) {
        const target = normalizeMode(mode)
        activeMode = target
        searchText = ""
        isOpen = true
        if (target === "clipboard") {
            refreshClipboard()
        }
    }

    function openMode(mode) {
        const target = normalizeMode(mode)
        if (isOpen && activeMode === target) {
            close()
        } else {
            open(target)
        }
    }

    function setMode(mode) {
        const target = normalizeMode(mode)
        if (activeMode === target) return
        activeMode = target
        searchText = ""
        if (target === "clipboard") {
            refreshClipboard()
        }
    }

    function cycleMode(step) {
        const order = ["apps", "actions", "clipboard"]
        const idx = order.indexOf(activeMode)
        const next = (idx + (step || 1) + order.length) % order.length
        setMode(order[next])
    }

    function close() {
        isOpen = false
        searchText = ""
    }

    function launch(entry) {
        if (!entry) return
        close()
        try {
            var cmd = entry.command || []
            if (cmd && cmd.length > 0) {
                var argv = ["enyxma-launch"]
                if (entry.runInTerminal) {
                    argv.push(SettingsState.resolvedTerminal, "-e")
                }
                for (var i = 0; i < cmd.length; i++) {
                    argv.push(String(cmd[i]))
                }
                if (entry.workingDirectory && String(entry.workingDirectory).length > 0) {
                    Quickshell.execDetached({ command: argv, workingDirectory: String(entry.workingDirectory) })
                } else {
                    Quickshell.execDetached(argv)
                }
                return
            }
            entry.execute()
        } catch (e) {
            console.warn("Launcher: Uygulama başlatılamadı:", e)
        }
    }

    function refreshClipboard() {
        clipboardLoading = true
        _clipThumbQueue = []
        clipListProc.exec(["cliphist", "list"])
    }

    function selectClipboardItem(item) {
        if (!item || !item.id) return
        const clipId = String(item.id)
        close()
        Quickshell.execDetached(["enyxma-cliphist", "copy", clipId])
        Quickshell.execDetached(["notify-send", "-a", "Enyxma", "-t", "1800", I18n.t("Pano", "Clipboard"), I18n.t("Seçilen öğe panoya kopyalandı", "Selected item copied to clipboard")])
    }

    function wipeClipboard() {
        close()
        clipboardItems = []
        _clipThumbQueue = []
        _clipThumbReady = ({})
        clipThumbRev++
        clipWipeProc.exec(["cliphist", "wipe"])
    }

    property int clipThumbRev: 0
    property var _clipThumbQueue: []
    property var _clipThumbReady: ({})
    property string _activeThumbId: ""
    readonly property string clipThumbDir: (Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")) + "/enyxma/clip-thumbs"

    function pumpThumbQueue() {
        if (clipThumbProc.running || _clipThumbQueue.length === 0) return
        const next = _clipThumbQueue.shift()
        if (!next || !next.id || !next.path) {
            pumpThumbQueue()
            return
        }
        _activeThumbId = next.id
        clipThumbProc.exec(["enyxma-cliphist", "thumb", next.id, next.path])
    }

    Process {
        id: clipThumbProc
        running: false
        onExited: (code) => {
            if (code === 0 && root._activeThumbId.length > 0) {
                root._clipThumbReady[root._activeThumbId] = true
                root.clipThumbRev++
            }
            root._activeThumbId = ""
            root.pumpThumbQueue()
        }
    }

    function runSystemAction(actionId) {
        close()
        switch (actionId) {
        case "overview":
            OverviewState.open()
            break
        case "welcome-wizard":
            WelcomeState.open()
            break
        case "theme-cycle":
            WallpaperState.cycleTheme()
            break
        case "wallpaper-picker":
            WallpaperState.openPicker()
            break
        case "screenshot-studio":
            Quickshell.execDetached(["enyxma-shot"])
            break
        case "enyxma-translate":
            Quickshell.execDetached(["enyxma-shot", "--translate"])
            break
        case "enyxma-lens":
            Quickshell.execDetached(["enyxma-shot", "--lens"])
            break
        case "control-center":
            SystemState.openControlCenter()
            break
        case "scene-gaming":
            SceneState.toggleScene("gaming")
            break
        case "scene-focus":
            SceneState.toggleScene("focus")
            break
        case "scene-cinema":
            SceneState.toggleScene("cinema")
            break
        case "scene-work":
            SceneState.setScene("work")
            break
        case "enyxma-settings":
            SettingsState.open("")
            break
        case "time-machine":
            SettingsState.openTimeMachine()
            break
        case "performance-panel":
            PerformanceState.open()
            break
        case "network-panel":
            NetworkState.open()
            break
        case "storage-panel":
            StorageState.open()
            break
        case "media-gallery":
            MediaBrowserState.open("screenshots")
            break
        case "system-update":
            Quickshell.execDetached(["enyxma-launch", SettingsState.resolvedTerminal, "-e", "enyxma", "update"])
            break
        case "clipboard-wipe":
            clipboardItems = []
            _clipThumbQueue = []
            _clipThumbReady = ({})
            clipThumbRev++
            clipWipeProc.exec(["cliphist", "wipe"])
            break
        case "lock-screen":
            Quickshell.execDetached(["enyxma-lock"])
            break
        case "suspend-system":
            Quickshell.execDetached(["systemctl", "suspend"])
            break
        case "reboot-system":
            Quickshell.execDetached(["systemctl", "reboot"])
            break
        case "poweroff-system":
            Quickshell.execDetached(["systemctl", "poweroff"])
            break
        }
    }

    function evaluateMathQuery(raw) {
        var q = String(raw || "").trim()
        if (q.length < 3 || q.length > 64) return null
        if (!/^[0-9\s\+\-\*\/\(\)\.\,\%]+$/.test(q)) return null
        if (!/[\+\-\*\/\%]/.test(q)) return null
        var expr = q.replace(/,/g, ".")
        try {
            var val = Function("\"use strict\"; return (" + expr + ")")()
            if (typeof val !== "number" || !isFinite(val)) return null
            var formatted = Number.isInteger(val) ? String(val) : String(Number(val.toFixed(6)))
            return { expr: q, result: formatted }
        } catch (e) {
            return null
        }
    }

    function activateItem(item) {
        if (!item) return
        if (item.kind === "calc") {
            Quickshell.execDetached(["wl-copy", "--", String(item.result || "")])
            close()
        } else if (item.kind === "app") {
            launch(item.entry)
        } else if (item.kind === "action") {
            runSystemAction(item.id)
        } else if (item.kind === "clipboard") {
            selectClipboardItem(item)
        }
    }

    Process {
        id: clipListProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = this.text.split("\n")
                const items = []
                const q = []
                for (let i = 0; i < lines.length && items.length < 60; i++) {
                    const line = lines[i]
                    if (!line) continue
                    const tab = line.indexOf("\t")
                    if (tab <= 0) continue
                    const id = line.substring(0, tab).trim()
                    const preview = line.substring(tab + 1).trim()
                    if (id.length === 0) continue
                    const isImg = /^\[\[\s*binary data.*\b(png|jpe?g|webp|bmp)\b/i.test(preview)
                    const cleanPreview = isImg
                        ? preview.replace(/^\[\[\s*binary data\s*/i, "").replace(/\s*\]\]$/, "").trim()
                        : preview
                    items.push({
                        id: id,
                        isImage: isImg,
                        preview: cleanPreview.length > 0 ? cleanPreview : I18n.t("İkili veya boş içerik", "Binary or empty content")
                    })
                    if (isImg && !root._clipThumbReady[id]) {
                        q.push({ id: id, path: root.clipThumbDir + "/" + id + ".png" })
                    }
                }
                root.clipboardItems = items
                root.clipboardLoading = false
                root._clipThumbQueue = q
                root.pumpThumbQueue()
            }
        }
        onRunningChanged: {
            if (!running) {
                root.clipboardLoading = false
            }
        }
        onExited: (code) => {
            if (code !== 0) {
                root.clipboardLoading = false
            }
        }
    }

    Process {
        id: clipWipeProc
        running: false
        onExited: (code) => {
            if (code === 0) {
                root.clipboardItems = []
                Quickshell.execDetached(["notify-send", "-a", "Enyxma", "-t", "1800", I18n.t("Pano", "Clipboard"), I18n.t("Pano geçmişi temizlendi", "Clipboard history cleared")])
            }
        }
    }

    // Sistemde kurulu tüm görüntülenebilir uygulamalar
    readonly property var allApps: {
        const raw = DesktopEntries.applications?.values ?? []
        return raw.filter(entry => entry && !entry.noDisplay && (entry.name || "").length > 0)
    }

    // Arama metnine göre filtrelenmiş uygulamalar
    readonly property var filteredApps: {
        const query = searchText.trim().toLowerCase()
        if (!query) {
            return allApps.slice().sort((a, b) => (a.name || "").localeCompare(b.name || ""))
        }

        return allApps.filter(entry => {
            const name = (entry.name || "").toLowerCase()
            const gen = (entry.genericName || "").toLowerCase()
            const comm = (entry.comment || "").toLowerCase()
            const id = (entry.id || "").toLowerCase()
            return name.includes(query) || gen.includes(query) || comm.includes(query) || id.includes(query)
        }).sort((a, b) => {
            const aStarts = (a.name || "").toLowerCase().startsWith(query)
            const bStarts = (b.name || "").toLowerCase().startsWith(query)
            if (aStarts && !bStarts) return -1
            if (!aStarts && bStarts) return 1
            return (a.name || "").localeCompare(b.name || "")
        })
    }

    // Arama metnine göre filtrelenmiş sistem komutları
    readonly property var filteredActions: {
        const query = searchText.trim().toLowerCase()
        if (!query) return systemActions
        return systemActions.filter(act =>
            act.title.toLowerCase().includes(query) ||
            act.subtitle.toLowerCase().includes(query) ||
            act.badge.toLowerCase().includes(query) ||
            act.id.toLowerCase().includes(query)
        )
    }

    // Arama metnine göre filtrelenmiş pano kayıtları
    readonly property var filteredClipboard: {
        const query = searchText.trim().toLowerCase()
        if (!query) return clipboardItems
        return clipboardItems.filter(item =>
            item.preview.toLowerCase().includes(query) ||
            item.id.toLowerCase().includes(query)
        )
    }

    // Aktif sekmeye göre tek tip liste öğeleri
    readonly property var currentItems: {
        if (activeMode === "actions") {
            return filteredActions.map(act => ({
                kind: "action",
                id: act.id,
                title: act.title,
                subtitle: act.subtitle,
                iconName: "",
                iconGlyph: act.icon,
                badge: act.badge,
                entry: null
            }))
        }
        if (activeMode === "clipboard") {
            const _rev = root.clipThumbRev
            return filteredClipboard.map(clip => {
                const hasThumb = !!(clip.isImage && root._clipThumbReady[clip.id])
                return {
                    kind: "clipboard",
                    id: clip.id,
                    isImage: !!clip.isImage,
                    thumbPath: hasThumb ? ("file://" + root.clipThumbDir + "/" + clip.id + ".png") : "",
                    title: clip.isImage ? (I18n.t("Görsel · ", "Image · ") + clip.preview) : clip.preview,
                    subtitle: I18n.t("Pano kaydı #", "Clipboard entry #") + clip.id,
                    iconName: "",
                    iconGlyph: clip.isImage ? "󰋩" : "󰅍",
                    badge: I18n.t("KOPYALA", "COPY"),
                    entry: null
                }
            })
        }
        var appItems = filteredApps.map(entry => ({
            kind: "app",
            id: entry.id || "",
            title: entry.name || "",
            subtitle: entry.genericName || entry.comment || entry.id || "",
            iconName: entry.icon || "",
            iconGlyph: "󰀻",
            badge: "↵",
            entry: entry
        }))
        var calc = root.evaluateMathQuery(root.searchText)
        if (calc) {
            appItems.unshift({
                kind: "calc",
                id: "calc-result",
                result: calc.result,
                title: "= " + calc.result,
                subtitle: calc.expr + "  ·  " + I18n.t("Panoya kopyalamak için Enter", "Press Enter to copy"),
                iconName: "",
                iconGlyph: "󰃬",
                badge: I18n.t("HESAP", "CALC"),
                entry: null
            })
        }
        return appItems
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void { root.toggle() }
        function open(): void { root.open("apps") }
        function close(): void { root.close() }
        function menu(): void { root.openMode("actions") }
        function clipboard(): void { root.openMode("clipboard") }
    }

    IpcHandler {
        target: "enyxma-launcher"

        function toggle(): void { root.toggle() }
        function open(): void { root.open("apps") }
        function close(): void { root.close() }
        function menu(): void { root.openMode("actions") }
        function clipboard(): void { root.openMode("clipboard") }
    }
}
