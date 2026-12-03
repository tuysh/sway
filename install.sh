#!/usr/bin/env bash
# Enlaza los archivos de este repo en ~/.config y recarga sway
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

enlazar() {  # enlazar <origen> <destino>  (un archivo propio en el destino se guarda como .bak)
    mkdir -p "$(dirname "$2")"
    if [ -e "$2" ] && [ ! -L "$2" ]; then
        mv "$2" "$2.bak.$(date +%s)"
        echo "copia de seguridad: $2.bak.*"
    fi
    ln -sfn "$1" "$2"
    echo "enlazado: $2"
}

# Fuente con iconos para la barra
"$REPO/scripts/fuentes.sh"

# Cursor Bibata Modern Ice: sway (40-apariencia.conf), GTK (modo-oscuro.sh) y, para las
# aplicaciones X11, el tema «default» que hereda de él
"$REPO/scripts/cursor.sh"
enlazar "$REPO/cursor/index.theme" "$DATA/icons/default/index.theme"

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

# Guiones que usa la config: bloqueo (Super+Escape), notificaciones (Super+Shift+N) y el
# vigilante de ventanas emergentes (45-flotantes.conf)
for f in bloquear.sh notificaciones.sh emergentes.py; do
    enlazar "$REPO/scripts/$f" "$CFG/sway/$f"
done

# Fondo de escritorio y de la pantalla de bloqueo (40-apariencia.conf, swaylock/config)
for f in teto.png teto-bloqueo.png; do
    enlazar "$REPO/fondos/$f" "$DATA/backgrounds/$f"
done

# Rofi: tema, menú de energía (Super+Shift+E) y lista de atajos (Super+F1)
for f in config.rasi teto.rasi energia.sh atajos.sh; do
    enlazar "$REPO/rofi/$f" "$CFG/rofi/$f"
done

# Bloqueo, barras de aviso y notificaciones (dunst en Fedora Sway; mako por si acaso)
enlazar "$REPO/swaylock/config" "$CFG/swaylock/config"
enlazar "$REPO/swaynag/config" "$CFG/swaynag/config"
enlazar "$REPO/dunst/dunstrc" "$CFG/dunst/dunstrc"
enlazar "$REPO/mako/config" "$CFG/mako/config"
pgrep -x dunst >/dev/null && dunstctl reload 2>/dev/null && echo "dunst recargado"
pgrep -x mako >/dev/null && makoctl reload 2>/dev/null && echo "mako recargado"

# Tema GTK (Thunar y demás aplicaciones GTK3/GTK4) y tema de iconos con carpetas Teto
enlazar "$REPO/gtk/gtk-3.0.css" "$CFG/gtk-3.0/gtk.css"
enlazar "$REPO/gtk/gtk-4.0.css" "$CFG/gtk-4.0/gtk.css"
enlazar "$REPO/iconos/Teto" "$DATA/icons/Teto"

# Thunar: «Abrir terminal aquí» con Ghostty. El helper se llama como el ejecutable: si no está
# xfce4-mime-helper, exo toma el valor de helpers.rc como nombre de programa y también funciona
rm -f "$DATA/xfce4/helpers/teto-ghostty.desktop"
enlazar "$REPO/thunar/ghostty.desktop" "$DATA/xfce4/helpers/ghostty.desktop"
helpers="$CFG/xfce4/helpers.rc"
mkdir -p "$(dirname "$helpers")"
touch "$helpers"
if grep '^TerminalEmulator=' "$helpers" >/dev/null; then
    sed -i 's/^TerminalEmulator=.*/TerminalEmulator=ghostty/' "$helpers"
else
    echo 'TerminalEmulator=ghostty' >> "$helpers"
fi

# Thunar: ruta como botones (la carpeta actual sale en el degradado de la insignia テト).
# Solo si nunca elegiste un estilo; se cambia en Ver ▸ Selector de ubicación
if command -v xfconf-query >/dev/null && ! xfconf-query -c thunar -p /last-location-bar >/dev/null 2>&1; then
    xfconf-query -c thunar -p /last-location-bar -n -t string -s ThunarLocationButtons 2>/dev/null \
        && echo "Thunar: ruta en botones" || true
fi

# Modo oscuro, iconos y fuentes para las aplicaciones
"$REPO/scripts/modo-oscuro.sh"

# Zsh + oh-my-zsh (instalar el paquete y cambiar el shell piden contraseña: ver el script)
"$REPO/scripts/zsh.sh"

# La pantalla de inicio de sesión necesita sudo: se instala aparte
if [ -d /usr/share/sddm ] && [ ! -f /etc/sddm.conf.d/10-teto.conf ]; then
    echo "para el tema del inicio de sesión ejecuta en una terminal: scripts/login.sh"
fi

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
