# zsh-dotfiles

Zsh config for macOS and Arch Linux with a Starship prompt, syntax highlighting, and fuzzy Tab completion.

## Setup

Install Git, Zsh, Starship, and a version of fzf that supports `fzf --zsh`. Select a Nerd Font in your terminal for the prompt icons.

Install Antidote through your package manager.

- macOS — `brew install antidote`
- Arch Linux — `zsh-antidote` from the AUR
- Nix or another layout — Set `ANTIDOTE_INIT_FILE` in your environment to the installed `antidote.zsh` before starting Zsh.

Move any existing `~/.config/zsh` directory and `~/.zshenv` file aside before setting up the default layout.

```sh
git clone https://github.com/irisblur17/zsh-dotfiles.git ~/.config/zsh
ln -s ~/.config/zsh/.zshenv ~/.zshenv
exec zsh
```

On first startup, Antidote downloads the plugins in [`.zsh_plugins.txt`](.zsh_plugins.txt) that it hasn't cached. If Antidote is missing, Zsh prints an installation hint and still starts.

## Appearance

New shells use Warp by default. Preview Warp or DMS Purple from the repository root.

```sh
zsh scripts/prompt-preview.zsh demo warp
zsh scripts/prompt-preview.zsh demo dms-purple
```

Add `--interactive` to try the theme in a temporary shell. Press `Ctrl+U`, type `cd ` with a trailing space, then press `Tab` to open the menu. Press `Esc` to close it. Clear the line with `Ctrl+U` and run `exit` to return.

To select a theme for new shells, set the `theme` path in [`.zshrc.d/appearance.zsh`](.zshrc.d/appearance.zsh) to the corresponding directory under [`appearance/`](appearance/).
