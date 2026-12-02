# 重音テト × Gruvbox — tema de oh-my-zsh (se enlaza en ~/.oh-my-zsh/custom/themes/)
#
#   ♪ ~/Proyectos/sway  master ● ❯
#
# ♪ carmesí · carpeta en rosa claro · rama de git en rosa · ● si hay cambios sin confirmar
# ❯ carmesí si la orden anterior salió bien, amarillo (con el código a la derecha) si falló

# Contexto: solo aparece dentro de un contenedor (distrobox/toolbox) o por SSH
_teto_ctx=""
if [[ -n "$CONTAINER_ID" ]]; then
    _teto_ctx="%F{#f4708e}⬢ ${CONTAINER_ID}%f "
elif [[ -n "$SSH_CONNECTION" ]]; then
    _teto_ctx="%F{#a89984}%n@%m%f "
fi

ZSH_THEME_GIT_PROMPT_PREFIX=" %F{#a89984}%f %F{#f4708e}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%f"
ZSH_THEME_GIT_PROMPT_DIRTY=" %F{#fabd2f}●"
ZSH_THEME_GIT_PROMPT_CLEAN=""

PROMPT='%F{#e84a6f}♪%f ${_teto_ctx}%B%F{#f2a6c8}%~%f%b$(git_prompt_info) %(?.%F{#e84a6f}.%F{#fabd2f})❯%f '
RPROMPT='%(?..%F{#fabd2f}%? ↵%f)'
