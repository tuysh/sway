#!/usr/bin/env bash
# Atajos de notificaciones que funcionan con dunst (Fedora Sway) o con mako.
#   notificaciones.sh ultima     vuelve a mostrar la última notificación cerrada
#   notificaciones.sh silencio   activa/desactiva «no molestar»
set -euo pipefail

if pgrep -x mako >/dev/null; then demonio=mako; else demonio=dunst; fi

case "${1:-}" in
    ultima)
        if [ "$demonio" = mako ]; then makoctl restore; else dunstctl history-pop; fi ;;
    silencio)
        if [ "$demonio" = mako ]; then
            makoctl mode -t no-molestar >/dev/null
            modos="$(makoctl mode)"
            [[ "$modos" == *no-molestar* ]] && activo=1 || activo=0
        else
            dunstctl set-paused toggle
            [ "$(dunstctl is-paused)" = true ] && activo=1 || activo=0
        fi
        # El aviso se ve también en pausa: dunst/dunstrc deja pasar los de «テト»
        # (override_pause_level) y en mako la regla del modo solo oculta, no retiene
        if [ "$activo" = 1 ]; then
            notify-send -u low -a テト "No molestar" "Notificaciones en pausa ♪"
        else
            notify-send -u low -a テト "No molestar" "Notificaciones activadas de nuevo ♪"
        fi ;;
    *)
        echo "uso: $(basename "$0") ultima|silencio" >&2; exit 2 ;;
esac
