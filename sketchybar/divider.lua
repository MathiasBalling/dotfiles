local colors = require("colors")

-- A thin vertical line between groups of items. sketchybar draws no background
-- for an item without content, so the line is the background of a
-- one-point-wide icon.
return function(name, position, padding_left, padding_right)
  return sbar.add("item", name, {
    position = position,
    padding_left = padding_left,
    padding_right = padding_right,
    label = { drawing = false },
    icon = {
      string = " ",
      width = 1,
      background = {
        drawing = true,
        color = colors.divider,
        height = 14,
        corner_radius = 0,
      },
    },
  })
end
