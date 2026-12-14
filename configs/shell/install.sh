#!/bin/sh
# Deploy the zsh configuration from this directory.
#
# - Installs fnm, zsh-autosuggestions and zsh-syntax-highlighting with Homebrew.
# - Copies zshrc to ~/.zshrc.
# - Never fails because a config file is missing.
#
# Usage: sh install.sh [--backup]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ZSHRC="$HOME/.zshrc"
BACKUP=0

usage() {
  cat <<'EOF'
Usage: install.sh [--backup]

  --backup   Keep a timestamped copy of ~/.zshrc before overwriting it.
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

for pkg in fnm zsh-autosuggestions zsh-syntax-highlighting; do
  if ! brew list --formula "$pkg" >/dev/null 2>&1; then
    echo "$pkg not found; installing with Homebrew..."
    brew install "$pkg"
  fi
done

if [ -f "$SCRIPT_DIR/zshrc" ]; then
  if [ "$BACKUP" -eq 1 ] && [ -f "$ZSHRC" ]; then
    stamp=$(date +%Y%m%d-%H%M%S)
    cp -p "$ZSHRC" "$ZSHRC.bak.$stamp"
    echo "Backed up $ZSHRC -> $ZSHRC.bak.$stamp"
  fi
  cp "$SCRIPT_DIR/zshrc" "$ZSHRC"
  echo "Deployed $ZSHRC"
else
  echo "warning: $SCRIPT_DIR/zshrc not found; skipping zsh config." >&2
fi
