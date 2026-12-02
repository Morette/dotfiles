-- Pickers that are "navigate a short list" open focused on the list (normal mode),
-- so j/k, <cr>, etc. work right away. Press `i` or `/` to start filtering.
-- Search-style pickers (files, grep, lines, symbols, recent, ...) keep the default
-- (focus on the input, insert mode).
local list_focus = {
  "projects",
  -- goto ...
  "lsp_definitions",
  "lsp_declarations",
  "lsp_implementations",
  "lsp_type_definitions",
  "lsp_references",
  "lsp_incoming_calls",
  "lsp_outgoing_calls",
  -- lists
  "buffers",
  "diagnostics",
  "diagnostics_buffer",
  "jumps",
  "marks",
  "registers",
  "undo",
  "notifications",
  "git_status",
  "git_branches",
  "git_log",
  "git_log_file",
  "git_log_line",
  "git_stash",
  "git_diff",
  "lazy",
}

local sources = {}
for _, name in ipairs(list_focus) do
  sources[name] = { focus = "list" }
end

return {
  {
    "folke/snacks.nvim",
    opts = { picker = { sources = sources } },
  },
}
