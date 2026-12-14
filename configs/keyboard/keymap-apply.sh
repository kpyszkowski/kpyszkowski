#!/bin/zsh
# Applies the key remaps. Each target is independent: a missing device is
# reported and skipped, but does not prevent the other keyboard being mapped.
#
# MonsGeek 2.4G Wireless Keyboard (2.4G dongle, 0x3151/0x4011):
#   right Cmd (0xE7) -> right Alt (0xE6)
#   Insert -> PageUp, Home -> Insert, Delete -> End, End -> Delete
#
# MacBook built-in keyboard (0x5ac, Product "Keyboard"):
#   right Cmd (0xE7) -> right Alt (0xE6)
#   Left Cmd is deliberately not remapped: the mapping only matches usage 0xE7
#   (right GUI), so 0xE3 (left GUI) is untouched.
#
# Product "Keyboard" is matched on purpose to exclude the built-in mouse, which
# shares vendor/product with the keyboard.

set -u

MONSGEEK_MATCHING='{"VendorID":0x3151,"ProductID":0x4011}'
BUILTIN_MATCHING='{"VendorID":0x5ac,"ProductID":0xffff,"Product":"Keyboard"}'

MONSGEEK_MAPPING='{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6},
  {"HIDKeyboardModifierMappingSrc":0x70000004A,"HIDKeyboardModifierMappingDst":0x70000004C},
  {"HIDKeyboardModifierMappingSrc":0x70000004B,"HIDKeyboardModifierMappingDst":0x70000004A},
  {"HIDKeyboardModifierMappingSrc":0x70000004E,"HIDKeyboardModifierMappingDst":0x70000004D},
  {"HIDKeyboardModifierMappingSrc":0x70000004D,"HIDKeyboardModifierMappingDst":0x70000004E}
]}'

BUILTIN_MAPPING='{"UserKeyMapping":[
  {"HIDKeyboardModifierMappingSrc":0x7000000E7,"HIDKeyboardModifierMappingDst":0x7000000E6}
]}'

# A --get returns rows only when a device actually matches, so a non-empty
# result is the presence test. hidutil --set exits 0 even when nothing matches,
# which is why presence is checked first rather than trusted afterwards.
present() { [[ -n "$(/usr/bin/hidutil property --matching "$1" --get UserKeyMapping 2>/dev/null)" ]]; }

apply_map() {
  local matching=$1 mapping=$2 label=$3

  for _ in {1..30}; do
    if present "$matching"; then
      break
    fi
    sleep 1
  done

  if ! present "$matching"; then
    print -u2 "keymap-apply: $label not found; skipped"
    return 1
  fi

  /usr/bin/hidutil property --matching "$matching" --set "$mapping" || {
    print -u2 "keymap-apply: $label failed to apply"
    return 1
  }

  print "keymap-apply: $label mapped"
  return 0
}

# Exit 0 if at least one target applied, so an unplugged keyboard does not make
# this look like a hard failure to the watcher.
# "status" is read-only in zsh (it is an alias for $?), so use rc here.
rc=0
apply_map "$MONSGEEK_MATCHING" "$MONSGEEK_MAPPING" "monsgeek 0x3151/0x4011" || rc=1
apply_map "$BUILTIN_MATCHING" "$BUILTIN_MAPPING" "builtin 0x5ac keyboard" || rc=1

exit "$rc"
