#!/usr/bin/env bash
# Reemplaza sway por SwayFX (fork con esquinas redondeadas, sombras y desenfoque)
# en Fedora Sway Atomic. Requiere reiniciar al terminar.
# Deshacer: sudo rpm-ostree override reset sway --uninstall swayfx
#           (o elegir el arranque anterior en el menú de GRUB si algo falla)
set -euo pipefail
VER="$(rpm -E %fedora)"
REPO=/etc/yum.repos.d/_copr:copr.fedorainfracloud.org:swayfx:swayfx.repo

if rpm -q swayfx >/dev/null 2>&1; then echo "SwayFX ya está instalado"; exit 0; fi

if [ ! -f "$REPO" ]; then
    curl -fsSL "https://copr.fedorainfracloud.org/coprs/swayfx/swayfx/repo/fedora-$VER/swayfx-swayfx-fedora-$VER.repo" \
        | sudo tee "$REPO" >/dev/null
    echo "repositorio COPR añadido"
fi

sudo rpm-ostree override remove sway --install swayfx
echo
echo "Listo. Reinicia (systemctl reboot) y luego ejecuta ./install.sh"
