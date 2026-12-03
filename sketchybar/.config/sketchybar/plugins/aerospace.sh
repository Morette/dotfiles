#!/usr/bin/env bash

# $FOCUSED_WORKSPACE is injected by aerospace via exec-on-workspace-change
FOCUSED="${FOCUSED_WORKSPACE:-$(aerospace list-workspaces --focused 2>/dev/null)}"

# Assign to the correct monitor display
while IFS= read -r m; do
    if aerospace list-workspaces --monitor "$m" 2>/dev/null | grep -q "^${1}$"; then
        sketchybar --set "$NAME" display="$m"
        break
    fi
done < <(aerospace list-monitors 2>/dev/null | awk '{print $1}')

# --all updates immediately when any window moves to a workspace
IS_ACTIVE=$(aerospace list-workspaces --all 2>/dev/null | grep -c "^${1}$")

if [ "$IS_ACTIVE" -gt 0 ] || [ "$1" = "$FOCUSED" ]; then
    sketchybar --set "$NAME" \
        label="$1" \
        label.padding_left=10 \
        label.padding_right=10 \
        background.drawing=$([ "$1" = "$FOCUSED" ] && echo "on" || echo "off")
else
    # Keep drawing=on so this script keeps receiving events;
    # hide visually by collapsing label and padding to zero
    sketchybar --set "$NAME" \
        label="" \
        label.padding_left=0 \
        label.padding_right=0 \
        background.drawing=off
fi
