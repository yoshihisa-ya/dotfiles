local map = vim.keymap.set

map("n", "<C-n>", "<cmd>cnext<CR>")
map("n", "<C-p>", "<cmd>cprevious<CR>")
map("n", "<leader>a", "<cmd>cclose<CR>")
map("n", "n", "nzz")
map("n", "N", "Nzz")
map("n", "ZZ", "<Nop>")
map("n", "<ESC><ESC>", "<cmd>nohlsearch<CR>")
