-- Reads ~/.config/theme.conf and the theme it names: theme.load().accent == "#eb6f92"
local M = {}

local read
read = function(path, theme)
	for line in io.lines(vim.fn.expand(path)) do
		local name, value = line:match("^%s*%$([%w_]+)%s*=%s*(.-)%s*$")
		local source = line:match("^%s*source%s*=%s*(.-)%s*$")
		if name then
			theme[name] = value:match("^%x%x%x%x%x%x$") and "#" .. value or value
		elseif source then
			read(source, theme)
		end
	end
	return theme
end

M.load = function()
	return read("~/.config/theme.conf", {})
end

return M
