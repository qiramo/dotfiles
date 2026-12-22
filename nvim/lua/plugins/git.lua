local M = {}

M.setup = function()
	MiniDeps.add("nvim-mini/mini.diff")

	require("mini.diff").setup({
		view = {
			style = "sign",
			signs = { add = "▎", change = "▎", delete = "▁" },
		},
		mappings = {
			apply = "",
			reset = "",
			textobject = "",
			goto_first = "",
			goto_prev = "",
			goto_next = "",
			goto_last = "",
		},
	})
end

return M
