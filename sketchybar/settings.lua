local colors = require("colors")
local icons = require("icons")

return {
  paddings = 3,
  group_paddings = 5,
  -- AeroSpace binding modes, shown by items/mode.lua ("main" is hidden)
  modes = {
    service = {
      icon = icons.aerospace.mode.service,
      color = 0xffff9e64,
    },
    resize = {
      icon = icons.aerospace.mode.resize,
      color = colors.blue,
    },
  },
  bar = {
    height = 30,
    padding = {
      x = 10,
      y = 5,
    },
    background = colors.transparent,
  },
  items = {
    height = 26,
    gap = 3,
    padding = {
      right = 8,
      left = 8,
      top = 0,
      bottom = 0,
    },
    default_color = function(workspace)
      return colors.dimmer_white
    end,
    highlight_color = function(workspace)
      return colors.dim_white
    end,
    colors = {
      background = colors.bg,
    },
    corner_radius = 6,
  },

  apps_font = "sketchybar-app-font:Regular:16:normal",

  font = {
    text = "JetBrainsMono Nerd Font", -- Used for text
    numbers = "JetBrainsMono Nerd Font", -- Used for numbers
  },
}
