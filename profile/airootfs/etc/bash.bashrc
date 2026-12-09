# /etc/bash.bashrc - MedOS Terminal Edition 1.0 system-wide interactive Bash configuration

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Prevent duplicate initialization within the same shell
if [[ -z "${MEDOS_BASHRC_LOADED:-}" ]]; then
    MEDOS_BASHRC_LOADED=1

    shopt -s checkwinsize
    shopt -s histappend

    export HISTSIZE=5000
    export HISTFILESIZE=10000
    export HISTCONTROL=ignoredups:erasedups
    export EDITOR="${EDITOR:-nano}"
    export PAGER="${PAGER:-less}"

    # Load bash-completion if available
    if [[ -r /usr/share/bash-completion/bash_completion ]]; then
        . /usr/share/bash-completion/bash_completion
    fi

    # MedOS official prompt: USERNAME@MEDOS ~ $
    # Username: red | @: green | Hostname (MEDOS): blue | Dir: green | $: green
    PS1='\[\e[1;31m\]\u\[\e[0;32m\]@\[\e[1;34m\]\h \[\e[0;32m\]\w \$\[\e[0m\] '

    # Colorized core utilities
    alias ls='ls --color=auto'
    alias ll='ls -lh --color=auto'
    alias la='ls -lah --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias cls='clear'

    # Categorized MedOS command reference (pass --bash for Bash builtin help)
    help() {
        if [[ "${1:-}" == "--bash" ]]; then
            shift
            builtin help "$@"
        else
            /usr/local/bin/medos-help "$@"
        fi
    }

    # Safe interactive 'install' wrapper:
    # - Uses GNU /usr/bin/install when flags (-*) or path/directory targets are provided
    # - Uses 'medos install' (pacman) when given package name(s)
    install() {
        if [[ $# -eq 0 ]]; then
            /usr/local/bin/medos install --help
            echo ""
            echo "Note: For GNU coreutils 'install', pass flags (e.g. -m 755) or use 'command install'."
            return 0
        fi
        local arg last_arg="${!#}"
        for arg in "$@"; do
            if [[ "${arg}" == -* ]]; then
                command /usr/bin/install "$@"
                return $?
            fi
        done
        if [[ $# -ge 2 && ( -d "${last_arg}" || "${last_arg}" == */* ) ]]; then
            command /usr/bin/install "$@"
            return $?
        fi
        /usr/local/bin/medos install "$@"
    }
fi

# Auto-run Fastfetch once per top-level interactive session unless disabled
if [[ -z "${MEDOS_FASTFETCH_SHOWN:-}" ]]; then
    export MEDOS_FASTFETCH_SHOWN=1
    if [[ -z "${MEDOS_NO_FASTFETCH:-}" && ! -f "${HOME}/.config/medos/no-fastfetch" && ! -f /etc/medos-firstboot-pending ]]; then
        if command -v fastfetch >/dev/null 2>&1; then
            if [[ -f "${HOME}/.config/fastfetch/config.jsonc" ]]; then
                fastfetch
            elif [[ -f /etc/medos/fastfetch/config.jsonc ]]; then
                fastfetch --config /etc/medos/fastfetch/config.jsonc
            else
                fastfetch
            fi
        fi
        if [[ -d /run/archiso/bootmnt ]]; then
            echo ""
            printf '\e[1;36mMedOS Terminal Edition 1.0 (Live Environment)\e[0m\n'
            printf 'Type \e[1;32mhelp\e[0m for commands, \e[1;32mnetwork\e[0m for Wi-Fi/Ethernet, or \e[1;32msudo medos-install\e[0m to install.\n'
            printf 'To disable Fastfetch on login: \e[1;33mmedos fastfetch off\e[0m\n\n'
        fi
    fi
fi
