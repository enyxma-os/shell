pragma Singleton
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import "."

/**
 * ScreenTimeState — Enyxma Time yerel ekran süresi ve aktivite analitiği servisi.
 *
 * - Yalnızca gerçek uygulama sınıfı olan aktif pencere sayılır.
 * - Wayland appId boşsa XWayland / lastIpcObject.class yedeğine düşer.
 * - /proc/uptime doğrudan okunur (sıfır harici süreç).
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

    // ── Panel Durumu ──────────────────────────────────────────────────
    property bool isOpen: false
    property string viewMode: "today"   // "today" | "year" | "settings"
    property int weekOffset: 0          // 0 = bu hafta, -1 = geçen hafta ...

    // ── Veri Durumu ───────────────────────────────────────────────────
    property var days: ({})
    property string today: ""
    property string selectedDayKey: ""
    property int dailyGoalHours: 0      // 0 = kapalı, 4 / 6 / 8 saat
    property int uptimeSeconds: 0
    property bool dirty: false
    property bool _migratedLegacy: false

    function open() {
        ScreenState.closeOverlays()
        const key = root.dateKey(new Date())
        root.today = key
        root.selectedDayKey = key
        root.weekOffset = 0
        root.viewMode = "today"
        root.isOpen = true
    }

    function close() {
        root.isOpen = false
    }

    function toggle() {
        if (root.isOpen) root.close()
        else root.open()
    }

    function prevWeek() { root.weekOffset = Math.max(-51, root.weekOffset - 1) }
    function nextWeek() { root.weekOffset = Math.min(0, root.weekOffset + 1) }

    // ── Türetilmiş Bugün / Seçili Gün Verileri ────────────────────────
    readonly property string activeKey: root.selectedDayKey || root.today
    readonly property var todayEntry: root.days[root.today] || null
    readonly property int activeToday: root.todayEntry ? (root.todayEntry.total || 0) : 0

    readonly property var selectedEntry: root.days[root.activeKey] || null
    readonly property int selectedTotal: root.selectedEntry ? (root.selectedEntry.total || 0) : 0
    readonly property bool isViewingToday: root.activeKey === root.today || root.selectedDayKey === ""

    readonly property int dailyGoalSeconds: root.dailyGoalHours * 3600
    readonly property real goalProgress: root.dailyGoalSeconds > 0
        ? Math.min(1.0, root.activeToday / root.dailyGoalSeconds)
        : 0.0
    readonly property bool goalReached: root.dailyGoalSeconds > 0 && root.activeToday >= root.dailyGoalSeconds

    readonly property string selectedShortDate: {
        var _l = I18n.lang
        if (!root.activeKey) return ""
        const parts = root.activeKey.split("-")
        if (parts.length !== 3) return root.activeKey
        const months = I18n.isEn
            ? ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
            : ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
        const mi = Math.max(0, Math.min(11, parseInt(parts[1], 10) - 1))
        return parseInt(parts[2], 10) + " " + months[mi]
    }

    readonly property string selectedDateLabel: {
        var _l = I18n.lang
        if (root.isViewingToday) return I18n.t("Bugün · ", "Today · ") + root.selectedShortDate
        return root.selectedShortDate + " " + (root.activeKey.split("-")[0] || "")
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
        return arr.slice(0, 6).map(function(item) {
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
    readonly property var topApps: root.selectedApps
    readonly property int topSeconds: root.selectedTopSeconds

    // ── Düne Göre Fark (Seçili Güne Göre Bir Önceki Gün) ──────────────
    readonly property int vsPreviousDay: {
        if (!root.activeKey) return 0
        const parts = root.activeKey.split("-")
        if (parts.length !== 3) return 0
        const d = new Date(parseInt(parts[0], 10), parseInt(parts[1], 10) - 1, parseInt(parts[2], 10) - 1)
        const prevEntry = root.days[root.dateKey(d)]
        const prevSec = prevEntry ? (prevEntry.total || 0) : 0
        return root.selectedTotal - prevSec
    }

    // ── Sayfalanabilir Haftalık Seri (Pzt..Paz) ───────────────────────
    readonly property var weekly: {
        var _l = I18n.lang
        const out = []
        const now = new Date()
        const mondayDelta = (now.getDay() + 6) % 7 // Pzt = 0 .. Paz = 6
        const monday = new Date(now.getFullYear(), now.getMonth(), now.getDate() - mondayDelta + (root.weekOffset * 7))
        const dow = I18n.isEn ? ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"] : ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
        const todayStr = root.dateKey(now)
        for (let i = 0; i < 7; i++) {
            const d = new Date(monday.getFullYear(), monday.getMonth(), monday.getDate() + i)
            const key = root.dateKey(d)
            const entry = root.days[key]
            out.push({
                key: key,
                label: dow[i],
                dayNum: ("0" + d.getDate()).slice(-2),
                total: entry ? (entry.total || 0) : 0,
                isToday: key === todayStr,
                isSelected: key === root.activeKey
            })
        }
        return out
    }

    readonly property string weekRangeLabel: {
        var _l = I18n.lang
        if (root.weekly.length < 7) return ""
        const months = I18n.isEn
            ? ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
            : ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
        const a = root.weekly[0].key.split("-")
        const b = root.weekly[6].key.split("-")
        const am = months[Math.max(0, Math.min(11, parseInt(a[1], 10) - 1))]
        const bm = months[Math.max(0, Math.min(11, parseInt(b[1], 10) - 1))]
        const startLbl = parseInt(a[2], 10) + (am === bm ? "" : (" " + am))
        return startLbl + " – " + parseInt(b[2], 10) + " " + bm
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

    readonly property var busiestWeekDay: {
        let best = null
        for (let i = 0; i < root.weekly.length; i++) {
            if (root.weekly[i].total > 0 && (!best || root.weekly[i].total > best.total)) {
                best = root.weekly[i]
            }
        }
        return best
    }

    // ── Yıllık ve Aylık Özetler ───────────────────────────────────────
    readonly property int currentYear: (new Date()).getFullYear()

    readonly property var monthlyTotals: {
        var _l = I18n.lang
        const yrPrefix = root.currentYear + "-"
        const sums = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
        for (const k in root.days) {
            if (k.indexOf(yrPrefix) !== 0) continue
            const m = parseInt(k.substring(5, 7), 10) - 1
            if (m >= 0 && m < 12) sums[m] += (root.days[k].total || 0)
        }
        const names = I18n.isEn
            ? ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
            : ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
        let maxVal = 1
        for (let i = 0; i < 12; i++) maxVal = Math.max(maxVal, sums[i])
        const curM = (new Date()).getMonth()
        const out = []
        for (let i = 0; i < 12; i++) {
            if (sums[i] > 0 || i === curM) {
                out.push({ month: i, label: names[i], total: sums[i], ratio: sums[i] / maxVal, isCurrent: i === curM })
            }
        }
        return out
    }

    readonly property int yearlyTotal: {
        const yrPrefix = root.currentYear + "-"
        let sum = 0
        for (const k in root.days) {
            if (k.indexOf(yrPrefix) === 0) sum += (root.days[k].total || 0)
        }
        return sum
    }

    readonly property int activeDayCount: {
        const yrPrefix = root.currentYear + "-"
        let c = 0
        for (const k in root.days) {
            if (k.indexOf(yrPrefix) === 0 && (root.days[k].total || 0) > 0) c++
        }
        return c
    }

    readonly property int dailyAverage: root.activeDayCount > 0 ? Math.round(root.yearlyTotal / root.activeDayCount) : 0

    readonly property int longestStreak: {
        const keys = []
        for (const k in root.days) {
            if ((root.days[k].total || 0) > 0) keys.push(k)
        }
        if (keys.length === 0) return 0
        keys.sort()
        let best = 1
        let cur = 1
        for (let i = 1; i < keys.length; i++) {
            const p = keys[i - 1].split("-")
            const c = keys[i].split("-")
            const prevD = new Date(parseInt(p[0], 10), parseInt(p[1], 10) - 1, parseInt(p[2], 10))
            const curD = new Date(parseInt(c[0], 10), parseInt(c[1], 10) - 1, parseInt(c[2], 10))
            const diffDays = Math.round((curD - prevD) / 86400000)
            if (diffDays === 1) {
                cur++
                if (cur > best) best = cur
            } else if (diffDays > 1) {
                cur = 1
            }
        }
        return best
    }

    // ── Yardımcı Fonksiyonlar ─────────────────────────────────────────
    function selectDay(key) {
        if (!key) return
        root.selectedDayKey = key
    }

    function setDailyGoal(hours) {
        const h = parseInt(hours, 10)
        if (isNaN(h) || h < 0 || h > 24) return
        root.dailyGoalHours = h
        root.dirty = true
        root.persist()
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

    function fmtCompact(sec) {
        sec = Math.max(0, Math.floor(sec))
        const h = Math.floor(sec / 3600)
        const m = Math.floor((sec % 3600) / 60)
        if (h > 0) return h + (I18n.isEn ? "h" : "s") + (m > 0 ? (" " + m + (I18n.isEn ? "m" : "d")) : "")
        if (m > 0) return m + (I18n.isEn ? "m" : "d")
        return sec + (I18n.isEn ? "s" : "sn")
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
        root.weekOffset = 0
        root.dirty = true
        root.persist()
    }

    function persist() {
        if (!root.dirty) return
        try {
            dataFile.setText(JSON.stringify({ days: root.days, dailyGoalHours: root.dailyGoalHours }, null, 2))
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
            if (j && typeof j.dailyGoalHours === "number" && j.dailyGoalHours >= 0 && j.dailyGoalHours <= 24) {
                root.dailyGoalHours = Math.floor(j.dailyGoalHours)
            }
        } catch (e) {}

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

    // ── IPC Arayüzü ───────────────────────────────────────────────────
    IpcHandler {
        target: "screentime"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
        function resetToday(): void { root.resetSelectedDay() }
    }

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
