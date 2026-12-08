local settings = require("settings")
local colors = require("colors")

-- Equivalent to the --default domain. Items start with no padding and no
-- background, so all spacing comes from settings.spacing.
sbar.default({
  updates = "when_shown",
  padding_left = 0,
  padding_right = 0,
  icon = {
    font = {
      family = settings.font.text,
      style = "Bold",
      size = 14.0,
    },
    color = colors.text.bright,
    padding_left = 0,
    padding_right = 0,
  },
  label = {
    font = {
      family = settings.font.text,
      style = "Semibold",
      size = 13.0,
    },
    color = colors.text.bright,
    padding_left = 0,
    padding_right = 0,
  },
  background = {
    drawing = false,
    border_width = 0,
    corner_radius = 0,
  },
  scroll_texts = true,
})
