pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * MaintenanceState — Enyxma Time Machine (canlı NixOS nesil zaman çizelgesi,
 * kök yetkisiz `nvd diff` paket farkı, esnek nesil temizliği, GC, Store
 * optimizasyonu ve güvenli geri dönüş) + `enyxma doctor --json` okuyucusu.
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

    // ── NixOS Time Machine: Nesiller, Aktif/Boot ve /nix/store ───────
    property bool genLoading: false
    property bool genLoaded: false
    property var generations: []
    property int totalGenerations: 0
    readonly property int generationCount: root.totalGenerations > 0 ? root.totalGenerations : root.generations.length
    property int activeGen: 0
    property int bootedGen: 0
    property string activeKernel: ""
    property string bootedKernel: ""
    property bool rebootRecommended: false
    property bool hasNvd: false
    property string _helperPath: "enyxma-timemachine"
    property string storeUsed: ""
    property string storeSize: ""
    property string storeAvail: ""
    property string storePercent: ""
    property int storePercentNum: 0

    // ── Time Machine: Seçili Nesil ve Paket Farkı (nvd diff) ─────────
    property int selectedGen: 0
    property string compareMode: "prev" // prev | active | booted
    property bool diffLoading: false
    property bool diffLoaded: false
    property string diffError: ""
    property int diffFrom: 0
    property int diffTo: 0
    property var diffAdded: []
    property var diffRemoved: []
    property var diffUpgraded: []
    property var diffDowngraded: []
    property var diffChanged: []
    property int diffTotal: 0
    property var diffSummary: ({
        fromPaths: 0,
        toPaths: 0,
        addedPaths: 0,
        removedPaths: 0,
        deltaPaths: "0",
        diskDelta: "0 MB"
    })

    // ── İşlem geri bildirimi ──────────────────────────────────────────
    property string actionStatus: ""
    property bool actionError: false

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
        if (root.genLoading) return
        root.genLoading = true
        tmListProc.exec(["enyxma-timemachine", "list", "--limit", "60"])
    }

    function _findPrevGen(genNum) {
        var list = root.generations
        for (var i = 0; i < list.length; i++) {
            if (list[i].generation === genNum) {
                if (i + 1 < list.length) return list[i + 1].generation
                return 0
            }
        }
        return 0
    }

    function selectGeneration(genNum) {
        var g = parseInt(genNum, 10) || 0
        if (g <= 0) return
        root.selectedGen = g
        root._runDiffForSelection()
    }

    function setCompareMode(mode) {
        if (mode !== "prev" && mode !== "active" && mode !== "booted") return
        if (root.compareMode === mode && root.diffLoaded) return
        root.compareMode = mode
        root._runDiffForSelection()
    }

    function _runDiffForSelection() {
        var sel = root.selectedGen
        if (sel <= 0) return
        var genA = 0
        var genB = sel

        if (root.compareMode === "prev") {
            genA = root._findPrevGen(sel)
            genB = sel
        } else if (root.compareMode === "active") {
            if (sel === root.activeGen) {
                genA = root._findPrevGen(sel)
                genB = sel
            } else if (sel < root.activeGen) {
                genA = sel
                genB = root.activeGen
            } else {
                genA = root.activeGen
                genB = sel
            }
        } else if (root.compareMode === "booted") {
            if (sel === root.bootedGen) {
                genA = root._findPrevGen(sel)
                genB = sel
            } else if (sel < root.bootedGen) {
                genA = sel
                genB = root.bootedGen
            } else {
                genA = root.bootedGen
                genB = sel
            }
        }

        if (genA <= 0 || genB <= 0 || genA === genB) {
            root.diffLoading = false
            root.diffLoaded = true
            root.diffError = ""
            root.diffFrom = genA
            root.diffTo = genB
            root.diffAdded = []
            root.diffRemoved = []
            root.diffUpgraded = []
            root.diffDowngraded = []
            root.diffChanged = []
            root.diffTotal = 0
            root.diffSummary = { fromPaths: 0, toPaths: 0, addedPaths: 0, removedPaths: 0, deltaPaths: "0", diskDelta: "0 MB" }
            return
        }

        root.diffLoading = true
        root.diffError = ""
        root.diffFrom = genA
        root.diffTo = genB
        tmDiffProc.exec(["enyxma-timemachine", "diff", String(genA), String(genB)])
    }

    function _launchRunner(args, statusTr, statusEn) {
        if (!SettingsState.isNixos) return
        var helper = root._helperPath || "enyxma-timemachine"
        var cmd = ["enyxma-launch", SettingsState.resolvedTerminal, "-e", helper, "run"]
        for (var i = 0; i < args.length; i++) cmd.push(String(args[i]))
        Quickshell.execDetached(cmd)
        root.actionError = false
        root.actionStatus = I18n.t(statusTr, statusEn)
        actionMsgTimer.restart()
    }

    function cleanGenerations(keepCount) {
        var keep = Math.max(1, Math.min(50, parseInt(keepCount, 10) || 5))
        var trMsg = keep === 1
            ? "Temizlik penceresi açıldı — yalnızca aktif sistem korunacak, eskiler silinecek."
            : ("Temizlik penceresi açıldı — son " + keep + " kayıt korunacak, eskiler silinecek.")
        var enMsg = keep === 1
            ? "Cleanup window opened — keeping active generation only."
            : ("Cleanup window opened — keeping last " + keep + " generations.")
        root._launchRunner(["clean", String(keep)], trMsg, enMsg)
    }

    function runGarbageCollect() {
        root._launchRunner(
            ["gc"],
            "Çöp toplama penceresi açıldı — hiçbir nesil silinmeden artık paketler temizlenecek.",
            "GC window opened — removing unused packages without deleting generations."
        )
    }

    function runStoreOptimise() {
        root._launchRunner(
            ["optimise"],
            "Store optimizasyon penceresi açıldı — eş dosyalar birleştirilip disk alanı kazanılacak.",
            "Store optimisation window opened — deduplicating /nix/store files."
        )
    }

    function applyGeneration(mode, genNum) {
        if (mode !== "test" && mode !== "switch") return
        var g = parseInt(genNum, 10) || 0
        if (g <= 0) return
        var trMsg = mode === "test"
            ? ("#" + g + " geçici test penceresi açıldı — yeniden başlatınca eski haline döner.")
            : ("#" + g + " geri dönüş penceresi açıldı — işlem bitince liste otomatik yenilenir.")
        var enMsg = mode === "test"
            ? ("Temporary test window opened for #" + g + " — reverts on reboot.")
            : ("Restore window opened for #" + g + " — timeline refreshes automatically.")
        root._launchRunner([mode, String(g)], trMsg, enMsg)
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
        id: actionMsgTimer
        interval: 7000
        onTriggered: root.actionStatus = ""
    }

    Process {
        id: doctorProc
        running: false
        command: ["enyxma", "doctor", "--json"]
        stdout: StdioCollector { id: doctorOut }
        onRunningChanged: {
            if (!running && root.doctorLoading) {
                root.doctorLoading = false
                if (!root.doctorLoaded) root.doctorMissing = true
            }
        }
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
        id: tmListProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.genLoading = false
                try {
                    var d = JSON.parse(String(this.text || "{}").trim())
                    if (!d || !d.ok) return
                    root.totalGenerations = typeof d.total === "number" ? d.total : 0
                    root.activeGen = typeof d.activeGen === "number" ? d.activeGen : 0
                    root.bootedGen = typeof d.bootedGen === "number" ? d.bootedGen : 0
                    root.activeKernel = String(d.activeKernel || "")
                    root.bootedKernel = String(d.bootedKernel || "")
                    root.rebootRecommended = d.rebootRecommended === true
                    root.hasNvd = d.hasNvd === true
                    if (d.helperPath) root._helperPath = String(d.helperPath)
                    if (d.store) {
                        root.storeUsed = String(d.store.used || "")
                        root.storeSize = String(d.store.size || "")
                        root.storeAvail = String(d.store.avail || "")
                        var pct = typeof d.store.percent === "number" ? d.store.percent : 0
                        root.storePercentNum = Math.max(0, Math.min(100, pct))
                        root.storePercent = root.storePercentNum + "%"
                    }
                    var list = Array.isArray(d.generations) ? d.generations : []
                    root.generations = list
                    root.genLoaded = true

                    if (list.length > 0) {
                        var hasSel = false
                        for (var i = 0; i < list.length; i++) {
                            if (list[i].generation === root.selectedGen) { hasSel = true; break }
                        }
                        if (!hasSel) {
                            root.selectedGen = root.activeGen > 0 ? root.activeGen : list[0].generation
                        }
                        root._runDiffForSelection()
                    }
                } catch (e) {
                    console.warn("MaintenanceState: timemachine list JSON hatası:", e)
                }
            }
        }
    }

    Process {
        id: tmDiffProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                root.diffLoading = false
                try {
                    var d = JSON.parse(String(this.text || "{}").trim())
                    if (!d || !d.ok) {
                        root.diffError = String((d && d.error) || I18n.t("Paket farkı hesaplanamadı", "Could not compute package diff"))
                        root.diffLoaded = true
                        return
                    }
                    root.diffError = ""
                    root.diffFrom = typeof d.from === "number" ? d.from : root.diffFrom
                    root.diffTo = typeof d.to === "number" ? d.to : root.diffTo
                    root.diffAdded = Array.isArray(d.added) ? d.added : []
                    root.diffRemoved = Array.isArray(d.removed) ? d.removed : []
                    root.diffUpgraded = Array.isArray(d.upgraded) ? d.upgraded : []
                    root.diffDowngraded = Array.isArray(d.downgraded) ? d.downgraded : []
                    root.diffChanged = Array.isArray(d.changed) ? d.changed : []
                    root.diffTotal = typeof d.totalChanges === "number" ? d.totalChanges : 0
                    if (d.summary) root.diffSummary = d.summary
                    root.diffLoaded = true
                } catch (e) {
                    root.diffError = I18n.t("Fark çıktısı çözümlenemedi", "Failed to parse diff output")
                    root.diffLoaded = true
                }
            }
        }
    }

    IpcHandler {
        target: "maintenance"

        function refresh(): void {
            root.refreshGenerations()
            SettingsState.refreshNixosInfo()
        }
    }
}
