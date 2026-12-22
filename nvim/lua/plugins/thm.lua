local M = {}

local ansi = { "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }

local apply = function()
	local t = require("theme").load()

	require("kanagawa").setup({
		transparent = true,
		background = { dark = "dragon", light = "dragon" },
		colors = {
			theme = {
				all = {
					ui = {
						fg = t.text,
						fg_dim = t.paper,
						fg_reverse = t.background,
						special = t.dim,
						whitespace = t.border,
						nontext = t.border,
						bg = t.background,
						bg_dim = t.shadow,
						bg_m3 = t.shadow,
						bg_m2 = t.shadow,
						bg_m1 = t.background,
						bg_p1 = t.selection,
						bg_p2 = t.border,
						bg_gutter = "none",
						bg_visual = t.highlight,
						bg_search = t.highlight,
						pmenu = {
							fg = t.text,
							bg = t.background,
							bg_sel = t.border,
							bg_thumb = t.border,
							bg_sbar = t.selection,
						},
						float = {
							fg = t.text,
							bg = t.background,
							fg_border = t.faint,
							bg_border = "none",
						},
					},
					syn = {
						string = t.string,
						number = t.number,
						constant = t.constant,
						identifier = t.identifier,
						parameter = t.parameter,
						fun = t["function"],
						statement = t.keyword,
						keyword = t.keyword,
						operator = t.operator,
						preproc = t.keyword,
						type = t.type,
						regex = t.string,
						deprecated = t.faint,
						punct = t.punctuation,
						comment = t.comment,
						special1 = t.type,
						special2 = t.keyword,
						special3 = t.keyword,
					},
					diag = {
						error = t.red,
						ok = t.green,
						warning = t.warning,
						info = t.blue,
						hint = t.magenta,
					},
					vcs = { added = t.green, removed = t.red, changed = t.yellow },
				},
			},
		},
		overrides = function()
			return {
				CursorLine = { bg = t.selection },
				CursorLineNr = { fg = t.accent, bold = true },
				LineNr = { fg = t.faint },
				Visual = { bg = t.highlight },
				WinSeparator = { fg = t.border },

				NormalFloat = { fg = t.text, bg = "none" },
				FloatBorder = { fg = t.faint, bg = "none" },
				FloatTitle = { fg = t.accent, bg = "none" },
				Pmenu = { fg = t.text, bg = t.background },
				PmenuSel = { fg = "none", bg = t.border },
				BlinkCmpMenuBorder = { fg = t.faint, bg = t.background },

				StatusLine = { fg = t.dim, bg = "none" },
				StatusMode = { fg = t.accent, bg = "none", bold = true },
				StatusFile = { fg = t.text, bg = "none" },
				StatusFaint = { fg = t.faint, bg = "none" },
				StatusError = { fg = t.bright_red, bg = "none" },
				StatusWarn = { fg = t.warning, bg = "none" },

				MiniDiffSignAdd = { fg = t.green, bg = "none" },
				MiniDiffSignChange = { fg = t.blue, bg = "none" },
				MiniDiffSignDelete = { fg = t.red, bg = "none" },
				MiniIndentscopeSymbol = { fg = t.faint },
			}
		end,
	})

	vim.cmd.colorscheme("kanagawa-dragon")

	for i, name in ipairs(ansi) do
		vim.g["terminal_color_" .. i - 1] = t[name]
		vim.g["terminal_color_" .. i + 7] = t["bright_" .. name]
	end
end

M.setup = function()
	MiniDeps.add("rebelot/kanagawa.nvim")

	apply()

	-- quickshell sends this when theme.conf is saved
	vim.api.nvim_create_autocmd("Signal", {
		pattern = "SIGUSR1",
		callback = vim.schedule_wrap(apply),
	})
end

return M
