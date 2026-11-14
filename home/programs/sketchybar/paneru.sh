# Keeps the paneru workspace / window dot items in sketchybar up to date.
# Wrapped by writeShellApplication; JQ_PROGRAM and MAX_DOTS come from runtimeEnv.

SKETCHYBAR=/opt/homebrew/bin/sketchybar
memo='{"ws":{},"disp":{}}'
last=""

refresh() {
  local state displays
  local -a lines
  state=$(paneru query state --json 2>/dev/null) || return 0
  displays=$("$SKETCHYBAR" --query displays) || return 0
  mapfile -t lines < <(jq -n -r \
    --argjson state "$state" \
    --argjson displays "$displays" \
    --argjson memo "$memo" \
    --argjson max "$MAX_DOTS" \
    -f "$JQ_PROGRAM")
  [ "${#lines[@]}" -gt 1 ] || return 0
  memo=${lines[0]}
  # Re-sending unchanged values would restart running animations.
  [ "${lines[*]:1}" != "$last" ] || return 0
  last="${lines[*]:1}"
  "$SKETCHYBAR" --animate tanh 8 "${lines[@]:1}"
}

sub_pid=""
trap '[ -n "$sub_pid" ] && kill "$sub_pid" 2>/dev/null' EXIT
trap 'exit 0' TERM INT

while true; do
  exec {events}< <(paneru subscribe --json 2>/dev/null)
  sub_pid=$!
  refresh
  while read -r -u "$events" event; do
    # Paneru sends on_screen_changed for every frame of its own window
    # animations; everything the bar shows is covered by the other events.
    case "$event" in
      *'"event":"on_screen_changed"'*) ;;
      *) refresh ;;
    esac
  done
  exec {events}<&-
  # paneru is not running (yet) or restarted
  sleep 2
done
