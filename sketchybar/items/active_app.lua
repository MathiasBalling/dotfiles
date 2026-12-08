local settings = require("settings")
local app_icons = require("app_icons")
local colors = require("colors")

local active = sbar.add("item", "active_app", {
  position = "left",
  padding_right = settings.spacing.left,
  icon = {
    font = settings.font.apps,
    color = colors.text.mid,
  },
  label = {
    color = colors.text.mid,
    padding_left = settings.spacing.inner,
  },
})

-- "T3 Code (Nightly)" becomes "T3 Code"; the icon already tells the apps apart.
local function display_name(app_name)
  local name = app_name:gsub("%s*%b()$", ""):gsub("^%l", string.upper)
  return name
end

local function show(app_name)
  if app_name == nil or app_name == "" then
    return
  end
  local icon = app_icons[app_name] or app_icons["Default"]
  active:set({
    icon = { string = icon },
    label = { string = display_name(app_name) },
  })
end

sbar.exec("aerospace list-windows --focused --format %{app-name}", function(app_name)
  if type(app_name) == "string" then
    show((app_name:gsub("%s+$", "")))
  end
end)

active:subscribe("front_app_switched", function(env)
  show(env.INFO)
end)
