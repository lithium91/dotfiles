vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

opt.clipboard = "unnamedplus"
opt.mouse = "a"
opt.swapfile = false
opt.undofile = true

opt.number = true
opt.cursorline = true
opt.signcolumn = "no"
opt.termguicolors = true
opt.winborder = "rounded"
opt.wrap = true
opt.linebreak = true
opt.scrolloff = 8
opt.sidescrolloff = 8

opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false

opt.splitbelow = true
opt.splitright = true

opt.updatetime = 250
opt.timeoutlen = 400
