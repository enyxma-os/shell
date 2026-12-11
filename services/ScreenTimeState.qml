pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import "."

/**
 * ScreenTimeState — yerel ekran süresi ve sistem çalışma süresi servisi.
 *
 * - Yalnızca gerçek uygulama sınıfı olan aktif pencere sayılır.
 * - Wayland appId boşsa XWayland / lastIpcObject.class yedeğine düşer.
 * - /proc/uptime doğrudan okunur (harici süreç yok).
 * - Kalıcı veri: ${XDG_STATE_HOME:-~/.local/state}/enyxma/screentime.json
 */
Singleton {
    id: root

    readonly property int sampleSec: 10
    readonly property string stateDir: {
        const xdg = Quickshell.env("XDG_STATE_HOME")
        if (xdg && xdg.length > 0) return xdg + "/enyxma"
        return (Quickshell.env("HOME") || "") + "/.local/state/enyxma"
    }
    readonly property string statePath: root.stateDir + "/screentime.json"

    property var days: ({})
    property string today: ""
    property string selectedDayKey: ""
    property int uptimeSeconds: 0
    property bool dirty: false
    property bool _migratedLegacy: false

    readonly property string activeKey: root.selectedDayKey || root.today
    readonly property var todayEntry: root.days[root.today] || null
    readonly property int activeToday: root.todayEntry ? (root.todayEntry.total || 0) : 0

    readonly property var selectedEntry: root.days[root.activeKey] || null
    readonly property int selectedTotal: root.selectedEntry ? (root.selectedEntry.total || 0) : 0
    readonly property bool isViewingToday: root.activeKey === root.today || root.selectedDayKey === ""

    readonly property string selectedDateLabel: {
        var _l = I18n.lang
        if (root.isViewingToday) return I18n.t("Bugün", "Today")
        return root.activeKey
    }

    readonly property var selectedApps: {
        const e = root.selectedEntry
        if (!e || !e.apps) return []
        const arr = []
        for (const cls in e.apps) {
            if (e.apps[cls] > 0) arr.push({ cls: cls, seconds: e.apps[cls] })
        }
        arr.sort((a, b) => b.seconds - a.seconds)
        const total = Math.max(1, root.selectedTotal)
        return arr.slice(0, 8).map(function(item) {
            const resolved = root.lookupApp(item.cls)
            return {
                cls: item.cls,
                seconds: item.seconds,
                pct: Math.round((item.seconds / total) * 100),
                name: resolved.name,
                icon: resolved.icon
            }
        })
    }

    readonly property int selectedTopSeconds: root.selectedApps.length > 0 ? Math.max(1, root.selectedApps[0].seconds) : 1

    // Geriye dönük uyumluluk
    readonly property var topApps: root.selectedApps
    readonly property int topSeconds: root.selectedTopSeconds

    readonly property var weekly: {
        var _l = I18n.lang
        const out = []
        const now = new Date()
        const dow = I18n.isEn ? ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"] : ["Paz", "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt"]
        for (let i = 6; i >= 0; i--) {
            const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() - i)
            const key = root.dateKey(d)
            const entry = root.days[key]
            out.push({
                key: key,
                label: dow[d.getDay()],
                dayNum: ("0" + d.getDate()).slice(-2),
                total: entry ? (entry.total || 0) : 0,
                isToday: i === 0,
                isSelected: key === root.activeKey
            })
        }
        return out
    }

    readonly property int weeklyMax: {
        let m = 1
        for (let i = 0; i < root.weekly.length; i++) m = Math.max(m, root.weekly[i].total)
        return m
    }

    readonly property int weeklyTotal: {
        let sum = 0
        for (let i = 0; i < root.weekly.length; i++) sum += root.weekly[i].total
        return sum
    }

    function selectDay(key) {
        if (!key) return
        root.selectedDayKey = key
    }

    function dateKey(d) {
        const m = ("0" + (d.getMonth() + 1)).slice(-2)
        const day = ("0" + d.getDate()).slice(-2)
        return d.getFullYear() + "-" + m + "-" + day
    }

    function fmtDuration(sec) {
        sec = Math.max(0, Math.floor(sec))
        const h = Math.floor(sec / 3600)
        const m = Math.floor((sec % 3600) / 60)
        if (I18n.isEn) {
            if (h > 0) return h + "h " + m + "m"
            if (m > 0) return m + "m"
            return sec + "s"
        }
        if (h > 0) return h + "s " + m + "d"
        if (m > 0) return m + "d"
        return sec + "sn"
    }

    function lookupApp(cls) {
        if (!cls) return { name: I18n.t("Masaüstü", "Desktop"), icon: "" }
        const apps = DesktopEntries.applications?.values ?? []
        const lowerCls = cls.toLowerCase()
        const cleanCls = lowerCls.replace(/^\./, "").replace(/-wrapped$/, "")
        for (let i = 0; i < apps.length; i++) {
            const a = apps[i]
            if (!a) continue
            const aid = (a.id || "").toLowerCase()
            const aname = (a.name || "").toLowerCase()
            if (aid.indexOf(cleanCls) >= 0 || cleanCls.indexOf(aid) >= 0 || aname === cleanCls) {
                return {
                    name: a.name || cls,
                    icon: a.icon ? (Quickshell.iconPath(a.icon) || "") : ""
                }
            }
        }
        let pretty = cleanCls.split(".").pop()
        pretty = pretty.charAt(0).toUpperCase() + pretty.slice(1)
        return { name: pretty, icon: Quickshell.iconPath(cleanCls) || "" }
    }

    function isRealApp(c) {
        return !!c && !/^(enyxma|quickshell|org\.quickshell)/i.test(c)
    }

    function activeWindowClass() {
        const activeTop = Hyprland.activeToplevel
        if (!activeTop) return ""
        if (activeTop.wayland && activeTop.wayland.appId && activeTop.wayland.appId.length > 0) {
            return activeTop.wayland.appId
        }
        if (activeTop.lastIpcObject) {
            if (activeTop.lastIpcObject.class && activeTop.lastIpcObject.class.length > 0) {
                return activeTop.lastIpcObject.class
            }
            if (activeTop.lastIpcObject.initialClass && activeTop.lastIpcObject.initialClass.length > 0) {
                return activeTop.lastIpcObject.initialClass
            }
        }
        return ""
    }

    function accrue(cls) {
        if (!root.isRealApp(cls)) return
        const key = root.dateKey(new Date())
        const prev = root.days[key] || { total: 0, apps: ({}) }
        const nextEntry = {
            total: (prev.total || 0) + root.sampleSec,
            apps: Object.assign({}, prev.apps)
        }
        nextEntry.apps[cls] = (nextEntry.apps[cls] || 0) + root.sampleSec

        const nextDays = Object.assign({}, root.days)
        nextDays[key] = nextEntry
        root.days = nextDays
        if (root.selectedDayKey === root.today || root.selectedDayKey === "") {
            root.selectedDayKey = key
        }
        root.today = key
        root.dirty = true
    }

    function resetSelectedDay() {
        const key = root.activeKey
        if (!key) return
        const nextDays = Object.assign({}, root.days)
        nextDays[key] = { total: 0, apps: ({}) }
        root.days = nextDays
        root.dirty = true
        root.persist()
    }

    function clearAll() {
        const key = root.dateKey(new Date())
        const fresh = ({})
        fresh[key] = { total: 0, apps: ({}) }
        root.days = fresh
        root.today = key
        root.selectedDayKey = key
        root.dirty = true
        root.persist()
    }

    function persist() {
        if (!root.dirty) return
        try {
            dataFile.setText(JSON.stringify({ days: root.days }, null, 2))
            root.dirty = false
        } catch (e) {
            console.warn("ScreenTimeState: Kaydedilemedi:", e)
        }
    }

    function load(text) {
        root.days = ({})
        try {
            const j = JSON.parse(text || "{}")
            if (j && j.days && typeof j.days === "object") root.days = j.days
        } catch (e) {
            console.warn("ScreenTimeState: Veri okunamadı, boş geçmişle başlanıyor:", e)
        }

        const key = root.dateKey(new Date())
        root.today = key
        if (!root.selectedDayKey) root.selectedDayKey = key
        if (!root.days[key]) {
            const nextDays = Object.assign({}, root.days)
            nextDays[key] = { total: 0, apps: ({}) }
            root.days = nextDays
        }
    }

    function parseUptime(text) {
        const first = (text || "").trim().split(/\s+/)[0]
        const val = parseFloat(first)
        if (!isNaN(val) && val >= 0) root.uptimeSeconds = Math.floor(val)
    }

    // ── /proc/uptime okuyucu (sifir harici surec) ────────────────────
    FileView {
        id: uptimeFile
        path: "/proc/uptime"
        printErrors: false
        onLoaded: root.parseUptime(uptimeFile.text())
    }

    Timer {
        interval: root.sampleSec * 1000
        running: true
        repeat: true
        onTriggered: {
            const cls = root.activeWindowClass()
            if (cls) root.accrue(cls)
        }
    }

    Timer {
        interval: 20000
        running: true
        repeat: true
        onTriggered: {
            root.persist()
            uptimeFile.reload()
        }
    }

    FileView {
        id: dataFile
        path: root.statePath
        printErrors: false
        onLoaded: root.load(dataFile.text())
        onLoadFailed: {
            if (!root._migratedLegacy) {
                root._migratedLegacy = true
                legacyFile.reload()
            } else {
                root.load("{}")
            }
        }
    }

    // Eski by-shell/<hash>/screentime.json dosyasindan tek seferlik gecis
    FileView {
        id: legacyFile
        path: Quickshell.statePath("screentime.json")
        printErrors: false
        blockLoading: false
        onLoaded: {
            if (root._migratedLegacy) {
                root.load(legacyFile.text())
                root.dirty = true
                root.persist()
            }
        }
        onLoadFailed: {
            if (root._migratedLegacy) root.load("{}")
        }
    }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", root.stateDir])
        uptimeFile.reload()
    }
    Component.onDestruction: root.persist()
}
