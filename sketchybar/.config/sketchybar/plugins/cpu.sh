#!/bin/sh

# Get CPU usage percentage
CPU_USAGE=$(top -l 1 | awk '/CPU usage/ {print $3}' | sed 's/%//')

# If we can't get CPU usage, try alternative method
if [ -z "$CPU_USAGE" ]; then
    CPU_USAGE=$(ps -A -o %cpu | awk '{s+=$1} END {printf "%.0f", s}')
fi

# Set icon based on CPU usage
# if [ "${CPU_USAGE%.*}" -ge 80 ]; then
#     ICON="󰻠"  # High usage
# elif [ "${CPU_USAGE%.*}" -ge 50 ]; then
#     ICON="󰻟"  # Medium usage
# elif [ "${CPU_USAGE%.*}" -ge 20 ]; then
#     ICON="󰻞"  # Low-medium usage
# else
#     ICON="󰻝"  # Low usage
# fi

ICON="󰻟"

# Update sketchybar item
sketchybar --set "$NAME" icon="$ICON" label="${CPU_USAGE%.*}%"
