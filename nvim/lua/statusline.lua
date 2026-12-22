local M = {}

local modes = {
	n = "normal",
	i = "insert",
	v = "visual",
	V = "v-line",
	["\22"] = "v-block",
	s = "select",
	S = "s-line",
	["\19"] = "s-block",
	c = "command",
	R = "replace",
	r = "prompt",
	t = "terminal",
}

local branch_icon = vim.fn.nr2char(0xe0a0)
local branch = ""

local update_branch = function()
	local dir = vim.bo.buftype == "" and vim.fn.expand("%:p:h") or vim.fn.getcwd()
	if vim.fn.isdirectory(dir) == 0 then
		dir = vim.fn.getcwd()
	end

	vim.system({ "git", "-C", dir, "branch", "--show-current" }, { text = true }, function(result)
		branch = result.code == 0 and vim.trim(result.stdout) or ""
		vim.schedule(function() vim.cmd.redrawstatus() end)
	end)
end

local escape = function(text)
	return (text:gsub("%%", "%%%%"))
end

M.render = function()
	local buf = vim.api.nvim_get_current_buf()
	local parts = { " %#StatusMode#", modes[vim.fn.mode()] or vim.fn.mode() }

	if branch ~= "" then
		vim.list_extend(parts, { "   %#StatusFaint#", branch_icon, " ", escape(branch) })
	end

	vim.list_extend(parts, { "   %#StatusFile#", "%f" })
	table.insert(parts, vim.bo[buf].buftype == "" and " %#StatusMode#%m%=" or "%=")

	local counts = vim.diagnostic.count(buf)
	local errors = counts[vim.diagnostic.severity.ERROR]
	local warnings = counts[vim.diagnostic.severity.WARN]

	if errors then
		vim.list_extend(parts, { "%#StatusError#● ", errors, "   " })
	end
	if warnings then
		vim.list_extend(parts, { "%#StatusWarn#● ", warnings, "   " })
	end

	table.insert(parts, "%#StatusLine#%l:%v ")

	return table.concat(parts)
end

M.setup = function()
	vim.opt.showmode = false
	vim.opt.statusline = "%!v:lua.require'statusline'.render()"

	vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "TermLeave", "DirChanged" }, {
		callback = update_branch,
	})
	vim.api.nvim_create_autocmd("DiagnosticChanged", {
		callback = function() vim.cmd.redrawstatus() end,
	})
end

return M
