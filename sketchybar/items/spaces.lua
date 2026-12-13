local app_icons = require("app_icons")
local colors = require("colors")
local settings = require("settings")
local divider = require("divider")

-- Each workspace is a number item followed by one icon item per window. The
-- focused workspace's number is blue, the workspace shown on the other monitor
-- is white, and the focused window's icon is lit and underlined.
--
-- Workspaces and their windows change at runtime (e.g. right after login
-- AeroSpace may only have a temporary workspace like "10"), so items are
-- created and removed as needed. AeroSpace triggers aerospace_workspace_change
-- and aerospace_focus_change (see Aerospace/aerospace.toml).

-- Two neighbouring icon items already sit this far apart (the glyphs' own side
-- space), so only the rest of settings.spacing.icons is added as padding.
local glyph_gap = 1

local numbers = {} -- workspace name -> number item
local icons = {} -- workspace name -> list of icon items, one per window
local window_of = {} -- icon item name -> id of the window it shows
local order = {} -- workspace names, sorted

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

local function icon_name(workspace, i)
  return "app." .. workspace .. "." .. i
end

local function add_workspace(workspace)
  local number = sbar.add("item", "item." .. workspace, {
    position = "left",
    icon = {
      string = workspace,
      color = colors.text.dim,
      highlight_color = colors.accent,
    },
    label = { drawing = false },
  })

  number:subscribe("mouse.clicked", function(env)
    if env.BUTTON ~= "other" then
      sbar.exec("aerospace workspace '" .. workspace .. "'")
    end
  end)

  numbers[workspace] = number
  icons[workspace] = {}
end

local function remove_workspace(workspace)
  sbar.remove("item." .. workspace)
  for i = 1, #icons[workspace] do
    sbar.remove(icon_name(workspace, i))
  end
  numbers[workspace] = nil
  icons[workspace] = nil
end

