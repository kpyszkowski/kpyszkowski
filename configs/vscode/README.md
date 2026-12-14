# Visual Studio Code configuration

## Install

From the repo root:

```sh
sh configs/vscode/install.sh
```

The script:

- installs VS Code with Homebrew when it is missing,
- deploys [settings.jsonc](settings.jsonc) as `settings.json` and [keybindings.json](keybindings.json),
- installs every extension from [extensions.txt](extensions.txt), continuing when one fails.

It exits with an error only for real failures (non-macOS, missing Homebrew, failed install), never because a config file or extension is missing.

Pass `--backup` to keep timestamped copies of files that get overwritten.

## Version

The extension used to customize the UI is deprecated. It means it doesn't work with latest VSC. It needs to be downgraded.
For Homebrew to install old version of application it needs to be in a tap. Local tap needs to be created:

```sh
brew tap-new kpyszkowski/local
mkdir -p $(brew --repo kpyszkowski/local)/Casks
curl -o $(brew --repo kpyszkowski/local)/Casks https://raw.githubusercontent.com/Homebrew/homebrew-cask/b8fe6eb/Casks/v/visual-studio-code.rb
brew install --cask kpyszkowski/local/visual-studio-code
```

To prevent it being automatically updated, update mode setting must me changed:

```json
{
  "update.mode": "manual"
}
```

> [!tip]
>
> It is already included in the [settings file](settings.jsonc).

## Extensions

The install script takes care of them. Manually, from the repo root:

```sh
xargs -n 1 code --install-extension < ./configs/vscode/extensions.txt
```

## Settings

The install script copies the [settings file](settings.jsonc) to the local settings file. Manually, copy its contents to the VSC local settings file.

> [!tip]
>
> To open the local settings file double tap Shift and type `> user settings json`

## Fonts

Settings include FiraCode Nerd Font as the UI and Editor font. `configs/fonts/install.sh` installs it, or manually:

```sh
brew install --cask font-fira-code-nerd-font
```
