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

-- navigate git changes: gj / gk jump to the previous / next hunk in the buffer,
-- gh lists every hunk in the repo in a snacks picker (one entry per hunk)
vim.keymap.set("n", "gj", function()
  require("gitsigns").nav_hunk("prev")
end, { desc = "Prev Git Hunk" })
vim.keymap.set("n", "gk", function()
  require("gitsigns").nav_hunk("next")
end, { desc = "Next Git Hunk" })
vim.keymap.set("n", "gh", function()
  Snacks.picker.git_diff({ group = false })
end, { desc = "Git Hunks" })
