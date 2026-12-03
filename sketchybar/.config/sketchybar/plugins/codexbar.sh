#!/bin/sh

CONFIG="$HOME/.codexbar/config.json"
BUDGET=550

PROVIDERS=$(jq -r '.providers[] | select(.enabled == true) | .id' "$CONFIG" 2>/dev/null)

SEP=" "
RESULTS=""
for provider in $PROVIDERS; do
  tmpfile="/tmp/sketchybar_codexbar_${provider}.json"
  codexbar usage --provider "$provider" --format json --no-color > "$tmpfile" 2>/dev/null &

  pid=$!
  sleep 6 && kill "$pid" 2>/dev/null &
  wait "$pid" 2>/dev/null

  pct=$(jq -r '.[0].usage.primary.usedPercent // empty' "$tmpfile" 2>/dev/null)
  if [ -n "$pct" ]; then
    pct_int=${pct%.*}
    remaining=$((100 - pct_int))
    case $provider in
      codex) entry="${SEP}${remaining}%" ;;
      claude) entry="󰛄${SEP}${remaining}%" ;;
      copilot) entry="${SEP}\$$(awk "BEGIN {printf \"%.2f\", $BUDGET * $pct / 100}")/\$${BUDGET}" ;;
      *) entry="${remaining}%" ;;
    esac
    RESULTS="${RESULTS}${entry}${SEP}"
  fi
done

if [ -z "$RESULTS" ]; then
  sketchybar --set "$NAME" label="..."
else
  sketchybar --set "$NAME" label="$RESULTS"
fi
