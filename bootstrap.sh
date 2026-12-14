#!/bin/sh
# Run the setup without cloning the repo.
#
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/kpyszkowski/kpyszkowski/main/bootstrap.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/kpyszkowski/kpyszkowski/main/bootstrap.sh | sh -s -- --backup

set -eu

URL="https://github.com/kpyszkowski/kpyszkowski/archive/refs/heads/main.tar.gz"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fsSL "$URL" | tar -xz -C "$TMP_DIR"
sh "$TMP_DIR/kpyszkowski-main/setup.sh" "$@"
