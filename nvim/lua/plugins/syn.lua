local M = {}

-- Nvim can parse C and Lua by itself, but not Zig. Needs gcc.
local build = function(args)
	local result = vim.system({
		"gcc", "-O2", "-shared", "-fPIC", "-Isrc", "src/parser.c", "-o", "parser.so",
	}, { cwd = args.path }):wait()

	if result.code ~= 0 then
		vim.notify("Couldn't build the Zig parser:\n" .. result.stderr, vim.log.levels.WARN)
	end
end

M.setup = function()
	MiniDeps.add({
		source = "tree-sitter-grammars/tree-sitter-zig",
		hooks = { post_install = build, post_checkout = build },
	})

	local path = MiniDeps.config.path.package .. "/pack/deps/opt/tree-sitter-zig"

	-- Without the parser, nvim's simpler highlighting is used
	if not vim.uv.fs_stat(path .. "/parser.so") then return end

	vim.treesitter.language.add("zig", { path = path .. "/parser.so" })

	local file = assert(io.open(path .. "/queries/highlights.scm"))
	vim.treesitter.query.set("zig", "highlights", file:read("*a"))
	file:close()

	vim.api.nvim_create_autocmd("FileType", {
		pattern = "zig",
		callback = function() vim.treesitter.start() end,
	})
end

return M
