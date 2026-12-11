pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick
import "."

/**
 * AIState — Thornhill + Yerel Ollama + İsteğe Bağlı Localmind + CLI Ajan Köprüsü.
 *
 * GÜVENLİK SÖZLEŞMESİ:
 *   - Yalnızca loopback (127.0.0.1) ve kullanıcı UDS soketi konuşur.
 *   - `sh -c` / `bash -c` YASAKTIR.
 *   - Varsayılan salt okunur; riskli Thornhill aksiyon çiplerinde onay zorunludur.
 *   - CLI ajanları asla `--yolo` / izinsiz otomatik onay bayrağıyla başlatılmaz.
 */
Singleton {
    id: root

    // ── Panel Durumu ──────────────────────────────────────────────────
    property bool isOpen: false
    property bool expanded: false
    property bool isStreaming: false
    property var messages: []
    property string activeTab: "chat"          // geriye donuk uyumluluk
    property string routeMode: "auto"          // "auto" | "thornhill" | "ollama"
    property bool includeSystemContext: true

    // ── Servis Keşif Durumları ────────────────────────────────────────
    property bool thornhillConnected: false
    property var thornhillChips: []            // [{id, title, why, actions, deadline, execCmd}]
    property string thornhillStatus: ""

    property bool ollamaOnline: false
    property var ollamaModels: []
    property string selectedModel: ""

    property bool localmindOnline: false
    property int localmindMemories: 0
    property string toastText: ""
    property bool toastError: false
    property bool isThinking: false

    property var installedAgents: []           // ["agy", "opencode", "gemini", "claude", "codex"]

    readonly property string runtimeDir: Quickshell.env("XDG_RUNTIME_DIR") || ""
    readonly property string thornhillSockPath: {
        const envSock = Quickshell.env("THORNHILL_SOCK")
        if (envSock && envSock.length > 0) return envSock
        return root.runtimeDir.length > 0 ? (root.runtimeDir + "/thornhill/thornhill.sock") : ""
    }
    readonly property string thornhillWebUrl: "http://127.0.0.1:9099"
    readonly property string ollamaBaseUrl: Quickshell.env("OLLAMA_HOST") || "http://127.0.0.1:11434"
    readonly property string localmindBaseUrl: "http://127.0.0.1:8000"

    readonly property string stateDir: {
        const xdg = Quickshell.env("XDG_STATE_HOME")
        if (xdg && xdg.length > 0) return xdg + "/enyxma"
        return (Quickshell.env("HOME") || "") + "/.local/state/enyxma"
    }
    readonly property string historyPath: root.stateDir + "/ai-history.json"
    readonly property string configPath: root.stateDir + "/ai-config.json"

    readonly property string effectiveBackend: {
        if (root.routeMode === "thornhill" && root.thornhillConnected) return "thornhill"
        if (root.routeMode === "ollama" && root.ollamaOnline) return "ollama"
        if (root.ollamaOnline) return "ollama"
        if (root.thornhillConnected) return "thornhill"
        return "none"
    }

    property var _activeXhr: null
    property int _xhrReadOffset: 0
    property string _xhrLineBuf: ""
    property int _backoffMs: 2000
    property var _pendingAskReqId: ""

    // ── Panel Kontrolleri ─────────────────────────────────────────────
    function setTab(tab) {
        if (!isOpen) open()
    }

    function toggle() {
        isOpen = !isOpen
    }

    function open() {
        isOpen = true
    }

    function close() {
        isOpen = false
    }

    onIsOpenChanged: {
        WallpaperState.dimLevel = (isOpen || LauncherState.isOpen) ? 0.3 : 0.0
        if (isOpen) {
            root.refreshServices()
        }
    }

    function showToast(msg, isError) {
        root.toastText = msg
        root.toastError = !!isError
        toastTimer.restart()
    }

    Timer {
        id: toastTimer
        interval: 2600
        onTriggered: root.toastText = ""
    }

    // ── IPC Arayüzü ───────────────────────────────────────────────────
    IpcHandler {
        target: "ai"
        function toggle(): void { root.toggle() }
        function open(): void { root.open() }
        function close(): void { root.close() }
        function clear(): void { root.clearHistory() }
        function newChat(): void { root.newChat() }
        function send(text: string): void { root.sendMessage(text) }
        function tab(t: string): void { root.setTab(t) }
        function refresh(): void { root.refreshServices() }
    }

    // ── Geçmiş Kalıcılığı ─────────────────────────────────────────────
    FileView {
        id: historyFile
        path: root.historyPath
        printErrors: false
        onLoaded: root.loadHistory()
    }

    FileView {
        id: configFile
        path: root.configPath
        printErrors: false
        onLoaded: root.loadConfig()
    }

    function loadConfig() {
        try {
            const raw = configFile.text()
            if (raw && raw.trim().length > 0) {
                const cfg = JSON.parse(raw)
                if (cfg && typeof cfg.selectedModel === "string") root.selectedModel = cfg.selectedModel
                if (cfg && typeof cfg.includeSystemContext === "boolean") root.includeSystemContext = cfg.includeSystemContext
            }
        } catch (e) {}
    }

    function saveConfig() {
        try {
            configFile.setText(JSON.stringify({
                selectedModel: root.selectedModel,
                includeSystemContext: root.includeSystemContext
            }, null, 2))
        } catch (e) {}
    }

    function shortModelName(name) {
        if (!name) return "Ollama"
        let s = String(name)
        const slash = s.lastIndexOf("/")
        if (slash >= 0) s = s.substring(slash + 1)
        s = s.replace(/-GGUF(?=:|$)/i, "")
        return s
    }

    function selectModel(name) {
        if (!name || root.selectedModel === name) return
        root.selectedModel = name
        root.saveConfig()
        root.showToast(name)
    }

    function loadHistory() {
        try {
            const raw = historyFile.text()
            if (raw && raw.trim().length > 0) {
                const data = JSON.parse(raw)
                if (Array.isArray(data)) root.messages = data
            }
        } catch (e) {}
    }

    function saveHistory() {
        try {
            historyFile.setText(JSON.stringify(root.messages.slice(-40), null, 2))
        } catch (e) {}
    }

    function clearHistory() {
        root.cancelStream()
        root.messages = []
        root.saveHistory()
    }

    function newChat() {
        root.clearHistory()
    }

    function cancelStream() {
        if (root._activeXhr) {
            try { root._activeXhr.abort() } catch (e) {}
            root._activeXhr = null
        }
        root.isStreaming = false
    }

    // ── 1. Thornhill UDS Köprüsü (RFC-001 NDJSON) ─────────────────────
    property bool _wantThornhill: true

    Socket {
        id: thornhillSock
        path: root.thornhillSockPath
        connected: root._wantThornhill && root.thornhillSockPath.length > 0

        parser: SplitParser {
            splitMarker: "\n"
            onRead: data => root._onThornhillLine(data)
        }

        onConnectedChanged: {
            root.thornhillConnected = connected
            if (connected) {
                root._backoffMs = 2000
                root._thornhillHandshake()
            } else {
                reconnectTimer.interval = root._backoffMs
                root._backoffMs = Math.min(30000, root._backoffMs * 2)
                reconnectTimer.restart()
            }
        }
    }

    Timer {
        id: reconnectTimer
        interval: 2000
        repeat: false
        onTriggered: {
            if (!root.thornhillConnected) {
                root._wantThornhill = false
                root._wantThornhill = true
            }
        }
    }

    Timer {
        id: chipPruneTimer
        interval: 2000
        running: root.thornhillChips.length > 0
        repeat: true
        onTriggered: {
            const now = Date.now()
            const kept = root.thornhillChips.filter(c => c.deadline > now)
            if (kept.length !== root.thornhillChips.length) {
                root.thornhillChips = kept
            }
        }
    }

    function _sendThornhill(obj) {
        if (!root.thornhillConnected) return false
        try {
            thornhillSock.write(JSON.stringify(obj) + "\n")
            thornhillSock.flush()
            return true
        } catch (e) {
            return false
        }
    }

    function _thornhillHandshake() {
        root._sendThornhill({ op: "hello", req: "enyxma-hello", client: "enyxma-shell", v: 1 })
        root._sendThornhill({ op: "sub", req: "enyxma-sub", filter: { kinds: [], srcs: [], chips: true } })
    }

    function _onThornhillLine(line) {
        if (!line || line.trim().length === 0) return
        let msg
        try { msg = JSON.parse(line) } catch (e) { return }

        if (msg.op === "chip.push" && msg.chip) {
            const c = msg.chip
            const execCmd = (c.actions || [])
                .filter(a => a.action_type === "exec")
                .map(a => a.payload && a.payload.cmd ? a.payload.cmd : "")
                .join(" ")
            const entry = {
                id: c.id,
                title: c.title || "",
                why: c.why || "",
                actions: c.actions || [],
                deadline: Date.now() + (c.ttl_ms || 60000),
                execCmd: execCmd
            }
            const next = root.thornhillChips.filter(x => x.id !== entry.id)
            next.unshift(entry)
            root.thornhillChips = next.slice(0, 6)
            return
        }

        if (msg.req && msg.req === root._pendingAskReqId) {
            root._pendingAskReqId = ""
            root.isStreaming = false
            if (msg.ok && msg.data) {
                const exp = msg.data.explanation || ""
                const rem = msg.data.remedy ? ("\n\n→ " + msg.data.remedy) : ""
                root.setLastAssistant(exp + rem)
            } else {
                root.setLastAssistant(I18n.t("Thornhill S2 yanıt vermedi: ", "Thornhill S2 error: ") + (msg.error || "unknown"))
            }
            root.saveHistory()
            return
        }

        if (msg.op === "chip.act" || (msg.req && String(msg.req).indexOf("act-") === 0)) {
            if (msg.ok) {
                root.showToast(I18n.t("Eylem yürütüldü", "Action executed"))
            } else if (msg.error) {
                root.showToast(String(msg.error))
            }
        }
    }

    function actOnChip(chipId, actionLabel, confirm) {
        if (!root.thornhillConnected) return
        root._sendThornhill({
            op: "chip.act",
            req: "act-" + Date.now(),
            chip_id: chipId,
            action_label: actionLabel,
            confirm: !!confirm
        })
        if (confirm) {
            root.thornhillChips = root.thornhillChips.filter(c => c.id !== chipId)
        }
    }

    function dismissChip(chipId) {
        root.thornhillChips = root.thornhillChips.filter(c => c.id !== chipId)
    }

    // ── 2. Ollama + Localmind Loopback Keşfi ──────────────────────────
    function probeOllama() {
        const xhr = new XMLHttpRequest()
        xhr.open("GET", root.ollamaBaseUrl + "/api/tags")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText || "{}")
                    const models = (data.models || []).map(m => m.name).filter(Boolean)
                    root.ollamaOnline = true
                    root.ollamaModels = models
                    if (!root.selectedModel && models.length > 0) {
                        root.selectedModel = models[0]
                    } else if (root.selectedModel && models.length > 0 && models.indexOf(root.selectedModel) < 0) {
                        root.selectedModel = models[0]
                    }
                } catch (e) {
                    root.ollamaOnline = false
                    root.ollamaModels = []
                }
            } else {
                root.ollamaOnline = false
                root.ollamaModels = []
            }
        }
        xhr.send()
    }

    function probeLocalmind() {
        const xhr = new XMLHttpRequest()
        xhr.open("GET", root.localmindBaseUrl + "/api/health")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status === 200) {
                try {
                    const data = JSON.parse(xhr.responseText || "{}")
                    root.localmindOnline = data.status === "ok"
                    root.localmindMemories = data.active_memories || data.memories || 0
                } catch (e) {
                    root.localmindOnline = false
                }
            } else {
                root.localmindOnline = false
            }
        }
        xhr.send()
    }

    function saveToLocalmind(title, body) {
        if (!root.localmindOnline || !body) return
        const xhr = new XMLHttpRequest()
        xhr.open("POST", root.localmindBaseUrl + "/api/memory")
        xhr.setRequestHeader("Content-Type", "application/json")
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return
            if (xhr.status >= 200 && xhr.status < 300) {
                root.showToast(I18n.t("Localmind hafızasına kaydedildi", "Saved to Localmind memory"), false)
                root.probeLocalmind()
            } else {
                root.showToast(I18n.t("Localmind kaydı başarısız (HTTP ", "Localmind save failed (HTTP ") + xhr.status + ")", true)
            }
        }
        xhr.send(JSON.stringify({
            konu: (title || "Thornhill Notu").substring(0, 80),
            bilgi: body.substring(0, 4000),
            kanat: "Enyxma",
            oda: "thornhill",
            agent_id: "thornhill-shell",
            importance: 6.5,
            use_ai: false
        }))
    }

    // ── 3. Kurulu CLI Ajanlarını Keşfet (kabuksuz which) ──────────────
    readonly property var _candidateAgents: ["agy", "opencode", "gemini", "claude", "codex"]
    property int _probeIdx: 0
    property var _probeFound: []

    Process {
        id: whichAgentProc
        running: false
        onExited: (code) => {
            if (code === 0 && root._probeIdx < root._candidateAgents.length) {
                root._probeFound.push(root._candidateAgents[root._probeIdx])
            }
            root._probeIdx += 1
            root._probeNextAgent()
        }
    }

    function _probeNextAgent() {
        if (root._probeIdx >= root._candidateAgents.length) {
            root.installedAgents = root._probeFound.slice()
            return
        }
        whichAgentProc.exec(["which", root._candidateAgents[root._probeIdx]])
    }

    function probeAgents() {
        if (whichAgentProc.running) return
        root._probeIdx = 0
        root._probeFound = []
        root._probeNextAgent()
    }

    function launchCliAgent(bin) {
        if (!bin || root.installedAgents.indexOf(bin) < 0) return
        const term = SettingsState.resolvedTerminal || "kitty"
        // Izinsiz otomatik onay / --yolo bayragi ASLA verilmez.
        Quickshell.execDetached([term, "-e", bin])
        root.close()
    }

    function openThornhillConsole() {
        Quickshell.execDetached(["xdg-open", root.thornhillWebUrl])
        root.close()
    }

    function openLocalmindConsole() {
        Quickshell.execDetached(["xdg-open", root.localmindBaseUrl])
        root.close()
    }

    function refreshServices() {
        root.probeOllama()
        root.probeLocalmind()
        root.probeAgents()
        if (!root.thornhillConnected) {
            root._wantThornhill = false
            root._wantThornhill = true
        }
    }

    // ── 4. Salt Okunur Canlı Makine Bağlamı ───────────────────────────
    function buildSystemPrompt() {
        let base = I18n.isEn
            ? "You are Thornhill, the local desktop assistant of Enyxma OS. Always reply strictly in English. Be concise, technical, and direct. Use ONLY the verified numbers in the snapshot below; never invent or guess metrics."
            : "Sen Enyxma OS'in yerel masaüstü asistanı Thornhill'sin. Her zaman yalnızca düzgün Türkçe yanıt ver, İngilizce karıştırma. Kısa, teknik ve doğrudan ol. Yalnızca aşağıdaki canlı verileri kullan; verilmeyen metrikleri asla uydurma."
        if (!root.includeSystemContext) return base
        const parts = [
            "OS: " + (SettingsState.osPrettyName || "Linux"),
            "Kernel: " + (PerformanceState.kernel || SettingsState.kernelVersion || "unknown"),
            "CPU: " + PerformanceState.cpuModel + " (" + PerformanceState.cpuPercent + "%, " + PerformanceState.cpuTempC + "C)",
            "RAM: " + PerformanceState.memUsedGiB.toFixed(1) + " / " + PerformanceState.memTotalGiB.toFixed(1) + " GiB (" + PerformanceState.memPercent + "%)",
            "GPU: " + PerformanceState.gpuModel + " (" + PerformanceState.gpuPercent + "%, " + PerformanceState.gpuTempC + "C, VRAM " + PerformanceState.vramUsedGiB.toFixed(1) + "/" + PerformanceState.vramTotalGiB.toFixed(1) + " GiB)",
            "Uptime: " + ScreenTimeState.fmtDuration(ScreenTimeState.uptimeSeconds) + " | Active today: " + ScreenTimeState.fmtDuration(ScreenTimeState.activeToday),
            "Network: " + (SystemState.isConnected ? (SystemState.wifiSSID || "Connected") : "Offline"),
            "Power: " + (SystemState.isBatteryPresent ? (SystemState.batteryPercent + "%") : "AC") + " (" + SystemState.powerProfile + ")",
            "Theme: " + (Theme.isGotham ? "Gotham 2.0" : "Dynamic Matugen"),
            "Active window: " + (HyprlandState.activeWindowTitle || "Desktop"),
            "Services: Thornhill=" + (root.thornhillConnected ? "online" : "offline") + ", Localmind=" + (root.localmindOnline ? ("online," + root.localmindMemories + " memories") : "offline")
        ]
        return base + "\n\n[Live read-only machine telemetry]\n" + parts.join("\n")
    }

    // ── 5. Mesaj Gönderme ve Akış (Ollama / Thornhill S2) ─────────────
    function appendAssistantChunk(chunk) {
        if (!chunk) return
        let list = root.messages.slice()
        if (list.length === 0 || list[list.length - 1].role !== "assistant") {
            list.push({ role: "assistant", content: chunk })
        } else {
            let last = Object.assign({}, list[list.length - 1])
            last.content += chunk
            list[list.length - 1] = last
        }
        root.messages = list
    }

    function setLastAssistant(text) {
        let list = root.messages.slice()
        if (list.length === 0 || list[list.length - 1].role !== "assistant") {
            list.push({ role: "assistant", content: text })
        } else {
            let last = Object.assign({}, list[list.length - 1])
            last.content = text
            list[list.length - 1] = last
        }
        root.messages = list
    }

    function sendMessage(text) {
        if (typeof text !== "string") return
        const sanitized = text.replace(/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/g, "").trim()
        if (sanitized.length === 0) return
        const safeText = sanitized.length > 8192 ? sanitized.substring(0, 8192) : sanitized

        root.cancelStream()

        const backend = root.effectiveBackend
        let list = root.messages.slice()
        list.push({ role: "user", content: safeText })
        list.push({ role: "assistant", content: "" })
        root.messages = list

        if (backend === "none") {
            root.setLastAssistant(I18n.t(
                "Bağlı yerel model yok. Ollama (127.0.0.1:11434) veya thornhilld başlatın, ya da alttan kurulu CLI ajanını açın.",
                "No local model connected. Start Ollama (127.0.0.1:11434) or thornhilld, or launch a CLI agent below."
            ))
            root.saveHistory()
            return
        }

        if (backend === "thornhill") {
            root.isStreaming = true
            const reqId = "ask-" + Date.now()
            root._pendingAskReqId = reqId
            if (!root._sendThornhill({ op: "ask", req: reqId, question: safeText })) {
                root.isStreaming = false
                root.isThinking = false
                root._pendingAskReqId = ""
                root.setLastAssistant(I18n.t("Thornhill soketine ulaşılamadı.", "Could not reach Thornhill socket."))
            }
            return
        }

        // Ollama /api/chat akışlı yerel sorgu
        if (!root.selectedModel) {
            root.setLastAssistant(I18n.t(
                "Ollama çalışıyor ancak indirili model bulunamadı. Örnek: ollama pull qwen2.5-coder:7b",
                "Ollama is running but no models are installed. Example: ollama pull qwen2.5-coder:7b"
            ))
            root.saveHistory()
            return
        }

        root.isStreaming = true
        root.isThinking = false
        root._xhrReadOffset = 0
        root._xhrLineBuf = ""

        const historySlice = root.messages.slice(0, -1).slice(-10).map(m => ({
            role: m.role,
            content: m.content
        }))
        const payload = {
            model: root.selectedModel,
            stream: true,
            messages: [{ role: "system", content: root.buildSystemPrompt() }].concat(historySlice)
        }

        const xhr = new XMLHttpRequest()
        root._activeXhr = xhr
        xhr.open("POST", root.ollamaBaseUrl + "/api/chat")
        xhr.setRequestHeader("Content-Type", "application/json")

        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.LOADING || xhr.readyState === XMLHttpRequest.DONE) {
                const full = xhr.responseText || ""
                if (full.length > root._xhrReadOffset) {
                    const delta = full.substring(root._xhrReadOffset)
                    root._xhrReadOffset = full.length
                    root._xhrLineBuf += delta
                    const lines = root._xhrLineBuf.split("\n")
                    root._xhrLineBuf = lines.pop()
                    for (let i = 0; i < lines.length; i++) {
                        const ln = lines[i].trim()
                        if (!ln) continue
                        try {
                            const obj = JSON.parse(ln)
                            if (obj.message && obj.message.thinking && !obj.message.content) {
                                root.isThinking = true
                            }
                            if (obj.message && obj.message.content) {
                                root.isThinking = false
                                root.appendAssistantChunk(obj.message.content)
                            }
                            if (obj.error) {
                                root.setLastAssistant("Ollama: " + obj.error)
                            }
                        } catch (e) {}
                    }
                }
            }
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (root._activeXhr === xhr) root._activeXhr = null
                root.isStreaming = false
                root.isThinking = false
                if (xhr.status !== 200 && root.messages.length > 0 && root.messages[root.messages.length - 1].content === "") {
                    root.setLastAssistant(I18n.t("Ollama bağlantısı kesildi.", "Ollama connection failed."))
                }
                root.saveHistory()
            }
        }
        xhr.send(JSON.stringify(payload))
    }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", root.stateDir])
        root.loadHistory()
        root.refreshServices()
    }
}
