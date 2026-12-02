#!/usr/bin/env bash
# Zsh como shell por defecto + oh-my-zsh con el tema Teto.
# Lo que no necesita permisos (oh-my-zsh, enlaces) se hace siempre; instalar el paquete
# zsh y cambiar el shell piden contraseña, así que solo se intentan desde una terminal.
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OMZ="$HOME/.oh-my-zsh"
ZSH_BIN=/usr/bin/zsh

# 1. oh-my-zsh (basta con clonarlo; no hace falta que zsh esté instalado todavía)
if [ ! -d "$OMZ/.git" ]; then
    git clone --quiet --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OMZ"
    echo "oh-my-zsh instalado en $OMZ"
fi

# 2. Tema Teto y ~/.zshrc
mkdir -p "$OMZ/custom/themes"
ln -sfn "$REPO/zsh/teto.zsh-theme" "$OMZ/custom/themes/teto.zsh-theme"
if [ -e "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
    mv "$HOME/.zshrc" "$HOME/.zshrc.bak.$(date +%s)"
    echo "copia de seguridad del .zshrc anterior en ~/.zshrc.bak.*"
fi
ln -sfn "$REPO/zsh/zshrc" "$HOME/.zshrc"
echo "enlazado: ~/.zshrc"

# 3. Paquete zsh (rpm-ostree: queda listo tras reiniciar)
if [ ! -x "$ZSH_BIN" ]; then
    estado="$(rpm-ostree status 2>/dev/null || true)"
    if [[ "$estado" =~ LayeredPackages:[^$'\n']*[[:space:]]zsh([[:space:]]|$) ]]; then
        echo "zsh ya está instalado para el próximo arranque: reinicia y vuelve a ejecutar scripts/zsh.sh"
    elif [ -t 0 ]; then
        sudo rpm-ostree install --idempotent zsh
        echo "zsh instalado: reinicia y vuelve a ejecutar scripts/zsh.sh"
    else
        echo "falta zsh: ejecuta scripts/zsh.sh en una terminal (pide contraseña)"
    fi
    exit 0
fi

# 4. Shell por defecto
actual="$(getent passwd "$USER" | cut -d: -f7)"
if [ "$actual" = "$ZSH_BIN" ] || [ "$actual" = /bin/zsh ]; then
    echo "zsh ya es el shell por defecto"
elif [ -t 0 ]; then
    chsh -s "$ZSH_BIN"
    echo "zsh es ahora el shell por defecto: cierra la sesión y vuelve a entrar"
else
    echo "para dejar zsh por defecto ejecuta en una terminal: chsh -s $ZSH_BIN"
fi
