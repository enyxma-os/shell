pragma Singleton
import Quickshell
import QtQuick
import "."

/**
 * StyleTokens — evrensel yüzey ve geometri token'ları.
 *
 * Renk bilgisi taşımaz; tüm renkler ColorPalette singleton'ından gelir.
 * Profil kimliği SettingsState.styleProfile üzerinden okunur:
 *   - "solid" : opak mat koyu yüzey, 0 px keskin köşeler, kenara yaslı bar
 *   - "glass" : yarı saydam buzlu cam yüzey, yumuşak köşeler, yüzen bar
 */
Singleton {
    id: root

    readonly property string profileId: (SettingsState.styleProfile === "solid" || SettingsState.styleProfile === "sharp") ? "solid" : "glass"
    readonly property bool isSolid: root.profileId === "solid"
    readonly property bool isSharp: root.isSolid
    readonly property string profileLabel: root.isSolid ? "Solid" : "Glass"

    readonly property var profiles: [
        {
            id: "solid",
            nameTr: "Solid",
            nameEn: "Solid",
            descTr: "Mat koyu yüzey, 0 px köşe, kenara yaslı düz çubuk",
            descEn: "Matte dark surface, 0 px corners, docked flat bar"
        },
        {
            id: "glass",
            nameTr: "Glass",
            nameEn: "Glass",
            descTr: "Yarı saydam cam yüzey, yumuşak köşe, yüzen çubuk",
            descEn: "Translucent glass surface, soft corners, floating bar"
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
    readonly property int radiusPanel: root.isSolid ? 0 : 14
    readonly property int radiusCard: root.isSolid ? 0 : 10
    readonly property int radiusWidget: root.radiusCard
    readonly property int radiusButton: root.isSolid ? 0 : 8
    readonly property int radiusSmall: root.isSolid ? 0 : 6
    readonly property int radiusPill: root.isSolid ? 0 : 999

    readonly property int sliderThumbWidth: root.isSolid ? 8 : 14
    readonly property int sliderThumbHeight: 14
    readonly property int sliderThumbRadius: root.isSolid ? 0 : 7

    // ── Yapısal Yüzey ve Krom Kuralları ──────────────────────────────
    readonly property bool hasTopAccentBar: root.isSolid
    readonly property bool hasLeftAccentBar: root.isSolid
    readonly property bool uppercaseLabels: root.isSolid
    readonly property bool osdSegmented: root.isSolid
    readonly property bool clockStacked: root.isSolid
    readonly property string workspaceStyle: root.isSolid ? "cells" : "pills"
    readonly property string barMode: root.isSolid ? "docked" : "floating"
    readonly property string closeGlyph: root.isSolid ? "×" : "✕"

    // ── Üst Çubuk ve Açılır Panel Ölçüleri ───────────────────────────
    readonly property real uiScale: SettingsState.uiScale
    function scaled(px) {
        return Math.max(1, Math.round(px * root.uiScale))
    }
    function fontPx(px) {
        var floor = root.uiScale < 1.0 ? 10 : 11
        return Math.max(floor, Math.round(px * root.uiScale))
    }

    readonly property int barMarginTop: root.isSolid ? 0 : 4
    readonly property int barMarginSide: root.isSolid ? 0 : 8
    readonly property int barHeight: Math.round((root.isSolid ? 34 : 36) * Math.max(1.0, root.uiScale)) + SettingsState.barHeightOffset
    readonly property int panelTopMargin: root.isSolid
        ? (root.barHeight + 8)
        : (root.barHeight + root.barMarginTop + 8)
    readonly property int panelRightMargin: root.isSolid ? 8 : 12

    readonly property int panelWidthCompact: root.scaled(368)
    readonly property int panelWidthStandard: root.scaled(396)
    readonly property int panelWidthWide: root.scaled(440)

    // ── Boşluk Ölçeği ────────────────────────────────────────────────
    readonly property int spacingXS: 4
    readonly property int spacingSmall: 8
    readonly property int spacingMedium: 12
    readonly property int spacingLarge: 18

    function space(px) {
        return Math.round(px)
    }

    // ── Tipografi ve İkon Merdiveni (Evrensel Enyxma Standardı) ──────
    readonly property string fontFamily: "Inter"
    readonly property string fontDisplay: root.isSolid ? "Orbitron" : "Inter"
    readonly property string fontMono: "JetBrainsMono Nerd Font"
    readonly property string fontPanelBody: root.isSolid ? root.fontMono : root.fontFamily
    readonly property int fontSizeXS: root.fontPx(11)
    readonly property int fontSizeSmall: root.fontPx(12)
    readonly property int fontSizeNormal: root.fontPx(13)
    readonly property int fontSizeLarge: root.fontPx(16)
    readonly property int fontSizeXL: root.fontPx(20)
    readonly property int fontSizeDisplay: root.fontPx(28)
    readonly property int iconSm: root.scaled(15)
    readonly property int iconMd: root.scaled(18)
    readonly property int iconLg: root.scaled(22)

    // ── Yüzey Opaklıkları ve Etkileşim Katmanları ────────────────────
    readonly property real glassOpacity: 0.82
    readonly property real panelOpacity: 0.95
    readonly property real surface1Opacity: 0.50
    readonly property real surface2Opacity: 0.70
    readonly property real scrimOpacity: root.isSolid ? 0.88 : 1.0
    readonly property real borderSubtleAlpha: root.isSolid ? 0.72 : 0.24
    readonly property real borderFocusAlpha: 0.55

    // ── Profil Varsayılan Hyprland Geometrisi ────────────────────────
    readonly property int defaultHyprRounding: root.isSolid ? 0 : 8
    readonly property int defaultHyprGapsIn: 4
    readonly property int defaultHyprGapsOut: 8
    readonly property int defaultHyprBorderSize: 2
}
