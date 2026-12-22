local M = {}

M.setup = function()
	vim.lsp.log.set_level("off")

	vim.diagnostic.config({
		virtual_text = {
			prefix = "●",
			spacing = 2,
		},
		float = {
			border = "rounded",
		},
		severity_sort = true,
	})

	MiniDeps.add("mason-org/mason.nvim")

	require("mason").setup({
	})

	vim.lsp.config("clangd", {
		cmd = {
			"clangd",
			"--clang-tidy",
			"--background-index",
			"--compile-commands-dir=.",
			"--header-insertion=never",
			"--completion-style=detailed",
			"--all-scopes-completion=false",
		},
		filetypes = { "h", "hpp", "c", "cpp" },
		root_markers = { "compile_commands.json" },
	})

	-- Zls runs the real zig and not ~/.config/bin/zig, so it's told here to use
	-- the project's bin folder too
	vim.lsp.config("zls", {
		cmd = function(dispatchers, config)
			local root = config.root_dir
			return vim.lsp.rpc.start({ "zls" }, dispatchers, {
				cwd = root,
				env = root and { ZIG_LOCAL_CACHE_DIR = root .. "/bin/cache" },
			})
		end,
		filetypes = { "zig", "zir" },
		root_markers = { "build.zig", "zls.json", ".git" },
		settings = {
			zls = {
				build_on_save_args = { "--prefix", "bin", "--prefix-exe-dir", "." },
			},
		},
	})

	vim.lsp.enable({ "clangd", "zls" })
end

return M
