#!/bin/sh
set -eu

rc="$HOME/.zshrc"
history_file="$HOME/.zsh_history"
marker='# BEGIN limpiar-historial (Kali)'

if [ -e "$history_file" ] && [ ! -f "$history_file" ]; then
    printf '%s\n' 'El historial de Zsh no es un archivo regular.' >&2
    exit 1
fi

if ! grep -Fqx -- "$marker" "$rc" 2>/dev/null; then
    cat >> "$rc" <<'ZSH'

# BEGIN limpiar-historial (Kali)
unset HISTFILE
HISTSIZE=0
SAVEHIST=0
unsetopt APPEND_HISTORY INC_APPEND_HISTORY INC_APPEND_HISTORY_TIME SHARE_HISTORY
for limpiar_historial_mapa in main vicmd; do
    bindkey -M "$limpiar_historial_mapa" $'\e[A' undefined-key
    bindkey -M "$limpiar_historial_mapa" $'\eOA' undefined-key
done
unset limpiar_historial_mapa
# END limpiar-historial (Kali)
ZSH
fi

if [ -f "$history_file" ]; then
    : > "$history_file"
fi
printf '%s\n' 'Historial de Zsh vaciado. La configuración se aplica al abrir una terminal nueva.'
