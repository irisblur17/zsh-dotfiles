#!/bin/zsh
#
# .zshrc - Zsh file loaded on interactive shell sessions.
#

# Lazy-load (autoload) Zsh function files from a directory.
ZFUNCDIR=${ZDOTDIR:-$HOME}/.zfunctions
fpath=($ZFUNCDIR $fpath)
autoload -Uz $ZFUNCDIR/*(.:t)

# Set any zstyles you might use for configuration.
[[ ! -f ${ZDOTDIR:-$HOME}/.zstyles ]] || source ${ZDOTDIR:-$HOME}/.zstyles

# Load Antidote from the installed package.
if _antidote_init_file=$(antidote-init-path); then
  source "$_antidote_init_file" && antidote load
fi
unset _antidote_init_file

# Source anything in .zshrc.d.
for _rc in ${ZDOTDIR:-$HOME}/.zshrc.d/*.zsh(N); do
  # Ignore tilde files.
  if [[ $_rc:t != '~'* ]]; then
    source "$_rc"
  fi
done
unset _rc

# Apply personal overrides after the shared configuration.
_zsh_custom_file="${XDG_CONFIG_HOME:-$HOME/.config}/zsh-custom.zsh"
if [[ -f $_zsh_custom_file && -r $_zsh_custom_file ]]; then
  source "$_zsh_custom_file"
fi
unset _zsh_custom_file
