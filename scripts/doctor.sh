#!/usr/bin/env bash
set -euo pipefail

# Read-only, distro-agnostic preflight check for Enyxma Shell.
# Exit 0 when all required dependencies are present (warnings allowed); exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

FAIL=0
WARN=0

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then ok "$1" "$2"; else fail "$1" "missing — $2"; fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then ok "$1" "$2"; else warn "$1" "optional — $2"; fi
}

FONT_LIST=""
if command -v fc-list >/dev/null 2>&1; then
  FONT_LIST="$(fc-list : family 2>/dev/null || true)"
fi

check_font() {
  if [[ -z "$FONT_LIST" ]]; then
    warn "font:$1" "fc-list not found or empty; cannot verify font"
    return
  fi
  if grep -qi "$1" <<<"$FONT_LIST"; then
    ok "font:$1" "$2"
  else
    warn "font:$1" "recommended — $2"
  fi
}

printf '%s== Enyxma Shell Doctor ==%s\n' "$C_DIM" "$C_RST"

printf '\nRequired:\n'
check_req quickshell "Qt 6 / QML desktop shell runtime"
check_req hyprctl    "Hyprland IPC and live display/window settings"
check_req wl-copy    "Wayland clipboard (wl-clipboard)"
check_req matugen    "Dynamic wallpaper color extraction"

printf '\nOptional (features degrade gracefully if missing):\n'
check_opt wpctl         "PipeWire / WirePlumber audio mixer"
check_opt nmcli         "NetworkManager Wi-Fi and VPN panel"
check_opt bluetoothctl  "BlueZ Bluetooth manager"
check_opt hyprsunset    "Night Light Kelvin control"
check_opt hypridle      "Idle lock and DPMS automation"
check_opt brightnessctl "Backlight brightness control"
check_opt cliphist      "Clipboard history menu"
check_opt notify-send   "Desktop notification bridge (libnotify)"
check_opt qrencode      "Wi-Fi QR code sharing"
check_opt yt-dlp        "Side-panel media downloader"
check_opt enyxma-record "Top-bar screen recorder plugin"

printf '\nFonts & Session:\n'
check_font "JetBrainsMono" "Nerd Font monospace icons and glyphs"
check_font "Inter"         "Primary UI sans-serif font"
check_font "Orbitron"      "Gotham theme display headers"

if [[ -n "${WAYLAND_DISPLAY:-}" && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "Wayland + Hyprland detected (${WAYLAND_DISPLAY})"
else
  warn "session" "not inside an active Hyprland Wayland session"
fi

printf '\nSummary: %d failed, %d warnings.\n' "$FAIL" "$WARN"
(( FAIL == 0 ))
