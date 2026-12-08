--- @sync entry
-- Zoxide tracking lives in init.lua (preset zoxide plugin, update_db = true).
return {
	entry = function()
		local h = cx.active.current.hovered
		ya.emit(h and h.cha.is_dir and "enter" or "open", { hovered = true })
	end,
}
