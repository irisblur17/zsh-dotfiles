() {
  local preset=warp  # warp or dms-purple
  local theme="${${(%):-%x}:A:h:h}/appearance/$preset"

  if [[ -z ${STARSHIP_CONFIG:-} ]]; then
    export STARSHIP_CONFIG="$theme/starship.toml"
  fi

  if (( $+functions[fast-theme] )); then
    # Apply the theme to this session's styles without a shared cache write.
    FAST_WORK_DIR="$theme" fast-theme -q --xchg "$theme/syntax-highlighting.ini"
  fi

  source "$theme/fzf-tab.zsh"
}
