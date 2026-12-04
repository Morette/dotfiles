local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.window_decorations = "RESIZE"
config.native_macos_fullscreen_mode = true
config.enable_tab_bar = false
config.color_scheme = "Tokyo Night Moon"
config.font = wezterm.font("FantasqueSansM Nerd Font Propo", { weight = "Bold", style = "Normal" })
-- config.font = wezterm.font("Hack Nerd Font", { weight = "Bold", style = "Normal" })
config.line_height = 1.2
config.font_size = 11
config.window_background_opacity = 1
config.macos_window_background_blur = 0
config.window_close_confirmation = "NeverPrompt"
config.audible_bell = "Disabled"
config.front_end = "WebGpu"
config.webgpu_power_preference = "HighPerformance"

local act = wezterm.action
config.keys = {
  { key = "Return", mods = "SHIFT", action = act.SendString("\x1b\r") },
  -- Opt+Shift+h/j/k/l → forward as Ctrl+W+h/j/k/l (bypasses herdr)
  { key = "H", mods = "OPT", action = act.SendString("\x17h") },
  { key = "J", mods = "OPT", action = act.SendString("\x17j") },
  { key = "K", mods = "OPT", action = act.SendString("\x17k") },
  { key = "L", mods = "OPT", action = act.SendString("\x17l") },
}
return config
