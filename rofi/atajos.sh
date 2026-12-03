#!/usr/bin/env bash
# Lista de atajos con rofi (Super+F1). La saca de la tabla «## Atajos» del README, así que
# basta con mantener la tabla al día. Escribir filtra; elegir una fila no hace nada.
set -euo pipefail

# README.md del repo (este archivo se usa enlazado desde ~/.config/rofi)
readme="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../README.md"

# Filas de la tabla, sin cabecera ni separador ni comillas invertidas de Markdown, con el atajo
# en una columna fija. En Python porque awk (mawk, o gawk con locale C) mide en bytes y las
# flechas o la Ñ descuadran la columna
lista="$(python3 - "$readme" <<'PY'
import re, sys
filas, dentro = [], False
for linea in open(sys.argv[1], encoding="utf-8"):
    if linea.startswith("## "):
        dentro = linea.startswith("## Atajos")
        continue
    celdas = [c.strip().replace("`", "") for c in linea.strip().strip("|").split(" | ")]
    if dentro and linea.startswith("|") and len(celdas) == 2 and celdas[0] != "Atajo" \
            and not re.fullmatch(r"[-: ]+", celdas[0]):
        filas.append(celdas)
ancho = max(len(a) for a, _ in filas)
for atajo, accion in filas:
    print(f"{atajo:<{ancho}}   {accion}")
PY
)"

tema='window { width: 1180px; }
      estandarte { enabled: false; } textbox-ayuda { enabled: false; }
      mode-switcher { enabled: false; }
      listview { lines: 14; }
      element-icon { enabled: false; }
      element-text { font: "JetBrainsMono Nerd Font 11"; }'

printf '%s\n' "$lista" | rofi -dmenu -i -no-custom -p "♪ atajos" -theme-str "$tema" >/dev/null || true
