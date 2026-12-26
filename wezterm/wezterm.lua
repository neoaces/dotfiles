local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Default to WSL Ubuntu on Windows
if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:Ubuntu"
end

-- Font (matches Windows Terminal Ubuntu profile)
config.font = wezterm.font("BlexMono Nerd Font Mono", { weight = 450 })
config.font_size = 11.0

-- Color scheme: Dark+ (matches Windows Terminal Ubuntu profile)
config.colors = {
  foreground = "#cccccc",
  background = "#1e1e1e",
  cursor_bg = "#808080",
  cursor_border = "#808080",
  cursor_fg = "#1e1e1e",
  selection_bg = "#ffffff",
  selection_fg = "#1e1e1e",

  ansi = {
    "#000000", -- black
    "#cd3131", -- red
    "#0dbc79", -- green
    "#e5e510", -- yellow
    "#2472c8", -- blue
    "#bc3fbc", -- purple
    "#11a8cd", -- cyan
    "#e5e5e5", -- white
  },
  brights = {
    "#666666", -- brightBlack
    "#f14c4c", -- brightRed
    "#23d18b", -- brightGreen
    "#f5f543", -- brightYellow
    "#3b8eea", -- brightBlue
    "#d670d6", -- brightPurple
    "#29b8db", -- brightCyan
    "#e5e5e5", -- brightWhite
  },
}

-- Borderless window ("RESIZE" removes title bar/chrome while keeping edge resize;
-- switch to "NONE" to also remove the thin 1px Windows resize border)
config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.window_padding = {
  left = 6,
  right = 6,
  top = 6,
  bottom = 6,
}

-- Allow dragging the borderless window with Alt + Left-drag
config.mouse_bindings = {
  {
    event = { Drag = { streak = 1, button = "Left" } },
    mods = "ALT",
    action = wezterm.action.StartWindowDrag,
  },
}

return config
