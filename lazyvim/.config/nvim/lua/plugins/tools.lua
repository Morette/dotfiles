return {
  -- use basedpyright for python (ruff handles lint + format via lang.python)
  { "LazyVim/LazyVim", init = function() vim.g.lazyvim_python_lsp = "basedpyright" end },

  -- diff / merge UI
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gD", "<cmd>DiffviewOpen<cr>", desc = "Diffview (working tree)" },
      { "<leader>gH", "<cmd>DiffviewFileHistory %<cr>", desc = "File history (diffview)" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Close diffview" },
    },
  },
}
