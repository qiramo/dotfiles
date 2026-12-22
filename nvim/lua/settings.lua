vim.g.c_syntax_for_h = true
vim.g.zig_recommended_style = 0
vim.opt.cinoptions:append("l1")

vim.opt.swapfile = false
vim.opt.autoread = true
vim.opt.shadafile = "NONE"
vim.opt.undofile = true
vim.opt.confirm = true

vim.opt.list = true
vim.opt.listchars = "tab:  ,precedes:<,extends:>,trail:."

vim.opt.number = true
vim.opt.signcolumn = "yes"

vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.scrolloff = 8

vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.laststatus = 3

vim.opt.cursorline = true
vim.opt.winborder = "rounded"

vim.opt.smartcase = true
vim.opt.ignorecase = true

vim.opt.hlsearch = true
vim.opt.incsearch = true

vim.opt.fillchars = "eob: "
vim.opt.nrformats = "alpha,bin,hex"

-- Kitty puts "+y on the system clipboard, so no clipboard program is needed
vim.g.clipboard = "osc52"
