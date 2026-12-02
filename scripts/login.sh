#!/usr/bin/env bash
# Pone el tema Teto en la pantalla de inicio de sesión (SDDM, la de Fedora Sway).
# Pide contraseña (sudo) y no necesita reiniciar: se ve al cerrar sesión.
#
# /usr es de solo lectura en Fedora Atomic, así que el tema va a /usr/local/share/sddm/themes
# y un archivo en /etc/sddm.conf.d le dice a SDDM que busque ahí.
# Deshacer:  sudo rm /etc/sddm.conf.d/10-teto.conf      (vuelve el tema de Fedora)
# Probar sin cerrar sesión:  sddm-greeter-qt6 --test-mode --theme /usr/local/share/sddm/themes/teto
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMAS=/usr/local/share/sddm/themes
CONF=/etc/sddm.conf.d/10-teto.conf
FUENTE="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/JetBrainsMonoNerd/JetBrainsMonoNerdFont-Bold.ttf"

if ! command -v sddm >/dev/null && [ ! -d /usr/share/sddm ]; then
    echo "no encuentro SDDM: este guion es para la pantalla de inicio de Fedora Sway" >&2
    exit 1
fi

# El usuario «sddm» no ve ~/.local/share/fonts: la fuente viaja dentro del tema
[ -f "$FUENTE" ] || "$REPO/scripts/fuentes.sh"

# Se monta en una carpeta temporal y se copia de una vez con sudo
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp -r "$REPO/sddm/teto" "$TMP/teto"
cp "$REPO/fondos/teto-login.png" "$TMP/teto/fondo.png"
mkdir -p "$TMP/teto/fuentes"
cp "$FUENTE" "$TMP/teto/fuentes/"

sudo mkdir -p "$TEMAS" "$(dirname "$CONF")"
sudo rm -rf "$TEMAS/teto"
sudo cp -r "$TMP/teto" "$TEMAS/teto"
sudo chmod -R a+rX "$TEMAS/teto"
# Etiquetas de SELinux correctas para que el greeter pueda leer el tema
command -v restorecon >/dev/null && sudo restorecon -R "$TEMAS" || true

printf '# Tema Teto para SDDM (scripts/login.sh del repo sway)\n[Theme]\nThemeDir=%s\nCurrent=teto\n' "$TEMAS" \
    | sudo tee "$CONF" >/dev/null

echo "tema instalado en $TEMAS/teto"
echo "Listo: cierra la sesión para verlo (o pruébalo con sddm-greeter-qt6 --test-mode --theme $TEMAS/teto)"
