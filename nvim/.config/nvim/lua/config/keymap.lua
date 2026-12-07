local map = vim.keymap.set

map("n", ";", ":")
map("i", "jj", "<Esc>")

map("n", "q", "<nop>")
map("n", "@", "<nop>")

map("n", "<A-j>", "<cmd>m .+1<CR>==")
map("n", "<A-k>", "<cmd>m .-2<CR>==")

map("n", "<leader>e", function()
    require("oil").open()
end, { desc = "File explorer" })
