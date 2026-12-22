#!/usr/bin/env bash
set -euo pipefail

# Read-only dependency and session check for Enyxma Shell.
# Exit 0 when all required tools are present; exit 1 otherwise.

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
  C_OK=$'\e[32m' C_WARN=$'\e[33m' C_FAIL=$'\e[31m' C_DIM=$'\e[2m' C_RST=$'\e[0m'
else
  C_OK="" C_WARN="" C_FAIL="" C_DIM="" C_RST=""
fi

IS_TR=0
case "${LC_ALL:-${LANG:-}}" in tr*|TR*) IS_TR=1 ;; esac
t() { if (( IS_TR )); then printf '%s' "$1"; else printf '%s' "$2"; fi; }

FAIL=0
WARN=0
MISSING_REQ=()

ok()   { printf '%s[ OK ]%s %-18s %s\n' "$C_OK"   "$C_RST" "$1" "$2"; }
warn() { printf '%s[WARN]%s %-18s %s\n' "$C_WARN" "$C_RST" "$1" "$2"; WARN=$((WARN + 1)); }
fail() { printf '%s[FAIL]%s %-18s %s\n' "$C_FAIL" "$C_RST" "$1" "$2"; FAIL=$((FAIL + 1)); }

check_req() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$(t "$2" "$3")"
  else
    fail "$1" "$(t "eksik; $4" "missing; $5")"
    [[ " ${MISSING_REQ[*]} " == *" $1 "* ]] || MISSING_REQ+=("$1")
  fi
}

check_opt() {
  if command -v "$1" >/dev/null 2>&1; then
    ok "$1" "$(t "$2" "$3")"
  else
    warn "$1" "$(t "isteğe bağlı; $4" "optional; $5")"
  fi
}

FONT_LIST=""
if command -v fc-list >/dev/null 2>&1; then
  FONT_LIST="$(fc-list : family 2>/dev/null || true)"
fi

check_font() {
  if [[ -z "$FONT_LIST" ]]; then
    warn "font:$1" "$(t "fc-list yok; yazı tipi doğrulanamadı" "fc-list unavailable; cannot verify font")"
    return
  fi
  if grep -qi "$1" <<<"$FONT_LIST"; then
    ok "font:$1" "$(t "$2" "$3")"
  else
    warn "font:$1" "$(t "önerilen; $2" "recommended; $3")"
  fi
}

printf '%s== %s ==%s\n' "$C_DIM" "$(t "Enyxma Shell Teşhis" "Enyxma Shell Doctor")" "$C_RST"

printf '\n%s\n' "$(t "Zorunlu:" "Required:")"
check_req quickshell "Qt 6 / QML kabuk motoru"       "Qt 6 / QML shell runtime"      "kabuk başlamaz"                        "shell will not start"
check_req hyprctl    "Hyprland IPC"                  "Hyprland IPC"                  "çalışma alanları ve ekran kontrolü çalışmaz" "workspaces and display controls fail"
check_req wl-copy    "Wayland pano"                  "Wayland clipboard"             "kopyalama düğmeleri çalışmaz"          "copy buttons fail"
check_req matugen    "Duvar kağıdı renk çıkarımı"    "Wallpaper color extraction"    "duvar kağıdı paleti varsayılana düşer" "wallpaper palette falls back to defaults"

printf '\n%s\n' "$(t "İsteğe bağlı:" "Optional:")"
check_opt wpctl         "PipeWire ses mikseri"       "PipeWire audio mixer"          "ses paneli boş kalır"                  "audio panel stays empty"
check_opt nmcli         "NetworkManager Wi-Fi / VPN" "NetworkManager Wi-Fi / VPN"    "ağ paneli boş kalır"                   "network panel stays empty"
check_opt bluetoothctl  "BlueZ Bluetooth"            "BlueZ Bluetooth"               "bluetooth paneli boş kalır"            "bluetooth panel stays empty"
check_opt hyprsunset    "Gece Işığı kontrolü"        "Night Light Kelvin control"    "gece ışığı işlemez"                    "night light toggle has no effect"
check_opt hypridle      "Otomatik kilit / DPMS"      "Idle lock / DPMS"              "boşta kalma süreleri işlemez"          "idle timers will not apply"
check_opt brightnessctl "Ekran parlaklığı"           "Backlight control"             "parlaklık kaydırıcısı işlemez"         "brightness slider disabled"
check_opt cliphist      "Pano geçmişi"               "Clipboard history"             "pano menüsü boş kalır"                 "clipboard menu empty"
check_opt notify-send   "Masaüstü bildirimleri"      "Desktop notifications"         "harici bildirimler atlanır"            "external alerts skipped"
check_opt qrencode      "Wi-Fi QR paylaşımı"         "Wi-Fi QR sharing"              "QR düğmesi çalışmaz"                   "QR button disabled"
check_opt yt-dlp        "Medya indirici"             "Side-panel media downloader"   "indirme sekmesi çalışmaz"              "download tab cannot fetch"
check_opt enyxma-record "Enyxma Record eklentisi"    "Enyxma Record companion"       "kayıt kapsülü gizlenir — codeberg.org/enyxma/record" "record pill hidden — codeberg.org/enyxma/record"

printf '\n%s\n' "$(t "Yazı Tipleri ve Oturum:" "Fonts & Session:")"
check_font "JetBrainsMono" "Nerd Font simgeleri" "Nerd Font glyphs"
check_font "Inter"         "Arayüz yazı tipi"    "UI sans-serif font"
check_font "Orbitron"      "Solid profil başlıkları" "Solid profile display headers"

if [[ -n "${WAYLAND_DISPLAY:-}" && -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
  ok "session" "$(t "Wayland + Hyprland aktif: ${WAYLAND_DISPLAY}" "Wayland + Hyprland active: ${WAYLAND_DISPLAY}")"
else
  warn "session" "$(t "aktif Hyprland Wayland oturumu dışında" "not inside an active Hyprland Wayland session")"
fi

printf '\n%s\n' "$(t "Özet: $FAIL eksik zorunlu, $WARN uyarı." "Summary: $FAIL failed, $WARN warnings.")"
if (( ${#MISSING_REQ[@]} > 0 )); then
  printf '%s %s\n' "$(t "Eksik zorunlu araçlar:" "Missing required tools:")" "${MISSING_REQ[*]}"
  printf '%s\n' "$(t "Not: quickshell, hyprland ve matugen Fedora'da COPR, Arch'ta AUR veya NixOS Flake ile kurulur." "Note: quickshell, hyprland, and matugen may require COPR on Fedora, AUR on Arch, or the NixOS Flake.")"
fi

(( FAIL == 0 ))
