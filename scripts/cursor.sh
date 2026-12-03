#!/usr/bin/env bash
# Instala el cursor Bibata Modern Ice (blanco, de puntas redondeadas) en ~/.local/share/icons,
# sin rpm-ostree ni reinicio. Lo usan sway (40-apariencia.conf), GTK (modo-oscuro.sh) y las
# aplicaciones X11 (icons/default/index.theme, que enlaza install.sh)
set -euo pipefail
TEMA=Bibata-Modern-Ice
VERSION=v2.0.7
SHA256=a68cae60c4dc706350e194ebc91c5fe48bc7bc9d59e119555834a2a7ee5078ef
ICONOS="${XDG_DATA_HOME:-$HOME/.local/share}/icons"

# Ya instalado, aquí o en el sistema (paquete bibata-cursor-themes)
for d in "$ICONOS" "$HOME/.icons" /usr/share/icons /usr/local/share/icons; do
    if [ -f "$d/$TEMA/cursors/left_ptr" ]; then
        echo "cursor $TEMA ya está instalado ($d)"; exit 0
    fi
done

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsSL -o "$TMP/c.tar.xz" \
  "https://github.com/ful1e5/Bibata_Cursor/releases/download/$VERSION/$TEMA.tar.xz"
echo "$SHA256  $TMP/c.tar.xz" | sha256sum -c --quiet -
mkdir -p "$ICONOS"
tar -xJf "$TMP/c.tar.xz" -C "$TMP"
rm -rf "${ICONOS:?}/$TEMA"
mv "$TMP/$TEMA" "$ICONOS/$TEMA"
echo "cursor instalado en $ICONOS/$TEMA"
