#!/usr/bin/env bash
# Bloquea la pantalla con swaylock (tema en swaylock/config).
#   bloquear.sh           solo bloquea                                  (Super+Escape)
#   bloquear.sh apagar    bloquea y apaga la pantalla, tipo salvapantallas (Super+Shift+Escape)
# Con «apagar» la pantalla se apaga a los 3 s y vuelve al mover el ratón o pulsar una tecla;
# sigue bloqueada hasta escribir la contraseña. (Sin él, Fedora la apaga sola al minuto
# de estar bloqueada: /usr/share/sway/config.d/90-swayidle.conf.)
set -euo pipefail
yo="$(id -u)"

bloqueada() { pgrep -xU "$yo" swaylock >/dev/null; }

# -f: swaylock vuelve en cuanto la pantalla está bloqueada de verdad
bloqueada || swaylock -f

[ "${1:-}" = apagar ] || exit 0

# Un solo vigilante a la vez, aunque se pulse el atajo varias veces
exec 9>"${XDG_RUNTIME_DIR:-/tmp}/teto-bloquear.lock"
flock -n 9 || exit 0

swayidle -w timeout 3 'swaymsg "output * power off"' resume 'swaymsg "output * power on"' 9>&- &
vigilante=$!
# Al desbloquear (o si algo falla) se quita el vigilante y la pantalla queda encendida
trap 'kill "$vigilante" 2>/dev/null || true; swaymsg "output * power on" >/dev/null 2>&1 || true' EXIT
while bloqueada; do sleep 1; done
