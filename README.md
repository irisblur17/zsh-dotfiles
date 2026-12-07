# zdotdir

Personal Zsh configuration using `ZDOTDIR`.

Install Antidote before starting Zsh. On Arch, install `zsh-antidote` from the AUR. On macOS, run `brew install antidote`.

For a Nix package or another layout, set `ANTIDOTE_INIT_FILE` to the installed `antidote.zsh` before `.zshrc` runs.

To use it, clone this repo and create symlinks from your home directory:

```sh
ln -s ~/.config/zsh/.zshenv ~/.zshenv
ln -s ~/.config/zsh/.zshrc ~/.zshrc
```

## Appearance

Install `starship` and a version of `fzf` that supports `fzf --zsh`. Use a Nerd Font in the terminal to display the prompt icons.

New shells use the Warp appearance by default. DMS Purple is also available for preview.

From the repository root, run either preview for the theme you want to try.

```sh
zsh scripts/prompt-preview.zsh demo warp
zsh scripts/prompt-preview.zsh demo dms-purple --interactive
```

The plain demo prints sample prompts and highlighted commands. Add `--interactive` to try the prompt, syntax colors, and Tab completion together in a temporary shell.
