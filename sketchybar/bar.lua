local settings = require("settings")

sbar.bar({
  topmost = "window",
  height = settings.bar.height,
  color = settings.bar.background,
  padding_right = settings.bar.padding,
  padding_left = settings.bar.padding,
  sticky = true,
  position = "top",
  shadow = false,
  font_smoothing = false,
})
