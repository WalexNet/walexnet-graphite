# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite
for graphite_plugin in /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh; do
    if [[ -r "$graphite_plugin" ]]; then source "$graphite_plugin"; break; fi
done
if (( $+commands[fzf] )); then
    export FZF_DEFAULT_OPTS="${FZF_DEFAULT_OPTS:---height=70% --layout=reverse --border=rounded}"
    export FZF_CTRL_T_OPTS="${FZF_CTRL_T_OPTS:---preview 'if [ -d {} ]; then ls -la -- {}; elif command -v bat >/dev/null; then bat --color=always --line-range=:200 -- {}; elif command -v batcat >/dev/null; then batcat --color=always --line-range=:200 -- {}; else head -n 200 -- {}; fi' --preview-window right:50%:wrap}"
    export FZF_ALT_C_OPTS="${FZF_ALT_C_OPTS:---preview 'if command -v eza >/dev/null; then eza --tree --level=2 --color=always -- {}; else ls -la -- {}; fi'}"
    if graphite_fzf=$(fzf --zsh 2>/dev/null); then
        eval "$graphite_fzf"
    else
        for graphite_plugin in /usr/share/fzf/key-bindings.zsh /usr/share/doc/fzf/examples/key-bindings.zsh; do
            if [[ -r "$graphite_plugin" ]]; then source "$graphite_plugin"; break; fi
        done
        for graphite_plugin in /usr/share/fzf/completion.zsh /usr/share/doc/fzf/examples/completion.zsh; do
            if [[ -r "$graphite_plugin" ]]; then source "$graphite_plugin"; break; fi
        done
    fi
    unset graphite_fzf
    if (( $+widgets[fzf-file-widget] )); then bindkey -M viins '^[t' fzf-file-widget; fi
fi
if (( $+commands[zoxide] )); then eval "$(zoxide init zsh)"; fi
if [[ -z ${TRANSIENT_PROMPT_TRANSIENT_PROMPT:-} ]]; then
    TRANSIENT_PROMPT_TRANSIENT_PROMPT="%F{${GRAPHITE_PROMPT_ACCENT:-#45c4b0}}❯%f "
fi
if [[ -r "$GRAPHITE_ZSH_DIR/zsh-transient-prompt/transient-prompt.zsh-theme" ]]; then
    source "$GRAPHITE_ZSH_DIR/zsh-transient-prompt/transient-prompt.zsh-theme"
fi
for graphite_plugin in /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh; do
    if [[ -r "$graphite_plugin" ]]; then source "$graphite_plugin"; break; fi
done
unset graphite_plugin
