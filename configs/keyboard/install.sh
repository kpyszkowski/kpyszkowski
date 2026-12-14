#!/bin/sh
# Deploy the keyboard remap helpers and their LaunchAgent.
#
# The helper scripts live outside $HOME, under the Homebrew prefix:
#   $(brew --prefix)/libexec/kpyszkowski
# The LaunchAgent plist has to stay in ~/Library/LaunchAgents: launchd only
# loads per-user agents from there.
#
# Usage: sh install.sh [--backup]

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LABEL="com.kamil.m1w-keymap"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"
LOG="$HOME/Library/Logs/keymap.log"
BACKUP=0

usage() {
  cat <<'EOF'
Usage: install.sh [--backup]

  --backup   Keep a timestamped copy of an existing LaunchAgent plist.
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

BREW_PREFIX=$(brew --prefix)
PAYLOAD_DIR="$BREW_PREFIX/libexec/kpyszkowski"

if ! mkdir -p "$PAYLOAD_DIR"; then
  echo "error: cannot create $PAYLOAD_DIR (check permissions on $BREW_PREFIX)." >&2
  exit 1
fi
mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"

for script in keymap-apply.sh keymap-watch.sh; do
  if [ -f "$SCRIPT_DIR/$script" ]; then
    cp "$SCRIPT_DIR/$script" "$PAYLOAD_DIR/$script"
    chmod +x "$PAYLOAD_DIR/$script"
  else
    echo "warning: $SCRIPT_DIR/$script not found; skipping." >&2
  fi
done
echo "Deployed helpers to $PAYLOAD_DIR"

if [ "$BACKUP" -eq 1 ] && [ -f "$PLIST" ]; then
  stamp=$(date +%Y%m%d-%H%M%S)
  cp -p "$PLIST" "$PLIST.bak.$stamp"
  echo "Backed up $PLIST -> $PLIST.bak.$stamp"
fi

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">

<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$LABEL</string>

    <key>ProgramArguments</key>
    <array>
        <string>$PAYLOAD_DIR/keymap-watch.sh</string>
    </array>

    <key>RunAtLoad</key>
    <true/>

    <key>KeepAlive</key>
    <true/>

    <key>ThrottleInterval</key>
    <integer>10</integer>

    <key>ProcessType</key>
    <string>Background</string>

    <key>StandardOutPath</key>
    <string>$LOG</string>
    <key>StandardErrorPath</key>
    <string>$LOG</string>
</dict>
</plist>
EOF
echo "Wrote $PLIST"

UID_NUM=$(id -u)
launchctl bootout "gui/$UID_NUM/$LABEL" >/dev/null 2>&1 || true
if launchctl bootstrap "gui/$UID_NUM" "$PLIST"; then
  echo "Loaded $LABEL"
else
  echo "warning: could not load $LABEL; it will start at next login." >&2
fi
