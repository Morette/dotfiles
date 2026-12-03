#!/bin/sh

# macOS uses APFS where all volumes share a single container pool.
# Reading just "/" only shows system files (~13G). We must read the
# Data volume and compute used = total - available on the shared container.
DISK_INFO=$(df -k /System/Volumes/Data | tail -1)
TOTAL_K=$(echo "$DISK_INFO" | awk '{print $2}')
AVAIL_K=$(echo "$DISK_INFO" | awk '{print $4}')
USED_K=$((TOTAL_K - AVAIL_K))

# Convert KB → GB with one decimal place
to_gb() {
    local kb=$1
    echo "$((kb / 1024 / 1024)).$((kb / 1024 % 1024 * 10 / 1024))"
}

USED_GB=$(to_gb "$USED_K")
FREE_GB=$(to_gb "$AVAIL_K")
PERCENT=$((USED_K * 100 / TOTAL_K))

ICON="󰋊"

sketchybar --set "$NAME" icon="$ICON" label="${USED_GB}G/${FREE_GB}G (${PERCENT}%)"
