local settings = require("settings")
local colors = require("colors")

-- The name of the focused app. Its icon is the lit one in the workspace list
-- (items/spaces.lua), so this item shows only the name.
local active = sbar.add("item", "active_app", {
  position = "left",
  padding_right = settings.spacing.left,
  icon = { drawing = false },
  label = { color = colors.text.mid },
})

-- "T3 Code (Nightly)" becomes "T3 Code".
local function show(app_name)
  if app_name == nil or app_name == "" then
    return
  end
  local name = app_name:gsub("%s*%b()$", ""):gsub("^%l", string.upper)
  active:set({ label = { string = name } })
end

sbar.exec("aerospace list-windows --focused --format %{app-name}", function(app_name)
  if type(app_name) == "string" then
    show((app_name:gsub("%s+$", "")))
  end
end)

active:subscribe("front_app_switched", function(env)
  show(env.INFO)
end)
