# Enyxma Shell

> **Language:** **English** | [Türkçe](./README.tr.md)

Adaptive Solid & Glass desktop shell for Hyprland written in Quickshell and Qt 6 QML.

## Install

### NixOS Flake

All runtime binaries and fonts are wrapped automatically. Add the flake input:

```nix
inputs.enyxma-shell.url = "git+https://codeberg.org/enyxma/shell";
```

NixOS module:

```nix
imports = [ inputs.enyxma-shell.nixosModules.default ];
enyxma.shell.enable = true;
```

Home Manager module:

```nix
imports = [ inputs.enyxma-shell.homeManagerModules.default ];
enyxma.shell.enable = true;
```

### Other Linux Distributions

Enyxma Shell stores its state in `~/.config/enyxma/` and `~/.local/share/enyxma-shell/`. When Matugen theme sync runs, `enyxma-theme-apply` also writes symlink-safe theme files for Hyprland, GTK, Kitty, Foot, Starship, btop, Yazi, and `hyprlock` (never clobbering Nix-managed symlinks). Note: workspace/overview actions currently target Hyprland 0.56+ with `hyprland-lua` (`hl.dsp.*`).

```bash
git clone --depth 1 https://codeberg.org/enyxma/shell ~/.config/quickshell/enyxma && \
  ~/.config/quickshell/enyxma/scripts/install.sh && \
  enyxma-shell
```

`scripts/install.sh` never invokes any distro package manager; it runs `scripts/doctor.sh` first, symlinks `bin/enyxma-*` into `$PREFIX/bin` (`~/.local/bin` by default), and initializes the theme safely.

## Features

- **Adaptive Theme Engine & UI Scale:** Independent **Solid** (matte obsidian, `0 px` corners, docked bar) and **Glass** (translucent surfaces, soft corners, floating bar) surface profiles paired with 10 curated palettes or live Matugen wallpaper color sync across Hyprland, GTK, Kitty, Foot, Starship, btop, Yazi, and `hyprlock`, plus a global shell **UI Scale** (`90% / 100% / 115% / 125%`) that adjusts typography and icons without scaling apps or games.
- **Settings — `SUPER + I`:** 7 tabs covering System Overview, Appearance, Top Bar, Plugins, Display & Input, Power & Notifications, and System (with zero-sudo Hardware & Service Watchdog for NVMe SMART, thermals, disk pressure & failed systemd units, live `enyxma doctor` health grid, flake input freshness, NixOS Time Machine with `nvd` generation diffs & guided cleanup, and a 4-step Welcome Wizard). Persists to `~/.config/enyxma/settings.json` (`schemaVersion: 2`) and applies Hyprland changes live via `hyprctl eval`.
- **Workspace Overview — `SUPER + Tab`:** Lazy-loaded full-screen workspace & window expo with hardware `ScreencopyView` previews, drag-and-drop window transfer between workspaces, keyboard navigation (`Tab`/arrows/`1..9`), middle-click close, and `special:magic` access.
- **Enyxma Island Cockpit:** Optional built-in morphing top-center notch (`LazyLoader`, 0 MB when disabled) with live activity pills (media + 8-bar CAVA + active Pomodoro/Stopwatch + active Scene badge), live morphing hardware OSD for volume & brightness, smart drop-down notifications, labeled 1-click **Translate** & **Lens** quick pills, a tactile Hardware Control Cockpit (live audio/DDC brightness sliders, power profiles, DND, Night Light, Keep Awake, Record), bottom Scene switcher strip, and a 5-tab cockpit (`Cockpit`, `Media` with 24-band live PipeWire CAVA, `Timer`/Stopwatch, `Clipboard` with `#HEX` color swatches, and `Calendar`).
- **Enyxma Scene Modes — `SUPER + G` / `SUPER + ALT + G`:** Unified 1-click desktop scene engine (**Work · Gaming · Focus · Cinema**) coordinating Hyprland low-latency/VRR/dimming, `powerprofilesctl`, Do Not Disturb, `hypridle` Keep Awake, and Pomodoro — with automatic snapshot & exact restore on return to Work.
- **Enyxma Lens & Screen Translate — `SUPER + SHIFT + O` / `SUPER + ALT + T`:** Screen intelligence integrated into `enyxma-shot` — RapidOCR `PP-OCRv6` ONNX scene-text extraction, 1-step screen translation (fast online translate and local Ollama AI explanations), `zbarimg` QR/barcode decoding with 1-click URL open, and pixel/5-color palette extraction (`HEX`/`RGB`/`HSL`).
- **Enyxma Kit — `SUPER + K`:** Lazy-loaded shortcut browser, command book with favorites, and offline utilities for passwords, UUID v4, JSON formatting, Base64/URL, and `chmod`/color conversion.
- **Desktop Panels:** System/GPU/NVMe telemetry, PipeWire mixer, NetworkManager with Wi-Fi QR sharing, BlueZ manager, Calendar & Weather, Notification Center, OmniLauncher with inline calculator, Wallpaper Picker with favorites/shuffle/palettes, and Desktop right-click menu.
- **Local Plugins:** Drop a `manifest.json` and `Main.qml` into `~/.config/enyxma/plugins/<name>/` and enable it under Settings -> System.
- **App Isolation:** `enyxma-launch` starts apps inside `uwsm app` or `systemd-run --user --scope` so windows survive shell restarts.

## Dependencies

| Binary / Font | Level | If missing |
| :--- | :--- | :--- |
| `quickshell` | Required | Shell will not start |
| `hyprctl` | Required | Workspaces and display controls fail |
| `wl-copy` | Required | Copy actions fail |
| `matugen` | Required | Wallpaper palette stays on fallback colors |
| `JetBrainsMono Nerd Font`, `Inter`, `Orbitron` | Recommended | Icons or headers fall back to system fonts |
| `wpctl` | Optional | Audio mixer stays empty |
| `nmcli`, `qrencode` | Optional | Network panel or Wi-Fi QR stays unavailable |
| `bluetoothctl` | Optional | Bluetooth panel stays empty |
| `hyprsunset`, `hypridle`, `brightnessctl` | Optional | Night Light, idle timers, or backlight slider disabled |
| `cliphist`, `notify-send`, `yt-dlp` | Optional | Clipboard history, alerts, or media downloader disabled |
| `python3` + `rapidocr`, `zbarimg` | Optional | Offline Enyxma Lens OCR and QR scanning unavailable (bundled in Nix flake) |
| `cava` | Optional | Live 24-band PipeWire audio spectrum inside Enyxma Island disabled (bundled in Nix flake) |
| `enyxma-record` | Optional | Top-bar recording capsule hidden |

## Local Plugin Manifest

```json
{
  "id": "example-plugin",
  "name": "Example Widget",
  "description": "Short description",
  "slot": "bar",
  "entry": "Main.qml"
}
```

## Development

```bash
just doctor                # Read-only dependency check
nix develop -c just verify # Static gates and qmllint
nix develop -c just run    # Launch from local checkout
```

## License

GPL-3.0-or-later — [LICENSE](./LICENSE)
