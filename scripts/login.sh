#!/usr/bin/env bash
# Pone el tema Teto en la pantalla de inicio de sesión (SDDM, la de Fedora Sway).
# Pide contraseña (sudo) y no necesita reiniciar: se ve al cerrar sesión.
#
#   scripts/login.sh               instala el tema; la foto de perfil que ya hubiera se conserva
#                                  (la primera vez toma ~/.face.icon o ~/.face, si existen)
#   scripts/login.sh ~/foto.jpg    además pone esa imagen como tu foto de perfil
#
# Se ejecuta SIN sudo: el guion pide la contraseña cuando la necesita.
#
# /usr es de solo lectura en Fedora Atomic, así que el tema va a /usr/local/share/sddm/themes
# y un archivo en /etc/sddm.conf.d le dice a SDDM que busque ahí.
# Deshacer:  sudo rm /etc/sddm.conf.d/10-teto.conf      (vuelve el tema de Fedora)
# Probar sin cerrar sesión:  sddm-greeter-qt6 --test-mode --theme /usr/local/share/sddm/themes/teto
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BASE=/usr/local/share/sddm
TEMAS=$BASE/themes
CARAS=$BASE/faces
CONF=/etc/sddm.conf.d/10-teto.conf
YO="$(id -un)"

if [ "$(id -u)" -eq 0 ]; then
    echo "ejecútalo sin sudo, con tu usuario: la foto y las fuentes salen de tu carpeta personal" >&2
    exit 1
fi

if ! command -v sddm >/dev/null && [ ! -d /usr/share/sddm ]; then
    echo "no encuentro SDDM: este guion es para la pantalla de inicio de Fedora Sway" >&2
    exit 1
fi

# ── Foto de perfil ──
# El inicio de sesión corre como el usuario «sddm», que no puede leer tu carpeta personal:
# la foto se copia a una carpeta suya (FacesDir), con el nombre <usuario>.face.icon
FOTO="${1:-}"
if [ -n "$FOTO" ]; then
    [ -f "$FOTO" ] || { echo "no encuentro la foto: $FOTO" >&2; exit 1; }
elif [ ! -f "$CARAS/$YO.face.icon" ]; then
    # solo si aún no hay ninguna instalada: volver a ejecutar el guion no cambia la foto
    for f in "$HOME/.face.icon" "$HOME/.face"; do
        if [ -f "$f" ]; then FOTO="$f"; break; fi
    done
fi
if [ -n "$FOTO" ] && command -v file >/dev/null; then
    TIPO="$(file -bL --mime-type "$FOTO")"
    case "$TIPO" in
        image/png|image/jpeg) ;;
        image/*) echo "aviso: la foto es $TIPO; si no se ve en el inicio de sesión, conviértela a PNG o JPEG" >&2 ;;
        *) echo "eso no parece una imagen ($TIPO): $FOTO" >&2; exit 1 ;;
    esac
fi

# ── Fuentes ──
# El usuario «sddm» tampoco ve ~/.local/share/fonts: las fuentes viajan dentro del tema
buscar_fuente() {
    find "${XDG_DATA_HOME:-$HOME/.local/share}/fonts" /usr/local/share/fonts /usr/share/fonts \
        -name "$1" -print -quit 2>/dev/null || true
}
PESOS="Bold ExtraBold Medium"
[ -n "$(buscar_fuente JetBrainsMonoNerdFont-Bold.ttf)" ] || "$REPO/scripts/fuentes.sh"

# Se monta en una carpeta temporal y se copia de una vez con sudo
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp -r "$REPO/sddm/teto" "$TMP/teto"
cp "$REPO/fondos/teto-login.png" "$TMP/teto/fondo.png"
mkdir -p "$TMP/teto/fuentes"
for peso in $PESOS; do
    archivo="$(buscar_fuente "JetBrainsMonoNerdFont-$peso.ttf")"
    if [ -n "$archivo" ]; then
        cp "$archivo" "$TMP/teto/fuentes/"
    else
        echo "aviso: no encuentro JetBrainsMonoNerdFont-$peso.ttf; el tema usará otra letra" >&2
    fi
done
[ -z "$FOTO" ] || cp -L "$FOTO" "$TMP/$YO.face.icon"
printf '# Tema Teto para SDDM (scripts/login.sh del repo sway)\n[Theme]\nThemeDir=%s\nCurrent=teto\nFacesDir=%s\n' \
    "$TEMAS" "$CARAS" > "$TMP/10-teto.conf"

# Permisos explícitos (install -m): con un umask estricto, lo que crea sudo no lo podría leer
# el usuario «sddm», y el greeter lee él mismo la configuración para saber dónde están las fotos
sudo install -d -m 755 "$TEMAS" "$CARAS" "$(dirname "$CONF")"
sudo rm -rf "$TEMAS/teto"
sudo cp -r "$TMP/teto" "$TEMAS/teto"
[ -z "$FOTO" ] || sudo install -m 644 "$TMP/$YO.face.icon" "$CARAS/$YO.face.icon"
sudo chmod -R a+rX "$BASE"
# Etiquetas de SELinux correctas para que el greeter pueda leer el tema y las fotos
command -v restorecon >/dev/null && sudo restorecon -R "$BASE" || true
sudo install -m 644 "$TMP/10-teto.conf" "$CONF"

echo "tema instalado en $TEMAS/teto"
if [ -n "$FOTO" ]; then
    echo "foto de perfil: $FOTO  →  $CARAS/$YO.face.icon"
elif [ -f "$CARAS/$YO.face.icon" ]; then
    echo "foto de perfil: se conserva la que ya estaba en $CARAS/$YO.face.icon"
else
    echo "sin foto de perfil: saldrá tu inicial. Para ponerla:  scripts/login.sh ~/ruta/a/tu-foto.jpg"
fi
echo "Listo: cierra la sesión para verlo (o pruébalo con sddm-greeter-qt6 --test-mode --theme $TEMAS/teto)"
