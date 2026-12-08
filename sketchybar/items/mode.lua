local colors = require("colors")
local settings = require("settings")

-- Shows the active AeroSpace binding mode, hidden while in "main".
-- AeroSpace fires aerospace_mode_change from its on-mode-changed callback.
local mode = sbar.add("item", "aerospace_mode", {
  position = "left",
  drawing = false,
  -- The item is hidden most of the time; "when_shown" would drop its events.
  updates = true,
  icon = {
    font = {
      family = settings.font.text,
      size = 16.0,
    },
    padding_left = settings.items.padding.left,
    padding_right = 4,
  },
  label = {
    padding_right = settings.items.padding.right,
  },
  background = {
    color = settings.items.colors.background,
    border_width = 1,
    height = settings.items.height,
  },
})

local function show(name)
  if name == nil or name == "" or name == "main" then
    mode:set({ drawing = false })
    return
  end

  local style = settings.modes[name] or {}
  local color = style.color or colors.white
  mode:set({
    drawing = true,
    icon = { string = style.icon or "", color = color },
    label = { string = name, color = color },
    background = { border_color = color },
  })
end

sbar.add("event", "aerospace_mode_change")

mode:subscribe("aerospace_mode_change", function(env)
  show(env.MODE)
end)

-- Pick up the current mode when sketchybar (re)starts.
sbar.exec("aerospace list-modes --current", function(output)
  if type(output) == "string" then
    show((output:gsub("%s+", "")))
  end
end)
