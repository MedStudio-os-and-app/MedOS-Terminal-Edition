# ~/.bashrc - MedOS user Bash configuration

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

if [[ -r /etc/bash.bashrc ]]; then
    . /etc/bash.bashrc
fi
