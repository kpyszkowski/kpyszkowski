#!/bin/sh
# Install the fonts used by the VS Code and Ghostty configurations.
#
# Usage: sh install.sh [--backup]
# (--backup is accepted for consistency with the other installers; this
# script has no files to back up.)

set -eu

BACKUP=0

usage() {
  cat <<'EOF'
Usage: install.sh [--backup]

  --backup   Accepted for consistency; this script has no files to back up.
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

for font in font-fira-code-nerd-font; do
  if ! brew list --cask "$font" >/dev/null 2>&1; then
    echo "$font not found; installing with Homebrew..."
    brew install --cask "$font"
  fi
done
