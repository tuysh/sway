# 重音テト × Gruvbox — tema de oh-my-zsh (se enlaza en ~/.oh-my-zsh/custom/themes/)
#
# Un prompt propio, hecho con las mismas piezas que el resto del escritorio:
# el marco ╭─ … ╰─ ♪ de fastfetch, la insignia テト de la barra y notación musical
# (Teto canta) para el estado de git y de las órdenes.
#
#   ╭─ (テト) ~/Proyectos/sway ♫ main + ! ♯
#   ╰─ ♪ git status                                             ♩ 2.3s
#
#   insignia   テト en degradado carmesí → rosa, como la de la barra
#   ruta       carpetas anteriores en gris y la actual resaltada; si es larga, …/a/b/actual
#   ♫ rama     solo dentro de un repo de git, seguida de su estado:
#                ♮ becuadro: limpio, sin alteraciones
#                + preparado   ! modificado   ? sin seguimiento   ✘ borrado
#                » renombrado  = en conflicto  ≡ guardado (stash)
#                ♯ sostenido: commits por subir   ♭ bemol: commits por bajar
#   ♪          la orden anterior salió bien; ♭ en amarillo si falló (desafinó)
#   derecha    ♭ código de error · ♩ duración si tardó 2 s o más · ⌂ entorno de Python
#              y, si la orden no existe, la frase de Teto: 君は実に馬鹿だな
#   │          las órdenes de varias líneas continúan el marco
#
# Dentro de un contenedor (distrobox/toolbox) aparece ⬢ nombre tras la insignia; por SSH,
# usuario@equipo.
#
# Ajustes opcionales, en ~/.zshrc.local:
#   TETO_PROMPT_COMPACTO=1   una sola línea, sin marco ni renglón en blanco
#   TETO_PROMPT_FRASE=0      sin la frase cuando la orden no existe

# Consola de texto (Ctrl+Alt+F3): sin color real ni fuente de iconos, prompt sencillo
if [[ $TERM == linux ]]; then
    PROMPT='%B%F{red}%~%f%b %(?..%F{yellow}%? %f)%# '
    return
fi

zmodload zsh/datetime 2>/dev/null
autoload -Uz add-zsh-hook
# En terminales sin color de 24 bits, aproxima al color más cercano de la paleta de 256
[[ $COLORTERM == (truecolor|24bit) ]] || zmodload zsh/nearcolor 2>/dev/null

# ── Paleta ──────────────────────────────────────
typeset -g _teto_fondo='#1d2021' _teto_gris='#928374' _teto_claro='#fbf1c7'
typeset -g _teto_vino='#a92f50' _teto_carmesi='#e84a6f' _teto_rosa='#f4708e' _teto_rubor='#f2a6c8'
typeset -g _teto_amarillo='#fabd2f' _teto_verde='#b8bb26' _teto_azul='#83a598'

# ── Git (lo calcula oh-my-zsh en segundo plano) ──
ZSH_THEME_GIT_PROMPT_PREFIX=" %F{$_teto_carmesi}♫ %F{$_teto_rosa}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=""
ZSH_THEME_GIT_PROMPT_CLEAN=" %F{$_teto_gris}♮"
ZSH_THEME_GIT_PROMPT_ADDED=" %F{$_teto_verde}+"
ZSH_THEME_GIT_PROMPT_MODIFIED=" %F{$_teto_amarillo}!"
ZSH_THEME_GIT_PROMPT_UNTRACKED=" %F{$_teto_azul}?"
ZSH_THEME_GIT_PROMPT_DELETED=" %F{$_teto_carmesi}✘"
ZSH_THEME_GIT_PROMPT_RENAMED=" %F{$_teto_azul}»"
ZSH_THEME_GIT_PROMPT_UNMERGED=" %F{$_teto_carmesi}="
ZSH_THEME_GIT_PROMPT_STASHED=" %F{$_teto_gris}≡"
ZSH_THEME_GIT_PROMPT_AHEAD=" %F{$_teto_rubor}♯"
ZSH_THEME_GIT_PROMPT_BEHIND=" %F{$_teto_rubor}♭"
ZSH_THEME_GIT_PROMPT_DIVERGED=" %F{$_teto_rubor}♯♭"

