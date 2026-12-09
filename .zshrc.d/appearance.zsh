typeset -g _zsh_appearance_root="${${(%):-%x}:A:h:h}/appearance"

zsh-appearance() {
  emulate -L zsh
  local preset=${1:-warp}
  local theme="$_zsh_appearance_root/$preset"

  if [[ $preset == *[^a-zA-Z0-9_-]* || ! -r $theme/starship.toml ||
        ! -r $theme/syntax-highlighting.ini || ! -r $theme/fzf-tab.zsh ]]; then
    print -ru2 -- "zsh-appearance: unknown preset '$preset'."
    return 1
  fi

  # Replace our own selection and respect an explicitly set Starship config.
  if [[ -z ${STARSHIP_CONFIG:-} || $STARSHIP_CONFIG == "${_ZSH_APPEARANCE_STARSHIP_CONFIG:-}" ]]; then
    export STARSHIP_CONFIG="$theme/starship.toml"
    export _ZSH_APPEARANCE_STARSHIP_CONFIG="$STARSHIP_CONFIG"
  else
    unset _ZSH_APPEARANCE_STARSHIP_CONFIG
  fi

  if (( $+functions[fast-theme] )); then
    # Apply the theme to this session's styles without a shared cache write.
    FAST_WORK_DIR="$theme" fast-theme -q --xchg "$theme/syntax-highlighting.ini"
  fi

  source "$theme/fzf-tab.zsh"
}

zsh-appearance warp
