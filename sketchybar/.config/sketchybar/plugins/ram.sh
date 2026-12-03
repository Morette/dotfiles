#!/bin/sh

# Get memory usage in GB using vm_stat (more accurate, similar to Activity Monitor)
TOTAL_MEM=$(sysctl -n hw.memsize)
TOTAL_MEM_GB=$((TOTAL_MEM / 1024 / 1024 / 1024))

VM_STAT=$(vm_stat)

# Extract memory info from vm_stat
WIRED_BLOCKS=$(echo "$VM_STAT" | grep "Pages wired down" | awk '{print $4}' | sed 's/\.//')
ACTIVE_BLOCKS=$(echo "$VM_STAT" | grep "Pages active" | awk '{print $3}' | sed 's/\.//')
COMPRESSOR_BLOCKS=$(echo "$VM_STAT" | grep "Pages occupied by compressor" | awk '{print $5}' | sed 's/\.//')

# Calculate used memory (wired + active + compressor) (page size is 16KB on this system)
# This calculation focuses on core memory components: Wired Memory + App Memory + Compressed
USED_MEM=$(((WIRED_BLOCKS + ACTIVE_BLOCKS + COMPRESSOR_BLOCKS) * 16384))
USED_MEM_MB=$((USED_MEM / 1024 / 1024))
USED_MEM_GB=$((USED_MEM_MB / 1024))
USED_MEM_DECIMAL=$(((USED_MEM_MB % 1024) * 10 / 1024))
MEMORY_USAGE_PERCENT=$((USED_MEM_GB * 100 / TOTAL_MEM_GB))

# Set icon based on memory usage
# if [ "$MEMORY_USAGE_PERCENT" -ge 80 ]; then
#     ICON="󰍛"  # High usage
# elif [ "$MEMORY_USAGE_PERCENT" -ge 60 ]; then
#     ICON="󰍜"  # Medium-high usage
# elif [ "$MEMORY_USAGE_PERCENT" -ge 40 ]; then
#     ICON="󰍟"  # Medium usage
# elif [ "$MEMORY_USAGE_PERCENT" -ge 20 ]; then
#     ICON="󰍞"  # Low-medium usage
# else
#     ICON="󰍝"  # Low usage
# fi

ICON="󰍛"

# Update sketchybar item
sketchybar --set "$NAME" icon="$ICON" label="${USED_MEM_GB}.${USED_MEM_DECIMAL}GB"
