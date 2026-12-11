pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * ToolsState: Evrensel yt-dlp medya indirici ve ffmpeg sıkıştırma servisi.
 *
 * GÜVENLİK SÖZLEŞMESİ (P0):
 *   Bu dosyada `bash -c` / `sh -c` ile string komut birleştirme YASAKTIR.
 *   Tüm harici çağrılar `Process.command: [...]` dizisi veya `Process.exec([...])`
 *   ile yapılır. Kullanıcı girdisi daima ayrı argüman olarak geçer.
 */
Singleton {
    id: root

    readonly property string downloadDir: (Quickshell.env("HOME") || "") + "/Downloads/Enyxma"
    property string urlText: ""
    property string dlMode: "auto"       // auto | audio | mute
    property string dlQuality: "best"    // best | 1080 | 720 | 480
    property bool isDownloading: false
    property real downloadProgress: 0.0  // 0.0 .. 1.0
    property string downloadStatus: ""
    property string downloadDetail: ""
    property bool isCompressing: false
    property var recentDownloads: []

    property bool _cancelled: false
    property bool _exitHandled: false
    property string lastOutput: ""

    // Sadece http/https; bosluk, kontrol karakteri ve tirnak yasak.
    // Query parametrelerindeki & = % ? # karakterleri guvenlidir (execve, kabuk yok).
    readonly property var urlPattern: /^https?:\/\/[^\s"'`<>\\\x00-\x1f]+$/i

    function isSafeUrl(u) {
        if (typeof u !== "string") return false
        if (u.length === 0 || u.length > 2048) return false
        return root.urlPattern.test(u)
    }

    function buildFormatExpr() {
        const cap = root.dlQuality === "best" ? "" : ("[height<=" + root.dlQuality + "]")
        if (root.dlMode === "mute") {
            return "bestvideo" + cap + "/bestvideo"
        }
        if (root.dlQuality === "best") {
            return ""
        }
        return "bestvideo" + cap + "+bestaudio/best" + cap + "/best"
    }

    function startDownload() {
        const u = root.urlText.trim()
        if (root.isDownloading) return
        if (!root.isSafeUrl(u)) {
            root.downloadStatus = I18n.t(
                "Geçersiz URL — yalnızca http/https adresleri kabul edilir",
                "Invalid URL — only http/https addresses are accepted"
            )
            root.downloadDetail = ""
            return
        }

        root._cancelled = false
        root._exitHandled = false
        root.isDownloading = true
        root.downloadProgress = 0.0
        root.downloadStatus = I18n.t("Bağlantı çözümleniyor...", "Resolving link...")
        root.downloadDetail = ""
        root.lastOutput = ""

        const args = ["--no-playlist", "--no-mtime", "--newline", "--progress", "-P", root.downloadDir]
        if (root.dlMode === "audio") {
            args.push("-x", "--audio-format", "mp3")
        } else {
            const fmt = root.buildFormatExpr()
            if (fmt.length > 0) {
                args.push("-f", fmt)
            }
        }
        args.push("--", u)

        ensureDirProc.exec(["mkdir", "-p", root.downloadDir])
        downloadProc.exec(["yt-dlp"].concat(args))
        root.urlText = ""
    }

    function cancelDownload() {
        if (!root.isDownloading) return
        root._cancelled = true
        downloadProc.running = false
        root.isDownloading = false
        root.downloadProgress = 0.0
        root.downloadStatus = I18n.t("İndirme iptal edildi", "Download cancelled")
        root.downloadDetail = ""
    }

    function parseProgressLine(line) {
        const trimmed = (line || "").trim()
        if (!trimmed) return
        root.lastOutput = trimmed

        // [download]  42.3% of 18.42MiB at 3.21MiB/s ETA 00:04
        const pctMatch = trimmed.match(/\[download\]\s+(\d+(?:\.\d+)?)%/)
        if (pctMatch) {
            const pct = parseFloat(pctMatch[1])
            if (!isNaN(pct)) {
                root.downloadProgress = Math.max(0, Math.min(1, pct / 100.0))
                root.downloadStatus = I18n.t("İndiriliyor", "Downloading") + "  " + Math.round(pct) + "%"
            }
            const detailMatch = trimmed.match(/of\s+([^\s]+)(?:\s+at\s+([^\s]+))?(?:\s+ETA\s+([^\s]+))?/)
            if (detailMatch) {
                let parts = []
                if (detailMatch[1]) parts.push(detailMatch[1])
                if (detailMatch[2]) parts.push(detailMatch[2])
                if (detailMatch[3]) parts.push("ETA " + detailMatch[3])
                root.downloadDetail = parts.join("  ·  ")
            }
            return
        }

        if (trimmed.indexOf("[Merger]") === 0 || trimmed.indexOf("[ExtractAudio]") === 0) {
            root.downloadProgress = 0.98
            root.downloadStatus = I18n.t("Dönüştürülüyor...", "Post-processing...")
            root.downloadDetail = ""
        } else if (trimmed.indexOf("[download] Destination:") === 0) {
            const dest = trimmed.substring("[download] Destination:".length).trim()
            const slash = dest.lastIndexOf("/")
            root.downloadDetail = slash >= 0 ? dest.substring(slash + 1) : dest
        }
    }

    Process {
        id: downloadProc
        running: false
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => root.parseProgressLine(data)
        }
        onExited: (code, status) => {
            root._exitHandled = true
            root.isDownloading = false
            if (root._cancelled) {
                root._cancelled = false
                return
            }
            if (code === 0) {
                root.downloadProgress = 1.0
                root.downloadStatus = I18n.t("Tamamlandı", "Completed")
                root.downloadDetail = root.downloadDir
                root.refreshRecent()
                root.notify(
                    I18n.t("İndirme Tamamlandı", "Download Completed"),
                    I18n.t("Dosya ~/Downloads/Enyxma klasörüne kaydedildi.", "File saved to ~/Downloads/Enyxma folder.")
                )
            } else {
                root.downloadProgress = 0.0
                root.downloadStatus = I18n.t("İndirme başarısız, çıkış kodu: ", "Download failed, exit code: ") + code
                root.notify(
                    I18n.t("İndirme Hatası", "Download Error"),
                    I18n.t("Bağlantı indirilemedi.", "Could not download link.")
                )
            }
        }
        onRunningChanged: {
            if (!running && root.isDownloading && !root._exitHandled && !root._cancelled) {
                root.isDownloading = false
                root.downloadProgress = 0.0
                root.downloadStatus = I18n.t("yt-dlp bulunamadı", "yt-dlp not found")
                root.downloadDetail = I18n.t("Sistemde yt-dlp kurulu değil.", "yt-dlp is not installed on this system.")
            }
        }
    }

    // ── Panodan URL yapıştır (wl-paste) ──────────────────────────────
    Process {
        id: pasteProc
        running: false
        command: ["wl-paste", "--no-newline"]
        stdout: StdioCollector {
            onStreamFinished: {
                const text = (this.text || "").trim()
                if (text.length > 0) {
                    root.urlText = text
                    if (!root.isSafeUrl(text)) {
                        root.downloadStatus = I18n.t("Panodaki metin geçerli bir http/https bağlantısı değil", "Clipboard text is not a valid http/https URL")
                    } else {
                        root.downloadStatus = ""
                    }
                }
            }
        }
    }

    function pasteUrl() {
        pasteProc.running = true
    }

    function notify(title, body) {
        Quickshell.execDetached(["notify-send", "-a", "Enyxma", title, body])
    }

    // ── Video sıkıştırma (zenity + ffmpeg) ───────────────────────────
    property string pendingVideo: ""

    Process {
        id: pickVideoProc
        running: false
        command: [
            "zenity", "--file-selection",
            "--title=Sıkıştırılacak Videoyu Seçin",
            "--file-filter=Video | *.mp4 *.mkv *.webm *.mov *.avi"
        ]
        stdout: StdioCollector {
            onStreamFinished: root.pendingVideo = (this.text || "").trim()
        }
        onExited: (code) => {
            if (code !== 0 || root.pendingVideo.length === 0) return
            const src = root.pendingVideo
            const dot = src.lastIndexOf(".")
            const out = (dot > src.lastIndexOf("/") ? src.substring(0, dot) : src) + "_compressed.mp4"
            root.isCompressing = true
            root.notify(I18n.t("Video Sıkıştırma", "Video Compression"), I18n.t("Başladı → ", "Started → ") + out)
            compressProc.exec([
                "ffmpeg", "-y", "-i", src,
                "-vcodec", "libx264", "-crf", "28",
                "-pix_fmt", "yuv420p", out
            ])
        }
    }

    Process {
        id: compressProc
        running: false
        onExited: (code) => {
            root.isCompressing = false
            if (code === 0) {
                root.refreshRecent()
                root.notify(I18n.t("Video Sıkıştırma", "Video Compression"), I18n.t("Tamamlandı.", "Completed."))
            } else {
                root.notify(I18n.t("Video Sıkıştırma", "Video Compression"), I18n.t("Başarısız, çıkış kodu: ", "Failed, exit code: ") + code)
            }
        }
        onRunningChanged: {
            if (!running && root.isCompressing) {
                root.isCompressing = false
            }
        }
    }

    function compressVideo() {
        if (root.isCompressing) return
        root.pendingVideo = ""
        pickVideoProc.running = true
    }

    function openFile(path) {
        if (!path) return
        Quickshell.execDetached(["xdg-open", path])
    }

    function openDownloadsDir() {
        ensureDirProc.exec(["mkdir", "-p", root.downloadDir])
        Quickshell.execDetached(["xdg-open", root.downloadDir])
    }

    function removeFile(path) {
        root.recentDownloads = root.recentDownloads.filter(f => f.path !== path)
    }

    Process {
        id: ensureDirProc
        running: false
    }

    // ── Son indirilenler (-L ile sembolik baglantilari da takip eder) ─
    Process {
        id: recentProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = (this.text || "").split("\n")
                const entries = []
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]
                    if (!line) continue
                    const tab = line.indexOf("\t")
                    if (tab < 0) continue
                    const mtime = parseFloat(line.substring(0, tab)) || 0
                    const full = line.substring(tab + 1)
                    if (!full) continue
                    const name = full.substring(full.lastIndexOf("/") + 1)
                    if (name.endsWith(".part") || name.endsWith(".ytdl")) continue
                    entries.push({ name: name, path: full, mtime: mtime })
                }
                entries.sort((a, b) => b.mtime - a.mtime)
                root.recentDownloads = entries.slice(0, 8)
            }
        }
    }

    function refreshRecent() {
        recentProc.exec([
            "find", "-L", root.downloadDir,
            "-maxdepth", "1", "-type", "f",
            "-printf", "%T@\\t%p\\n"
        ])
    }

    Component.onCompleted: {
        ensureDirProc.exec(["mkdir", "-p", root.downloadDir])
        root.refreshRecent()
    }
}
