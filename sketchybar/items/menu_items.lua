-- Mirrors selected macOS menu bar extras into sketchybar.
--
-- macOS 27 draws every menu bar extra inside a single MenuBarAgent window.
-- SketchyBar finds the items through that window's accessibility tree, crops
-- the capture to each item and forwards clicks to the real item (an alias
-- without a click_script). This needs the MenuBarAgent patch from
-- nix/overlays/sketchybar-macos27.nix (upstream PR FelixKratz/SketchyBar#893)
-- and Accessibility permission for sketchybar.
--
-- An alias named after an app picks that app's first item. List the names with
-- `sketchybar --query default_menu_items` ("<App>,Item-0" or
-- "MenuBarAgent,com.apple.menuextra.<name>" for Apple's own items).
-- Aliases re-find their item on every update, so apps that start after
-- sketchybar show up on their own.
--
-- Tailscale is left out: its capture comes back as a thin strip instead of the
-- icon.
local settings = require("settings")
local colors = require("colors")
local divider = require("divider")

-- Menu bar items, left to right.
local apps = {
  "Vorssaint",
  "AlDente",
}

-- A captured menu bar item carries about this much empty space on each side.
local trim = 9

-- Right items are laid out from the screen edge inwards, so the divider next to
-- the clock comes first, then the rightmost app.
divider("divider.menu_items", "right", settings.spacing.right, 0)

for i = #apps, 1, -1 do
  sbar.add("alias", apps[i], {
    position = "right",
    alias = { color = colors.text.bright },
    padding_left = settings.spacing.right - trim,
    padding_right = -trim,
  })
end
