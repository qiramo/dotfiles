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

	local diff = require("mini.diff")

	vim.keymap.set('n', "<leader>gj", function() diff.goto_hunk("next") end, { desc = "Next change" })
	vim.keymap.set('n', "<leader>gk", function() diff.goto_hunk("prev") end, { desc = "Previous change" })
	vim.keymap.set('n', "<leader>gd", function() diff.toggle_overlay(0) end, { desc = "Show changes" })
	vim.keymap.set('n', "<leader>gr", function()
		local line = vim.fn.line(".")
		diff.do_hunks(0, "reset", { line_start = line, line_end = line })
	end, { desc = "Undo change" })
end

return M
