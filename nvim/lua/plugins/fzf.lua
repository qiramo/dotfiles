local M = {}

M.setup = function()
	MiniDeps.add("ibhagwan/fzf-lua")

	local fzf = require("fzf-lua")

	-- Follow .gitignore in projects that don't use git yet, too
	fzf.setup({
		files = {
			rg_opts = [[--color=never --files --no-require-git -g "!.git"]],
		},
		grep = {
			rg_opts = "--column --line-number --no-heading --color=always --smart-case --no-require-git --max-columns=4096 -e",
		},
	})

	-- Also use it for menus, like the fixes under <leader><cr>
	fzf.register_ui_select()

	vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Files" })
	vim.keymap.set("n", "<leader>fg", fzf.live_grep, { desc = "Text" })
	vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Open files" })
	vim.keymap.set("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Symbols" })
	vim.keymap.set("n", "<leader>fd", fzf.diagnostics_workspace, { desc = "Problems" })
	vim.keymap.set("n", "<leader>fr", fzf.resume, { desc = "Last search" })
	vim.keymap.set("n", "<leader>fh", fzf.help_tags, { desc = "Help" })
end

return M
