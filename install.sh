#!/usr/bin/env bash
# Enlaza los archivos de este repo en ~/.config y recarga sway
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

enlazar() {  # enlazar <origen> <destino>
    mkdir -p "$(dirname "$2")"
    ln -sfn "$1" "$2"
    echo "enlazado: $2"
}

# Fuente con iconos para la barra
"$REPO/scripts/fuentes.sh"

# Sway: fragmentos en config.d (los incluye /etc/sway/config)
# 50-swayfx.conf solo si el compositor es SwayFX (ver scripts/swayfx.sh)
for f in "$REPO"/config.d/*.conf; do
    if [[ "$(basename "$f")" == *swayfx* ]] && [[ "$(sway --version 2>/dev/null)" != *[Ss]way[Ff][Xx]* ]]; then
        rm -f "$CFG/sway/config.d/$(basename "$f")"
        echo "omitido (sin SwayFX): $(basename "$f")"
        continue
    fi
    enlazar "$f" "$CFG/sway/config.d/$(basename "$f")"
done

# Waybar: se enlaza la carpeta entera, porque los diseños se incluyen entre sí
# (comun.jsonc, @import "comun.css") y cambiar.sh vive dentro
if [ -d "$CFG/waybar" ] && [ ! -L "$CFG/waybar" ]; then
    find "$CFG/waybar" -maxdepth 1 -type l -delete
    rmdir "$CFG/waybar" 2>/dev/null || mv "$CFG/waybar" "$CFG/waybar.bak.$(date +%s)"
fi
enlazar "$REPO/waybar" "$CFG/waybar"

# Rofi
for f in config.rasi teto.rasi; do
    enlazar "$REPO/rofi/$f" "$CFG/rofi/$f"
done

# Tema GTK (Thunar y demás aplicaciones GTK3/GTK4)
enlazar "$REPO/gtk/gtk-3.0.css" "$CFG/gtk-3.0/gtk.css"
enlazar "$REPO/gtk/gtk-4.0.css" "$CFG/gtk-4.0/gtk.css"

# Modo oscuro para las aplicaciones
"$REPO/scripts/modo-oscuro.sh"

# Zsh + oh-my-zsh (instalar el paquete y cambiar el shell piden contraseña: ver el script)
"$REPO/scripts/zsh.sh"

# Recarga sway (también reinicia la barra)
if [ -n "${SWAYSOCK:-}" ]; then
    swaymsg reload >/dev/null && echo "sway recargado"
    # Los márgenes y bordes del config solo afectan a espacios/ventanas nuevos:
    # aplícalos también a lo que ya está abierto
    swaymsg gaps inner all set 8 >/dev/null
    swaymsg gaps outer all set 4 >/dev/null
    swaymsg '[tiling] border pixel 2' >/dev/null 2>&1 || true
    swaymsg '[floating] border pixel 2' >/dev/null 2>&1 || true
fi
