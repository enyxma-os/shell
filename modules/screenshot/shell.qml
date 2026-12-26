import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Singletons"
import "lib/coords.js" as Coords
import "lib/AnnotationModel.js" as Ann
import "lib/hittest.js" as Hit
import "lib/constrain.js" as Constrain

ShellRoot {
    id: root

    property var globalSel: null
    property var pressPoint: null
    property bool capturing: false
    property string phase: "selecting" // selecting | editing | beautify | lens
    property string lensMode: {
        var m = String(Quickshell.env("ENYXMA_SHOT_MODE") || "").trim().toLowerCase();
        if (m === "auto" || m === "ocr" || m === "translate" || m === "qr" || m === "color") return m;
        return "";
    }
    property bool lensBusy: false
    property string lensBusyLabel: ""
    property var lensResult: null
    property bool translateBusy: false
    property string translateBusyLabel: ""
    property bool argosInstalling: false
    property string lensTargetLang: Theme.lang === "en" ? "en" : "tr"
    property string _pendingArgosText: ""
    property string _pendingArgosTarget: "tr"
    property string activeTool: "rect"
    property color activeColor: Theme.accent
    property int activeWidth: 4
    property bool activeFill: false
    property bool activeRough: false

    property var model: Ann.create()
    property var draft: null
    property int annRevision: 0
    property bool shortcutsOpen: false
    property bool textEditing: false
    property string openPopover: ""

    property var selectedIndex: null
    property var moveOffset: null
    property var resizing: null
    property var hoverWindow: null

    property real toolbarDX: 0
    property real toolbarDY: 0
    property var overlays: []

    property string beautifySrc: ""
    property string beautifyBgImage: ""
    property bool fromFile: false
    property bool exported: false

    readonly property string openPath: Quickshell.env("ENYXMA_SHOT_OPEN") || ""

    readonly property string saveRoot: (Quickshell.env("XDG_PICTURES_DIR") || (Quickshell.env("HOME") + "/Pictures")) + "/Screenshots"

    function makeTimestamp() {
        var d = new Date();
        function pad(n) { return (n < 10 ? "0" : "") + n; }
        return d.getFullYear() + pad(d.getMonth() + 1) + pad(d.getDate()) + "_"
            + pad(d.getHours()) + pad(d.getMinutes()) + pad(d.getSeconds());
    }

    function generateSavePath() {
        return root.saveRoot + "/enyxma_" + makeTimestamp() + ".png";
    }

    function exitApp() {
        Qt.quit();
    }

    readonly property string defaultPath: generateSavePath()

    readonly property var toolDescriptors: {
        var _l = Theme.lang;
        return [
            { id: "select",   key: "s", icon: "select",   label: Theme.t("Kırp", "Select") },
            { id: "rect",     key: "r", icon: "rect",     label: Theme.t("Kutu", "Rectangle") },
            { id: "ellipse",  key: "e", icon: "ellipse",  label: Theme.t("Daire", "Ellipse") },
            { id: "arrow",    key: "a", icon: "arrow",    label: Theme.t("Ok", "Arrow") },
            { id: "line",     key: "l", icon: "line",     label: Theme.t("Çizgi", "Line") },
            { id: "pen",      key: "p", icon: "pen",      label: Theme.t("Kalem", "Pen") },
            { id: "marker",   key: "m", icon: "marker",   label: Theme.t("Vurgula", "Highlighter") },
            { id: "counter",  key: "n", icon: "counter",  label: Theme.t("Numara", "Counter") },
            { id: "text",     key: "t", icon: "text",     label: Theme.t("Metin", "Text") },
            { id: "blur",     key: "b", icon: "blur",     label: Theme.t("Bulanıklaştır", "Blur") },
            { id: "redact",   key: "x", icon: "redact",   label: Theme.t("Sansür", "Redact") },
            { id: "magnify",  key: "z", icon: "magnify",  label: Theme.t("Büyüteç", "Magnify") }
        ];
    }

    function toolHasFill(tool) {
        return tool === "rect" || tool === "ellipse";
    }

    function selectTool(t) {
        if (textEditing) commitText();
        activeTool = t;
        clearSelection();
    }

    function clearSelection() {
        selectedIndex = null;
        moveOffset = null;
        bumpAnn();
    }

    function bumpAnn() {
        annRevision += 1;
    }

    function setToolColor(c) {
        activeColor = c;
        if (selectedIndex !== null && selectedIndex >= 0 && selectedIndex < model.items.length) {
            model.commit();
            model.items[selectedIndex].color = c;
            bumpAnn();
        }
    }

    function setToolWidth(w) {
        activeWidth = w;
        if (selectedIndex !== null && selectedIndex >= 0 && selectedIndex < model.items.length) {
            model.commit();
            model.items[selectedIndex].width = w;
            bumpAnn();
        }
    }

    function setToolFill(f) {
        activeFill = f;
        if (selectedIndex !== null && selectedIndex >= 0 && selectedIndex < model.items.length) {
            model.commit();
            model.items[selectedIndex].filled = f;
            bumpAnn();
        }
    }

    function deleteSelected() {
        if (selectedIndex === null) return;
        model.remove(selectedIndex);
        selectedIndex = null;
        moveOffset = null;
        bumpAnn();
    }

    function undo() {
        if (model.undo()) {
            selectedIndex = null;
            moveOffset = null;
            bumpAnn();
        }
    }

    function redo() {
        if (model.redo()) {
            selectedIndex = null;
            moveOffset = null;
            bumpAnn();
        }
    }

    function anchorOverlay() {
        if (!globalSel) return overlays.length ? overlays[0] : null;
        var cx = globalSel.x + globalSel.w / 2;
        var cy = globalSel.y + globalSel.h / 2;
        for (var i = 0; i < overlays.length; i++) {
            var m = overlays[i].modelData;
            if (cx >= m.x && cx < m.x + m.width && cy >= m.y && cy < m.y + m.height)
                return overlays[i];
        }
        return overlays.length ? overlays[0] : null;
    }

    function openForBeautify(path) {
        var scr = Quickshell.screens;
        if (scr.length > 0)
            globalSel = { x: scr[0].x, y: scr[0].y, w: scr[0].width, h: scr[0].height };
        fromFile = true;
        beautifySrc = path;
        phase = "beautify";
    }

    Component.onCompleted: {
        if (openPath.length > 0) openForBeautify(openPath);
    }

    function beginSelection(gx, gy) {
        pressPoint = { x: gx, y: gy };
        capturing = true;
        globalSel = { x: gx, y: gy, w: 0, h: 0 };
    }

    function updateSelection(gx, gy, mods) {
        if (!pressPoint) return;
        var p = { x: gx, y: gy };
        if (mods & Qt.ShiftModifier) p = Constrain.square(pressPoint, p);
        globalSel = Coords.rectFromPoints(pressPoint, p);
    }

    function endSelection() {
        capturing = false;
        var pt = pressPoint;
        pressPoint = null;
        if (root.lensMode === "color" && pt && (!globalSel || globalSel.w <= 4 || globalSel.h <= 4)) {
            globalSel = { x: Math.max(0, pt.x - 6), y: Math.max(0, pt.y - 6), w: 12, h: 12 };
            runLens("color");
            return;
        }
        if (globalSel && globalSel.w > 4 && globalSel.h > 4) {
            if (root.lensMode !== "") {
                runLens(root.lensMode);
            } else {
                phase = "editing";
            }
        } else {
            globalSel = null;
        }
    }

    function wholeMonitor() {
        var w = anchorOverlay();
        if (!w || !w.modelData) return;
        globalSel = { x: w.modelData.x, y: w.modelData.y, w: w.modelData.width, h: w.modelData.height };
        phase = "editing";
    }

    function beginResize(role, gx, gy) {
        resizing = role;
    }

    function updateResize(gx, gy) {
        if (resizing === null || !globalSel) return;
        globalSel = Hit.resizeRect(globalSel, resizing, gx, gy, 8);
    }

    function endResize() {
        resizing = null;
    }

    function beginDraw(gx, gy) {
        if (!globalSel) return;
        if (activeTool === "select") {
            var hitIdx = Hit.hitTest(model.items, gx, gy);
            if (hitIdx >= 0) {
                selectedIndex = hitIdx;
                pressPoint = { x: gx, y: gy };
                moveOffset = { x: 0, y: 0 };
                capturing = true;
            } else {
                clearSelection();
            }
            bumpAnn();
            return;
        }
        if (activeTool === "text") {
            placeText(gx, gy);
            return;
        }
        var p = { x: gx, y: gy };
        if (activeTool === "counter") {
            var n = 1;
            for (var i = 0; i < model.items.length; i++)
                if (model.items[i].type === "counter") n += 1;
            model.add({ type: "counter", points: [p], n: n, color: activeColor, width: activeWidth });
            bumpAnn();
            return;
        }
        draft = {
            type: activeTool,
            points: [p, p],
            color: activeColor,
            width: activeWidth,
            filled: activeFill,
            rough: activeRough
        };
        capturing = true;
        bumpAnn();
    }

    function updateDraw(gx, gy, mods) {
        if (activeTool === "select" && selectedIndex !== null && pressPoint) {
            moveOffset = { x: gx - pressPoint.x, y: gy - pressPoint.y };
            bumpAnn();
            return;
        }
        if (!draft) return;
        var p = { x: gx, y: gy };
        if (mods & Qt.ShiftModifier) p = Constrain.constrain(draft.type, draft.points[0], p);
        if (draft.type === "pen") {
            draft.points.push(p);
        } else {
            draft.points[draft.points.length - 1] = p;
        }
        bumpAnn();
    }

    function endDraw() {
        capturing = false;
        if (activeTool === "select") {
            if (selectedIndex !== null && moveOffset
                && selectedIndex >= 0 && selectedIndex < model.items.length
                && Math.hypot(moveOffset.x, moveOffset.y) > 1) {
                model.commit();
                var item = model.items[selectedIndex];
                for (var i = 0; i < item.points.length; i++) {
                    item.points[i].x += moveOffset.x;
                    item.points[i].y += moveOffset.y;
                }
            }
            moveOffset = null;
            pressPoint = null;
            bumpAnn();
            return;
        }
        if (!draft) return;
        var d = draft;
        draft = null;
        if (d.points.length >= 2) {
            var p0 = d.points[0], p1 = d.points[d.points.length - 1];
            if (Math.hypot(p1.x - p0.x, p1.y - p0.y) > 2 || d.type === "pen") {
                model.add(d);
            }
        }
        bumpAnn();
    }

    function placeText(gx, gy) {
        draft = {
            type: "text",
            points: [{ x: gx, y: gy }],
            text: "",
            color: activeColor,
            size: Math.max(14, activeWidth * 4)
        };
        textEditing = true;
        bumpAnn();
    }

    function commitText() {
        if (!draft || draft.type !== "text") return;
        if (draft.text && draft.text.trim().length > 0) model.add(draft);
        draft = null;
        textEditing = false;
        bumpAnn();
    }

    function cancelText() {
        draft = null;
        textEditing = false;
        bumpAnn();
    }

    function pointerPressed(gx, gy, mods) {
        openPopover = "";
        shortcutsOpen = false;
        if (phase === "lens" || phase === "beautify") return;
        if (phase === "selecting") beginSelection(gx, gy);
        else beginDraw(gx, gy);
    }

    function pointerMoved(gx, gy, mods) {
        if (phase === "lens" || phase === "beautify") return;
        if (phase === "selecting") updateSelection(gx, gy, mods);
        else updateDraw(gx, gy, mods);
    }

    function pointerReleased() {
        if (phase === "lens" || phase === "beautify") return;
        if (phase === "selecting") endSelection();
        else endDraw();
    }

    function grabTo(path, after) {
        var plan = Coords.stitchPlan(globalSel, Quickshell.screens);
        if (plan.slices.length === 0) { if (after) after(false); return; }
        overlays[plan.slices[0].screen].grabExport(path, after);
    }

    function copyImageAndQuit(file) {
        if (root.exported) return;
        root.exported = true;
        // Kabuk yok: wl-copy stdin ister → repo ile gelen yardımcı betik
        // (bin/enyxma-clip) dosyayı kendisi yönlendirir; geri kalan her şey
        // ayrı execve argümanıdır ve dosya adındaki tırnak/boşluk kaçış gerektirmez.
        Quickshell.execDetached(["enyxma-clip", file]);
        Quickshell.execDetached(["notify-send", "-a", "Enyxma Shot", "-i", file,
                                 Theme.t("✦ Ekran Görüntüsü Kopyalandı", "✦ Screenshot Copied"),
                                 Theme.t("Görsel panoya aktarıldı.", "Image copied to clipboard.")]);
        quitTimer.restart();
    }

    property string _pendingSaveSrc: ""
    property string _pendingSaveTarget: ""

    Process {
        id: saveMkdirProc
        running: false
        onExited: (code) => {
            if (code === 0 && root._pendingSaveSrc.length > 0 && root._pendingSaveTarget.length > 0) {
                saveCpProc.exec(["cp", "-f", root._pendingSaveSrc, root._pendingSaveTarget]);
            } else {
                quitTimer.restart();
            }
        }
    }

    Process {
        id: saveCpProc
        running: false
        onExited: (code) => {
            var target = root._pendingSaveTarget;
            if (code === 0 && target.length > 0) {
                Quickshell.execDetached(["enyxma-clip", target]);
                Quickshell.execDetached(["notify-send", "-a", "Enyxma Shot", "-i", target,
                                         Theme.t("✦ Ekran Görüntüsü Kaydedildi", "✦ Screenshot Saved"), target]);
                Quickshell.execDetached(["enyxma-shell-ipc", "media-browser", "refresh"]);
            } else {
                Quickshell.execDetached(["notify-send", "-a", "Enyxma Shot", "-u", "critical",
                                         Theme.t("Ekran Görüntüsü Kaydedilemedi", "Failed to Save Screenshot"),
                                         target || Theme.t("Kopyalama hatası", "Copy error")]);
            }
            quitTimer.restart();
        }
    }

    function saveToScreenshots(file) {
        if (root.exported) return;
        root.exported = true;
        var target = root.generateSavePath();
        root._pendingSaveSrc = file;
        root._pendingSaveTarget = target;
        saveMkdirProc.exec(["mkdir", "-p", root.saveRoot]);
    }

    function doCopy() {
        var tmp = "/tmp/enyxma-shot-copy.png";
        grabTo(tmp, function (ok) {
            if (ok) copyImageAndQuit(tmp);
            else root.exitApp();
        });
    }

    function doSave() {
        var tmp = "/tmp/enyxma-shot-save.png";
        grabTo(tmp, function (ok) {
            if (ok) saveToScreenshots(tmp);
            else root.exitApp();
        });
    }

    function openBeautify() {
        if (textEditing) commitText();
        clearSelection();
        beautifySrc = "";
        grabTo("/tmp/enyxma-shot-beautify-src.png", function (ok) {
            if (!ok) return;
            beautifySrc = "/tmp/enyxma-shot-beautify-src.png";
            phase = "beautify";
        });
    }

    function handleLensOutput(rawText) {
        var raw = String(rawText || "").trim();
        if (!raw.length) return false;
        try {
            var parsed = JSON.parse(raw);
            root.lensBusy = false;
            root.lensResult = parsed;
            var clipTxt = (parsed && parsed.ok && parsed.translateOk && parsed.translated)
                ? String(parsed.translated)
                : ((parsed && parsed.ok && parsed.text) ? String(parsed.text) : "");
            if (clipTxt) {
                try { Quickshell.clipboardText = clipTxt; } catch (ce) {}
            }
            return true;
        } catch (e) {
            return false;
        }
    }

    function applyTranslateResult(rawText) {
        var raw = String(rawText || "").trim();
        if (!raw.length) return false;
        try {
            var tr = JSON.parse(raw);
            root.translateBusy = false;
            var base = root.lensResult ? Object.assign({}, root.lensResult) : { ok: true, kind: "ocr", text: "" };
            base.translateOk = !!(tr && tr.ok);
            base.translated = (tr && tr.translated) ? String(tr.translated) : (base.translated || "");
            base.translateEngine = (tr && tr.engine) ? String(tr.engine) : "";
            base.translateLabel = (tr && tr.engineLabel) ? String(tr.engineLabel) : "";
            base.translateError = (tr && !tr.ok && tr.error) ? String(tr.error) : "";
            base.needsModel = !!(tr && tr.needsModel);
            base.ollamaOffline = !!(tr && tr.ollamaOffline);
            base.targetLang = (tr && tr.targetLang) ? String(tr.targetLang) : root.lensTargetLang;
            base.detectedLang = (tr && tr.detectedLang) ? String(tr.detectedLang) : "";
            if (base.translateOk && base.translated) {
                base.initialView = "translated";
                try { Quickshell.clipboardText = String(base.translated); } catch (ce) {}
            }
            root.lensResult = base;
            return true;
        } catch (e) {
            return false;
        }
    }

    Process {
        id: lensTranslateProc
        running: false
        stdout: StdioCollector {
            id: lensTranslateOut
            onStreamFinished: {
                if (root.applyTranslateResult(this.text)) return;
                root.translateBusy = false;
            }
        }
        onExited: () => {
            if (root.applyTranslateResult(lensTranslateOut.text)) return;
            root.translateBusy = false;
        }
    }

    Process {
        id: argosInstallProc
        running: false
        stdout: StdioCollector {
            id: argosInstallOut
            onStreamFinished: {
                root.argosInstalling = false;
                try {
                    var res = JSON.parse(String(this.text || "{}").trim());
                    if (res && res.ok) {
                        if (root._pendingArgosText.length > 0) {
                            root.runLensTranslate(root._pendingArgosText, "argos", root._pendingArgosTarget);
                        }
                        return;
                    }
                    var base = root.lensResult ? Object.assign({}, root.lensResult) : { ok: true, kind: "ocr", text: "" };
                    base.translateError = String((res && res.error) || Theme.t("Argos dil paketi indirilemedi", "Could not download Argos language pack"));
                    root.lensResult = base;
                } catch (e) {}
            }
        }
        onExited: () => { root.argosInstalling = false; }
    }

    function runLensTranslate(text, engine, targetLang) {
        var clean = String(text || "").trim();
        if (!clean || root.translateBusy || root.argosInstalling) return;
        var eng = String(engine || "auto");
        var tgt = String(targetLang || root.lensTargetLang || "tr");
        root.lensTargetLang = tgt;
        root.translateBusy = true;
        root.translateBusyLabel = eng === "ollama"
            ? Theme.t("Yerel Ollama analiz edip açıklıyor...", "Local Ollama is analyzing & explaining...")
            : (eng === "argos"
                ? Theme.t("Çevrimdışı Argos ile çevriliyor...", "Translating offline with Argos...")
                : Theme.t("Hızlı çeviri yapılıyor...", "Translating..."));
        lensTranslateProc.exec(["enyxma-lens", "translate", eng, tgt, "--text", clean]);
    }

    function installArgosModel(text, targetLang) {
        if (root.argosInstalling) return;
        root._pendingArgosText = String(text || "");
        root._pendingArgosTarget = String(targetLang || "tr");
        root.argosInstalling = true;
        var base = root.lensResult ? Object.assign({}, root.lensResult) : null;
        if (base) {
            base.translateError = "";
            root.lensResult = base;
        }
        argosInstallProc.exec(["enyxma-lens", "install-argos", "en", "tr"]);
    }

    Process {
        id: lensProc
        running: false
        stdout: StdioCollector {
            id: lensOut
            onStreamFinished: {
                if (root.handleLensOutput(this.text)) return;
                root.lensBusy = false;
                if (!root.lensResult) {
                    root.lensResult = {
                        ok: false,
                        kind: "error",
                        error: Theme.t("Lens çıktısı çözümlenemedi", "Could not parse Lens output")
                    };
                }
            }
        }
        onExited: (code) => {
            if (root.handleLensOutput(lensOut.text)) return;
            if (root.lensBusy) {
                root.lensBusy = false;
                root.lensResult = {
                    ok: false,
                    kind: "error",
                    error: Theme.t("Lens işlemi tamamlanamadı", "Lens process could not complete")
                };
            }
        }
    }

    function runLens(mode) {
        if (textEditing) commitText();
        clearSelection();
        var m = String(mode || "auto");
        root.lensBusy = true;
        root.translateBusy = false;
        root.lensResult = null;
        root.lensBusyLabel = m === "translate"
            ? Theme.t("Metin okunuyor ve Türkçeye çevriliyor...", "Extracting text and translating...")
            : (m === "ocr"
                ? Theme.t("PP-OCRv6 ile metin okunuyor...", "Extracting text with PP-OCRv6...")
                : (m === "qr"
                    ? Theme.t("QR / barkod taranıyor...", "Scanning QR / barcode...")
                    : (m === "color"
                        ? Theme.t("Piksel rengi ve palet çıkarılıyor...", "Sampling pixel color & palette...")
                        : Theme.t("Enyxma Lens akıllı tarama yapıyor...", "Running Enyxma Lens smart scan..."))));
        root.phase = "lens";
        var tmp = "/tmp/enyxma-lens-crop.png";
        grabTo(tmp, function (ok) {
            if (!ok) {
                root.lensBusy = false;
                root.lensResult = { ok: false, kind: "error", error: Theme.t("Bölge yakalanamadı", "Failed to capture region") };
                return;
            }
            if (m === "translate") {
                lensProc.exec(["enyxma-lens", "translate-img", "auto", root.lensTargetLang, tmp]);
            } else {
                lensProc.exec(["enyxma-lens", m, tmp]);
            }
        });
    }

    function copyLensText(text) {
        var s = String(text || "");
        if (!s) return;
        try { Quickshell.clipboardText = s; } catch (e) {}
        Quickshell.execDetached(["wl-copy", "--", s]);
    }

    function openLensUrl(url) {
        var u = String(url || "").trim();
        if (!u) return;
        Quickshell.execDetached(["xdg-open", u]);
        root.exitApp();
    }

    function retryLensSelection() {
        root.lensBusy = false;
        root.lensResult = null;
        root.globalSel = null;
        root.phase = "selecting";
    }

    function escapeStep() {
        if (textEditing) { cancelText(); return; }
        if (openPopover.length > 0) { openPopover = ""; return; }
        if (shortcutsOpen) { shortcutsOpen = false; return; }
        if (phase === "lens") {
            if (root.lensMode !== "") root.exitApp();
            else { root.lensResult = null; root.phase = "editing"; }
            return;
        }
        if (phase === "beautify") {
            if (fromFile) root.exitApp();
            else phase = "editing";
            return;
        }
        root.exitApp();
    }

    function editKey(e) {
        if (phase === "beautify" || phase === "lens") return false;
        var ctrl = (e.modifiers & Qt.ControlModifier) !== 0;
        var shift = (e.modifiers & Qt.ShiftModifier) !== 0;
        if (ctrl) {
            if (e.key === Qt.Key_C) { doCopy(); return true; }
            if (e.key === Qt.Key_S) { doSave(); return true; }
            if (e.key === Qt.Key_B) { openBeautify(); return true; }
            if (e.key === Qt.Key_O) { runLens("ocr"); return true; }
            if (e.key === Qt.Key_T) { runLens("translate"); return true; }
            if (e.key === Qt.Key_Q) { runLens("qr"); return true; }
            if (e.key === Qt.Key_L) { runLens("color"); return true; }
            if (e.key === Qt.Key_Z) { if (shift) redo(); else undo(); return true; }
            if (e.key === Qt.Key_Y) { redo(); return true; }
            return false;
        }
        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { doSave(); return true; }
        if (e.key === Qt.Key_Delete || e.key === Qt.Key_Backspace) { deleteSelected(); return true; }
        if (e.key === Qt.Key_F) { setToolFill(!activeFill); return true; }
        if (e.key === Qt.Key_K) { activeRough = !activeRough; return true; }
        if (e.key === Qt.Key_Question || (shift && e.key === Qt.Key_Slash)) {
            shortcutsOpen = !shortcutsOpen;
            return true;
        }
        var ch = String.fromCharCode(e.key).toLowerCase();
        for (var i = 0; i < toolDescriptors.length; i++) {
            if (toolDescriptors[i].key === ch) {
                selectTool(toolDescriptors[i].id);
                return true;
            }
        }
        return false;
    }

    function selectKey(e) {
        if (e.key === Qt.Key_A && (e.modifiers & Qt.ControlModifier)) { wholeMonitor(); return true; }
        if (e.key === Qt.Key_Question) { shortcutsOpen = !shortcutsOpen; return true; }
        return false;
    }

    Timer {
        id: quitTimer
        interval: 200
        onTriggered: root.exitApp()
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            screen: modelData

            anchors { top: true; left: true; right: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "enyxma-shot"

            readonly property bool showToolbar: root.phase === "editing" && root.anchorOverlay() === win && root.globalSel !== null

            readonly property var selLocal: root.globalSel
                ? Coords.intersectRect(root.globalSel, { x: win.modelData.x, y: win.modelData.y, width: win.width, height: win.height })
                : null

            Shortcut {
                sequences: ["Escape"]
                onActivated: root.escapeStep()
            }

            FocusScope {
                id: focusRoot
                anchors.fill: parent
                focus: true

                Component.onCompleted: focusRoot.forceActiveFocus()

                Keys.onEscapePressed: root.escapeStep()
                Keys.onPressed: (e) => {
                    if (e.key === Qt.Key_Escape) {
                        root.escapeStep();
                        e.accepted = true;
                        return;
                    }
                    if (root.textEditing) return;
                    var handled = root.phase === "selecting" ? root.selectKey(e) : root.editKey(e);
                    if (handled) e.accepted = true;
                }

                Overlay {
                    id: ov
                    anchors.fill: parent
                    visible: !root.fromFile && root.phase !== "beautify"
                    screenData: win.modelData
                    globalSel: root.globalSel
                    capturing: root.capturing
                    model: root.model
                    draft: root.draft
                    annRevision: root.annRevision
                    textEditing: root.textEditing
                    selectedIndex: root.selectedIndex
                    moveOffset: root.moveOffset
                    resizable: root.phase === "editing"

                    onFrozen: focusRoot.forceActiveFocus()
                    onCancelRequested: {
                        if (root.phase === "selecting") root.escapeStep();
                        else root.clearSelection();
                    }
                    onPressedAt: (gx, gy, mods) => { focusRoot.forceActiveFocus(); root.pointerPressed(gx, gy, mods); }
                    onMovedTo: (gx, gy, mods) => root.pointerMoved(gx, gy, mods)
                    onReleased: root.pointerReleased()
                    onTextChanged: (t) => { if (root.draft && root.draft.type === "text") { root.draft.text = t; root.bumpAnn(); } }
                    onTextCommitted: root.commitText()
                    onResizeStarted: (role, gx, gy) => root.beginResize(role, gx, gy)
                    onResizeMoved: (gx, gy) => root.updateResize(gx, gy)
                    onResizeEnded: root.endResize()
                }

                // Üst komuta çubuğu: Yalnızca Enyxma Lens / Ekran Çevirisi modunda görünür;
                // düz ekran alıntısı (SUPER+SHIFT+S) tamamen sade ve engelsiz açılır.
                Rectangle {
                    id: selectHintBar
                    visible: root.phase === "selecting" && !root.capturing && root.lensMode !== "" && root.anchorOverlay() === win
                    anchors.top: parent.top
                    anchors.topMargin: 56
                    anchors.horizontalCenter: parent.horizontalCenter
                    z: 30
                    width: Math.max(hintRow.implicitWidth + 36, Theme.scaled(620))
                    height: hintCol.implicitHeight + 22
                    radius: Theme.radiusPanel
                    color: Theme.bgPanel
                    border.color: root.lensMode !== "" ? Theme.borderFocus : Theme.borderSubtle
                    border.width: 1

                    // Solid profil üst 2 px vurgu çizgisi (aktif temayla uyumlu)
                    Rectangle {
                        visible: Theme.isSolid
                        anchors { top: parent.top; left: parent.left; right: parent.right }
                        height: 2
                        color: Theme.accent
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.ArrowCursor
                        onClicked: {}
                    }

                    Column {
                        id: hintCol
                        anchors {
                            verticalCenter: parent.verticalCenter
                            left: parent.left
                            right: parent.right
                            leftMargin: 16
                            rightMargin: 16
                        }
                        spacing: 9

                        // Üst kimlik satırı: sabit uç hizalaması (sekme değişince kayma yapmaz)
                        Item {
                            width: parent.width
                            height: Theme.scaled(26)

                            Rectangle {
                                id: modeBadge
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                width: modeBadgeRow.implicitWidth + 16
                                height: Theme.scaled(26)
                                radius: Theme.radiusSmall
                                color: root.lensMode !== "" ? Theme.accent : Theme.surface2

                                Row {
                                    id: modeBadgeRow
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.lensMode === "translate" ? "󰗊" : (root.lensMode !== "" ? "󰚀" : "󰄀")
                                        color: root.lensMode !== "" ? Theme.accentOn : Theme.textPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: Theme.iconSm
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: root.lensMode === "translate"
                                            ? Theme.t("EKRAN ÇEVİRİ", "SCREEN TRANSLATE")
                                            : (root.lensMode !== ""
                                                ? Theme.t("ENYXMA LENS", "ENYXMA LENS")
                                                : Theme.t("EKRAN ALINTISI", "SCREENSHOT"))
                                        color: root.lensMode !== "" ? Theme.accentOn : Theme.textPrimary
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: Theme.fontSizeXS
                                        font.bold: true
                                        font.letterSpacing: 0.7
                                    }
                                }
                            }

                            Text {
                                anchors {
                                    left: modeBadge.right
                                    leftMargin: 12
                                    right: closeHintBtn.left
                                    rightMargin: 12
                                    verticalCenter: parent.verticalCenter
                                }
                                elide: Text.ElideRight
                                text: {
                                    if (root.lensMode === "translate") return Theme.t("Çevirmek istediğin metin alanını sürükle  ·  Esc: İptal", "Drag text area to translate  ·  Esc: Cancel");
                                    if (root.lensMode === "color") return Theme.t("Renk yakalamak için tıkla veya alan sürükle  ·  Esc: İptal", "Click or drag area to pick colors  ·  Esc: Cancel");
                                    if (root.lensMode === "qr") return Theme.t("QR veya barkod üzerine alan sürükle  ·  Esc: İptal", "Drag over a QR or barcode  ·  Esc: Cancel");
                                    if (root.lensMode === "ocr") return Theme.t("Metin okumak için alan sürükle  ·  Esc: İptal", "Drag area to extract text  ·  Esc: Cancel");
                                    if (root.lensMode === "auto") return Theme.t("Metin, QR veya renk taramak için alan sürükle  ·  Esc: İptal", "Drag area to scan text, QR, or color  ·  Esc: Cancel");
                                    return Theme.t("Alıntı için alan sürükle  ·  Tam ekran: Ctrl+A  ·  Esc: İptal", "Drag region  ·  Full: Ctrl+A  ·  Esc: Cancel");
                                }
                                color: Theme.textSecondary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeSmall
                            }

                            Rectangle {
                                id: closeHintBtn
                                width: Theme.scaled(26)
                                height: Theme.scaled(26)
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                radius: Theme.radiusSmall
                                color: closeHintMa.containsMouse ? Theme.danger : Theme.surface2
                                border.color: Theme.borderSubtle
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: Theme.isSolid ? "×" : "✕"
                                    color: Theme.textPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeSmall
                                    font.bold: true
                                }

                                MouseArea {
                                    id: closeHintMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.escapeStep()
                                }
                            }
                        }

                        // Alt mod değiştirme hapları (tek tema vurgusu, sabit konum)
                        Row {
                            id: hintRow
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 6

                            Repeater {
                                model: [
                                    { id: "",          icon: "󰄀", label: Theme.t("Alıntı", "Shot") },
                                    { id: "translate", icon: "󰗊", label: Theme.t("Çevir", "Translate") },
                                    { id: "auto",      icon: "󰚀", label: Theme.t("Akıllı Lens", "Smart Lens") },
                                    { id: "ocr",       icon: "󱎸", label: Theme.t("Metin", "Text") },
                                    { id: "qr",        icon: "󰐳", label: "QR" },
                                    { id: "color",     icon: "󰏘", label: Theme.t("Renk", "Color") }
                                ]
                                delegate: Rectangle {
                                    id: mChip
                                    required property var modelData
                                    readonly property bool active: root.lensMode === modelData.id
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: mChipRow.implicitWidth + 20
                                    height: Theme.scaled(28)
                                    radius: Theme.radiusSmall
                                    color: active ? Theme.accent : (mMa.containsMouse ? Theme.surfaceHover : Theme.surface1)
                                    border.width: 1
                                    border.color: active ? Theme.accent : Theme.borderSubtle

                                    Row {
                                        id: mChipRow
                                        anchors.centerIn: parent
                                        spacing: 6

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: mChip.modelData.icon
                                            color: mChip.active ? Theme.accentOn : Theme.textSecondary
                                            font.family: Theme.fontMono
                                            font.pixelSize: Theme.iconSm
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: mChip.modelData.label
                                            color: mChip.active ? Theme.accentOn : Theme.textPrimary
                                            font.family: Theme.fontFamily
                                            font.pixelSize: Theme.fontSizeSmall
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        id: mMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.lensMode = mChip.modelData.id
                                    }
                                }
                            }
                        }
                    }
                }

                Toolbar {
                    id: toolbar
                    visible: win.showToolbar && win.selLocal !== null
                    tools: root.toolDescriptors
                    activeTool: root.activeTool
                    activeColor: root.activeColor
                    activeWidth: root.activeWidth
                    activeFill: root.activeFill
                    activeRough: root.activeRough
                    hasFill: root.toolHasFill(root.activeTool)
                    openPopover: root.openPopover
                    canUndo: { root.annRevision; return root.model ? root.model.canUndo() : false; }
                    canRedo: { root.annRevision; return root.model ? root.model.canRedo() : false; }

                    x: {
                        if (!win.selLocal) return 0;
                        var cx = win.selLocal.x + win.selLocal.w / 2 - width / 2 + root.toolbarDX;
                        return Math.max(8, Math.min(cx, win.width - width - 8));
                    }
                    y: {
                        if (!win.selLocal) return 0;
                        var below = win.selLocal.y + win.selLocal.h + 12;
                        if (below + height > win.height - 8) below = win.selLocal.y - height - 12;
                        return Math.max(8, Math.min(below + root.toolbarDY, win.height - height - 8));
                    }

                    onToolPicked: (t) => root.selectTool(t)
                    onColorButtonClicked: root.openPopover = root.openPopover === "color" ? "" : "color"
                    onWidthButtonClicked: root.openPopover = root.openPopover === "width" ? "" : "width"
                    onFillToggled: root.setToolFill(!root.activeFill)
                    onRoughToggled: root.activeRough = !root.activeRough
                    onUndoRequested: root.undo()
                    onRedoRequested: root.redo()
                    onCopyRequested: root.doCopy()
                    onSaveRequested: root.doSave()
                    onBeautifyRequested: root.openBeautify()
                    onOcrRequested: root.runLens("ocr")
                    onQrRequested: root.runLens("qr")
                    onColorPickRequested: root.runLens("color")
                    onCancelRequested: root.escapeStep()
                    onDragged: (dx, dy) => { root.toolbarDX += dx; root.toolbarDY += dy; }
                }

                ColorPopover {
                    visible: toolbar.visible && root.openPopover === "color"
                    selected: root.activeColor
                    x: Math.max(8, Math.min(toolbar.x + toolbar.colorCenterX - width / 2, win.width - width - 8))
                    y: toolbar.y - height - 6
                    onPicked: (c) => root.setToolColor(c)
                    onCloseRequested: root.openPopover = ""
                }

                WidthPopover {
                    visible: toolbar.visible && root.openPopover === "width"
                    selected: root.activeWidth
                    x: Math.max(8, Math.min(toolbar.x + toolbar.widthCenterX - width / 2, win.width - width - 8))
                    y: toolbar.y - height - 6
                    onPicked: (w) => root.setToolWidth(w)
                    onCloseRequested: root.openPopover = ""
                }

                ShortcutSheet {
                    anchors.centerIn: parent
                    visible: root.shortcutsOpen && root.anchorOverlay() === win
                    tools: root.toolDescriptors
                    onCloseRequested: root.shortcutsOpen = false
                }

                LensResultCard {
                    anchors.centerIn: parent
                    z: 45
                    visible: root.phase === "lens" && root.anchorOverlay() === win
                    busy: root.lensBusy
                    busyLabel: root.lensBusyLabel
                    translateBusy: root.translateBusy
                    translateBusyLabel: root.translateBusyLabel
                    argosInstalling: root.argosInstalling
                    targetLang: root.lensTargetLang
                    result: root.lensResult
                    onCopyTextRequested: (txt, _tag) => root.copyLensText(txt)
                    onOpenUrlRequested: (url) => root.openLensUrl(url)
                    onTranslateRequested: (txt, eng, tgt) => root.runLensTranslate(txt, eng, tgt)
                    onInstallArgosRequested: (txt, tgt) => root.installArgosModel(txt, tgt)
                    onTargetLangToggled: (tgt) => { root.lensTargetLang = tgt; }
                    onRetryRequested: root.retryLensSelection()
                    onCloseRequested: root.exitApp()
                }

                Rectangle {
                    anchors.fill: parent
                    visible: root.phase === "beautify" && root.anchorOverlay() !== win
                    color: Theme.bgDark
                }

                Beautify {
                    anchors.fill: parent
                    visible: root.phase === "beautify" && root.anchorOverlay() === win
                    srcPath: root.beautifySrc
                    bgImagePath: root.beautifyBgImage
                    onCopyRequested: (p) => root.copyImageAndQuit(p)
                    onSaveRequested: (p) => root.saveToScreenshots(p)
                    onCloseRequested: {
                        if (root.fromFile) root.exitApp();
                        else root.phase = "editing";
                    }
                }
            }

            Component.onCompleted: root.overlays = root.overlays.concat([win])

            function grabExport(path, cb, targetSize) {
                ov.grabExport(path, cb, targetSize);
            }
        }
    }
}
