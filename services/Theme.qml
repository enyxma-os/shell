pragma Singleton
import Quickshell
import QtQuick
import "."

/**
 * Theme — StyleTokens (yüzey/geometri) ve ColorPalette (renk)
 * singleton'larını birleştiren semantik tasarım token cephesi.
 */
Singleton {
    id: root

    // ── Profil ve Palet Özeti ────────────────────────────────────────
    readonly property string styleProfile: StyleTokens.profileId
    readonly property string colorSource: ColorPalette.colorSource
    readonly property string paletteId: ColorPalette.paletteId
    readonly property string preset: StyleTokens.isSolid ? "gotham" : "dynamic"
    readonly property bool isGotham: StyleTokens.isSolid

    // ── Hareket Kontrolü ─────────────────────────────────────────────
    readonly property bool reduceMotion: StyleTokens.reduceMotion
    readonly property int animFast: StyleTokens.animFast
    readonly property int animNormal: StyleTokens.animNormal
    readonly property int animSlow: StyleTokens.animSlow

    function duration(ms) {
        return StyleTokens.duration(ms)
    }

    // ── Yüzeyler ve Arka Planlar ─────────────────────────────────────
    // Solid profilde yüzeyler her palet ve duvar kağıdında derin mat koyu kalır;
    // palet/duvar kağıdı kimliği vurgu ve aktif çizgilerde taşınır.
    readonly property color bgGlass: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidSurface.r, ColorPalette.solidSurface.g, ColorPalette.solidSurface.b, 0.94)
        : Qt.rgba(ColorPalette.surface.r, ColorPalette.surface.g, ColorPalette.surface.b, StyleTokens.glassOpacity)
    readonly property color bgPanel: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidSurface.r, ColorPalette.solidSurface.g, ColorPalette.solidSurface.b, 0.96)
        : Qt.rgba(ColorPalette.surfaceContainer.r, ColorPalette.surfaceContainer.g, ColorPalette.surfaceContainer.b, StyleTokens.panelOpacity)
    readonly property color bgDark: StyleTokens.isSolid ? ColorPalette.solidBg : ColorPalette.background
    readonly property color surface1: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidContainer.r, ColorPalette.solidContainer.g, ColorPalette.solidContainer.b, 0.78)
        : Qt.rgba(ColorPalette.surfaceContainer.r, ColorPalette.surfaceContainer.g, ColorPalette.surfaceContainer.b, StyleTokens.surface1Opacity)
    readonly property color surface2: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidContainerHigh.r, ColorPalette.solidContainerHigh.g, ColorPalette.solidContainerHigh.b, 0.88)
        : Qt.rgba(ColorPalette.surfaceContainerHigh.r, ColorPalette.surfaceContainerHigh.g, ColorPalette.surfaceContainerHigh.b, StyleTokens.surface2Opacity)
    readonly property color surfaceHover: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidContainerHigh.r, ColorPalette.solidContainerHigh.g, ColorPalette.solidContainerHigh.b, 0.95)
        : Qt.rgba(1, 1, 1, 0.10)
    readonly property color surfaceActive: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidContainerHigh.r, ColorPalette.solidContainerHigh.g, ColorPalette.solidContainerHigh.b, 1.0)
        : Qt.rgba(1, 1, 1, 0.16)
    readonly property color scrim: StyleTokens.isSolid
        ? Qt.rgba(0.02, 0.02, 0.03, StyleTokens.scrimOpacity)
        : Qt.rgba(0.0, 0.0, 0.0, StyleTokens.scrimOpacity)

    // ── Kenarlıklar (sakin, göz yormayan ince hatlar) ────────────────
    readonly property int borderWidth: StyleTokens.borderWidth
    readonly property color borderSubtle: StyleTokens.isSolid
        ? Qt.rgba(ColorPalette.solidOutline.r, ColorPalette.solidOutline.g, ColorPalette.solidOutline.b, StyleTokens.borderSubtleAlpha)
        : Qt.rgba(ColorPalette.outlineVariant.r, ColorPalette.outlineVariant.g, ColorPalette.outlineVariant.b, StyleTokens.borderSubtleAlpha)
    readonly property color borderFocus: Qt.rgba(ColorPalette.primary.r, ColorPalette.primary.g, ColorPalette.primary.b, StyleTokens.borderFocusAlpha)
    readonly property color panelBorder: root.borderSubtle

    // ── Metin ve Vurgu Renkleri ──────────────────────────────────────
    readonly property color textPrimary: StyleTokens.isSolid ? ColorPalette.solidFg : ColorPalette.surfaceFg
    readonly property color textSecondary: StyleTokens.isSolid ? ColorPalette.solidVariantFg : ColorPalette.surfaceVariantFg
    readonly property color textMuted: "#475569"
    readonly property color accent: ColorPalette.primary
    readonly property color accentOn: ColorPalette.primaryFg
    readonly property color secondary: ColorPalette.secondary
    readonly property color danger: ColorPalette.danger
    readonly property color success: "#10B981"
    readonly property color warning: "#F59E0B"
    readonly property var chartPalette: [root.accent, root.secondary, root.success, root.warning, "#EC4899", root.danger]

    // ── Geometri, Ölçü ve Yapısal Krom ──────────────────────────────
    readonly property int radiusPanel: StyleTokens.radiusPanel
    readonly property int radiusCard: StyleTokens.radiusCard
    readonly property int radiusWidget: StyleTokens.radiusWidget
    readonly property int radiusButton: StyleTokens.radiusButton
    readonly property int radiusSmall: StyleTokens.radiusSmall
    readonly property int radiusPill: StyleTokens.radiusPill
    readonly property int barMarginTop: StyleTokens.barMarginTop
    readonly property int barMarginSide: StyleTokens.barMarginSide
    readonly property int barHeight: StyleTokens.barHeight
    readonly property int panelTopMargin: StyleTokens.panelTopMargin
    readonly property int panelRightMargin: StyleTokens.panelRightMargin
    readonly property int spacingXS: StyleTokens.spacingXS
    readonly property int spacingSmall: StyleTokens.spacingSmall
    readonly property int spacingMedium: StyleTokens.spacingMedium
    readonly property int spacingLarge: StyleTokens.spacingLarge

    readonly property bool hasTopAccentBar: StyleTokens.hasTopAccentBar
    readonly property bool hasLeftAccentBar: StyleTokens.hasLeftAccentBar
    readonly property bool uppercaseLabels: StyleTokens.uppercaseLabels
    readonly property string closeGlyph: StyleTokens.closeGlyph
    readonly property int sliderThumbWidth: StyleTokens.sliderThumbWidth
    readonly property int sliderThumbHeight: StyleTokens.sliderThumbHeight
    readonly property int sliderThumbRadius: StyleTokens.sliderThumbRadius

    // ── Tipografi ve Arayüz Ölçeği ───────────────────────────────────
    readonly property real uiScale: StyleTokens.uiScale
    function scaled(px) { return StyleTokens.scaled(px) }
    function fontPx(px) { return StyleTokens.fontPx(px) }
    readonly property string fontFamily: StyleTokens.fontFamily
    readonly property string fontDisplay: StyleTokens.fontDisplay
    readonly property string fontMono: StyleTokens.fontMono
    readonly property string fontPanelBody: StyleTokens.fontPanelBody
    readonly property int fontSizeXS: StyleTokens.fontSizeXS
    readonly property int fontSizeSmall: StyleTokens.fontSizeSmall
    readonly property int fontSizeNormal: StyleTokens.fontSizeNormal
    readonly property int fontSizeLarge: StyleTokens.fontSizeLarge
    readonly property int fontSizeXL: StyleTokens.fontSizeXL
    readonly property int fontSizeDisplay: StyleTokens.fontSizeDisplay
    readonly property int iconSm: StyleTokens.iconSm
    readonly property int iconMd: StyleTokens.iconMd
    readonly property int iconLg: StyleTokens.iconLg

    // ── Ekran Alıntısı ve Maket Token'ları ──────────────────────────
    readonly property var mockupSwatches: [accent, "#ffffff", "#111111", "#e23b3b", "#f2c14e", "#5bbf73", "#4f8fe0", "#b06fe0"]
    readonly property color redactSolid: "#121216"
    readonly property var mockupPalette: [
        "#ffffff", "#0B0F17", "#38BDF8", "#F43F5E", "#F59E0B", "#10B981",
        "#6366F1", "#8B5CF6", "#EC4899", "#94A3B8", "#1E293B", "#334155"
    ]
    readonly property var mockupPresets: [
        { "a": "#38BDF8", "b": "#0284C7", "ang": 135 },
        { "a": "#10B981", "b": "#065F46", "ang": 135 },
        { "a": "#8B5CF6", "b": "#3B82F6", "ang": 135 },
        { "a": "#F43F5E", "b": "#BE123C", "ang": 135 },
        { "a": "#F59E0B", "b": "#D97706", "ang": 135 },
        { "a": "#1E293B", "b": "#0F172A", "ang": 135 },
        { "a": "#0B0F17", "b": "#1A2234", "ang": 135 },
        { "a": "#06B6D4", "b": "#3B82F6", "ang": 135 },
        { "a": "#EC4899", "b": "#8B5CF6", "ang": 135 },
        { "a": "#334155", "b": "#1E293B", "ang": 135 },
        { "a": "#0D9488", "b": "#115E59", "ang": 135 },
        { "a": "#18181B", "b": "#27272A", "ang": 135 }
    ]
    readonly property var mockupLooks: [
        { "name": "Enyxma Cyber", "cfg": { "bgKind": "preset", "bgPreset": 0, "padding": 88, "roundness": 20, "borderW": 1, "shadowStrength": 50, "shadowBlur": 50, "shadowDist": 20, "shadowAngle": 90 } },
        { "name": "Derin Uzay",   "cfg": { "bgKind": "preset", "bgPreset": 6, "padding": 96, "roundness": 24, "borderW": 0, "shadowStrength": 45, "shadowBlur": 60, "shadowDist": 24, "shadowAngle": 90 } },
        { "name": "Neon Menekşe", "cfg": { "bgKind": "preset", "bgPreset": 2, "padding": 88, "roundness": 20, "borderW": 0, "shadowStrength": 48, "shadowBlur": 55, "shadowDist": 22, "shadowAngle": 110 } },
        { "name": "Minimal Koyu", "cfg": { "bgKind": "solid",  "bgSolid": "#0B0F17", "padding": 64, "roundness": 16, "borderW": 1, "shadowStrength": 30, "shadowBlur": 40, "shadowDist": 16, "shadowAngle": 90 } },
        { "name": "Sade Cam",     "cfg": { "bgKind": "solid",  "bgSolid": "#1E293B", "padding": 72, "roundness": 14, "borderW": 1, "shadowStrength": 25, "shadowBlur": 35, "shadowDist": 12, "shadowAngle": 90 } },
        { "name": "Ham Kırpma",   "cfg": { "bgKind": "none",   "padding": 0,  "roundness": 0,  "borderW": 0, "shadowStrength": 0 } }
    ]

    // ── Palet Katalogları ────────────────────────────────────────────
    readonly property var curatedPalettes: ColorPalette.curatedPalettes
    readonly property var gothamPalettes: ColorPalette.technicalPalettes
    readonly property var dynamicPalettes: ColorPalette.dynamicPalettes
}
