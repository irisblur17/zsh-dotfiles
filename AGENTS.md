# Working on zsh-dotfiles

- Keep the Zsh configuration small and readable. Reuse existing logic and preserve behavior outside the requested change. Refactor when it makes the affected code simpler to maintain.
- Keep startup portable across macOS and Arch Linux. Load Antidote from the installed package and preserve `ANTIDOTE_INIT_FILE` for Nix and other layouts. Print an install hint and continue startup when Antidote is missing.
- Keep each preset under `appearance/` with its `starship.toml`, syntax highlighting, and Tab completion styles together.
- Run `zsh -n` on each changed Zsh file. For startup changes, test with a temporary `ZDOTDIR`.
- Preview appearance changes with `zsh scripts/prompt-preview.zsh demo <preset>`. Use `--interactive` to check syntax highlighting and Tab completion in the live shell.
