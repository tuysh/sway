#!/usr/bin/env bash
# Menú de energía con rofi (Super+Shift+E): bloquear, suspender, salir, reiniciar, apagar.
# Las tres últimas piden confirmación.
set -euo pipefail

# scripts/bloquear.sh del repo (este archivo se usa enlazado desde ~/.config/rofi)
bloqueo="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../scripts/bloquear.sh"

# Iconos Nerd Font (candado, luna, puerta, flecha circular, encendido) como UTF-8 literal:
# escritos con $'\U…' dependerían del locale con el que arranque sway
bloquear='󰌾  Bloquear'
suspender='󰤄  Suspender'
salir='󰍃  Cerrar sesión'
reiniciar='󰜉  Reiniciar'
apagar='󰐥  Apagar'

# Tiempo encendido, solo las dos unidades mayores para que quepa en una línea.
# LC_ALL=C: uptime traduce su salida según el idioma y el sed espera la inglesa
encendido="$(LC_ALL=C uptime -p 2>/dev/null | sed 's/^up //; s/ minutes\?/ min/; s/ hours\?/ h/; s/ days\?/ d/; s/ weeks\?/ sem/' | cut -d, -f1,2)" || true

tema='window { width: 420px; }
      estandarte { enabled: false; } textbox-ayuda { enabled: false; }
      listview { lines: 5; }
      element { padding: 10px 14px; }
      element-icon { enabled: false; }
      element-text { font: "JetBrainsMono Nerd Font Bold 12"; }
      inputbar { children: [ prompt, textbox-uptime ]; }
      textbox-uptime { expand: true; vertical-align: 0.5; text-color: #a89984; content: "♪ encendido hace '"${encendido:-un rato}"'"; }
      mode-switcher { enabled: false; }'

tema_confirmar='window { width: 420px; } listview { lines: 2; } mode-switcher { enabled: false; }
                estandarte { enabled: false; } textbox-ayuda { enabled: false; }
                element { padding: 10px 14px; } element-icon { enabled: false; }
                element-text { font: "JetBrainsMono Nerd Font Bold 12"; }
                inputbar { children: [ prompt ]; }'

menu() {  # menu <tema> <prompt> <opciones…>
    local tema="$1" prompt="$2"; shift 2
    printf '%s\n' "$@" | rofi -dmenu -i -no-custom -p "$prompt" -theme-str "$tema" -selected-row 0
}

confirmar() {  # confirmar <Acción>: «No» va primero para que Enter por error no haga nada
    local si='󰄬  Sí, '"${1,,}" no='󰅖  No'
    [[ "$(menu "$tema_confirmar" "¿Seguro?" "$no" "$si")" == "$si" ]]
}

eleccion="$(menu "$tema" "電源" "$bloquear" "$suspender" "$salir" "$reiniciar" "$apagar")" || exit 0

case "$eleccion" in
    "$bloquear")  "$bloqueo" ;;
    "$suspender") "$bloqueo" && systemctl suspend ;;
    "$salir")     confirmar "Salir" && swaymsg exit ;;
    "$reiniciar") confirmar "Reiniciar" && systemctl reboot ;;
    "$apagar")    confirmar "Apagar" && systemctl poweroff ;;
esac
exit 0
