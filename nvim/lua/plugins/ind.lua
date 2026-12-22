local M = {}

M.setup = function()
	MiniDeps.add("nvim-mini/mini.indentscope")

	local indentscope = require("mini.indentscope")

	indentscope.setup({
		symbol = "│",
		draw = { delay = 50, animation = indentscope.gen_animation.none() },
		options = { try_as_border = true },
		mappings = {
			object_scope = "",
			object_scope_with_border = "",
			goto_top = "",
			goto_bottom = "",
		},
	})

	-- Only in files, not in the tree, pickers or terminals
	vim.api.nvim_create_autocmd({ "FileType", "TermOpen" }, {
		callback = function(event)
			vim.b[event.buf].miniindentscope_disable = vim.bo[event.buf].buftype ~= ""
		end,
	})
end

return M
