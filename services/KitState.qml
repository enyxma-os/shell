pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * KitState — Enyxma Kit (SUPER + K) merkezi durum ve IPC servisi.
 *
 * Kapaliyken UI katmani EnyxmaOverlayWindow uzerinden bellekten dusurulur;
 * yalnizca acildiginda yuklenir. Kisayollar, Enyxma/NixOS komut katalogu
 * ve yildizli favoriler buradan yonetilir.
 */
Singleton {
    id: root

    property bool isOpen: false
    property string activeTab: "keys"          // "keys" | "commands" | "tools"
    property string activeKeyCategory: "all"
    property string activeCmdCategory: "all"
    property string activeTool: "downloader"   // "downloader" | "password" | "uuid" | "json" | "codec" | "colorchmod"
    property string searchQuery: ""
    property var starredIds: []
    property string toastText: ""

    readonly property string statePath: (Quickshell.env("HOME") || "") + "/.config/enyxma/kit.json"

    function open(tab) {
        ScreenState.closeOverlays()
        if (tab && (tab === "keys" || tab === "commands" || tab === "tools")) {
            root.activeTab = tab
        }
        root.isOpen = true
    }

    function close() {
        root.isOpen = false
    }

    function toggle() {
        if (root.isOpen) root.close()
        else root.open("")
    }

    function showToast(msg) {
        root.toastText = msg
        toastTimer.restart()
    }

    function copyText(text) {
        var payload = String(text || "")
        if (payload === "") return
        Quickshell.execDetached(["wl-copy", "--", payload])
        root.showToast(I18n.t("Panoya kopyalandı", "Copied to clipboard"))
    }

    function runCommand(cmd, inTerminal) {
        var c = String(cmd || "").trim()
        if (c === "") return
        root.close()
        if (inTerminal) {
            var term = (SettingsState && SettingsState.resolvedTerminal) ? SettingsState.resolvedTerminal : "kitty"
            var hold = c + "; printf '\\n\\033[90m--- %s ---\\033[0m\\n' '" + I18n.t("Kapatmak için Enter", "Press Enter to close") + "'; read -r _"
            if (term === "foot") {
                Quickshell.execDetached(["foot", "-e", "sh", "-c", hold])
            } else {
                Quickshell.execDetached([term, "-e", "sh", "-c", hold])
            }
        } else {
            Quickshell.execDetached(c.split(/\s+/))
        }
    }

    function isStarred(id) {
        return root.starredIds.indexOf(id) >= 0
    }

    function toggleStar(id) {
        var next = root.starredIds.slice()
        var idx = next.indexOf(id)
        if (idx >= 0) next.splice(idx, 1)
        else next.push(id)
        root.starredIds = next
        root.saveState()
    }

    function saveState() {
        var payload = JSON.stringify({
            starredIds: root.starredIds,
            activeTab: root.activeTab
        }, null, 2)
        Quickshell.execDetached([
            "sh", "-c",
            "mkdir -p \"$(dirname \"$1\")\" && printf '%s\n' \"$2\" > \"$1\"",
            "_", root.statePath, payload
        ])
    }

    function classifyShortcut(keys, action) {
        var k = String(keys || "").toUpperCase()
        var a = String(action || "").toLowerCase()
        if (a.indexOf("kayıt") >= 0 || a.indexOf("record") >= 0 || a.indexOf("ekran görünt") >= 0 || a.indexOf("screenshot") >= 0 || k.indexOf("PRINT") >= 0) {
            return "capture"
        }
        if (a.indexOf("çalışma alan") >= 0 || a.indexOf("workspace") >= 0 || a.indexOf("monitör") >= 0 || a.indexOf("monitor") >= 0 || a.indexOf("magic") >= 0) {
            return "workspaces"
        }
        if (a.indexOf("kabuk") >= 0 || a.indexOf("ayar") >= 0 || a.indexOf("bildirim") >= 0 || a.indexOf("duvar") >= 0 || a.indexOf("launcher") >= 0 || a.indexOf("başlat") >= 0 || a.indexOf("panel") >= 0 || a.indexOf("bar") >= 0 || a.indexOf("ai") >= 0 || a.indexOf("kit") >= 0 || a.indexOf("oturum") >= 0 || a.indexOf("kilit") >= 0) {
            return "shell"
        }
        if (a.indexOf("terminal") >= 0 || a.indexOf("tarayıcı") >= 0 || a.indexOf("dosya") >= 0 || a.indexOf("pano") >= 0 || a.indexOf("browser") >= 0 || a.indexOf("files") >= 0) {
            return "apps"
        }
        if (k.indexOf("XF86") >= 0 || k.indexOf("MOUSE") >= 0 || a.indexOf("ses") >= 0 || a.indexOf("parlak") >= 0 || a.indexOf("medya") >= 0 || a.indexOf("fare") >= 0) {
            return "media"
        }
        return "windows"
    }

    readonly property var keyCategories: {
        var _l = I18n.lang
        return [
            { id: "all",        label: I18n.t("Tümü", "All") },
            { id: "windows",    label: I18n.t("Pencereler", "Windows") },
            { id: "workspaces", label: I18n.t("Çalışma Alanları", "Workspaces") },
            { id: "shell",      label: I18n.t("Kabuk & Paneller", "Shell & Panels") },
            { id: "capture",    label: I18n.t("Kayıt & Ekran Görüntüsü", "Capture & Record") },
            { id: "apps",       label: I18n.t("Uygulamalar", "Apps") },
            { id: "media",      label: I18n.t("Medya & Donanım", "Media & Hardware") }
        ]
    }

    readonly property var shortcuts: {
        var _l = I18n.lang
        var src = SettingsState.shortcuts || []
        var out = []
        var seen = {}
        for (var i = 0; i < src.length; i++) {
            var item = src[i]
            var ks = String(item.keys || "")
            var norm = ks.toUpperCase()
            seen[norm] = true
            out.push({
                keys: ks,
                action: String(item.action || ""),
                category: root.classifyShortcut(ks, item.action)
            })
        }
        // binds.lua icindeki dongu ve donanim tuslarini tamamla
        var extras = [
            { keys: "SUPER + K",                     action: I18n.t("Enyxma Kit — Kısayollar, Komutlar, Araçlar", "Enyxma Kit — Shortcuts, Commands, Tools"), category: "shell" },
            { keys: "SUPER + 1..0",                  action: I18n.t("Çalışma alanı 1–10'a geç", "Switch to workspace 1–10"), category: "workspaces" },
            { keys: "SUPER + SHIFT + 1..0",          action: I18n.t("Pencereyi çalışma alanı 1–10'a taşı", "Move window to workspace 1–10"), category: "workspaces" },
            { keys: "SUPER + SCROLL",                action: I18n.t("Sonraki / önceki çalışma alanı", "Next / previous workspace"), category: "workspaces" },
            { keys: "SUPER + , / .",                 action: I18n.t("Önceki / sonraki monitöre odaklan", "Focus previous / next monitor"), category: "workspaces" },
            { keys: "SUPER + SHIFT + , / .",         action: I18n.t("Pencereyi diğer monitöre taşı", "Move window to adjacent monitor"), category: "workspaces" },
            { keys: "SUPER + ARROWS",                action: I18n.t("Yöne göre pencere odağı", "Move window focus by direction"), category: "windows" },
            { keys: "SUPER + SHIFT + ARROWS",        action: I18n.t("Pencereyi yöne taşı", "Move window in direction"), category: "windows" },
            { keys: "SUPER + CTRL + ARROWS",         action: I18n.t("Pencerelerin yerini değiştir", "Swap windows by direction"), category: "windows" },
            { keys: "SUPER + SHIFT + CTRL + ARROWS", action: I18n.t("Pencere boyutunu değiştir", "Resize active window"), category: "windows" },
            { keys: "SUPER + LMB",                   action: I18n.t("Fare ile pencere sürükle", "Drag window with mouse"), category: "media" },
            { keys: "SUPER + RMB",                   action: I18n.t("Fare ile pencere boyutlandır", "Resize window with mouse"), category: "media" },
            { keys: "XF86AudioRaise / Lower",        action: I18n.t("Ses düzeyini artır / azalt", "Raise / lower volume"), category: "media" },
            { keys: "XF86AudioMute",                 action: I18n.t("Sesi kapat / aç", "Mute / unmute audio"), category: "media" },
            { keys: "XF86AudioMicMute",              action: I18n.t("Mikrofonu kapat / aç", "Mute / unmute microphone"), category: "media" },
            { keys: "XF86MonBrightness",             action: I18n.t("Ekran parlaklığını artır / azalt", "Adjust screen brightness"), category: "media" },
            { keys: "XF86AudioPlay / Next / Prev",   action: I18n.t("Medya oynat, duraklat, değiştir", "Media play, pause, next, previous"), category: "media" }
        ]
        for (var j = 0; j < extras.length; j++) {
            var ex = extras[j]
            if (!seen[ex.keys.toUpperCase()]) {
                out.push(ex)
            }
        }
        return out
    }

    readonly property var cmdCategories: {
        var _l = I18n.lang
        var cats = [
            { id: "all",      label: I18n.t("Tümü", "All") },
            { id: "starred",  label: I18n.t("Yıldızlı", "Starred") },
            { id: "enyxma",   label: "Enyxma" }
        ]
        if (SettingsState.isNixos) cats.push({ id: "nixos", label: "NixOS" })
        cats.push({ id: "hyprland", label: "Hyprland" })
        cats.push({ id: "system",   label: I18n.t("Sistem & Ağ", "System & Network") })
        return cats
    }

    readonly property var commands: {
        var _l = I18n.lang
        var list = []
        // ── Enyxma ──
        if (SettingsState.isNixos) {
            list.push({
                id: "enyxma-update",
                category: "enyxma",
                title: I18n.t("Enyxma Sistem Güncelleme", "Update Enyxma System"),
                cmd: "enyxma-update",
                desc: I18n.t("Ön disk kontrolü ile flake güncellemesi ve güvenli sistem geçişi", "Pre-flight disk check, flake update, and safe system switch"),
                inTerminal: true
            })
        }
        list.push(
            {
                id: "enyxma-shell-restart",
                category: "enyxma",
                title: I18n.t("Enyxma Kabuğu Yeniden Başlat", "Restart Enyxma Shell"),
                cmd: SettingsState.isNixos ? "systemctl --user restart enyxma-shell.service" : "pkill -x quickshell; quickshell -p ~/.config/quickshell/enyxma/shell.qml &",
                desc: I18n.t("Quickshell masaüstü kabuğunu canlı olarak yeniden başlatır", "Restarts the Quickshell desktop shell live"),
                inTerminal: false
            },
            {
                id: "enyxma-record-panel",
                category: "enyxma",
                title: I18n.t("Enyxma Record Stüdyo Aç", "Open Enyxma Record Studio"),
                cmd: "enyxma-record panel toggle",
                desc: I18n.t("Ekran kaydı stüdyo panelini açar veya kapatır", "Toggles the screen recording studio panel"),
                inTerminal: false
            },
            {
                id: "enyxma-record-toggle",
                category: "enyxma",
                title: I18n.t("Ekran Kaydını Başlat / Durdur", "Start / Stop Screen Recording"),
                cmd: "enyxma-record toggle",
                desc: I18n.t("Mevcut profil ayarlarıyla hızlı ekran kaydı başlatır", "Starts or stops quick screen recording with current profile"),
                inTerminal: false
            },
            {
                id: "enyxma-settings",
                category: "enyxma",
                title: I18n.t("Enyxma Ayarlar Penceresi", "Open Enyxma Settings"),
                cmd: "enyxma-shell-ipc settings toggle",
                desc: I18n.t("Masaüstü ayarlar panelini açar", "Opens the desktop settings window"),
                inTerminal: false
            }
        )
        // ── NixOS ──
        if (SettingsState.isNixos) {
            list.push(
                {
                    id: "nh-os-switch",
                    category: "nixos",
                    title: I18n.t("NixOS Yapılandırmayı Uygula", "Switch NixOS Configuration"),
                    cmd: "nh os switch",
                    desc: I18n.t("Aktif flake yapılandırmasını derleyip canlı sisteme geçirir", "Builds and activates the current flake configuration"),
                    inTerminal: true
                },
                {
                    id: "nh-os-boot",
                    category: "nixos",
                    title: I18n.t("Sonraki Açılış İçin Derle", "Build for Next Boot"),
                    cmd: "nh os boot",
                    desc: I18n.t("Canlı oturumu etkilemeden bir sonraki açılış neslini hazırlar", "Prepares the next boot generation without touching live session"),
                    inTerminal: true
                },
                {
                    id: "nh-clean",
                    category: "nixos",
                    title: I18n.t("Eski Nesilleri Temizle", "Clean Old Generations"),
                    cmd: "nh clean all --keep 5",
                    desc: I18n.t("Son 5 nesli koruyarak gereksiz Nix store dosyalarını siler", "Keeps the last 5 generations and garbage-collects the store"),
                    inTerminal: true
                },
                {
                    id: "nix-generations",
                    category: "nixos",
                    title: I18n.t("NixOS Nesillerini Listele", "List NixOS Generations"),
                    cmd: "nixos-rebuild list-generations",
                    desc: I18n.t("Önyükleme menüsündeki tüm sistem nesillerini gösterir", "Lists all available system generations"),
                    inTerminal: true
                },
                {
                    id: "nix-flake-check",
                    category: "nixos",
                    title: I18n.t("Flake Doğrulama Çalıştır", "Run Flake Check"),
                    cmd: "nix flake check",
                    desc: I18n.t("Bulunulan dizindeki flake çıktılarını ve testleri doğrular", "Validates flake outputs and checks in current directory"),
                    inTerminal: true
                },
                {
                    id: "nix-store-size",
                    category: "nixos",
                    title: I18n.t("Disk ve Nix Store Durumu", "Check Disk & Nix Store"),
                    cmd: "df -h / /nix/store",
                    desc: I18n.t("Kök ve Nix deposu boş alanını gösterir", "Displays free space on root and Nix store"),
                    inTerminal: true
                }
            )
        }
        // ── Hyprland & Sistem ──
        list.push(
            {
                id: "hypr-reload",
                category: "hyprland",
                title: I18n.t("Hyprland Yeniden Yükle", "Reload Hyprland"),
                cmd: "hyprctl reload",
                desc: I18n.t("Hyprland yapılandırmasını ve Lua kurallarını yeniler", "Reloads Hyprland configuration and Lua rules"),
                inTerminal: false
            },
            {
                id: "hypr-monitors",
                category: "hyprland",
                title: I18n.t("Monitör Bilgilerini Listele", "List Monitors"),
                cmd: "hyprctl monitors",
                desc: I18n.t("Bağlı ekranların çözünürlük, Hz, ölçek ve HDR durumunu gösterir", "Shows resolution, refresh rate, scale, and HDR state"),
                inTerminal: true
            },
            {
                id: "hypr-clients",
                category: "hyprland",
                title: I18n.t("Açık Pencereleri İncele", "Inspect Open Windows"),
                cmd: "hyprctl clients",
                desc: I18n.t("Pencere sınıfı, başlığı ve çalışma alanı detaylarını listeler", "Lists window classes, titles, and workspace assignments"),
                inTerminal: true
            },
            // ── Sistem & Ağ ──
            {
                id: "journal-errors",
                category: "system",
                title: I18n.t("Son Açılış Hata Günlükleri", "Boot Error Logs"),
                cmd: "journalctl -p 3 -xb",
                desc: I18n.t("Mevcut oturumdaki kritik sistem hatalarını listeler", "Shows priority error logs from the current boot"),
                inTerminal: true
            },
            {
                id: "shell-logs",
                category: "system",
                title: I18n.t("Enyxma Shell Canlı Günlük", "Live Enyxma Shell Logs"),
                cmd: "journalctl --user -u enyxma-shell.service -n 80 --no-pager",
                desc: I18n.t("Quickshell kabuğunun son 80 günlük satırını gösterir", "Displays the last 80 log lines of enyxma-shell"),
                inTerminal: true
            },
            {
                id: "net-ports",
                category: "system",
                title: I18n.t("Açık Ağ Portlarını Göster", "Show Listening Ports"),
                cmd: "ss -tulpn",
                desc: I18n.t("Dinlemedeki TCP ve UDP portlarını süreç adlarıyla listeler", "Lists listening TCP/UDP sockets with process info"),
                inTerminal: true
            },
            {
                id: "virsh-list",
                category: "system",
                title: I18n.t("Sanal Makineleri Listele", "List Libvirt VMs"),
                cmd: "virsh --connect qemu:///system list --all",
                desc: I18n.t("Tanımlı tüm KVM/QEMU sanal makinelerinin durumunu gösterir", "Shows state of all KVM/QEMU virtual machines"),
                inTerminal: true
            }
        )
        return list
    }

    Timer {
        id: toastTimer
        interval: 2200
        onTriggered: root.toastText = ""
    }

    FileView {
        id: kitFile
        path: root.statePath
        printErrors: false
        blockLoading: false
        onLoaded: {
            try {
                var obj = JSON.parse(kitFile.text())
                if (obj && Array.isArray(obj.starredIds)) {
                    root.starredIds = obj.starredIds
                }
            } catch (e) {}
        }
    }

    IpcHandler {
        target: "kit"

        function toggle(): void { root.toggle() }
        function open(): void { root.open("") }
        function keys(): void { root.open("keys") }
        function commands(): void { root.open("commands") }
        function tools(): void { root.open("tools") }
        function downloader(): void { root.activeTool = "downloader"; root.open("tools") }
        function close(): void { root.close() }
    }
}
