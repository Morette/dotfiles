#!/bin/sh

# Wi-Fi status item.
# Icon-only: shows a "disabled" icon when Wi-Fi is off, a "disconnected"
# icon when Wi-Fi is on but not associated with a network, and a
# "connected" icon otherwise. The SSID itself is intentionally not shown:
# on this machine, ipconfig/system_profiler/CoreWLAN all fail to return the
# real network name (redacted by an OS-level security/content policy), so
# there is no reliable way to display it.

WIFI_DEVICE="en0"

POWER="$(networksetup -getairportpower "$WIFI_DEVICE" 2>/dev/null | awk '{print $NF}')"

if [ "$POWER" != "On" ]; then
  sketchybar --set "$NAME" icon="󰤭" label.drawing=off
  exit 0
fi

# An active IPv4 address on the Wi-Fi device is used as a proxy for
# "associated with a network", since SSID lookups are unreliable here.
IP="$(ipconfig getifaddr "$WIFI_DEVICE" 2>/dev/null)"

if [ -z "$IP" ]; then
  sketchybar --set "$NAME" icon="󰤮" label.drawing=off
  exit 0
fi

sketchybar --set "$NAME" icon="󰤨" label.drawing=off
