#!/bin/sh
# Floating pane (95% of the window): toggle and navigation in one script.
#   float-toggle.sh <pane_id>            toggle the pane between tiled and floating
#   float-toggle.sh <pane_id> <L|D|U|R>  focus navigation (bind to ctrl+h/j/k/l):
#       - floating pane: hand the float over to the neighbouring pane (single redraw)
#       - pane running vim/nvim: pass ctrl+h/j/k/l through to it
#       - otherwise: plain select-pane
pane="$1"
dir="$2"
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"
t() { "$TMUX_BIN" "$@"; }

is_floating() { [ "$(t display -p -t "$pane" '#{pane_floating_flag}')" = 1 ]; }

is_vim() {
  tty=$(t display -p -t "$pane" '#{pane_tty}')
  ps -o state= -o comm= -t "$tty" | grep -iqE '^[^TXZ ]+ +(.*/)?g?(view|l?n?vim?x?|fzf)(diff)?$'
}

# Work out where the floating pane goes back to: sets $target, $before and $restore
# ($restore is non-empty only when the saved layout is still valid).
locate_slot() {
  layout=$(t show-options -pqv -t "$pane" @float_prev_layout)
  idx=$(t show-options -pqv -t "$pane" @float_prev_index)
  saved_n=$(t show-options -pqv -t "$pane" @float_prev_count)
  case "$idx" in '' | *[!0-9]*) idx=1 ;; esac
  tiled=$(t list-panes -t "$pane" -F '#{pane_id} #{pane_floating_flag}' | awk '$2==0{print $1}')
  [ -n "$tiled" ] || return 1
  ntiled=$(echo "$tiled" | wc -l | tr -d ' ')
  if [ "$idx" -le 1 ]; then
    target=$(echo "$tiled" | sed -n '1p')
    before="-b"
  else
    target=$(echo "$tiled" | sed -n "$((idx - 1))p")
    before=""
    [ -n "$target" ] || target=$(echo "$tiled" | tail -n 1)
  fi
  restore=""
  # a saved layout is stale if the number of tiled panes changed meanwhile
  [ -n "$layout" ] && [ "$saved_n" = "$((ntiled + 1))" ] && restore="$layout"
  return 0
}

if [ -n "$dir" ]; then
  if is_floating; then
    locate_slot || exit 0
    # One tmux invocation = one redraw: put the float back, move focus, float the new pane.
    set -- join-pane -h $before -s "$pane" -t "$target" \;
    [ -n "$restore" ] && set -- "$@" select-layout -t "$pane" "$restore" \;
    t "$@" set-option -pu -t "$pane" @float_prev_layout \; select-pane -t "$pane" "-$dir" \; \
      set-option -pF @float_prev_index '#{pane_index}' \; \
      set-option -pF @float_prev_layout '#{window_layout}' \; \
      set-option -pF @float_prev_count '#{window_panes}' \; \
      break-pane -W -x 95% -y 95% \; move-pane -P centre
  elif is_vim; then
    case "$dir" in L) key=C-h ;; D) key=C-j ;; U) key=C-k ;; R) key=C-l ;; esac
    t send-keys -t "$pane" "$key"
  else
    t select-pane -t "$pane" "-$dir"
  fi
  exit 0
fi

if is_floating; then
  if ! locate_slot; then
    t display-message "float-toggle: no tiled pane to return to (kill the float with prefix+x)"
    exit 0
  fi
  t join-pane -h $before -s "$pane" -t "$target" || exit 1
  [ -n "$restore" ] && t select-layout -t "$pane" "$restore" 2>/dev/null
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
