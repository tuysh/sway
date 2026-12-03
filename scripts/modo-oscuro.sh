#!/usr/bin/env bash
# Pone las aplicaciones en modo oscuro (GTK, libadwaita, Firefox/Chromium vía portal),
# con el tema de iconos Teto (carpetas carmesí), el cursor Bibata Modern Ice y JetBrainsMono
# como fuente monoespaciada
set -euo pipefail
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
ICONOS=Teto
MONO="JetBrainsMono Nerd Font 11"
# Igual que «seat * xcursor_theme» en 40-apariencia.conf
CURSOR=Bibata-Modern-Ice
CURSOR_TAM=24

# Preferencia que leen GTK4/libadwaita, Firefox, Chromium, Flatpak y Qt6 (por el portal)
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
# Tema oscuro para aplicaciones GTK3
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'
# Carpetas rosas (iconos/Teto, hereda de Adwaita el resto de iconos)
gsettings set org.gnome.desktop.interface icon-theme "$ICONOS"
# Fuente monoespaciada (terminal integrada de Thunar, editores, etc.)
gsettings set org.gnome.desktop.interface monospace-font-name "$MONO"
# Cursor (aplicaciones GTK en Wayland; sway pone el suyo sobre el escritorio y la barra)
gsettings set org.gnome.desktop.interface cursor-theme "$CURSOR"
gsettings set org.gnome.desktop.interface cursor-size "$CURSOR_TAM"

# Respaldo para aplicaciones que no leen gsettings (p. ej. bajo XWayland):
# añade o corrige cada clave sin tocar las demás del archivo
ini_poner() {  # ini_poner <archivo> <clave> <valor>
    local f="$1" clave="$2" valor="$3"
    # sin la cabecera (archivo nuevo, vacío o solo con comentarios) no habría dónde añadir
    grep '^\[Settings\]' "$f" >/dev/null 2>&1 || printf '[Settings]\n' >> "$f"
    if grep "^$clave=" "$f" >/dev/null; then
        sed -i "s|^$clave=.*|$clave=$valor|" "$f"
    else
        sed -i "/^\[Settings\]/a $clave=$valor" "$f"
    fi
}
for v in gtk-3.0 gtk-4.0; do
    mkdir -p "$CFG/$v"
    ini_poner "$CFG/$v/settings.ini" gtk-application-prefer-dark-theme 1
    ini_poner "$CFG/$v/settings.ini" gtk-icon-theme-name "$ICONOS"
    ini_poner "$CFG/$v/settings.ini" gtk-cursor-theme-name "$CURSOR"
    ini_poner "$CFG/$v/settings.ini" gtk-cursor-theme-size "$CURSOR_TAM"
done
echo "modo oscuro activado (iconos: $ICONOS, cursor: $CURSOR)"
