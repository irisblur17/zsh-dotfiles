() {
  local init
  (( $+commands[fzf] )) || return 0
  init=$(command fzf --zsh 2>/dev/null) || return 0
  eval "$init"
}
