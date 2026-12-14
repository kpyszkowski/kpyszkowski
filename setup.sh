#!/bin/sh
# Run every category installer. Arguments are forwarded to each script.
#
# Usage: sh setup.sh [--backup]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

sh "$SCRIPT_DIR/configs/vscode/install.sh" "$@"
sh "$SCRIPT_DIR/configs/terminal/install.sh" "$@"
sh "$SCRIPT_DIR/configs/shell/install.sh" "$@"
sh "$SCRIPT_DIR/configs/fonts/install.sh" "$@"
sh "$SCRIPT_DIR/configs/keyboard/install.sh" "$@"
