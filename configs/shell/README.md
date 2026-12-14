# Shell configuration (zsh)

## Install

From the repo root:

```sh
sh configs/shell/install.sh
```

The script:

- installs `fnm`, `zsh-autosuggestions` and `zsh-syntax-highlighting` with Homebrew when missing,
- deploys [zshrc](zshrc) to `~/.zshrc`.

It exits with an error only for real failures (non-macOS, missing Homebrew, failed install), never because a config file is missing.

Pass `--backup` to keep a timestamped copy of `~/.zshrc` before overwriting it.

## Notes

- Plugin paths are resolved with `$(brew --prefix)`, so the same file works on Intel and Apple Silicon.
- `fnm`, the plugins and Starship are sourced only when available; a missing tool does not break the shell.
- Machine-specific entries (for example an Android platform-tools `PATH`) are intentionally not synced. Add them per machine.
