#!/usr/bin/env bash
# Instala JetBrainsMono Nerd Font en ~/.local/share/fonts (sin rpm-ostree ni reinicio)
set -euo pipefail
DEST="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMonoNerd"
if fc-list : family | grep "JetBrainsMono Nerd Font" >/dev/null; then
    echo "JetBrainsMono Nerd Font ya está instalada"; exit 0
fi
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsSL -o "$TMP/f.tar.xz" \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
mkdir -p "$DEST"
tar -xJf "$TMP/f.tar.xz" -C "$DEST" --wildcards '*.ttf'
fc-cache -f "$DEST" >/dev/null
echo "instalada en $DEST"
