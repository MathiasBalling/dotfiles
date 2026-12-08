local settings = require("settings")

local cal = sbar.add("item", "calendar", {
  position = "right",
  padding_left = settings.spacing.right,
  -- Keep clear of the camera/microphone privacy dot at the screen edge.
  padding_right = settings.spacing.edge,
  icon = { drawing = false },
  update_freq = 15,
})

local function update()
  -- "Tue 8 Dec  21:15". %e pads single-digit days with a space; squeeze it out.
  local date = os.date("%a %e %b"):gsub("%s+", " ")
  cal:set({ label = date .. "  " .. os.date("%H:%M") })
end

cal:subscribe("routine", update)
cal:subscribe("forced", update)
