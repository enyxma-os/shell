pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * SceneState — Enyxma Sahne Modlari orkestratoru.
 *
 * Tek tikla veya kisayolla tum masaustu davranisini degistirir ve
 * Calisma (varsayilan) sahnesine donerken yalnizca sahnenin degistirdigi
 * katmanlari birebir eski haline geri yukler:
 *   - work   : Varsayilan masaustu (snapshot geri yukleme)
 *   - gaming : Hyprland dusuk gecikme + VRR=2 + performance + DND + Uyanik Tut
 *   - focus  : DND + Pomodoro sayaci + hafif pasif pencere karartmasi
 *   - cinema : DND + Uyanik Tut + belirgin sinema karartmasi
 */
Singleton {
    id: root

    property string activeScene: "work" // work | gaming | focus | cinema
    property var _snapshot: null

    readonly property bool isDefault: activeScene === "work"

    readonly property var scenes: {
        var _l = I18n.lang
        return [
            {
                id: "work",
                icon: "󰌢",
                label: I18n.t("Çalışma", "Work"),
                shortLabel: I18n.t("ÇALIŞMA", "WORK"),
                desc: I18n.t("Varsayılan masaüstü ayarları", "Default desktop settings")
            },
            {
                id: "gaming",
                icon: "󰊗",
                label: I18n.t("Oyun", "Gaming"),
                shortLabel: I18n.t("OYUN", "GAME"),
                desc: I18n.t("Düşük gecikme, VRR, performans, sessiz", "Low latency, VRR, performance, DND")
            },
            {
                id: "focus",
                icon: "󰔟",
                label: I18n.t("Odak", "Focus"),
                shortLabel: I18n.t("ODAK", "FOCUS"),
                desc: I18n.t("Pomodoro sayacı, sessiz, odak karartması", "Pomodoro timer, DND, subtle focus dim")
            },
            {
                id: "cinema",
                icon: "󰿎",
                label: I18n.t("Sinema", "Cinema"),
                shortLabel: I18n.t("SİNEMA", "CINEMA"),
                desc: I18n.t("Uyanık tut, sessiz, sinema karartması", "Keep awake, DND, cinema backdrop dim")
            }
        ]
    }

    readonly property var currentSceneObj: {
        for (var i = 0; i < scenes.length; i++) {
            if (scenes[i].id === activeScene) return scenes[i]
        }
        return scenes[0]
    }

    readonly property string badgeIcon: currentSceneObj ? currentSceneObj.icon : "󰌢"
    readonly property string badgeText: currentSceneObj ? currentSceneObj.shortLabel : ""

    function normalizeScene(id) {
        var s = String(id || "").trim().toLowerCase()
        if (s === "gaming" || s === "game") return "gaming"
        if (s === "focus" || s === "odak") return "focus"
        if (s === "cinema" || s === "sinema" || s === "movie") return "cinema"
        return "work"
    }

    Process {
        id: hyprSceneProc
        running: false
        property string fallbackBatch: ""
        stdout: StdioCollector { id: hyprSceneOut }
        onExited: (code) => {
            if (code === 0 && (hyprSceneOut.text || "").trim() === "ok") return
            if (fallbackBatch !== "") {
                Quickshell.execDetached(["hyprctl", "--batch", fallbackBatch])
            }
        }
    }

    function _applyHyprScene(sceneId) {
        var allowTear = false
        var vrrVal = SettingsState.hyprVrr
        var animOn = SettingsState.hyprAnimations
        var blurOn = SettingsState.hyprBlur
        var shadowOn = SettingsState.hyprShadow
        var dimOn = false
        var dimStr = 0.0
        var gmActive = false

        if (sceneId === "gaming") {
            allowTear = true
            vrrVal = 2
            animOn = false
            blurOn = false
            shadowOn = false
            dimOn = false
            dimStr = 0.0
            gmActive = true
        } else if (sceneId === "focus") {
            dimOn = true
            dimStr = 0.18
            gmActive = true
        } else if (sceneId === "cinema") {
            dimOn = true
            dimStr = 0.35
            gmActive = true
        }

        var luaExpr = "if GamingMode then GamingMode.active = " + (gmActive ? "true" : "false") + " end; "
            + "hl.config({ general = { allow_tearing = " + (allowTear ? "true" : "false")
            + " }, misc = { vrr = " + vrrVal
            + " }, animations = { enabled = " + (animOn ? "true" : "false")
            + " }, decoration = { blur = { enabled = " + (blurOn ? "true" : "false")
            + " }, shadow = { enabled = " + (shadowOn ? "true" : "false")
            + " }, dim_inactive = " + (dimOn ? "true" : "false")
            + ", dim_strength = " + dimStr.toFixed(2)
            + " } })"

        var cmds = [
            "keyword general:allow_tearing " + (allowTear ? "1" : "0"),
            "keyword misc:vrr " + vrrVal,
            "keyword animations:enabled " + (animOn ? "1" : "0"),
            "keyword decoration:blur:enabled " + (blurOn ? "1" : "0"),
            "keyword decoration:shadow:enabled " + (shadowOn ? "1" : "0"),
            "keyword decoration:dim_inactive " + (dimOn ? "1" : "0"),
            "keyword decoration:dim_strength " + dimStr.toFixed(2)
        ]

        hyprSceneProc.fallbackBatch = cmds.join(" ; ")
        hyprSceneProc.command = ["hyprctl", "eval", luaExpr]
        hyprSceneProc.running = false
        hyprSceneProc.running = true
    }

    function setScene(id) {
        var next = normalizeScene(id)
        if (next === root.activeScene) return

        var prev = root.activeScene

        // Calisma modundan ayrilirken gercek kullanici ayarlarini yedekle
        if (prev === "work" && next !== "work") {
            root._snapshot = {
                powerProfile: SystemState.powerProfile || "balanced",
                dnd: NotificationState.dnd,
                keepAwake: SettingsState.keepAwake,
                focusRunning: FocusState.running
            }
        }

        root.activeScene = next
        root._applyHyprScene(next)

        var snap = root._snapshot

        if (next === "gaming") {
            if (SystemState.powerProfileAvailable) SystemState.setPowerProfile("performance")
            NotificationState.dnd = true
            NotificationState.activePopup = null
            SettingsState.setKeepAwake(true)
            if (prev === "focus" && snap && !snap.focusRunning && FocusState.running) {
                FocusState.running = false
            }
        } else if (next === "focus") {
            if (SystemState.powerProfileAvailable && snap && snap.powerProfile) {
                SystemState.setPowerProfile(snap.powerProfile)
            }
            NotificationState.dnd = true
            NotificationState.activePopup = null
            if (snap) SettingsState.setKeepAwake(!!snap.keepAwake)
            if (!FocusState.running) {
                if (FocusState.remainingSeconds <= 0) FocusState.reset()
                FocusState.running = true
            }
        } else if (next === "cinema") {
            if (SystemState.powerProfileAvailable && snap && snap.powerProfile) {
                SystemState.setPowerProfile(snap.powerProfile)
            }
            NotificationState.dnd = true
            NotificationState.activePopup = null
            SettingsState.setKeepAwake(true)
            if (prev === "focus" && snap && !snap.focusRunning && FocusState.running) {
                FocusState.running = false
            }
        } else {
            // work: snapshot'tan birebir geri yukle
            if (snap) {
                if (SystemState.powerProfileAvailable && snap.powerProfile) {
                    SystemState.setPowerProfile(snap.powerProfile)
                }
                NotificationState.dnd = !!snap.dnd
                SettingsState.setKeepAwake(!!snap.keepAwake)
                if (!snap.focusRunning && FocusState.running) {
                    FocusState.running = false
                }
                root._snapshot = null
            } else {
                NotificationState.dnd = false
                SettingsState.setKeepAwake(false)
            }
            if (!NotificationState.dnd) {
                Quickshell.execDetached([
                    "notify-send", "-a", "Enyxma", "-t", "2200",
                    I18n.t("Çalışma Modu", "Work Mode"),
                    I18n.t("Varsayılan masaüstü ayarları geri yüklendi", "Default desktop settings restored")
                ])
            }
        }
    }

    function toggleScene(id) {
        var target = normalizeScene(id)
        if (root.activeScene === target) setScene("work")
        else setScene(target)
    }

    function cycleScene() {
        var order = ["work", "gaming", "focus", "cinema"]
        var idx = order.indexOf(root.activeScene)
        var next = order[(idx + 1) % order.length]
        setScene(next)
    }

    IpcHandler {
        target: "scene"

        function set(id: string): void { root.setScene(id) }
        function toggle(id: string): void { root.toggleScene(id) }
        function cycle(): void { root.cycleScene() }
        function reset(): void { root.setScene("work") }
        function status(): string { return root.activeScene }
    }
}
