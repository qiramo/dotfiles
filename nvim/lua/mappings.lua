vim.keymap.set({ 'n', 'v' }, "<a-j>", "<c-d>zz")
vim.keymap.set({ 'n', 'v' }, "<a-k>", "<c-u>zz")

vim.keymap.set({ 'i', 'c', 't' }, "<a-h>", "<left>")
vim.keymap.set({ 'i', 'c', 't' }, "<a-j>", "<down>")
vim.keymap.set({ 'i', 'c', 't' }, "<a-k>", "<up>")
vim.keymap.set({ 'i', 'c', 't' }, "<a-l>", "<right>")

vim.keymap.set('v', ">", ">gv")
vim.keymap.set('v', "<", "<gv")
vim.keymap.set('v', "v", "<c-v>")

vim.keymap.set('n', "<tab><tab>", "<c-w>v", { desc = "Split" })
vim.keymap.set('n', "<tab>h", "<c-w>h", { desc = "Window left" })
vim.keymap.set('n', "<tab>j", "<c-w>j", { desc = "Window below" })
vim.keymap.set('n', "<tab>k", "<c-w>k", { desc = "Window above" })
vim.keymap.set('n', "<tab>l", "<c-w>l", { desc = "Window right" })

-- Nvim's own explorer, at the current file. Mapping it directly would make nvim
-- drop the explorer's own - key.
vim.keymap.set('n', "<leader>e", function()
	vim.api.nvim_feedkeys(vim.keycode("<Plug>(nvim-dir-up)"), "m", false)
end, { desc = "Files here" })

vim.keymap.set('n', "qo", "<cmd>copen<cr>")
vim.keymap.set('n', "qq", "<cmd>cclose<cr>")
vim.keymap.set('n', "qj", "<cmd>cnext<cr>")
vim.keymap.set('n', "qk", "<cmd>cprev<cr>")

vim.keymap.set({ 'n', 'v' }, "<leader>y", '"+y', { desc = "Copy to clipboard" })

vim.keymap.set('n', "<esc>", function()
	vim.opt.hlsearch = false
	return "<esc>"
end, { expr = true, silent = true })
