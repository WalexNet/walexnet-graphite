# SPDX-License-Identifier: GPL-3.0-or-later
# WalexNET Graphite

# Zsh autosuggestions
for graphite_plugin in \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
do
    if [[ -r "$graphite_plugin" ]]; then
        source "$graphite_plugin"
        break
    fi
done

# FZF integration
if (( $+commands[fzf] )); then

    # Default appearance
    if [[ -z ${FZF_DEFAULT_OPTS:-} ]]; then
        export FZF_DEFAULT_OPTS="--height=70% --layout=reverse --border=rounded"
    fi

    # Select file search backend
    if (( $+commands[fd] )); then
        graphite_fd=fd
    elif (( $+commands[fdfind] )); then
        graphite_fd=fdfind
    else
        graphite_fd=""
    fi

    # File and directory discovery
    if [[ -n "$graphite_fd" ]]; then
        if [[ -z ${FZF_DEFAULT_COMMAND:-} ]]; then
            export FZF_DEFAULT_COMMAND="$graphite_fd --type f --hidden --follow --exclude .git"
        fi

        if [[ -z ${FZF_CTRL_T_COMMAND:-} ]]; then
            export FZF_CTRL_T_COMMAND="$graphite_fd --type f --type d --hidden --follow --exclude .git"
        fi

        if [[ -z ${FZF_ALT_C_COMMAND:-} ]]; then
            export FZF_ALT_C_COMMAND="$graphite_fd --type d --hidden --follow --exclude .git"
        fi
    fi

    # File and directory preview
    if [[ -z ${FZF_CTRL_T_OPTS:-} ]]; then
        export FZF_CTRL_T_OPTS="
            --preview 'if [ -d {} ]; then
                if command -v eza >/dev/null 2>&1; then
                    eza --tree --level=2 --color=always --icons=always --group-directories-first -- {};
                else
                    ls -la -- {};
                fi;
            elif command -v bat >/dev/null 2>&1; then
                bat --color=always --style=numbers --line-range=:200 -- {};
            elif command -v batcat >/dev/null 2>&1; then
                batcat --color=always --style=numbers --line-range=:200 -- {};
            else
                head -n 200 -- {};
            fi'
            --preview-window 'right:60%:wrap'
            --height=80%
            --border
        "
    fi

    # Directory preview
    if [[ -z ${FZF_ALT_C_OPTS:-} ]]; then
        export FZF_ALT_C_OPTS="
            --preview 'if command -v eza >/dev/null 2>&1; then
                eza --tree --level=2 --color=always --icons=always --group-directories-first -- {};
            else
                ls -la -- {};
            fi'
            --preview-window 'right:60%:wrap'
        "
    fi

    # Modern FZF integration
    if graphite_fzf=$(fzf --zsh 2>/dev/null); then
        eval "$graphite_fzf"
    else
        # Compatibility with older packaged versions
        for graphite_plugin in \
            /usr/share/fzf/key-bindings.zsh \
            /usr/share/doc/fzf/examples/key-bindings.zsh
        do
            if [[ -r "$graphite_plugin" ]]; then
                source "$graphite_plugin"
                break
            fi
        done

        for graphite_plugin in \
            /usr/share/fzf/completion.zsh \
            /usr/share/doc/fzf/examples/completion.zsh
        do
            if [[ -r "$graphite_plugin" ]]; then
                source "$graphite_plugin"
                break
            fi
        done
    fi

    unset graphite_fd graphite_fzf

    # Additional shortcut for VI insert mode
    if (( $+widgets[fzf-file-widget] )); then
        bindkey -M viins '^[t' fzf-file-widget
    fi
fi

# Zoxide integration
if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi

# Transient prompt
if [[ -z ${TRANSIENT_PROMPT_TRANSIENT_PROMPT:-} ]]; then
    TRANSIENT_PROMPT_TRANSIENT_PROMPT="%F{${GRAPHITE_PROMPT_ACCENT:-#45c4b0}}❯%f "
fi

if [[ -r "$GRAPHITE_ZSH_DIR/zsh-transient-prompt/transient-prompt.zsh-theme" ]]; then
    source "$GRAPHITE_ZSH_DIR/zsh-transient-prompt/transient-prompt.zsh-theme"
fi

# Syntax highlighting
for graphite_plugin in \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
do
    if [[ -r "$graphite_plugin" ]]; then
        source "$graphite_plugin"
        break
    fi
done

unset graphite_plugin
