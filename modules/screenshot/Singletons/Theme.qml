pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string lang: "tr"
    property bool isSolid: false
    property real uiScale: 1.0

    function scaled(px) {
        return Math.max(1, Math.round(px * root.uiScale));
    }
    function fontPx(px) {
        var floor = root.uiScale < 1.0 ? 10 : 11;
        return Math.max(floor, Math.round(px * root.uiScale));
    }

    property color liveAccent: Qt.rgba(0.220, 0.741, 0.973, 1.0)
    property color liveAccentOn: Qt.rgba(0.027, 0.031, 0.043, 1.0)
    property color liveSurface: Qt.rgba(0.059, 0.078, 0.125, 1.0)
    property color liveBgDark: Qt.rgba(0.043, 0.059, 0.090, 1.0)
    property color liveDanger: Qt.rgba(0.957, 0.247, 0.369, 1.0)

    function t(trText, enText) {
        return root.lang === "en" ? enText : trText;
    }

    function _loadSettings() {
        try {
            var raw = settingsFile.text();
            if (!raw || raw.trim() === "") return;
            var obj = JSON.parse(raw);
            if (!obj || typeof obj !== "object") return;
            if (obj.language === "en") root.lang = "en";
            else if (obj.language === "tr") root.lang = "tr";
            var sp = String(obj.styleProfile || "").trim().toLowerCase();
            root.isSolid = (sp === "solid" || sp === "sharp");
            if (typeof obj.uiScale === "number" && !isNaN(obj.uiScale)) {
                root.uiScale = Math.max(0.85, Math.min(1.35, Math.round(obj.uiScale * 100) / 100));
            }
        } catch (e) {}
    }

    function _loadColors() {
        try {
            var raw = colorsFile.text();
            if (!raw || raw.trim() === "") return;
            var d = JSON.parse(raw);
            if (!d || typeof d !== "object") return;
            var re = /^#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?$/;
            if (typeof d.primary === "string" && re.test(d.primary)) root.liveAccent = d.primary;
            if (typeof d.primaryFg === "string" && re.test(d.primaryFg)) root.liveAccentOn = d.primaryFg;
            if (typeof d.surface === "string" && re.test(d.surface)) root.liveSurface = d.surface;
            if (typeof d.background === "string" && re.test(d.background)) root.liveBgDark = d.background;
            if (typeof d.danger === "string" && re.test(d.danger)) root.liveDanger = d.danger;
        } catch (e) {}
    }

    FileView {
        id: settingsFile
        path: (Quickshell.env("HOME") || "") + "/.config/enyxma/settings.json"
        printErrors: false
        onLoaded: root._loadSettings()
    }

    FileView {
        id: colorsFile
        path: (Quickshell.env("HOME") || "") + "/.config/enyxma/colors.json"
        printErrors: false
        onLoaded: root._loadColors()
    }

    Component.onCompleted: {
        root._loadSettings();
        root._loadColors();
    }

    readonly property color bgGlass: root.isSolid
        ? Qt.rgba(0.043, 0.051, 0.071, 0.94)
        : Qt.rgba(root.liveSurface.r, root.liveSurface.g, root.liveSurface.b, 0.84)
    readonly property color bgPanel: root.isSolid
        ? Qt.rgba(0.043, 0.051, 0.071, 0.96)
        : Qt.rgba(root.liveSurface.r, root.liveSurface.g, root.liveSurface.b, 0.95)
    readonly property color bgDark: root.isSolid ? Qt.rgba(0.027, 0.031, 0.043, 1.0) : root.liveBgDark
    readonly property color surface1: root.isSolid ? Qt.rgba(0.067, 0.078, 0.110, 0.86) : Qt.rgba(1, 1, 1, 0.06)
    readonly property color surface2: root.isSolid ? Qt.rgba(0.090, 0.106, 0.149, 0.92) : Qt.rgba(1, 1, 1, 0.09)
    readonly property color surfaceHover: root.isSolid ? Qt.rgba(0.11, 0.13, 0.18, 0.96) : Qt.rgba(1, 1, 1, 0.13)
    readonly property color surfaceActive: Qt.rgba(root.liveAccent.r, root.liveAccent.g, root.liveAccent.b, 0.20)
    readonly property color scrim: Qt.rgba(0.0, 0.0, 0.0, 0.72)

    readonly property int borderWidth: 1
    readonly property color borderSubtle: root.isSolid
        ? Qt.rgba(0.133, 0.157, 0.204, 0.85)
        : Qt.rgba(1, 1, 1, 0.12)
    readonly property color borderFocus: Qt.rgba(root.liveAccent.r, root.liveAccent.g, root.liveAccent.b, 0.55)

    readonly property color textPrimary: Qt.rgba(0.949, 0.957, 0.973, 1.0)
    readonly property color textSecondary: Qt.rgba(0.580, 0.639, 0.722, 1.0)
    readonly property color textMuted: Qt.rgba(0.35, 0.41, 0.50, 1.0)
    readonly property color accent: root.liveAccent
    readonly property color accentOn: root.liveAccentOn
    readonly property color danger: root.liveDanger
    readonly property color success: Qt.rgba(0.063, 0.725, 0.506, 1.0)

    readonly property int radiusPanel: root.isSolid ? 0 : 14
    readonly property int radiusWidget: root.isSolid ? 0 : 10
    readonly property int radiusButton: root.isSolid ? 0 : 8
    readonly property int radiusSmall: root.isSolid ? 0 : 6
    readonly property int animFast: 150
    readonly property int animNormal: 240

    readonly property string fontFamily: "Inter"
    readonly property string fontDisplay: root.isSolid ? "Orbitron" : "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"
    readonly property int fontSizeXS: root.fontPx(11)
    readonly property int fontSizeSmall: root.fontPx(12)
    readonly property int fontSizeNormal: root.fontPx(13)
    readonly property int fontSizeLarge: root.fontPx(16)
    readonly property int fontSizeXL: root.fontPx(20)
    readonly property int iconSm: root.scaled(15)
    readonly property int iconMd: root.scaled(18)
    readonly property int iconLg: root.scaled(22)

    readonly property var mockupSwatches: [
        accent,
        Qt.rgba(1, 1, 1, 1),
        Qt.rgba(0.07, 0.07, 0.07, 1),
        Qt.rgba(0.89, 0.23, 0.23, 1),
        Qt.rgba(0.95, 0.76, 0.31, 1),
        Qt.rgba(0.36, 0.75, 0.45, 1),
        Qt.rgba(0.31, 0.56, 0.88, 1),
        Qt.rgba(0.69, 0.44, 0.88, 1)
    ]
    readonly property color redactSolid: Qt.rgba(0.07, 0.07, 0.09, 1.0)
    readonly property var mockupPalette: [
        Qt.rgba(1, 1, 1, 1),
        Qt.rgba(0.043, 0.059, 0.090, 1),
        Qt.rgba(0.220, 0.741, 0.973, 1),
        Qt.rgba(0.957, 0.247, 0.369, 1),
        Qt.rgba(0.961, 0.620, 0.043, 1),
        Qt.rgba(0.063, 0.725, 0.506, 1),
        Qt.rgba(0.388, 0.400, 0.945, 1),
        Qt.rgba(0.545, 0.361, 0.965, 1),
        Qt.rgba(0.925, 0.282, 0.600, 1),
        Qt.rgba(0.580, 0.639, 0.722, 1),
        Qt.rgba(0.118, 0.161, 0.231, 1),
        Qt.rgba(0.200, 0.255, 0.333, 1)
    ]
    readonly property var mockupPresets: [
        { "a": Qt.rgba(0.22, 0.74, 0.97, 1), "b": Qt.rgba(0.01, 0.52, 0.78, 1), "ang": 135 },
        { "a": Qt.rgba(0.06, 0.73, 0.51, 1), "b": Qt.rgba(0.02, 0.37, 0.27, 1), "ang": 135 },
        { "a": Qt.rgba(0.55, 0.36, 0.96, 1), "b": Qt.rgba(0.23, 0.51, 0.96, 1), "ang": 135 },
        { "a": Qt.rgba(0.96, 0.25, 0.37, 1), "b": Qt.rgba(0.75, 0.07, 0.24, 1), "ang": 135 },
        { "a": Qt.rgba(0.96, 0.62, 0.04, 1), "b": Qt.rgba(0.85, 0.47, 0.02, 1), "ang": 135 },
        { "a": Qt.rgba(0.12, 0.16, 0.23, 1), "b": Qt.rgba(0.06, 0.09, 0.16, 1), "ang": 135 },
        { "a": Qt.rgba(0.04, 0.06, 0.09, 1), "b": Qt.rgba(0.10, 0.13, 0.20, 1), "ang": 135 },
        { "a": Qt.rgba(0.02, 0.71, 0.83, 1), "b": Qt.rgba(0.23, 0.51, 0.96, 1), "ang": 135 },
        { "a": Qt.rgba(0.93, 0.28, 0.60, 1), "b": Qt.rgba(0.55, 0.36, 0.96, 1), "ang": 135 },
        { "a": Qt.rgba(0.20, 0.25, 0.33, 1), "b": Qt.rgba(0.12, 0.16, 0.23, 1), "ang": 135 },
        { "a": Qt.rgba(0.05, 0.58, 0.53, 1), "b": Qt.rgba(0.07, 0.37, 0.35, 1), "ang": 135 },
        { "a": Qt.rgba(0.09, 0.09, 0.11, 1), "b": Qt.rgba(0.15, 0.15, 0.16, 1), "ang": 135 }
    ]
    readonly property var mockupLooks: {
        var _l = root.lang;
        return [
            { "name": "Enyxma Cyber", "cfg": { "bgKind": "preset", "bgPreset": 0, "padding": 88, "roundness": 20, "borderW": 1, "shadowStrength": 50, "shadowBlur": 50, "shadowDist": 20, "shadowAngle": 90 } },
            { "name": root.t("Derin Uzay", "Deep Space"),   "cfg": { "bgKind": "preset", "bgPreset": 6, "padding": 96, "roundness": 24, "borderW": 0, "shadowStrength": 45, "shadowBlur": 60, "shadowDist": 24, "shadowAngle": 90 } },
            { "name": root.t("Neon Menekşe", "Neon Violet"), "cfg": { "bgKind": "preset", "bgPreset": 2, "padding": 88, "roundness": 20, "borderW": 0, "shadowStrength": 48, "shadowBlur": 55, "shadowDist": 22, "shadowAngle": 110 } },
            { "name": root.t("Minimal Koyu", "Minimal Dark"), "cfg": { "bgKind": "solid",  "bgSolid": Qt.rgba(0.043, 0.059, 0.090, 1), "padding": 64, "roundness": 16, "borderW": 1, "shadowStrength": 30, "shadowBlur": 40, "shadowDist": 16, "shadowAngle": 90 } },
            { "name": root.t("Sade Cam", "Frosted Glass"),     "cfg": { "bgKind": "solid",  "bgSolid": Qt.rgba(0.118, 0.161, 0.231, 1), "padding": 72, "roundness": 14, "borderW": 1, "shadowStrength": 25, "shadowBlur": 35, "shadowDist": 12, "shadowAngle": 90 } },
            { "name": root.t("Ham Kırpma", "Raw Crop"),   "cfg": { "bgKind": "none",   "padding": 0,  "roundness": 0,  "borderW": 0, "shadowStrength": 0 } }
        ];
    }
}
