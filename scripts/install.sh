#!/usr/bin/env bash
# Enyxma Shell — Evrensel XDG / PREFIX kurulum betiği.
# Hiçbir dağıtım paket yöneticisine (dnf/pacman/apt/nix) dokunmaz;
# yalnızca repo ikililerini $PREFIX/bin (varsayılan ~/.local/bin) altına bağlar.
set -euo pipefail

SCRIPT_REAL="$(readlink -f "$0" 2>/dev/null || printf '%s' "$0")"
REPO_DIR="$(cd "$(dirname "$SCRIPT_REAL")/.." && pwd)"
PREFIX="${PREFIX:-$HOME/.local}"
BIN_DIR="$PREFIX/bin"

echo "== Enyxma Shell Evrensel Kurulum =="
echo "Kaynak : $REPO_DIR"
echo "Hedef  : $BIN_DIR"
echo ""

if [ -x "$REPO_DIR/scripts/doctor.sh" ]; then
  if ! bash "$REPO_DIR/scripts/doctor.sh"; then
    echo ""
    echo "Kurulum durduruldu: yukarıdaki zorunlu bağımlılıkları sistem paket yöneticinizle kurup tekrar deneyin." >&2
    exit 1
  fi
fi

mkdir -p "$BIN_DIR"
for tool in "$REPO_DIR"/bin/enyxma-*; do
  [ -f "$tool" ] || continue
  chmod +x "$tool"
  ln -sf "$tool" "$BIN_DIR/$(basename "$tool")"
done

if [ ! -f "$HOME/.config/enyxma/colors.json" ]; then
  WP="$REPO_DIR/assets/wallpapers/enyxma-obsidian-monolith.jpg"
  if [ -f "$WP" ]; then
    ENYXMA_SHELL_DIR="$REPO_DIR" "$BIN_DIR/enyxma-theme-apply" image "$WP" glass || true
  fi
fi

echo ""
echo "Kurulum tamamlandı."
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "Not: $BIN_DIR dizinini kabuk PATH ayarınıza ekleyin." ;;
esac
echo "Başlatmak için: enyxma-shell  (veya: qs -c enyxma)"
