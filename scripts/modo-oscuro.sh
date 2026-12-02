#!/usr/bin/env bash
# Pone las aplicaciones en modo oscuro (GTK, libadwaita, Firefox/Chromium vía portal)
set -euo pipefail
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"

# Preferencia que leen GTK4/libadwaita, Firefox, Chromium, Flatpak y Qt6 (por el portal)
gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
# Tema oscuro para aplicaciones GTK3
gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark'

# Respaldo para aplicaciones que no leen gsettings (p. ej. bajo XWayland)
for v in gtk-3.0 gtk-4.0; do
    f="$CFG/$v/settings.ini"
    if [ ! -f "$f" ]; then
        mkdir -p "$CFG/$v"
        printf '[Settings]\ngtk-application-prefer-dark-theme=1\n' > "$f"
    fi
done
echo "modo oscuro activado"