# ── Piezas fijas ────────────────────────────────
() {
    # Medios círculos de Powerline para redondear la insignia
    local izq=$'\ue0b6' der=$'\ue0b4'
    # Insignia テト: el fondo cambia de color en cada carácter para formar el degradado
    local insignia="%F{#e84a6f}${izq}%F{$_teto_fondo}%B%K{#e84a6f} %K{#ec5a7b}テ%K{#f06c8a}ト%K{#f38aa8} %b%k%F{#f38aa8}${der}%f"
    local contexto=""
    if [[ -n $CONTAINER_ID ]]; then
        contexto=" %F{$_teto_rosa}⬢ ${CONTAINER_ID}%f"
    elif [[ -n $SSH_CONNECTION ]]; then
        contexto=" %F{$_teto_rubor}%n@%m%f"
    fi

    # oh-my-zsh busca el texto literal $(git_prompt_info) en PROMPT para activar su git asíncrono
    typeset -g _teto_linea="${insignia}${contexto}%(!. %F{$_teto_amarillo}root%f.) "'${_teto_ruta}$(git_prompt_info)$(git_prompt_status)%f'
    typeset -g _teto_nota="%(?.%F{$_teto_carmesi}♪.%F{$_teto_amarillo}♭)%f"
    typeset -g _teto_marco_1="%F{$_teto_gris}╭─%f " _teto_marco_2="%F{$_teto_gris}╰─%f "
}

PROMPT="${_teto_marco_1}${_teto_linea}"$'\n'"${_teto_marco_2}${_teto_nota} "
PS2="%F{$_teto_gris}│%f    "
RPROMPT='${_teto_derecha}'
export VIRTUAL_ENV_DISABLE_PROMPT=1

# ── Ganchos ─────────────────────────────────────
_teto_preexec() {
    _teto_t0=$EPOCHREALTIME
}

_teto_precmd() {
    local -i codigo=$? n
    local -F s
    local duracion="" ruta cabeza cola
    local -a partes

    # Duración de la última orden
    if [[ -n $_teto_t0 ]]; then
        (( s = EPOCHREALTIME - _teto_t0, n = s ))
        if (( n >= 3600 )); then
            duracion="$(( n / 3600 ))h $(( n % 3600 / 60 ))m"
        elif (( n >= 60 )); then
            duracion="$(( n / 60 ))m $(( n % 60 ))s"
        elif (( n >= 2 )); then
            duracion="$(printf '%.1fs' $s)"
        fi
        unset _teto_t0
    fi

    # Derecha: frase, código de error, duración y entorno virtual de Python
    typeset -g _teto_derecha=""
    if (( codigo == 127 )) && [[ ${TETO_PROMPT_FRASE:-1} != 0 ]]; then
        _teto_derecha+="%F{$_teto_vino}君は実に馬鹿だな%f "
    fi
    (( codigo )) && _teto_derecha+="%F{$_teto_amarillo}♭ ${codigo}%f "
    [[ -n $duracion ]] && _teto_derecha+="%F{$_teto_gris}♩ ${duracion}%f "
    [[ -n $VIRTUAL_ENV ]] && _teto_derecha+="%F{$_teto_rubor}⌂ ${VIRTUAL_ENV:t}%f"

    # Ruta: carpetas anteriores en gris, la actual resaltada
    ruta=${(%):-%~}
    partes=("${(@s:/:)ruta}")
    cola=${ruta:t}
    if [[ $ruta == "/" || $ruta != */* ]]; then
        cabeza="" cola=$ruta
    elif (( ${#partes} > 4 )); then
        cabeza="…/${partes[-3]}/${partes[-2]}/"
    else
        cabeza="${ruta:h}"
        [[ $cabeza == "/" ]] || cabeza+="/"
    fi
    typeset -g _teto_ruta="%F{$_teto_gris}${cabeza//\%/%%}%B%F{$_teto_rubor}${cola//\%/%%}%b%f"

    if [[ -n $TETO_PROMPT_COMPACTO ]]; then
        PROMPT="${_teto_linea} ${_teto_nota} "
        PS2="%F{$_teto_gris}…%f "
    else
        PROMPT="${_teto_marco_1}${_teto_linea}"$'\n'"${_teto_marco_2}${_teto_nota} "
        PS2="%F{$_teto_gris}│%f    "
        # Renglón en blanco entre una orden y la siguiente (no antes del primer prompt)
        [[ -n $_teto_ya_hubo_prompt ]] && print
    fi
    typeset -g _teto_ya_hubo_prompt=1
}

add-zsh-hook preexec _teto_preexec
add-zsh-hook precmd _teto_precmd
