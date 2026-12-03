#!/usr/bin/env bash
# Para el módulo custom/silencio de la barra: imprime el icono de «no molestar» mientras las
# notificaciones están en pausa (dunst o mako) y nada en caso contrario (el módulo se oculta).
if pgrep -x mako >/dev/null; then
    modos="$(makoctl mode 2>/dev/null)"
    [[ "$modos" == *no-molestar* ]] && pausa=1 || pausa=0
else
    [ "$(dunstctl is-paused 2>/dev/null)" = true ] && pausa=1 || pausa=0
fi
if [ "$pausa" = 1 ]; then
    printf '{"text": "󰂛", "class": "activo", "tooltip": "No molestar: notificaciones en pausa\\nClic para reanudarlas"}\n'
else
    printf '{"text": ""}\n'
fi
