local colors = require("colors")
local icons = require("icons")

return {
  bar = {
    height = 30,
    padding = 10, -- distance from the screen edges
    background = colors.transparent,
  },

  -- Every gap in the bar, in points. Items have no padding by default (see
  -- default.lua), so these are the only spacing values.
  spacing = {
    left = 18, -- between items on the left side
    right = 16, -- between items on the right side
    inner = 6, -- between a workspace number and its app icons
    icons = 4, -- between the app icons of a workspace
    edge = 16, -- right of the clock, clear of the camera/microphone dot
  },

  font = {
    text = "JetBrainsMono Nerd Font",
    apps = "sketchybar-app-font:Regular:16:normal",
  },

  -- AeroSpace binding modes, shown by items/mode.lua ("main" is hidden)
  modes = {
    service = {
      icon = icons.aerospace.mode.service,
      color = colors.orange,
    },
    resize = {
      icon = icons.aerospace.mode.resize,
      color = colors.magenta,
    },
  },
}
