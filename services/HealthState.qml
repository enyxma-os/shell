pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * HealthState — Sessiz donanım ve servis sağlık gözetimi.
 *
 * - Her 5 dakikada bir kök yetkisiz `enyxma-health` çalıştırır.
 * - Her şey yolundayken (%100 sağlıklı) hiçbir bildirim veya görsel gürültü üretmez.
 * - Yalnızca gerçek arıza (başarısız systemd servisi, SMART kritik uyarı,
 *   disk doluluk eşiği veya yüksek sıcaklık) oluştuğunda yeni uyarıyı tek sefer
 *   bildirir ve Enyxma Island / Ayarlar Sağlık sekmesine taşır.
 */
Singleton {
    id: root

    property bool loading: false
    property bool loaded: false
    property string status: "ok" // ok | warning | critical
    property int alertCount: 0
    property int criticalCount: 0
    property int warningCount: 0
    property var alerts: []
    property var telemetry: ({
        nvmeSupported: false,
        nvmeSmartOk: true,
        nvmeModel: "",
        nvmeTempC: 0,
        nvmePowerOnHours: 0,
        nvmeCriticalWarning: "",
        cpuTempC: 0,
        gpuTempC: 0,
        disks: [],
        failedSystem: [],
        failedUser: []
    })
    property string lastChecked: ""
    property var _seenAlerts: ({})

    readonly property bool hasAlerts: alertCount > 0
    readonly property bool hasCritical: criticalCount > 0
    readonly property string badgeText: {
        var _l = I18n.lang
        if (criticalCount > 0) return criticalCount + " " + I18n.t("KRİTİK", "CRIT")
        if (warningCount > 0) return warningCount + " " + I18n.t("UYARI", "WARN")
        return ""
    }

    function refresh() {
        if (root.loading) return
        root.loading = true
        healthProc.running = false
        healthProc.running = true
    }

    function _formatClock() {
        var d = new Date()
        var hh = d.getHours() < 10 ? ("0" + d.getHours()) : String(d.getHours())
        var mm = d.getMinutes() < 10 ? ("0" + d.getMinutes()) : String(d.getMinutes())
        return hh + ":" + mm
    }

    function _notifyNewAlerts(nextAlerts) {
        var nextSeen = {}
        for (var i = 0; i < nextAlerts.length; i++) {
            var a = nextAlerts[i]
            var key = String(a.id || "")
            if (!key) continue
            nextSeen[key] = true
            if (!root._seenAlerts[key]) {
                var title = I18n.isEn ? String(a.titleEn || a.titleTr || "") : String(a.titleTr || a.titleEn || "")
                var detail = I18n.isEn ? String(a.detailEn || a.detailTr || "") : String(a.detailTr || a.detailEn || "")
                var urg = a.severity === "critical" ? "critical" : "normal"
                Quickshell.execDetached([
                    "notify-send", "-a", "Enyxma Sağlık", "-u", urg, "-t", "7000",
                    title, detail
                ])
            }
        }
        root._seenAlerts = nextSeen
    }

    Process {
        id: healthProc
        running: false
        command: ["enyxma-health"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.loading = false
                try {
                    var d = JSON.parse(String(this.text || "").trim())
                    if (!d || !d.ok) return
                    root.loaded = true
                    root.status = String(d.status || "ok")
                    root.alertCount = Number(d.alertCount || 0)
                    root.criticalCount = Number(d.criticalCount || 0)
                    root.warningCount = Number(d.warningCount || 0)
                    root.alerts = Array.isArray(d.alerts) ? d.alerts : []
                    if (d.telemetry && typeof d.telemetry === "object") {
                        root.telemetry = d.telemetry
                    }
                    root.lastChecked = root._formatClock()
                    root._notifyNewAlerts(root.alerts)
                } catch (e) {
                    console.warn("HealthState: JSON okunamadi:", e)
                }
            }
        }
        onExited: root.loading = false
    }

    // Kabuk acildiktan 8 sn sonra ilk sessiz tarama
    Timer {
        interval: 8000
        running: true
        repeat: false
        onTriggered: root.refresh()
    }

    // Ardindan 5 dakikada bir dusuk maliyetli tarama
    Timer {
        interval: 300000
        running: true
        repeat: true
        onTriggered: root.refresh()
    }

    IpcHandler {
        target: "health"

        function refresh(): void { root.refresh() }
        function status(): string { return root.status + ":" + root.alertCount }
    }
}
