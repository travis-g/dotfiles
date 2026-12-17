#!/usr/bin/env sh
# ~/.profile — login shell environment (POSIX sh).
# Sourced natively by POSIX login shells and defensively by interactive
# ~/.bashrc and ~/.zshrc (for non-login shells), so it must be idempotent.

[ -n "${_PROFILE_SOURCED:-}" ] && return 0
export _PROFILE_SOURCED=1

export PATH="$PATH:$HOME/bin"
export PATH="$PATH:$HOME/.local/bin"
export PATH="$PATH:."
export PATH="$HOME/.rvm/gems/ruby-3.3.6/bin:$PATH"

if command -v nvim >/dev/null 2>&1; then
  EDITOR="$(command -v nvim)"
elif command -v vim >/dev/null 2>&1; then
  EDITOR="$(command -v vim)"
else
  EDITOR="$(command -v vi)"
fi
export EDITOR
export VISUAL="$EDITOR"
export PAGER=/usr/bin/less

#export BROWSER="/Users/t/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome -incognito"
export BROWSER="/Applications/Firefox.app/Contents/MacOS/firefox --private-window"

case "$TERM" in
    *kitty) export TERMCMD="kitty";;
esac

export GOPATH="$HOME/go"
export PATH="$PATH:$GOPATH/bin"

export PATH="/usr/local/opt/ncurses/bin:$PATH"
export PATH="/usr/local/opt/openssl/bin:$PATH"
export PATH="/usr/local/bin:$PATH"
export PATH="/usr/local/opt/ruby/bin:$PATH"
export PATH="$PATH:$HOME/Library/Python/3.9/bin"

export HOMEBREW_CASK_OPTS="--appdir=$HOME/Applications"
export PATH="/usr/local/Cellar/:$PATH"

# Rust toolchain
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Homebrew (Linux)
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv sh)"
fi

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# Add RVM to PATH for scripting. Make sure this is the last PATH variable change.
export PATH="$PATH:$HOME/.rvm/bin"
[ -s "$HOME/.rvm/scripts/rvm" ] && . "$HOME/.rvm/scripts/rvm" # Load RVM into a shell session *as a function*
