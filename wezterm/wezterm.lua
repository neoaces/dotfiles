local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Default to WSL Ubuntu on Windows
if wezterm.target_triple:find("windows") then
  config.default_domain = "WSL:Ubuntu"
end

-- Font (matches Windows Terminal Ubuntu profile)
config.font = wezterm.font("BlexMono Nerd Font Mono", { weight = 450 })
config.font_size = 11.0

-- Color scheme: Powder (matches ghostty/themes/Powder & alacritty.toml)
config.colors = {
  foreground = "#cfd3dd",
  background = "#0c1010",
  cursor_bg = "#6b97f2",
  cursor_border = "#6b97f2",
  cursor_fg = "#0c1010",
  selection_bg = "#1a302d",
  selection_fg = "#dde1ea",

  ansi = {
    "#1a1b21", -- black
    "#fb7185", -- red
    "#a3e635", -- green
    "#fbbf24", -- yellow
    "#6b97f2", -- blue
    "#a78bfa", -- magenta
    "#2dd4bf", -- cyan
    "#b6bac8", -- white
  },
  brights = {
    "#5d6070", -- brightBlack
    "#fda4af", -- brightRed
    "#bef264", -- brightGreen
    "#fcd34d", -- brightYellow
    "#9dbbf7", -- brightBlue
    "#c4b5fd", -- brightMagenta
    "#5eead4", -- brightCyan
    "#dde1ea", -- brightWhite
  },
}

-- Transparency and blur
config.window_background_opacity = 0.85
config.win32_system_backdrop = "Acrylic"
config.macos_window_background_blur = 20

-- Borderless window ("RESIZE" removes title bar/chrome while keeping edge resize;
-- switch to "NONE" to also remove the thin 1px Windows resize border)
config.window_decorations = "RESIZE"
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false
config.window_padding = {
  left = 14,
  right = 14,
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
