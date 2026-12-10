# Enyxma Shell

> **Language:** **English** | [Türkçe](./README.tr.md)

Dual-theme desktop shell for Hyprland written in Quickshell and Qt 6 QML.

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

Enyxma Shell only reads and writes `~/.config/enyxma/` and `~/.local/share/enyxma-shell/`. It does not touch your Hyprland or terminal configs.

```bash
git clone https://codeberg.org/enyxma/shell ~/.config/quickshell/enyxma
cd ~/.config/quickshell/enyxma
./scripts/doctor.sh
quickshell -p ./shell.qml
```

`scripts/doctor.sh` is read-only. If anything is marked `[FAIL]`, it prints the missing tool and the install command for your package manager.

## Features

- **Dual Themes:** Gotham 2.0 with Amber, Crimson Noir, and Arkham palettes; Dynamic Matugen with live wallpaper color sync across Hyprland, GTK, Kitty, Foot, Starship, btop, Yazi, and `hyprlock`.
- **Settings — `SUPER + I`:** 7 tabs covering Overview, Appearance, Top Bar, Display, Keyboard & Mouse, NixOS & Maintenance, and System. Persists to `~/.config/enyxma/settings.json` and applies Hyprland changes live via `hyprctl eval`.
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
| `matugen` | Required | Dynamic theme stays on fallback colors |
| `JetBrainsMono Nerd Font`, `Inter`, `Orbitron` | Recommended | Icons or headers fall back to system fonts |
| `wpctl` | Optional | Audio mixer stays empty |
| `nmcli`, `qrencode` | Optional | Network panel or Wi-Fi QR stays unavailable |
| `bluetoothctl` | Optional | Bluetooth panel stays empty |
| `hyprsunset`, `hypridle`, `brightnessctl` | Optional | Night Light, idle timers, or backlight slider disabled |
| `cliphist`, `notify-send`, `yt-dlp` | Optional | Clipboard history, alerts, or media downloader disabled |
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
