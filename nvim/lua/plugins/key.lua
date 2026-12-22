local M = {}

-- Pause after one of these keys to see what can follow
M.setup = function()
	MiniDeps.add("nvim-mini/mini.clue")

	local clue = require("mini.clue")

	clue.setup({
		triggers = {
			{ mode = 'n', keys = "<leader>" },
			{ mode = 'x', keys = "<leader>" },
			{ mode = 'n', keys = "<tab>" },
			{ mode = 'n', keys = "g" },
			{ mode = 'n', keys = "z" },
		},
		clues = {
			{ mode = 'n', keys = "<leader>f", desc = "+Find" },
			{ mode = 'n', keys = "<leader>g", desc = "+Git" },
			{ mode = 'n', keys = "<leader>l", desc = "+Code" },
			clue.gen_clues.g(),
			clue.gen_clues.z(),
		},
		window = {
			delay = 500,
		},
	})
end

return M
