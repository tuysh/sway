#!/usr/bin/env bash
# Cambia el diseño de la barra.
#   cambiar.sh            menú de rofi con todos los diseños
#   cambiar.sh <nombre>   aplica ese diseño
#   cambiar.sh siguiente  pasa al siguiente
#   cambiar.sh lista      los enumera
# El diseño activo son los enlaces config.jsonc y style.css de esta carpeta.
set -euo pipefail
cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"

mapfile -t DISENOS < <(for f in *.jsonc; do n="${f%.jsonc}"; [[ "$n" == comun || "$n" == config ]] || echo "$n"; done)
actual="$(basename "$(readlink config.jsonc 2>/dev/null || true)" .jsonc)"
desc() { sed -n '1s|^// desc: ||p' "$1.jsonc"; }

case "${1:-}" in
    lista)
        for n in "${DISENOS[@]}"; do
            [[ "$n" == "$actual" ]] && m="●" || m=" "
            printf '%s %-9s %s\n' "$m" "$n" "$(desc "$n")"
        done
        exit 0 ;;
    siguiente)
        elegido="${DISENOS[0]}"
        for i in "${!DISENOS[@]}"; do
            [[ "${DISENOS[$i]}" == "$actual" ]] && elegido="${DISENOS[$(( (i + 1) % ${#DISENOS[@]} ))]}"
        done ;;
    "")
        fila=0
        for i in "${!DISENOS[@]}"; do [[ "${DISENOS[$i]}" == "$actual" ]] && fila=$i; done
        sel="$(for n in "${DISENOS[@]}"; do printf '%s — %s\n' "$n" "$(desc "$n")"; done \
            | rofi -dmenu -i -p "barra" -selected-row "$fila" -theme-str "window { width: 900px; } listview { lines: ${#DISENOS[@]}; } element-icon { enabled: false; }
                           estandarte { enabled: false; } mode-switcher { enabled: false; }
                           textbox-ayuda { enabled: false; }")" || exit 0
        elegido="${sel%% *}" ;;
    *)
        elegido="$1" ;;
esac

if [[ ! -f "$elegido.jsonc" || ! -f "$elegido.css" ]]; then
    echo "no existe el diseño: $elegido" >&2
    exit 1
fi

ln -sfn "$elegido.jsonc" config.jsonc
ln -sfn "$elegido.css" style.css
pkill -SIGUSR2 -x waybar || swaymsg reload >/dev/null
echo "barra: $elegido"
