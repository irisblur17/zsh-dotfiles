#!/bin/zsh
#
# .aliases - Set whatever shell aliases you want.
#

# single character aliases - be sparing!
alias _=sudo
alias g=git

# Prefer Vim when installed.
(( $+commands[vim] )) && alias vi=vim

# more ways to ls
alias ldot='ls -ld .*'

# fix common typos
alias quit='exit'
alias cd..='cd ..'

# tar
alias tarls="tar -tvf"
alias untar="tar -xf"

# find
(( $+commands[fd] )) || alias fd='find . -type d -name'
alias ff='find . -type f -name'

# url encode/decode
alias urldecode='python3 -c "import sys, urllib.parse as ul; \
    print(ul.unquote_plus(sys.argv[1]))"'
alias urlencode='python3 -c "import sys, urllib.parse as ul; \
    print (ul.quote_plus(sys.argv[1]))"'

# misc
alias please=sudo
alias zbench='for i in {1..10}; do /usr/bin/time zsh -lic exit; done'
alias zdot='cd ${ZDOTDIR:-~}'

function zshrc {
  local default_editor=vi
  local -a editor

  (( $+commands[vim] )) && default_editor=vim
  editor=(${(z)${EDITOR:-$default_editor}})
  "${(@Q)editor}" "${ZDOTDIR:-$HOME}/.zshrc"
}
