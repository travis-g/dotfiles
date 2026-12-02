#!/usr/bin/env bash
# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Shared POSIX layer (login config + interactive config)
[[ -f ~/.profile ]] && source ~/.profile
for f in ~/.sh.d/{env,aliases,functions,init}; do
  [[ -f "$f" ]] && source "$f"
done

# Bash-specific
[[ -f ~/.bash.d/rc ]] && source ~/.bash.d/rc
