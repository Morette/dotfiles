#!/usr/bin/env bash
# SketchyBar space items — per-monitor, shows only non-empty workspaces

PLUGIN="$CONFIG_DIR/plugins/aerospace.sh"

sketchybar --add event aerospace_workspace_change

FOCUSED=$(aerospace list-workspaces --focused 2>/dev/null)
ALL_WS=$(aerospace list-workspaces --all 2>/dev/null)

# Build workspace → monitor map for currently known workspaces
declare -A WS_MONITOR
for m in $(aerospace list-monitors 2>/dev/null | awk '{print $1}'); do
    while IFS= read -r sid; do
        [ -n "$sid" ] && WS_MONITOR["$sid"]="$m"
    done < <(aerospace list-workspaces --monitor "$m" 2>/dev/null)
done

# Pre-register all 10 items — never use drawing=off (SketchyBar skips event
# scripts for hidden items). Instead, collapse label+padding to zero to hide.
for sid in $(seq 1 10); do
    IS_ACTIVE=$(echo "$ALL_WS" | grep -c "^${sid}$")
    IS_FOCUSED=$([ "$sid" = "$FOCUSED" ] && echo 1 || echo 0)

    if [ "$IS_ACTIVE" -gt 0 ] || [ "$IS_FOCUSED" -eq 1 ]; then
        LABEL="$sid"
        PAD_L=10; PAD_R=10
        BG=$([ "$IS_FOCUSED" -eq 1 ] && echo "on" || echo "off")
    else
        LABEL=""
        PAD_L=0; PAD_R=0
        BG="off"
    fi

    sketchybar --add item "space.$sid" left \
        --subscribe "space.$sid" aerospace_workspace_change \
        --set "space.$sid" \
            background.border_color=0xffffffff \
            background.border_width=2 \
            background.corner_radius=5 \
            background.height=30 \
            background.drawing="$BG" \
            label="$LABEL" \
            label.padding_left="$PAD_L" \
            label.padding_right="$PAD_R" \
            click_script="aerospace workspace $sid" \
            script="$PLUGIN $sid"

    if [ -n "${WS_MONITOR[$sid]}" ]; then
        sketchybar --set "space.$sid" display="${WS_MONITOR[$sid]}"
    fi
done