-- Grows or shrinks a workspace's icon items to `count`. Returns true when
-- items were added or removed.
local function resize_icons(workspace, count)
  local list = icons[workspace]
  local changed = #list ~= count

  while #list < count do
    local name = icon_name(workspace, #list + 1)
    local item = sbar.add("item", name, {
      position = "left",
      icon = {
        font = settings.font.apps,
        color = colors.text.dim,
        highlight_color = colors.text.bright,
      },
      label = { drawing = false },
      -- Underline for the focused window: a 2pt background moved to the
      -- bottom of the bar.
      background = {
        drawing = false,
        color = colors.accent,
        height = 2,
        corner_radius = 1,
        y_offset = -11,
      },
    })

    item:subscribe("mouse.clicked", function(env)
      local id = window_of[name]
      if env.BUTTON ~= "other" and id then
        sbar.exec(string.format("aerospace focus --window-id %d", id))
      end
    end)

    table.insert(list, item)
  end

  while #list > count do
    local name = icon_name(workspace, #list)
    sbar.remove(name)
    window_of[name] = nil
    table.remove(list)
  end

  return changed
end

-- Workspaces are grouped by monitor, main monitor first, with a divider
-- between groups. The group on the focused monitor sits on a faint tint. Both
-- bars show every group: sketchybar styles an item the same on every display.
local tint_gap = settings.spacing.inner -- inside the tint, at each group edge
local groups = {} -- lists of workspace names, one per monitor, in bar order
local layout_key = nil -- the item order last sent to --reorder
local tint_key = nil -- the members of the tint bracket last created

local function group_divider(i)
  return "divider.monitor." .. i
end

local function workspace_items(workspace)
  local names = { "item." .. workspace }
  for i = 1, #icons[workspace] do
    table.insert(names, icon_name(workspace, i))
  end
  return names
end

-- Keep the workspace items in sorted order, followed by the binding mode
-- (items/mode.lua) and the active app (items/active_app.lua).
local function reorder()
  local names = {}
  for g, group in ipairs(groups) do
    if g > 1 then
      table.insert(names, group_divider(g - 1))
    end
    for _, workspace in ipairs(group) do
      for _, name in ipairs(workspace_items(workspace)) do
        table.insert(names, name)
      end
    end
  end
  table.insert(names, "divider.workspaces")
  table.insert(names, "aerospace_mode")
  table.insert(names, "divider.mode")
  table.insert(names, "active_app")

  local key = table.concat(names, " ")
  if key ~= layout_key then
    layout_key = key
    sbar.exec("sketchybar --reorder " .. key)
  end
end

-- One divider per gap between groups; spare ones from a monitor that left are
-- removed.
local divider_count = 0
local function sync_dividers()
  local wanted = math.max(#groups - 1, 0)
  while divider_count < wanted do
    divider_count = divider_count + 1
    divider(group_divider(divider_count), "left", settings.spacing.left - tint_gap, settings.spacing.left - tint_gap)
  end
  while divider_count > wanted do
    sbar.remove(group_divider(divider_count))
    divider_count = divider_count - 1
  end
end

-- A bracket's members are fixed when it is added, so the tint is re-added
-- whenever its group changes. With one monitor there is nothing to tell
-- apart, so no tint.
local function sync_tint(focused_group)
  local members = {}
  if #groups > 1 and focused_group then
    for _, workspace in ipairs(groups[focused_group]) do
      for _, name in ipairs(workspace_items(workspace)) do
        table.insert(members, name)
      end
    end
  end

  local key = table.concat(members, " ")
  if key == tint_key then
    return
  end
  if tint_key and tint_key ~= "" then
    sbar.remove("spaces.tint")
  end
  tint_key = key
  if key ~= "" then
    sbar.add("bracket", "spaces.tint", members, {
      background = {
        drawing = true,
        color = colors.tint,
        height = settings.bar.height - 8,
        corner_radius = 6,
      },
    })
  end
end

-- `monitors` maps a workspace name to { visible = bool, display = number }.
-- display is the monitor's index in NSScreen.screens: 1 is the main monitor.
local function render(names, focused_workspace, monitors, windows, focused_id)
  -- Group windows by workspace, in AeroSpace's order.
  local by_workspace = {}
  if type(windows) == "table" then
    for _, window in ipairs(windows) do
      local list = by_workspace[window.workspace] or {}
      table.insert(list, window)
      by_workspace[window.workspace] = list
    end
  end

  local current = {}
  for _, workspace in ipairs(names) do
    current[workspace] = true
  end

  for workspace in pairs(numbers) do
    if not current[workspace] then
      remove_workspace(workspace)
    end
  end
  for _, workspace in ipairs(names) do
    if not numbers[workspace] then
      add_workspace(workspace)
    end
    resize_icons(workspace, #(by_workspace[workspace] or {}))
  end

  table.sort(names, function(a, b)
    local da, db = monitors[a].display, monitors[b].display
    if da ~= db then
      return da < db
    end
    return compare_workspaces(a, b)
  end)
  order = names

  groups = {}
  local group_of = {}
  local last_display = nil
  for _, workspace in ipairs(names) do
    local display = monitors[workspace].display
    if display ~= last_display then
      table.insert(groups, {})
      last_display = display
    end
    table.insert(groups[#groups], workspace)
    group_of[workspace] = #groups
  end

  sync_dividers()
  reorder()
  sync_tint(focused_workspace and group_of[focused_workspace])

  for g, group in ipairs(groups) do
    for w, workspace in ipairs(group) do
      local list = icons[workspace]
      local workspace_windows = by_workspace[workspace] or {}
      local first, last = w == 1, w == #group
      -- The last item of a group ends at the tint edge; the gaps between
      -- groups come from the dividers' padding.
      local trailing = last and tint_gap or settings.spacing.left

      numbers[workspace]:set({
        icon = {
          highlight = workspace == focused_workspace,
          color = monitors[workspace].visible and colors.text.bright or colors.text.dim,
        },
        padding_left = first and tint_gap or 0,
        padding_right = #list > 0 and settings.spacing.inner or trailing,
      })

      for i, item in ipairs(list) do
        local window = workspace_windows[i]
        local focused = window["window-id"] == focused_id
        window_of[item.name] = window["window-id"]
        item:set({
          icon = {
            string = app_icons[window["app-name"]] or app_icons["Default"],
            highlight = focused,
          },
          background = { drawing = focused },
          padding_left = i > 1 and settings.spacing.icons - glyph_gap or 0,
          padding_right = i == #list and trailing or 0,
        })
      end
    end
  end
end

-- Events come in bursts (a workspace switch fires several), so a refresh that
-- arrives while one is running is folded into a single follow-up run.
local running, again = false, false

local function refresh()
  if running then
    again = true
    return
  end
  running = true

  local function done()
    running = false
    if again then
      again = false
      refresh()
    end
  end

  local format = "%{workspace} %{workspace-is-focused} %{workspace-is-visible} %{monitor-appkit-nsscreen-screens-id}"
  sbar.exec("aerospace list-workspaces --all --format '" .. format .. "'", function(output)
    local names = {}
    local focused_workspace = nil
    local monitors = {}
    if type(output) == "string" then
      for line in output:gmatch("[^\n]+") do
        local workspace, is_focused, is_visible, display = line:match("^(%S+)%s+(%S+)%s+(%S+)%s+(%d+)$")
        if workspace then
          table.insert(names, workspace)
          monitors[workspace] = { visible = is_visible == "true", display = tonumber(display) }
          if is_focused == "true" then
            focused_workspace = workspace
          end
        end
      end
    end

    -- An empty list means AeroSpace isn't answering yet; keep what we have.
    if #names == 0 then
      done()
      return
    end

    sbar.exec("aerospace list-windows --all --json --format '%{window-id} %{workspace} %{app-name}'", function(windows)
      sbar.exec("aerospace list-windows --focused --format '%{window-id}'", function(focused)
        -- Empty when no window has focus (e.g. an empty workspace).
        local focused_id = tostring(focused):match("%d+")

        -- persistent-workspaces in aerospace.toml keeps 0-9 alive while empty,
        -- so draw only workspaces with windows, plus the one each monitor shows.
        local occupied = {}
        if type(windows) == "table" then
          for _, window in ipairs(windows) do
            occupied[window.workspace] = true
          end
        end
        local shown = {}
        for _, workspace in ipairs(names) do
          if occupied[workspace] or monitors[workspace].visible then
            table.insert(shown, workspace)
          end
        end

        render(shown, focused_workspace, monitors, windows, focused_id and tonumber(focused_id))
        done()
      end)
    end)
  end)
end

-- Separates the workspaces from the binding mode and the active app.
divider("divider.workspaces", "left", settings.spacing.left - tint_gap, settings.spacing.left)

sbar.add("event", "aerospace_workspace_change")
sbar.add("event", "aerospace_focus_change")

local observer = sbar.add("item", "spaces_observer", {
  drawing = false,
  updates = true,
})

observer:subscribe({
  "aerospace_workspace_change",
  "aerospace_focus_change",
  "space_windows_change",
  "front_app_switched",
  "display_change",
  "system_woke",
}, function(_)
  refresh()
end)

refresh()
