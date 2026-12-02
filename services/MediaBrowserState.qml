pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * MediaBrowserState — Enyxma Ekran Görüntüsü & Kayıt Stüdyosu Merkezi.
 *
 * - Dosyaları değiştirilme tarihine (%T@) göre en yeniden en eskiye sıralar
 * - Dosya boyutunu (%s) okunabilir biçimde sunar
 * - Görselleri `enyxma-clip` ile gerçek piksel olarak panoya kopyalar
 * - `enyxma-shot` ve `enyxma-record` ile doğrudan entegre çalışır
 * - Güvenli çöp kutusu silme (`gio trash` / `trash-put`)
 */
Singleton {
    id: root

    property bool isOpen: false
    property string mode: "screenshots" // screenshots | videos
    property var items: []
    property bool isScanning: false
    property string toastText: ""

    readonly property string home: Quickshell.env("HOME") || ""

    Timer {
        id: toastTimer
        interval: 2200
        repeat: false
        onTriggered: root.toastText = ""
    }

    function showToast(msg) {
        toastText = msg
        toastTimer.restart()
    }

    function toggle(targetMode) {
        var m = targetMode || "screenshots"
        if (isOpen && mode === m) { isOpen = false; return }
        mode = m
        isOpen = true
        scanMedia()
    }

    function open(targetMode) {
        mode = targetMode || "screenshots"
        isOpen = true
        scanMedia()
    }

    function setMode(targetMode) {
        var m = (targetMode === "videos") ? "videos" : "screenshots"
        if (mode === m && items.length > 0) return
        mode = m
        items = []
        scanMedia()
    }

    function close() { isOpen = false }

    function formatLabel(path) {
        if (!path) return ""
        var name = String(path).split("/").pop().replace(/\.[^.]+$/, "")
        var m1 = name.match(/(\d{4})[-_](\d{2})[-_](\d{2})[-_](\d{2})[-_](\d{2})[-_](\d{2})/)
        if (m1) return m1[1] + "-" + m1[2] + "-" + m1[3] + "  " + m1[4] + ":" + m1[5] + ":" + m1[6]
        var m2 = name.match(/(\d{4})(\d{2})(\d{2})[-_](\d{2})(\d{2})(\d{2})/)
        if (m2) return m2[1] + "-" + m2[2] + "-" + m2[3] + "  " + m2[4] + ":" + m2[5] + ":" + m2[6]
        return name
    }

    function formatBytes(bytes) {
        var b = Number(bytes) || 0
        if (b < 1024) return b + " B"
        if (b < 1024 * 1024) return (b / 1024).toFixed(0) + " KB"
        if (b < 1024 * 1024 * 1024) return (b / (1024 * 1024)).toFixed(1) + " MB"
        return (b / (1024 * 1024 * 1024)).toFixed(2) + " GB"
    }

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
        var res = []
        var seen = {}
        for (var i = 0; i < lines.length; i++) {
            var line = lines[i]
            if (!line) continue
            var parts = line.split("\t")
            if (parts.length < 3) continue
            var mtime = parseFloat(parts[0]) || 0
            var sizeBytes = parseFloat(parts[1]) || 0
            var p = parts.slice(2).join("\t")
            if (!p || seen[p]) continue
            seen[p] = true
            var fn = p.substring(p.lastIndexOf("/") + 1)
            res.push({
                filePath: "file://" + p,
                rawPath: p,
                fileName: fn,
                label: root.formatLabel(p),
                mtime: mtime,
                sizeText: root.formatBytes(sizeBytes),
                isVideo: root.mode === "videos"
            })
        }
        // En yeni dosyalar her zaman en başta
        res.sort((a, b) => b.mtime - a.mtime)
        if (res.length > 100) res = res.slice(0, 100)
        root.items = res
    }

    function scanMedia() {
        if (isScanning) return
        isScanning = true
        var args = []
        var dirs = []
        if (root.mode === "videos") {
            dirs = [root.home + "/Videos/Recordings", root.home + "/Videos"]
            args = ["find"].concat(dirs)
                .concat(["-maxdepth", "1", "-type", "f", "(",
                         "-iname", "*.mp4", "-o", "-iname", "*.mkv", "-o",
                         "-iname", "*.webm", "-o", "-iname", "*.mov", ")",
                         "-printf", "%T@\t%s\t%p\n"])
        } else {
            dirs = [root.home + "/Pictures/Screenshots", root.home + "/Pictures"]
            args = ["find"].concat(dirs)
                .concat(["-maxdepth", "1", "-type", "f", "(",
                         "-iname", "*.png", "-o", "-iname", "*.jpg", "-o",
                         "-iname", "*.jpeg", "-o", "-iname", "*.webp", ")",
                         "-printf", "%T@\t%s\t%p\n"])
        }
        scanProc.exec(args)
    }

    Process {
        id: openProc
        command: []
    }

    function openItem(path) {
        if (!path) return
        var p = String(path).replace(/^file:\/\//, "")
        openProc.exec(["xdg-open", p])
        root.close()
    }

    function openFolder() {
        var dir = root.mode === "videos"
            ? (root.home + "/Videos/Recordings")
            : (root.home + "/Pictures/Screenshots")
        openProc.exec(["xdg-open", dir])
        root.close()
    }

    function newScreenshot() {
        root.close()
        Quickshell.execDetached(["env", "-u", "QS_CONFIG_PATH", "enyxma-shot"])
    }

    function openRecordStudio() {
        root.close()
        Quickshell.execDetached(["enyxma-record", "panel", "toggle"])
    }

    function openInMockupStudio(path) {
        if (!path) return
        var p = String(path).replace(/^file:\/\//, "")
        root.close()
        Quickshell.execDetached({
            command: ["env", "-u", "QS_CONFIG_PATH", "enyxma-shot"],
            environment: ({ ENYXMA_SHOT_OPEN: p })
        })
    }

    // ── Görsel Piksel veya Video Yolu Kopyalama ──────────────────────
    Process {
        id: clipImageProc
        running: false
        onExited: (code) => {
            if (code === 0) root.showToast(I18n.t("Görsel panoya kopyalandı", "Image copied to clipboard"))
            else root.showToast(I18n.t("Görsel kopyalanamadı", "Image copy failed"))
        }
    }

    Process {
        id: copyPathProc
        running: false
        stdinEnabled: true
        onExited: (code) => {
            if (code === 0) root.showToast(I18n.t("Dosya yolu panoya kopyalandı", "File path copied to clipboard"))
            else root.showToast(I18n.t("Kopyalanamadı — wl-copy gerekli", "Copy failed — wl-copy required"))
        }
    }

    function copyItem(path, isVideo) {
        if (!path) return
        var p = String(path).replace(/^file:\/\//, "")
        if (!isVideo) {
            clipImageProc.exec(["enyxma-clip", p])
            return
        }
        copyPathProc.stdinEnabled = true
        copyPathProc.exec(["wl-copy"])
        copyPathProc.write(p + "\n")
        copyPathProc.stdinEnabled = false
    }

    // ── Çöp kutusu (sessiz rm YOK) ───────────────────────────────────
    Process {
        id: trashProc
        running: false
        stderr: StdioCollector { id: trashErr }
        onExited: (code) => {
            if (code === 0) {
                root.showToast(I18n.t("Çöp kutusuna taşındı", "Moved to trash"))
                root.scanMedia()
            } else {
                trashFallback.exec(["trash-put", "--", root.pendingPath])
            }
        }
    }

    Process {
        id: trashFallback
        running: false
        stderr: StdioCollector { id: fallbackErr }
        onExited: (code) => {
            if (code === 0) {
                root.showToast(I18n.t("Çöp kutusuna taşındı", "Moved to trash"))
                root.scanMedia()
            } else {
                var msg = (fallbackErr.text || "").trim().split("\n")[0]
                root.showToast(I18n.t("Silinemedi: ", "Delete failed: ") + (msg !== "" ? msg : I18n.t("çöp kutusu aracı bulunamadı", "trash utility not found")))
            }
        }
    }

    property string pendingPath: ""

    function deleteItem(path) {
        if (!path) return
        var p = String(path).replace(/^file:\/\//, "")
        root.pendingPath = p
        trashProc.exec(["gio", "trash", "--", p])
    }

    IpcHandler {
        target: "media-browser"
        function screenshots(): void { root.open("screenshots") }
        function videos(): void { root.open("videos") }
        function toggle(): void { root.toggle(root.mode) }
        function close(): void { root.close() }
        function refresh(): void { root.scanMedia() }
    }

    IpcHandler {
        target: "screenshots"
        function open(): void { root.open("screenshots") }
        function toggle(): void { root.toggle("screenshots") }
        function refresh(): void { root.scanMedia() }
    }
}
