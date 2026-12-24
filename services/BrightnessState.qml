pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

/**
 * BrightnessState — Otomatik arka ışık (brightnessctl) ve harici monitör (DDC/CI) köprüsü.
 *
 * Algılama sırası:
 *   1. `brightnessctl -c backlight -m` — yalnızca gerçek ekran arka ışığı (LED/numlock hariç).
 *   2. Arka ışık yoksa `ENYXMA_DDC_BUS` ortam değişkeni veya otomatik `ddcutil detect --brief`
 *      ile harici monitörlerin I2C veriyollarını bulur ve VCP 10 (Brightness) okur/yazar.
 *   3. Tüm okumalar `StdioCollector.onStreamFinished` kullanır (`SplitParser` + `onExited` yarışı yok).
 *   4. Tüm süreçler doğrudan argüman dizisiyle (`execve`) çalışır; kabuk (`sh -c`) kullanılmaz.
 */
Singleton {
    id: root

    // Parlaklık Seviyesi (DDC/CI: 0.00 - 1.00, backlight: 0.05 - 1.00)
    property real level: 0.85
    property bool hasDevice: false
    property bool syncing: true
    property string backend: "none" // none | brightnessctl | ddcutil
    property string deviceName: ""
    property string ddcBus: ""
    property var ddcBuses: []
    property int ddcMax: 100

    readonly property string _envDdcBus: Quickshell.env("ENYXMA_DDC_BUS") || ""
    property bool _triedEnvBus: false
    property int _pendingRaw: 85
    property bool _ddcDirty: false
    property int _writeQueueIdx: 0

    function _finishSync() {
        root.syncing = false
    }

    function _startDdcRead(bus) {
        root.ddcBus = String(bus)
        ddcReadProc.exec([
            "ddcutil", "-b", root.ddcBus, "getvcp", "10", "--brief", "--sleep-multiplier", "0.2"
        ])
    }

    function refresh() {
        if (readProc.running || ddcDetectProc.running || ddcReadProc.running) return
        root.syncing = true
        root.hasDevice = false
        root.backend = "none"
        root.deviceName = ""
        root.ddcBus = ""
        root.ddcBuses = []
        root._triedEnvBus = false
        readProc.exec(["brightnessctl", "-c", "backlight", "-m"])
    }

    Component.onCompleted: root.refresh()

    // 1) Dizüstü / dahili ekran arka ışığı (yalnızca backlight sınıfı; klavye LED'leri dışlanır)
    Process {
        id: readProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = String(this.text || "").trim().split("\n")
                for (let i = 0; i < lines.length; i++) {
                    // device,class,current,percent%,max
                    const f = lines[i].trim().split(",")
                    if (f.length < 5 || f[1] !== "backlight") continue
                    const cur = parseInt(f[2], 10)
                    const pct = parseInt(f[3], 10)
                    const max = parseInt(f[4], 10)
                    let ratio = NaN
                    if (!isNaN(cur) && !isNaN(max) && max > 0) {
                        ratio = cur / max
                    } else if (!isNaN(pct)) {
                        ratio = pct / 100.0
                    }
                    if (!isNaN(ratio)) {
                        root.hasDevice = true
                        root.backend = "brightnessctl"
                        root.deviceName = f[0]
                        root.level = Math.max(0.05, Math.min(1.0, ratio))
                        root._finishSync()
                        return
                    }
                }

                // Backlight bulunamadı → DDC/CI yoluna geç
                if (root._envDdcBus.length > 0 && /^\d+$/.test(root._envDdcBus)) {
                    root._triedEnvBus = true
                    root.ddcBuses = [root._envDdcBus]
                    root._startDdcRead(root._envDdcBus)
                } else {
                    ddcDetectProc.exec([
                        "ddcutil", "detect", "--brief", "--sleep-multiplier", "0.2"
                    ])
                }
            }
        }
    }

    // 2) Harici monitör I2C veriyolu otomatik tespiti
    Process {
        id: ddcDetectProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = String(this.text || "").split("\n")
                const buses = []
                let model = ""
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim()
                    const busMatch = line.match(/I2C bus:\s*\/dev\/i2c-(\d+)/)
                    if (busMatch && busMatch[1]) {
                        if (buses.indexOf(busMatch[1]) === -1) buses.push(busMatch[1])
                        continue
                    }
                    if (model.length === 0) {
                        const monMatch = line.match(/^Monitor:\s*([^:]*):([^:]*)/)
                        if (monMatch) {
                            const cand = (monMatch[2] || monMatch[1] || "").trim()
                            if (cand.length > 0) model = cand
                        }
                    }
                }
                if (buses.length > 0) {
                    root.ddcBuses = buses
                    root.deviceName = model
                    root._startDdcRead(buses[0])
                } else {
                    root.hasDevice = false
                    root.backend = "none"
                    root._finishSync()
                }
            }
        }
    }

    // 3) Harici monitör başlangıç parlaklık okuma (VCP 10)
    Process {
        id: ddcReadProc
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                const lines = String(this.text || "").trim().split("\n")
                for (let i = 0; i < lines.length; i++) {
                    // VCP 10 C <current> <max>
                    const parts = lines[i].trim().split(/\s+/)
                    if (parts.length >= 5 && parts[0] === "VCP" && parts[1] === "10") {
                        const cur = parseInt(parts[3], 10)
                        const max = parseInt(parts[4], 10)
                        if (!isNaN(cur) && !isNaN(max) && max > 0) {
                            root.ddcMax = max
                            root.hasDevice = true
                            root.backend = "ddcutil"
                            root.level = Math.max(0.0, Math.min(1.0, cur / max))
                            root._pendingRaw = cur
                            root._finishSync()
                            return
                        }
                    }
                }
                // Ortam değişkenindeki ENYXMA_DDC_BUS bayatsa otomatik tespit ile iyileş
                if (root._triedEnvBus) {
                    root._triedEnvBus = false
                    root.ddcBus = ""
                    root.ddcBuses = []
                    ddcDetectProc.exec([
                        "ddcutil", "detect", "--brief", "--sleep-multiplier", "0.2"
                    ])
                    return
                }
                // Okuma başarısız olsa bile tespit edilen I2C veriyoluyla yazmaya izin ver
                if (root.ddcBus.length > 0) {
                    root.hasDevice = true
                    root.backend = "ddcutil"
                } else {
                    root.hasDevice = false
                    root.backend = "none"
                }
                root._finishSync()
            }
        }
    }

    Process {
        id: setProc
        running: false
    }

    Process {
        id: ddcSetProc
        running: false
        onExited: () => {
            if (root._writeQueueIdx + 1 < root.ddcBuses.length) {
                root._writeQueueIdx += 1
                root._dispatchDdcWrite()
                return
            }
            if (root._ddcDirty) {
                root._ddcDirty = false
                root._writeQueueIdx = 0
                root._dispatchDdcWrite()
            }
        }
    }

    function _dispatchDdcWrite() {
        if (root.backend !== "ddcutil" || root.ddcBuses.length === 0) return
        const bus = root.ddcBuses[root._writeQueueIdx] || root.ddcBus
        if (!bus || !/^\d+$/.test(bus)) return
        ddcSetProc.exec([
            "ddcutil", "-b", bus, "setvcp", "10", String(root._pendingRaw),
            "--noverify", "--sleep-multiplier", "0.2"
        ])
    }

    Timer {
        id: ddcDebounceTimer
        interval: 100
        repeat: false
        onTriggered: {
            if (root.backend !== "ddcutil" || root.ddcBuses.length === 0) return
            if (ddcSetProc.running) {
                root._ddcDirty = true
                return
            }
            root._ddcDirty = false
            root._writeQueueIdx = 0
            root._dispatchDdcWrite()
        }
    }

    function setBrightness(val) {
        const minLevel = root.backend === "ddcutil" ? 0.0 : 0.05
        const clamped = Math.max(minLevel, Math.min(1.0, Number(val)))
        root.level = clamped

        if (!root.hasDevice) {
            root.refresh()
            return
        }
        if (root.backend === "ddcutil") {
            root._pendingRaw = Math.max(0, Math.min(root.ddcMax, Math.round(clamped * root.ddcMax)))
            ddcDebounceTimer.restart()
            return
        }
        const pct = Math.round(clamped * 100)
        setProc.exec(["brightnessctl", "-c", "backlight", "set", pct + "%"])
    }

    function stepUp() {
        root.setBrightness(root.level + 0.05)
    }

    function stepDown() {
        root.setBrightness(root.level - 0.05)
    }

    IpcHandler {
        target: "brightness"

        function set(val: real): void { root.setBrightness(val) }
        function stepUp(): void { root.stepUp() }
        function stepDown(): void { root.stepDown() }
        function get(): real { return root.level }
        function refresh(): void { root.refresh() }
        function status(): string {
            return JSON.stringify({
                backend: root.backend,
                hasDevice: root.hasDevice,
                device: root.deviceName,
                bus: root.ddcBus,
                buses: root.ddcBuses,
                ddcMax: root.ddcMax,
                level: root.level,
                syncing: root.syncing
            })
        }
    }
}
