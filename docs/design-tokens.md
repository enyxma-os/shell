# Enyxma Design Tokens & Theme Schema

Enyxma Shell decouples **surface geometry** from **color palettes** across three QML singletons under `services/`, exposed through a unified semantic facade (`Theme.qml`).

## 1. Architecture Overview

| Singleton | Responsibility | Source of Truth |
| :--- | :--- | :--- |
| `services/StyleTokens.qml` | Surface profile (`solid` / `glass`), radii, bar dimensions, spacing, typography, motion, structural chrome flags | `SettingsState.styleProfile`, `SettingsState.reduceMotion`, `SettingsState.barHeightOffset` |
| `services/ColorPalette.qml` | Semantic color roles (`primary`, `surface`, `outline`, `danger`, etc.), 10 curated palettes, live Matugen file watcher, high-contrast neutral obsidian layers for `solid` | `~/.config/enyxma/colors.json`, `SettingsState.colorSource`, `SettingsState.paletteId` |
| `services/Theme.qml` | Unified semantic facade combining `StyleTokens` and `ColorPalette` for all panels, widgets, and bar components | `StyleTokens` + `ColorPalette` |

### Surface Profiles (`StyleTokens.profileId`)

- **`solid`**: Matte high-contrast obsidian surfaces (`ColorPalette.solid*`), `0 px` sharp corners, docked full-width top bar, `1 px` top/left accent bars, `Orbitron` display headers, segmented OSD, and uppercase labels.
- **`glass`**: Translucent surfaces derived from active palette / wallpaper colors, soft rounded corners (`radiusPanel: 14`, `radiusCard: 10`, `radiusButton: 8`), floating top bar, `Inter` typography, and smooth capsule bars.

### Color Sources (`ColorPalette.colorSource`)

- **`wallpaper`**: Live Matugen extraction from the active wallpaper into `~/.config/enyxma/colors.json` and external app templates (Hyprland, GTK, Kitty, Foot, Starship, btop, Yazi, `hyprlock`).
- **`palette`**: Curated palette selection from `ColorPalette.curatedPalettes` (`auto`, `amber`, `crimson`, `arkham`, `catppuccin`, `tokyonight`, `gruvbox`, `dracula`, `nord`, `kanagawa`), usable with either `solid` or `glass`.

## 2. Hygiene & Leak Rules

- Literal hex colors (`"#..."`) and hardcoded user paths (`/home/...`, `/run/user/...`) are forbidden in `modules/` and `widgets/` (enforced by `just check-leaks`).
- Allowed exceptions: `services/Theme.qml`, `services/ColorPalette.qml`, `services/GeneratedColors.qml`, and `modules/screenshot/**`.
- `color: "transparent"` is allowed only on root `PanelWindow` or click-catcher containers.
- Avoid creating per-profile duplicate panel files. Every panel renders from a single QML file driven by `Theme.*` and `StyleTokens.*`.

## 3. Core Semantic Tokens (`Theme.*`)

### Surfaces & Borders
- `Theme.bgGlass`: Primary top bar and overlay surface
- `Theme.bgPanel`: Elevated popup card background
- `Theme.bgDark`: Deepest backdrop surface
- `Theme.surface1` / `Theme.surface2`: Inner cards, chips, and inputs
- `Theme.surfaceHover` / `Theme.surfaceActive`: Interactive pointer states
- `Theme.borderSubtle` / `Theme.panelBorder` / `Theme.borderFocus`: Calm `1 px` hairlines and focus rings

### Typography & Accents
- `Theme.textPrimary` / `Theme.textSecondary` / `Theme.textMuted`
- `Theme.accent` / `Theme.accentOn` / `Theme.secondary` / `Theme.success` / `Theme.danger`
- `Theme.fontFamily` (`Inter`), `Theme.fontDisplay` (`Orbitron` in Solid, `Inter` in Glass), `Theme.fontMono` (`JetBrainsMono Nerd Font`), `Theme.fontPanelBody`
- `Theme.fontSizeXS` (`9`), `Theme.fontSizeSmall` (`11`), `Theme.fontSizeNormal` (`13`), `Theme.fontSizeLarge` (`16`)

### Geometry & Motion
- `Theme.radiusPanel`, `Theme.radiusCard`, `Theme.radiusWidget`, `Theme.radiusButton`, `Theme.radiusSmall`, `Theme.radiusPill`
- `Theme.spacingXS` (`4`), `Theme.spacingSmall` (`8`), `Theme.spacingMedium` (`12`), `Theme.spacingLarge` (`18`)
- `Theme.animFast` (`150 ms`), `Theme.animNormal` (`240 ms`), `Theme.animSlow` (`350 ms`) — always wrap with `Theme.duration(...)` so `reduceMotion` resolves to `0 ms`.
- Standard easing curve: `Easing.OutQuint`.

## 4. Shared Popup Kit (`widgets/`)

All top-bar popover panels share a single set of primitives:

- `EnyxmaOverlayWindow`: Shared Hyprland Wayland overlay host (`contentComponent`, scrim backdrop, `Escape` dismissal, focus grab, top-right or custom anchoring).
- `EnyxmaPopupCard`: Profile-aware card shell with `Theme.bgPanel`, `Theme.panelBorder`, `Theme.radiusPanel`, and optional `StyleTokens.hasTopAccentBar`.
- `EnyxmaPanelHeader`: Standardized panel title, icon, subtitle, optional action slot, and close button (`Theme.closeGlyph`).
- `EnyxmaSlider`: Unified slider track and profile-aware thumb (`StyleTokens.sliderThumbWidth` / `sliderThumbRadius`).
