() {
  # Keep the terminal background and use Primary Container for the focused row.
  local -a flags=(
    '--color=bg:-1,fg:#e6e0e9,bg+:#4f378b,fg+:#e6e0e9,gutter:#49454e'
    '--color=hl:#d0bcff,hl+:#d0bcff,prompt:#d0bcff,pointer:#d0bcff,marker:#d0bcff'
    '--color=info:#cac4cf,header:#cac4cf,separator:#49454e,border:#49454e'
    '--pointer=▊'
    '--highlight-line'
  )

  # Keep all three fzf-tab fields and append a blank cell to the display only.
  # Plain trailing spaces are trimmed. Older fzf versions can skip the template.
  local padding=$'--with-nth={1..3}\u2800'
  if (( $+commands[fzf] )) &&
     FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE= command fzf "$padding" --filter=probe <<< probe >/dev/null 2>&1; then
    flags+=("$padding")
  fi

  zstyle ':fzf-tab:*' fzf-flags "${flags[@]}"
}

# Use the menu foreground for completion group markers.
zstyle ':fzf-tab:*' group-colors ''
