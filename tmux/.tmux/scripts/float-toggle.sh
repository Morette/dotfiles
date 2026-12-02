#!/bin/sh
# Toggle the given pane between tiled and a centered floating pane (95% of the window).
# Usage: float-toggle.sh <pane_id>
pane="$1"
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"
t() { "$TMUX_BIN" "$@"; }

if [ "$(t display -p -t "$pane" '#{pane_floating_flag}')" = 1 ]; then
  # Back to tiled: re-insert at the original position, then restore the old layout.
  layout=$(t show-options -wqv -t "$pane" @float_prev_layout)
  idx=$(t show-options -pqv -t "$pane" @float_prev_index)
  [ -n "$idx" ] || idx=1
  tiled=$(t list-panes -t "$pane" -F '#{pane_id} #{pane_floating_flag}' | awk '$2==0{print $1}')
  [ -n "$tiled" ] || exit 0
  if [ "$idx" -le 1 ]; then
    target=$(echo "$tiled" | sed -n '1p'); before="-b"
  else
    target=$(echo "$tiled" | sed -n "$((idx - 1))p"); before=""
    [ -n "$target" ] || target=$(echo "$tiled" | tail -n 1)
  fi
  t join-pane -h $before -s "$pane" -t "$target"
  [ -n "$layout" ] && t select-layout -t "$pane" "$layout"
  t select-pane -t "$pane"
else
  # need at least one other pane to float over
  [ "$(t display -p -t "$pane" '#{window_panes}')" -gt 1 ] || exit 0
  t set-option -p -t "$pane" @float_prev_index "$(t display -p -t "$pane" '#{pane_index}')"
  t set-option -w -t "$pane" @float_prev_layout "$(t display -p -t "$pane" '#{window_layout}')"
  t break-pane -W -x 95% -y 95% -s "$pane"
  t move-pane -P centre -t "$pane"
fi
