local colors = require("colors")
local settings = require("settings")
local divider = require("divider")

-- Shows the active AeroSpace binding mode, hidden while in "main".
-- AeroSpace fires aerospace_mode_change from its on-mode-changed callback.
local mode = sbar.add("item", "aerospace_mode", {
  position = "left",
  drawing = false,
  -- The item is hidden most of the time; "when_shown" would drop its events.
  updates = true,
  padding_right = settings.spacing.left,
  label = {
    padding_left = settings.spacing.inner,
  },
})

-- Separates the mode from the active app; shown and hidden with the mode.
local mode_divider = divider("divider.mode", "left", 0, settings.spacing.left)
mode_divider:set({ drawing = false })

local function show(name)
  if name == nil or name == "" or name == "main" then
    mode:set({ drawing = false })
    mode_divider:set({ drawing = false })
    return
  end

  local style = settings.modes[name] or {}
  local color = style.color or colors.text.bright
  mode:set({
    drawing = true,
    icon = { string = style.icon or "", color = color },
    label = { string = name, color = color },
  })
  mode_divider:set({ drawing = true })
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
