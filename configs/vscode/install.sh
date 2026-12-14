#!/bin/sh
# Deploy the Visual Studio Code configuration from this directory.
#
# - Installs VS Code with Homebrew when it is missing.
# - Copies settings.jsonc as settings.json and keybindings.json.
# - Installs every extension listed in extensions.txt.
# - Never fails because a config file or extension is missing.
#
# Usage: sh install.sh [--backup]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
VSCODE_APP="/Applications/Visual Studio Code.app"
VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
BACKUP=0

usage() {
  cat <<'EOF'
Usage: install.sh [--backup]

  --backup   Keep a timestamped copy of files that get overwritten.
  -h, --help Show this help.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --backup) BACKUP=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "error: unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if [ "$(uname -s)" != "Darwin" ]; then
  echo "error: this script only supports macOS (Darwin)." >&2
  exit 1
fi

if ! command -v brew >/dev/null 2>&1; then
  echo "error: Homebrew is required but was not found." >&2
  exit 1
fi

backup_file() {
  [ "$BACKUP" -eq 1 ] || return 0
  [ -f "$1" ] || return 0
  stamp=$(date +%Y%m%d-%H%M%S)
  cp -p "$1" "$1.bak.$stamp"
  echo "Backed up $1 -> $1.bak.$stamp"
}

if [ ! -d "$VSCODE_APP" ] && ! command -v code >/dev/null 2>&1; then
  echo "Visual Studio Code not found; installing with Homebrew..."
  brew install --cask visual-studio-code
fi

# The code CLI may be missing even when the app is installed.
CODE_BIN=""
if command -v code >/dev/null 2>&1; then
  CODE_BIN=$(command -v code)
elif [ -x "$VSCODE_APP/Contents/Resources/app/bin/code" ]; then
  CODE_BIN="$VSCODE_APP/Contents/Resources/app/bin/code"
fi

mkdir -p "$VSCODE_USER_DIR"

if [ -f "$SCRIPT_DIR/settings.jsonc" ]; then
  backup_file "$VSCODE_USER_DIR/settings.json"
  cp "$SCRIPT_DIR/settings.jsonc" "$VSCODE_USER_DIR/settings.json"
  echo "Deployed settings.json"
else
  echo "warning: $SCRIPT_DIR/settings.jsonc not found; skipping settings." >&2
fi

if [ -f "$SCRIPT_DIR/keybindings.json" ]; then
  backup_file "$VSCODE_USER_DIR/keybindings.json"
  cp "$SCRIPT_DIR/keybindings.json" "$VSCODE_USER_DIR/keybindings.json"
  echo "Deployed keybindings.json"
else
  echo "warning: $SCRIPT_DIR/keybindings.json not found; skipping keybindings." >&2
fi

if [ -f "$SCRIPT_DIR/extensions.txt" ] && [ -n "$CODE_BIN" ]; then
  while IFS= read -r ext || [ -n "$ext" ]; do
    case "$ext" in
      ''|'#'*) continue ;;
    esac
    if "$CODE_BIN" --install-extension "$ext" >/dev/null 2>&1; then
      echo "Extension installed: $ext"
    else
      echo "warning: could not install extension: $ext" >&2
    fi
  done < "$SCRIPT_DIR/extensions.txt"
elif [ -z "$CODE_BIN" ]; then
  echo "warning: the 'code' CLI is not available; skipping extension install." >&2
fi
