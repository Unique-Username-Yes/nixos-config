local map = vim.keymap.set

local function tpicker(picker)
  return function()
    require("telescope.builtin")[picker]()
  end
end

map({ "n", "v" }, "<Space>", "<Nop>", { silent = true })

map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "File explorer (netrw)" })
-- Window navigation
map("n", "<C-h>", "<C-w>h", { desc = "Go to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Go to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Go to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Go to right window" })

-- Keep selection when indenting
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Telescope
map("n", "<leader>ff", tpicker("find_files"), { desc = "Find files" })
map("n", "<leader>fg", tpicker("live_grep"), { desc = "Live grep" })
map("n", "<leader>fa", tpicker("grep_string"), { desc = "Grep word under cursor" })
