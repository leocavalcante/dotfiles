# Dotfiles

Personal configuration for Zsh, Fish, Neovim, tmux, terminal apps, and development tools.

## Install

Install Git, GNU Stow, and Zsh. On macOS, add this line to `~/.stowrc` first to keep Pi settings machine-local:

```text
--ignore=(^|/)\.pi/agent/settings\.json$
```

```sh
git clone https://github.com/leocavalcante/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
stow --no-folding .
```

`--no-folding` keeps machine-local files out of the repository. Replace existing folded links with real directories first; on macOS, also replace any existing Pi settings symlink with a private copy.

For Alacritty, select the platform configuration:

```sh
# Replace macos with windows as needed.
ln -sfn platforms/macos.toml ~/.dotfiles/.config/alacritty/platform.toml
```

For tmux plugins, clone TPM once:

```sh
git clone https://github.com/tmux-plugins/tpm.git ~/.tmux/plugins/tpm
```

Start tmux (or reload with `tmux source-file ~/.tmux.conf`), then press `Ctrl-Space`
followed by `Shift-I` to install the configured plugins.

## Update

```sh
cd ~/.dotfiles
git pull --ff-only && stow --no-folding --restow .
```

## Termux theme

On Termux, back up any existing `~/.termux/colors.properties`, then apply GitHub Dark:

```sh
mkdir -p ~/.termux
cp ~/.dotfiles/themes/github-dark/termux-colors.properties ~/.termux/colors.properties
termux-reload-settings
```

## Copilot CLI theme

After installing or updating Copilot CLI, apply its built-in GitHub theme:

```sh
sh ~/.dotfiles/scripts/apply-copilot-theme
```

This preserves other machine-local Copilot settings. The CLI calls the theme
`github`; it does not offer a separate `github-dark` setting.

## License

MIT
