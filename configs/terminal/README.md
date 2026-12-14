# Terminal configuration (Ghostty + Starship)

## Install

From the repo root:

```sh
sh configs/terminal/install.sh
```

The script:

- installs Ghostty (`brew install --cask ghostty`) and Starship (`brew install starship`) when missing,
- deploys [ghostty.conf](ghostty.conf) to `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`,
- deploys [starship.toml](starship.toml) to `${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml`,
- appends `eval "$(starship init zsh)"` to `.zshrc` when it is not there yet,
- creates an empty `~/.hushlogin` to suppress the "Last login" banner.

It exits with an error only for real failures (non-macOS, missing Homebrew, failed install), never because a config file is missing.

Pass `--backup` to keep timestamped copies of files that get overwritten.

## Files

| File           | Deployed to                                                            |
| -------------- | ---------------------------------------------------------------------- |
| `ghostty.conf` | `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty`   |
| `starship.toml`| `${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml`                      |

## Fonts

Ghostty uses FiraCode Nerd Font:

```sh
brew install --cask font-fira-code-nerd-font
```
