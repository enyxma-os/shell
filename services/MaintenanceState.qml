pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * MaintenanceState — Canlı NixOS nesil listesi, /nix/store doluluğu,
 * Polkit onaylı güvenli nesil temizliği ve `enyxma doctor --json` okuyucusu.
 *
 * Kapalıyken sıfır arka plan döngüsü çalıştırır; yalnızca Ayarlar Sistem sekmesi
 * veya Hoş Geldin Sihirbazı tarafından istendiğinde tazelenir.
 */
Singleton {
    id: root

    // ── enyxma doctor --json ──────────────────────────────────────────
    property bool doctorLoading: false
    property bool doctorLoaded: false
    property bool doctorMissing: false
    property int doctorOk: 0
    property int doctorWarn: 0
    property int doctorFail: 0
    property var doctorChecks: []
    property string doctorExportMessage: ""

    // ── NixOS Generations + /nix/store ────────────────────────────────
    property bool genLoading: false
    property bool genLoaded: false
    property var generations: []
    readonly property int generationCount: root.generations.length
    property string storeUsed: ""
    property string storeSize: ""
    property string storeAvail: ""
    property string storePercent: ""

    // ── Güvenli Nesil Temizliği (nh clean --elevation-strategy=pkexec) ─
    property bool cleaning: false
    property string cleanStatus: ""
    property bool cleanError: false
    property int _lastKeepRequested: 5

    function refreshAll() {
        root.refreshDoctor()
        if (SettingsState.isNixos) {
            root.refreshGenerations()
        }
    }

    function refreshDoctor() {
        if (root.doctorLoading) return
        root.doctorLoading = true
        root.doctorMissing = false
        doctorProc.running = true
    }

    function exportDoctorLogs() {
        if (doctorLogsProc.running) return
        root.doctorExportMessage = I18n.t("Günlük kaydediliyor...", "Exporting logs...")
        doctorLogsProc.running = true
    }

    function refreshGenerations() {
        if (!SettingsState.isNixos) return
        if (!root.genLoading) {
            root.genLoading = true
            genProc.running = true
        }
        if (!storeDfProc.running) {
            storeDfProc.running = true
        }
    }

    function cleanGenerations(keepCount) {
        if (root.cleaning || !SettingsState.isNixos) return
        var keep = Math.max(2, Math.min(30, parseInt(keepCount, 10) || 5))
        root._lastKeepRequested = keep
        root.cleaning = true
        root.cleanError = false
        root.cleanStatus = I18n.t(
            "Yetki onayı bekleniyor — son " + keep + " nesil korunacak...",
            "Waiting for authorization — keeping last " + keep + " generations..."
        )
        cleanProc.command = ["nh", "clean", "all", "--keep", String(keep), "--elevation-strategy=pkexec"]
        cleanProc.running = true
    }

    function launchRollbackInTerminal() {
        Quickshell.execDetached(["enyxma-launch", SettingsState.resolvedTerminal, "-e", "enyxma", "rollback"])
    }

    function groupLabel(group) {
        var g = String(group || "").toLowerCase()
        if (g === "session") return I18n.t("OTURUM", "SESSION")
        if (g === "hyprland") return "HYPRLAND"
        if (g === "shell") return I18n.t("KABUK", "SHELL")
        if (g === "services") return I18n.t("SERVİSLER", "SERVICES")
        if (g === "record") return I18n.t("KAYIT", "RECORD")
        return I18n.upper(g)
    }

    Timer {
        id: exportMsgTimer
        interval: 4500
        onTriggered: root.doctorExportMessage = ""
    }

    Timer {
        id: cleanMsgTimer
        interval: 6000
        onTriggered: {
            if (!root.cleaning) root.cleanStatus = ""
        }
    }

    Process {
        id: doctorProc
        running: false
        command: ["enyxma", "doctor", "--json"]
        stdout: StdioCollector { id: doctorOut }
        onExited: (code) => {
            root.doctorLoading = false
            if (code === 127) {
                root.doctorMissing = true
                return
            }
            try {
                var raw = String(doctorOut.text || "").trim()
                if (!raw) return
                var d = JSON.parse(raw)
                if (!d || typeof d !== "object") return
                root.doctorOk = typeof d.ok === "number" ? d.ok : 0
                root.doctorWarn = typeof d.warn === "number" ? d.warn : 0
                root.doctorFail = typeof d.fail === "number" ? d.fail : 0
                root.doctorChecks = Array.isArray(d.checks) ? d.checks : []
                root.doctorLoaded = true
            } catch (e) {
                console.warn("MaintenanceState: doctor JSON okunamadı:", e)
            }
        }
    }

    Process {
        id: doctorLogsProc
        running: false
        command: ["enyxma", "doctor", "--logs"]
        stdout: StdioCollector { id: doctorLogsOut }
        onExited: (code) => {
            if (code === 0 || code === 1) {
                var txt = String(doctorLogsOut.text || "")
                var m = txt.match(/Gunluk dosyasi:\s*(.+)/)
                root.doctorExportMessage = m && m[1]
                    ? (I18n.t("Kaydedildi: ", "Saved: ") + m[1].trim())
                    : I18n.t("Tanı günlüğü kaydedildi", "Diagnostic log exported")
            } else {
                root.doctorExportMessage = I18n.t("Günlük dışa aktarılamadı", "Could not export log")
            }
            exportMsgTimer.restart()
        }
    }

    Process {
        id: genProc
        running: false
        command: ["nixos-rebuild", "list-generations", "--json"]
        stdout: StdioCollector { id: genOut }
        onExited: (code) => {
            root.genLoading = false
            if (code !== 0) return
            try {
                var arr = JSON.parse(String(genOut.text || "[]").trim())
                if (!Array.isArray(arr)) return
                var out = []
                for (var i = 0; i < arr.length; i++) {
                    var g = arr[i]
                    if (!g) continue
                    out.push({
                        generation: typeof g.generation === "number" ? g.generation : 0,
                        date: String(g.date || ""),
                        nixosVersion: String(g.nixosVersion || ""),
                        kernelVersion: String(g.kernelVersion || ""),
                        current: g.current === true
                    })
                }
                root.generations = out
                root.genLoaded = true
            } catch (e) {
                console.warn("MaintenanceState: nesil JSON okunamadı:", e)
            }
        }
    }

    Process {
        id: storeDfProc
        running: false
        command: ["df", "-h", "--output=used,size,avail,pcent", "/nix/store"]
        stdout: StdioCollector { id: storeDfOut }
        onExited: (code) => {
            if (code !== 0) return
            var lines = String(storeDfOut.text || "").trim().split("\n")
            if (lines.length < 2) return
            var parts = lines[1].trim().split(/\s+/)
            if (parts.length >= 4) {
                root.storeUsed = parts[0]
                root.storeSize = parts[1]
                root.storeAvail = parts[2]
                root.storePercent = parts[3]
            }
        }
    }

    Process {
        id: cleanProc
        running: false
        onExited: (code) => {
            root.cleaning = false
            if (code === 0) {
                root.cleanError = false
                root.cleanStatus = I18n.t(
                    "✓ Temizlik tamamlandı — son " + root._lastKeepRequested + " nesil korundu",
                    "✓ Cleanup complete — kept last " + root._lastKeepRequested + " generations"
                )
                root.refreshGenerations()
            } else {
                root.cleanError = true
                root.cleanStatus = I18n.t(
                    "Temizlik iptal edildi veya yetki verilmedi",
                    "Cleanup cancelled or authorization declined"
                )
            }
            cleanMsgTimer.restart()
        }
    }
}
