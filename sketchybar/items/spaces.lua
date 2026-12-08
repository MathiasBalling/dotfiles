local app_icons = require("app_icons")
local colors = require("colors")
local settings = require("settings")
local divider = require("divider")

-- Workspace items are created/removed dynamically, because the set of
-- AeroSpace workspaces changes at runtime (e.g. right after login AeroSpace may
-- only have a temporary workspace like "10" before windows are assigned).
local spaces = {} -- workspace name -> sketchybar item
local order = {} -- sorted list of workspace names currently shown

local function compare_workspaces(a, b)
  local na, nb = tonumber(a), tonumber(b)
  if na and nb then
    return na < nb
  elseif na then
    return true
  elseif nb then
    return false
  end
  return a < b
end

local function add_space(workspace)
  local space = sbar.add("item", "item." .. workspace, {
    position = "left",
    padding_right = settings.spacing.left,
    icon = {
      string = workspace,
      color = colors.text.dim,
      highlight_color = colors.accent,
    },
    -- The icons of the workspace's apps.
    label = {
      drawing = false,
      font = settings.font.apps,
      padding_left = settings.spacing.inner,
      color = colors.text.dim,
      highlight_color = colors.text.bright,
    },
    -- Underline for the focused workspace: a 2pt background moved to the
    -- bottom of the bar. It spans the number and the app icons.
    background = {
      drawing = false,
      color = colors.accent,
      height = 2,
      corner_radius = 1,
      y_offset = -11,
    },
  })

  space:subscribe("mouse.clicked", function(env)
    if env.BUTTON ~= "other" then
      sbar.exec("aerospace workspace '" .. workspace .. "'")
    end
  end)

  spaces[workspace] = space
end

local function remove_space(workspace)
  sbar.remove("item." .. workspace)
  spaces[workspace] = nil
end

-- Separates the workspaces from the binding mode and the active app.
divider("divider.workspaces", "left", 0, settings.spacing.left)

-- Keep the workspace items in sorted order, followed by the binding mode
-- (items/mode.lua) and the active app (items/active_app.lua).
local function reorder()
  local names = {}
  for _, workspace in ipairs(order) do
    table.insert(names, "item." .. workspace)
  end
  table.insert(names, "divider.workspaces")
  table.insert(names, "aerospace_mode")
  table.insert(names, "divider.mode")
  table.insert(names, "active_app")
  sbar.exec("sketchybar --reorder " .. table.concat(names, " "))
end

local function update_icons()
  sbar.exec("aerospace list-windows --all --json --format '%{workspace} %{app-name}'", function(windows)
    local icon_lines = {}
    if type(windows) == "table" then
      for _, window in ipairs(windows) do
        local lookup = app_icons[window["app-name"]]
        local icon = (lookup == nil) and app_icons["Default"] or lookup
        icon_lines[window.workspace] = (icon_lines[window.workspace] or "") .. icon
      end
    end

    sbar.animate("tanh", 10, function()
      for workspace, space in pairs(spaces) do
        local icon_line = icon_lines[workspace]
        space:set({
          label = {
            drawing = icon_line ~= nil,
            string = icon_line or "",
          },
        })
      end
    end)
  end)
end

local function refresh()
  sbar.exec("aerospace list-workspaces --all --format '%{workspace} %{workspace-is-focused}'", function(output)
    if type(output) ~= "string" then
      return
    end

    local current = {}
    local names = {}
    local focused = nil
    for line in output:gmatch("[^\n]+") do
      local workspace, is_focused = line:match("^(%S+)%s+(%S+)$")
      if workspace then
        current[workspace] = true
        table.insert(names, workspace)
        if is_focused == "true" then
          focused = workspace
        end
      end
    end

    -- An empty list means AeroSpace isn't answering yet; keep what we have.
    if #names == 0 then
      return
    end

    local changed = false
    for workspace in pairs(spaces) do
      if not current[workspace] then
        remove_space(workspace)
        changed = true
      end
    end
    for _, workspace in ipairs(names) do
      if not spaces[workspace] then
        add_space(workspace)
        changed = true
      end
    end

    table.sort(names, compare_workspaces)
    order = names
    if changed then
      reorder()
    end

    for workspace, space in pairs(spaces) do
      local active = workspace == focused
      space:set({
        icon = { highlight = active },
        label = { highlight = active },
        background = { drawing = active },
      })
    end

    update_icons()
  end)
end

sbar.add("event", "aerospace_workspace_change")

local space_window_observer = sbar.add("item", "spaces_observer", {
  drawing = false,
  updates = true,
})

space_window_observer:subscribe({
  "aerospace_workspace_change",
  "space_windows_change",
  "front_app_switched",
  "display_change",
  "system_woke",
}, function(_)
  refresh()
end)

refresh()
