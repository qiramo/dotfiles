vim.g.mapleader = " "

require("settings")
require("mappings")
require("commands")
require("statusline").setup()

local package_path = vim.fn.stdpath("data") .. "/site/"
local mini_path = package_path .. "pack/deps/start/mini.deps"

if not vim.uv.fs_stat(mini_path) then
	vim.cmd('echo "Installing `mini.deps`" | redraw')

	vim.fn.system({
		"git", "clone", "--filter=blob:none",
		"https://github.com/nvim-mini/mini.deps", mini_path,
	})

	vim.cmd('packadd mini.deps | helptags ALL')
	vim.cmd('echo "Installed `mini.deps`" | redraw')
end

require("mini.deps").setup({ path = { package = package_path } })

-- UI
require("plugins.thm").setup()
require("plugins.git").setup()
require("plugins.ind").setup()
require("plugins.key").setup()

-- Workflow
require("plugins.exp").setup()
require("plugins.fzf").setup()

-- Editor
require("plugins.syn").setup()
require("plugins.par").setup()
require("plugins.lsp").setup()
require("plugins.cmp").setup()
