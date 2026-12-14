#!/bin/sh
# Deploy the Ghostty and Starship configuration from this directory.
#
# - Installs Ghostty and Starship with Homebrew when they are missing.
# - Copies ghostty.conf and starship.toml into place.
# - Adds the Starship init line to .zshrc when it is not there yet.
# - Never fails because a config file is missing.
#
# Usage: sh install.sh [--backup]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
GHOSTTY_CONFIG="$GHOSTTY_DIR/config.ghostty"
STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml"
ZSHRC="$HOME/.zshrc"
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

if [ ! -d "/Applications/Ghostty.app" ] && ! command -v ghostty >/dev/null 2>&1; then
  echo "Ghostty not found; installing with Homebrew..."
  brew install --cask ghostty
fi

if ! command -v starship >/dev/null 2>&1; then
  echo "Starship not found; installing with Homebrew..."
  brew install starship
fi

mkdir -p "$GHOSTTY_DIR"
if [ -f "$SCRIPT_DIR/ghostty.conf" ]; then
  backup_file "$GHOSTTY_CONFIG"
  cp "$SCRIPT_DIR/ghostty.conf" "$GHOSTTY_CONFIG"
  echo "Deployed $GHOSTTY_CONFIG"
else
  echo "warning: $SCRIPT_DIR/ghostty.conf not found; skipping Ghostty config." >&2
fi

mkdir -p "$(dirname -- "$STARSHIP_CONFIG")"
if [ -f "$SCRIPT_DIR/starship.toml" ]; then
  backup_file "$STARSHIP_CONFIG"
  cp "$SCRIPT_DIR/starship.toml" "$STARSHIP_CONFIG"
  echo "Deployed $STARSHIP_CONFIG"
else
  echo "warning: $SCRIPT_DIR/starship.toml not found; skipping Starship config." >&2
fi

# An empty ~/.hushlogin suppresses the "Last login" banner on shell start.
if [ ! -f "$HOME/.hushlogin" ]; then
  : > "$HOME/.hushlogin"
  echo "Created $HOME/.hushlogin"
fi

if [ -f "$ZSHRC" ] && grep -q 'starship init zsh' "$ZSHRC"; then
  echo "Starship already initialized in $ZSHRC"
else
  backup_file "$ZSHRC"
  {
    echo ''
    echo '# Starship prompt'
    echo 'eval "$(starship init zsh)"'
  } >> "$ZSHRC"
  echo "Added Starship init to $ZSHRC"
fi
