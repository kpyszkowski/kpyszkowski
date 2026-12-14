#!/bin/zsh
# Keeps the key remaps applied.
#
# hidutil's UserKeyMapping is a property on a specific IOHIDDevice object, so it
# is lost whenever the HID service is recreated: system sleep/wake, Thunderbolt
# dock re-enumeration, or the receiver dropping off the USB bus. This re-applies
# it whenever it goes missing, which covers all of those.
#
# States, per target, distinguished so we never spin retrying against a missing
# dongle:
#   ABSENT - no HID service matching (nothing to map; just wait)
#   NULL   - device present, mapping not applied -> apply
#   SET    - device present, mapping applied
#
# SET is detected by the presence of the mapping entries rather than by looking
# for an "unmapped" marker: an unmapped device reports either "(null)" (property
# never set) or "()" (cleared to an empty array), and both must count as NULL.

set -u

SCRIPT_DIR="${0:A:h}"
APPLY="$SCRIPT_DIR/keymap-apply.sh"
LOG="$HOME/Library/Logs/keymap.log"
INTERVAL=15

MATCHINGS=(
  '{"VendorID":0x3151,"ProductID":0x4011}'
  '{"VendorID":0x5ac,"ProductID":0xffff,"Product":"Keyboard"}'
)
LABELS=(monsgeek builtin)

stamp() { date '+%Y-%m-%d %H:%M:%S'; }
log() { print -r -- "$(stamp) $1" >> "$LOG"; }

states=()

while true; do
  need_apply=0
  current_states=()

  for (( i = 1; i <= $#MATCHINGS; i++ )); do
    out=$(/usr/bin/hidutil property --matching "${MATCHINGS[$i]}" --get UserKeyMapping 2>/dev/null)

    if [[ -z "$out" ]]; then
      current=ABSENT
    elif [[ "$out" == *HIDKeyboardModifierMappingSrc* ]]; then
      current=SET
    else
      current=NULL
      need_apply=1
    fi

    current_states+=("$current")

    if [[ "$current" != "${states[$i]:-INIT}" ]]; then
      log "${LABELS[$i]} state=$current"
    fi
  done

  states=("${current_states[@]}")

  if [[ $need_apply == 1 ]]; then
    if "$APPLY" >>"$LOG" 2>&1; then
      log "re-applied remaps"
    else
      log "apply failed"
    fi
  fi

  sleep "$INTERVAL"
done
