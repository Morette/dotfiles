#!/bin/sh
# Toggle the given pane between tiled and a centered floating pane (95% of the window).
# Usage: float-toggle.sh <pane_id>
pane="$1"
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"
t() { "$TMUX_BIN" "$@"; }

if [ "$(t display -p -t "$pane" '#{pane_floating_flag}')" = 1 ]; then
  # Back to tiled: re-insert at the original position, then restore the old layout.
  layout=$(t show-options -pqv -t "$pane" @float_prev_layout)
  idx=$(t show-options -pqv -t "$pane" @float_prev_index)
  case "$idx" in ''|*[!0-9]*) idx=1 ;; esac
  tiled=$(t list-panes -t "$pane" -F '#{pane_id} #{pane_floating_flag}' | awk '$2==0{print $1}')
  if [ -z "$tiled" ]; then
    t display-message "float-toggle: no tiled pane to return to (kill the float with prefix+x)"
    exit 0
  fi
  ntiled=$(echo "$tiled" | wc -l | tr -d ' ')
  saved_n=$(t show-options -pqv -t "$pane" @float_prev_count)
  if [ "$idx" -le 1 ]; then
    target=$(echo "$tiled" | sed -n '1p'); before="-b"
  else
    target=$(echo "$tiled" | sed -n "$((idx - 1))p"); before=""
    [ -n "$target" ] || target=$(echo "$tiled" | tail -n 1)
  fi
  t join-pane -h $before -s "$pane" -t "$target" || exit 1
  # only restore the saved layout if the tiled pane count is unchanged (else it is stale)
  if [ -n "$layout" ] && [ "$saved_n" = "$((ntiled + 1))" ]; then
    t select-layout -t "$pane" "$layout" 2>/dev/null
  fi
  t set-option -pu -t "$pane" @float_prev_layout
  t select-pane -t "$pane"
else
  # need at least one other pane to float over
  [ "$(t display -p -t "$pane" '#{window_panes}')" -gt 1 ] || exit 0
  t set-option -p -t "$pane" @float_prev_index "$(t display -p -t "$pane" '#{pane_index}')"
  t set-option -p -t "$pane" @float_prev_layout "$(t display -p -t "$pane" '#{window_layout}')"
  t set-option -p -t "$pane" @float_prev_count "$(t display -p -t "$pane" '#{window_panes}')"
  t break-pane -W -x 95% -y 95% -s "$pane"
  t move-pane -P centre -t "$pane"
fi
