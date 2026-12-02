#!/bin/sh
# Toggle a persistent floating scratch terminal (95% of the window) over the tiled panes.
# The float is a real tmux floating pane (new-pane), so the tiled panes are never resized
# or redrawn. It attaches to a long-lived session on a separate tmux server (-L float):
# closing the float only detaches, so shells/processes inside keep running.
# Usage: float-scratch.sh <active_pane_id>   (not bound to a key; bind it if you want it)
pane="$1"
TMUX_BIN="$(command -v tmux || echo /opt/homebrew/bin/tmux)"
t() { "$TMUX_BIN" "$@"; }

# Is the active pane the float? -> close it (detach)
if [ "$(t show-options -pqv -t "$pane" @is_float)" = 1 ]; then
  t kill-pane -t "$pane"
  exit 0
fi

# Float already open in this window? -> just focus it
existing=$(t list-panes -t "$pane" -F '#{pane_id} #{@is_float}' | awk '$2==1{print $1; exit}')
if [ -n "$existing" ]; then
  t select-pane -t "$existing"
  exit 0
fi

cwd=$(t display -p -t "$pane" '#{pane_current_path}')
# TMUX= so the nested client doesn't refuse to start; the inner server has no prefix and no
# status bar, so all keys (except the outer ctrl-f binding) go to what runs inside.
cmd="env -u TMUX $TMUX_BIN -L float new-session -A -s float -c '$cwd' \; set -g status off \; set -g prefix None \; set -g mouse on"
new=$(t new-pane -P -F '#{pane_id}' -t "$pane" -c "$cwd" -x 95% -y 95% "$cmd")
[ -n "$new" ] || exit 1
t set-option -p -t "$new" @is_float 1
t move-pane -P centre -t "$new"
