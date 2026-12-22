-- Reads ~/.config/theme.conf and the theme it names: theme.accent == "eb6f92"
local home = os.getenv("HOME")
local theme = {}

local function read(path)
	for line in io.lines(path) do
		local name, value = line:match("^%s*%$([%w_]+)%s*=%s*(.-)%s*$")
		local source = line:match("^%s*source%s*=%s*(.-)%s*$")
		if name then
			theme[name] = value
		elseif source then
			read((source:gsub("^~", home)))
		end
	end
end

read(home .. "/.config/theme.conf")

return theme
