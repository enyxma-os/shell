// Geriye dönük uyumluluk köprüsü — canlı renkler artık tek merkez olan
// ColorPalette singleton'ından, profil durumu ise StyleTokens/SettingsState'ten okunur.
pragma Singleton
import Quickshell
import QtQuick
import "."

Singleton {
    id: root

    readonly property string preset: StyleTokens.isSharp ? "gotham" : "dynamic"
    readonly property string gothamTone: (ColorPalette.paletteId === "crimson" || ColorPalette.paletteId === "arkham")
        ? ColorPalette.paletteId
        : "amber"

    readonly property color primary: ColorPalette.primary
    readonly property color primaryFg: ColorPalette.primaryFg
    readonly property color primaryContainer: ColorPalette.primaryContainer
    readonly property color primaryContainerFg: ColorPalette.primaryContainerFg

    readonly property color secondary: ColorPalette.secondary
    readonly property color secondaryFg: ColorPalette.secondaryFg
    readonly property color tertiary: ColorPalette.tertiary
    readonly property color tertiaryFg: ColorPalette.tertiaryFg

    readonly property color background: ColorPalette.background
    readonly property color backgroundFg: ColorPalette.backgroundFg
    readonly property color surface: ColorPalette.surface
    readonly property color surfaceFg: ColorPalette.surfaceFg
    readonly property color surfaceContainer: ColorPalette.surfaceContainer
    readonly property color surfaceContainerHigh: ColorPalette.surfaceContainerHigh
    readonly property color surfaceVariantFg: ColorPalette.surfaceVariantFg

    readonly property color outline: ColorPalette.outline
    readonly property color outlineVariant: ColorPalette.outlineVariant

    readonly property color danger: ColorPalette.danger
    readonly property color dangerFg: ColorPalette.dangerFg

    function setPreset(name) {
        SettingsState.setStyleProfile((name === "gotham" || name === "sharp" || name === "solid") ? "solid" : "glass", true)
    }

    function setGothamTone(tone) {
        var t = String(tone || "").trim().toLowerCase()
        if (t !== "crimson" && t !== "arkham") t = "amber"
        SettingsState.setColorPalette("palette", t, true)
    }

    function gothamToneColor(tone) {
        return ColorPalette.accentForPalette(tone)
    }

    function reload() {
        ColorPalette.reload()
    }
}
