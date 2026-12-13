-- One palette. The accent is the blue of WezTerm's active tab; the binding mode
-- colours come from Tokyo Night. Text is white at three strengths.
return {
  transparent = 0x00000000,
  accent = 0xff82a1f1,
  magenta = 0xffbb9af7,
  orange = 0xffff9e64,

  text = {
    bright = 0xd9ffffff, -- 85%
    mid = 0xa6ffffff, -- 65%
    dim = 0x66ffffff, -- 40%
  },
  divider = 0x26ffffff, -- 15%
  tint = 0x14ffffff, -- 8%, behind the focused monitor's workspaces
}
