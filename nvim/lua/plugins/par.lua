local M = {}

-- Closes brackets and quotes. Typing the closing one steps over it, backspace
-- removes both, and enter between them opens an indented line.
M.setup = function()
	MiniDeps.add("nvim-mini/mini.pairs")

	require("mini.pairs").setup()
end

return M
