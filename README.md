# zdotdir

Personal Zsh configuration using `ZDOTDIR`.

Install Antidote before starting Zsh. On Arch, install `zsh-antidote` from the AUR. On macOS, run `brew install antidote`.

For a Nix package or another layout, set `ANTIDOTE_INIT_FILE` to the installed `antidote.zsh` before `.zshrc` runs.

Clone this repo into `~/.config/zsh` (or `zsh` under `XDG_CONFIG_HOME`), then link its startup files from your home directory.

```sh
zsh_dir="${XDG_CONFIG_HOME:-$HOME/.config}/zsh"
ln -s "$zsh_dir/.zshenv" "$HOME/.zshenv"
ln -s "$zsh_dir/.zshrc" "$HOME/.zshrc"
```

## Personal settings

Put machine-specific preferences in `~/.config/zsh-custom.zsh` (or `zsh-custom.zsh` under `XDG_CONFIG_HOME`). Zsh sources this file after the shared modules, so you can override aliases, shell options, and appearance. For example, the file can contain:

```zsh
zsh-appearance dms-purple
alias gs='git status --short'
```

Open a new terminal to apply your settings. Update the standard checkout with `git -C "${XDG_CONFIG_HOME:-$HOME/.config}/zsh" pull --ff-only`. The personal settings file lives outside that checkout.

## Appearance

Install `starship` and a version of `fzf` that supports `fzf --zsh`. Use a Nerd Font in the terminal to display the prompt icons.

New shells use `warp` by default. Run `zsh-appearance dms-purple` or `zsh-appearance warp` to switch the prompt, syntax highlighting, and Tab completion colors in the current shell. An explicitly set `STARSHIP_CONFIG` still takes precedence for the prompt.

From the repository root, run either preview for the theme you want to try.

```sh
zsh scripts/prompt-preview.zsh demo warp
zsh scripts/prompt-preview.zsh demo dms-purple --interactive
```

The plain demo prints sample prompts and highlighted commands. Add `--interactive` to try the prompt, syntax colors, and Tab completion together in a temporary shell.
