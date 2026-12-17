#!/usr/bin/env zsh
# ~/.zshrc — interactive zsh configuration.
# zsh-specific setup only.

# If not running interactively, don't do anything
[[ -o interactive ]] || return

# Shared environment, aliases and functions (login config + shared interactive config)
[[ -f ~/.profile ]] && source ~/.profile
for f in ~/.sh.d/{env,aliases,functions}; do
  [[ -f "$f" ]] && source "$f"
done

zsh_syntax_highlighting=/usr/local/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
[[ -f "$zsh_syntax_highlighting" ]] && source "$zsh_syntax_highlighting"

# Enable colored prompt. Completion (compinit) is run by oh-my-zsh below,
# or by the fallback if oh-my-zsh is not installed.
autoload -U promptinit colors
promptinit
colors

# oh-my-zsh
export ZSH="$HOME/.oh-my-zsh"
plugins=(
  # git
)
if [ -d "$ZSH" ]; then
  source $ZSH/oh-my-zsh.sh
else
  autoload -Uz compinit && compinit
fi

# Keep history sizes aligned with ~/.sh.d/env (oh-my-zsh would otherwise override them)
HISTSIZE=5000
SAVEHIST=$HISTSIZE

#PROMPT="%{$fg_bold[black]%(! $fg[red] )─$fg_bold[black]%(1j $fg[green] )─$fg_bold[black]%(?  $fg[red])─$reset_color%} "
PROMPT="%(?.;.%F{red};%f) "
#PROMPT="%1d%% "
RPROMPT=""

#setopt AUTO_CD
setopt completealiases
setopt append_history
setopt hist_verify
setopt hist_ignore_dups
setopt hist_ignore_space

bindkey "^[[1;3C" forward-word
bindkey "^[[1;3D" backward-word

# Bash-style completion (needed by nvm's bash_completion in ~/.sh.d/init)
autoload -U +X bashcompinit && bashcompinit

# Tool inits
[[ -f ~/.sh.d/init ]] && source ~/.sh.d/init
