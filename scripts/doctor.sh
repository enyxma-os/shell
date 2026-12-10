#!/usr/bin/env bash
set -euo pipefail

# Read-only dependency and session check for Enyxma Shell.
# Exit 0 when all required tools are present; exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

FAIL=0
WARN=0
MISSING_REQ=()
MISSING_OPT=()

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$2"
  else
    fail "$1" "missing; $3"
    MISSING_REQ+=("$4")
  fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$2"
  else
    warn "$1" "optional; $3"
    MISSING_OPT+=("$4")
  fi
}

FONT_LIST=""
if command -v fc-list >/dev/null 2>&1; then
  FONT_LIST="$(fc-list : family 2>/dev/null || true)"
fi

check_font() {
  if [[ -z "$FONT_LIST" ]]; then
    warn "font:$1" "fc-list unavailable; cannot verify font"
    return
  fi
  if grep -qi "$1" <<<"$FONT_LIST"; then
    ok "font:$1" "$2"
  else
    warn "font:$1" "recommended; $2"
  fi
}

print_install_hint() {
  local label="$1"; shift
  local pkgs=("$@")
  (( ${#pkgs[@]} == 0 )) && return
  if command -v pacman >/dev/null 2>&1; then
    printf '  %s (Arch):   sudo pacman -S %s\n' "$label" "${pkgs[*]}"
  elif command -v dnf >/dev/null 2>&1; then
    printf '  %s (Fedora): sudo dnf install %s\n' "$label" "${pkgs[*]}"
  elif command -v apt-get >/dev/null 2>&1; then
    printf '  %s (Debian): sudo apt install %s\n' "$label" "${pkgs[*]}"
  elif command -v nix >/dev/null 2>&1; then
    printf '  %s (Nix):    use the NixOS/HM flake module or nix shell nixpkgs#...\n' "$label"
  else
    printf '  %s packages: %s\n' "$label" "${pkgs[*]}"
  fi
}

printf '%s== Enyxma Shell Doctor ==%s\n' "$C_DIM" "$C_RST"

printf '\nRequired:\n'
check_req quickshell "Qt 6 / QML shell runtime"      "shell will not start"                 quickshell
check_req hyprctl    "Hyprland IPC"                  "workspaces and display controls fail" hyprland
check_req wl-copy    "Wayland clipboard"             "copy buttons fail"                    wl-clipboard
check_req matugen    "Wallpaper color extraction"    "dynamic theme stays static"           matugen

printf '\nOptional:\n'
check_opt wpctl         "PipeWire audio mixer"        "audio panel stays empty"         wireplumber
check_opt nmcli         "NetworkManager Wi-Fi / VPN"  "network panel stays empty"       networkmanager
check_opt bluetoothctl  "BlueZ Bluetooth"             "bluetooth panel stays empty"     bluez
check_opt hyprsunset    "Night Light Kelvin control"  "night light toggle has no effect" hyprsunset
check_opt hypridle      "Idle lock / DPMS"            "idle timers will not apply"      hypridle
check_opt brightnessctl "Backlight control"           "brightness slider disabled"      brightnessctl
check_opt cliphist      "Clipboard history"           "clipboard menu empty"            cliphist
check_opt notify-send   "Desktop notifications"       "external alerts skipped"         libnotify
check_opt qrencode      "Wi-Fi QR sharing"            "QR button disabled"              qrencode
check_opt yt-dlp        "Side-panel media downloader" "download tab cannot fetch"       yt-dlp
check_opt enyxma-record "Top-bar screen recorder"     "record pill hidden"              enyxma-record

printf '\nFonts & Session:\n'
check_font "JetBrainsMono" "Nerd Font glyphs"
check_font "Inter"         "UI sans-serif font"
check_font "Orbitron"      "Gotham display headers"

if [[ -n "${WAYLAND_DISPLAY:-}" && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "Wayland + Hyprland active: ${WAYLAND_DISPLAY}"
else
  warn "session" "not inside an active Hyprland Wayland session"
fi

printf '\nSummary: %d failed, %d warnings.\n' "$FAIL" "$WARN"
if (( ${#MISSING_REQ[@]} > 0 || ${#MISSING_OPT[@]} > 0 )); then
  printf '\nSuggested next step (read-only hint; nothing was installed):\n'
  print_install_hint "Required" "${MISSING_REQ[@]}"
  print_install_hint "Optional" "${MISSING_OPT[@]}"
fi

(( FAIL == 0 ))
