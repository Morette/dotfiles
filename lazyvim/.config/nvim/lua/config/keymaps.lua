-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- format current buffer / selection with <leader>f
vim.keymap.set({ "n", "v" }, "<leader>f", function()
  LazyVim.format({ force = true })
end, { desc = "Format" })

-- kill current buffer with <leader>q (keeps the window layout intact)
vim.keymap.set("n", "<leader>q", function()
  Snacks.bufdelete()
end, { desc = "Kill Buffer" })

-- save the current file with <leader>w
vim.keymap.set("n", "<leader>w", "<cmd>write<cr>", { desc = "Save File" })
