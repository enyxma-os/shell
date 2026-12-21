pragma Singleton
import Quickshell
import QtQuick
import "."

/**
 * StyleTokens — tema adından bağımsız geometri, yüzey, tipografi ve hareket token'ları.
 *
 * Renk bilgisi taşımaz; tüm renkler ColorPalette singleton'ından gelir.
 * Profil kimliği SettingsState.styleProfile üzerinden okunur:
 *   - "sharp"   : keskin 0 px köşeler, kenara yaslı bar, üst vurgu şeridi
 *   - "rounded" : yuvarlatılmış köşeler, yüzen cam bar, yumuşak kartlar
 */
Singleton {
    id: root

    readonly property string profileId: (SettingsState.styleProfile === "sharp") ? "sharp" : "rounded"
    readonly property bool isSharp: root.profileId === "sharp"

    readonly property var profiles: [
        {
            id: "sharp",
            nameTr: "Keskin",
            nameEn: "Sharp",
            descTr: "0 px köşe, kenara yaslı çubuk, teknik çizgi dili",
            descEn: "0 px corners, docked bar, technical hairline chrome"
        },
        {
            id: "rounded",
            nameTr: "Yuvarlatılmış",
            nameEn: "Rounded",
            descTr: "Yumuşak köşeler, yüzen cam çubuk, katmanlı kartlar",
            descEn: "Soft corners, floating glass bar, layered cards"
        }
    ]

    // ── Hareket ve Animasyon ─────────────────────────────────────────
    readonly property bool reduceMotion: SettingsState.reduceMotion
    readonly property int animFast: 150
    readonly property int animNormal: 240
    readonly property int animSlow: 350

    function duration(ms) {
        return root.reduceMotion ? 0 : Math.max(0, Math.round(ms))
    }

    // ── Geometri ve Yarıçaplar ───────────────────────────────────────
    readonly property int borderWidth: 1
    readonly property int radiusPanel: root.isSharp ? 0 : 14
    readonly property int radiusCard: root.isSharp ? 0 : 10
    readonly property int radiusWidget: root.radiusCard
    readonly property int radiusButton: root.isSharp ? 0 : 8
    readonly property int radiusSmall: root.isSharp ? 0 : 6
    readonly property int radiusPill: root.isSharp ? 0 : 999

    readonly property int sliderThumbWidth: root.isSharp ? 8 : 14
    readonly property int sliderThumbHeight: 14
    readonly property int sliderThumbRadius: root.isSharp ? 0 : 7

    // ── Yapısal Yüzey ve Krom Kuralları ──────────────────────────────
    readonly property bool hasTopAccentBar: root.isSharp
    readonly property bool hasLeftAccentBar: root.isSharp
    readonly property bool uppercaseLabels: root.isSharp
    readonly property bool osdSegmented: root.isSharp
    readonly property bool clockStacked: root.isSharp
    readonly property string workspaceStyle: root.isSharp ? "cells" : "pills"
    readonly property string barMode: root.isSharp ? "docked" : "floating"
    readonly property string closeGlyph: root.isSharp ? "×" : "✕"

    // ── Üst Çubuk ve Açılır Panel Ölçüleri ───────────────────────────
    readonly property int barMarginTop: root.isSharp ? 0 : 4
    readonly property int barMarginSide: root.isSharp ? 0 : 8
    readonly property int barHeight: (root.isSharp ? 34 : 36) + SettingsState.barHeightOffset
    readonly property int panelTopMargin: root.isSharp
        ? (root.barHeight + 8)
        : (root.barHeight + root.barMarginTop + 8)
    readonly property int panelRightMargin: root.isSharp ? 8 : 12

    readonly property int panelWidthCompact: 360
    readonly property int panelWidthStandard: 384
    readonly property int panelWidthWide: 428

    // ── Boşluk Ölçeği ────────────────────────────────────────────────
    readonly property int spacingXS: 4
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 12
    readonly property int spacingLarge: 18

    function space(px) {
        return Math.round(px)
    }

    // ── Tipografi ────────────────────────────────────────────────────
    readonly property string fontFamily: "Inter"
    readonly property string fontDisplay: root.isSharp ? "Orbitron" : "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"
    readonly property string fontPanelBody: root.isSharp ? root.fontMono : root.fontFamily
    readonly property int fontSizeXS: 9
    readonly property int fontSizeSmall: 11
    readonly property int fontSizeNormal: 13
    readonly property int fontSizeLarge: 16

    // ── Yüzey Opaklıkları ve Etkileşim Katmanları ────────────────────
    readonly property real glassOpacity: 0.82
    readonly property real panelOpacity: 0.95
    readonly property real surface1Opacity: 0.50
    readonly property real surface2Opacity: 0.70
    readonly property real scrimOpacity: root.isSharp ? 0.88 : 1.0
    readonly property real borderSubtleAlpha: root.isSharp ? 0.65 : 0.20
    readonly property real borderFocusAlpha: 0.60

    // ── Profil Varsayılan Hyprland Geometrisi ────────────────────────
    readonly property int defaultHyprRounding: root.isSharp ? 0 : 8
    readonly property int defaultHyprGapsIn: 4
    readonly property int defaultHyprGapsOut: 8
    readonly property int defaultHyprBorderSize: 2
}
