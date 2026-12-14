# Keyboard remaps

hidutil key remaps for the MonsGeek 2.4G wireless keyboard and the built-in keyboard, kept applied by a LaunchAgent watcher.

## Install

From the repo root:

```sh
sh configs/keyboard/install.sh
```

The script:

- copies [keymap-apply.sh](keymap-apply.sh) and [keymap-watch.sh](keymap-watch.sh) to `$(brew --prefix)/libexec/kpyszkowski` (outside `$HOME`),
- writes the `com.kamil.m1w-keymap` LaunchAgent plist to `~/Library/LaunchAgents` (launchd only loads user agents from there),
- reloads the agent so the watcher starts immediately.

Pass `--backup` to keep a timestamped copy of an existing plist.

## Remaps

| Keyboard | Remap |
| --- | --- |
| MonsGeek 2.4G (`0x3151/0x4011`) | right Cmd → right Alt, Insert → PageUp, Home → Insert, Delete → End, End → Delete |
| Built-in (`0x5ac`, Product `Keyboard`) | right Cmd → right Alt |

Left Cmd is intentionally untouched.

## Why a watcher

`hidutil`'s `UserKeyMapping` belongs to a specific IOHIDDevice object and is lost on sleep/wake, dock re-enumeration or when the wireless receiver drops off the bus. [keymap-watch.sh](keymap-watch.sh) re-applies it whenever it goes missing.

Logs go to `~/Library/Logs/keymap.log`.
