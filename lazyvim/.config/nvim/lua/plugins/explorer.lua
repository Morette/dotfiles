-- The snacks explorer is built from floating windows over a split, so vim-tmux-navigator's
-- "did wincmd change the window?" edge check never fires there. The explorer sits at the far
-- left of nvim, so left/up/down go straight to tmux; right goes back to the editor.
local function tmux_select(flag)
  return function()
    local tmux = vim.env.TMUX
    if not tmux or tmux == "" then
      return
    end
    local socket = vim.split(tmux, ",")[1]
    vim.system({ "tmux", "-S", socket, "select-pane", "-t", vim.env.TMUX_PANE, flag })
  end
end

-- Floating file preview (95% of the screen) for the explorer.
--   P      toggle preview of the file under the cursor
--   <esc>  close the preview (when none is open, <esc> keeps its normal behavior)
--   J / K  scroll the preview down / up   (j / k still move the explorer cursor,
--          and the preview follows the cursor)
local preview = { win = nil }

local function preview_close()
  if preview.win and preview.win:valid() then
    preview.win:close()
  end
  preview.win = nil
end

local function preview_open(item)
  preview_close()
  local path = item and item.file
  if not path or vim.fn.isdirectory(path) == 1 then
    return
  end
  preview.win = Snacks.win({
    file = path,
    position = "float",
    width = 0.95,
    height = 0.95,
    border = "rounded",
    title = " " .. vim.fn.fnamemodify(path, ":~:.") .. " ",
    title_pos = "center",
    zindex = 200,
    backdrop = false,
    enter = false, -- keep focus in the explorer so j/k/J/K/<esc> keep working
    bo = { modifiable = false },
    wo = { number = true, wrap = false, signcolumn = "no", cursorline = false },
  })
end

local function preview_scroll(key)
  return function()
    local win = preview.win
    if win and win:valid() then
      vim.api.nvim_win_call(win.win, function()
        vim.cmd("normal! " .. vim.keycode(key))
      end)
    end
  end
end

-- picker actions (called as fn(picker, item)); keys below refer to them by name
local preview_actions = {
  explorer_float_preview = function(picker, item)
    if preview.win and preview.win:valid() then
      preview_close()
    else
      preview_open(item or picker:current())
    end
  end,
  explorer_float_esc = function(picker)
    if preview.win and preview.win:valid() then
      preview_close()
    else
      picker:action("cancel")
    end
  end,
  explorer_float_scroll_down = preview_scroll("<C-d>"),
  explorer_float_scroll_up = preview_scroll("<C-u>"),
}

local preview_keys = {
  ["P"] = "explorer_float_preview",
  ["<esc>"] = "explorer_float_esc",
  ["J"] = "explorer_float_scroll_down",
  ["K"] = "explorer_float_scroll_up",
}

local nav_keys = {
  -- terminals send <C-h> as <BS>; explorer binds <BS> to "go up", so free it
  ["<BS>"] = false,
  ["<c-h>"] = { tmux_select("-L"), mode = { "n", "i" } },
  ["<c-j>"] = { tmux_select("-D"), mode = { "n", "i" } },
  ["<c-k>"] = { tmux_select("-U"), mode = { "n", "i" } },
  ["<c-l>"] = {
    function()
      vim.cmd("TmuxNavigateRight")
    end,
    mode = { "n", "i" },
  },
}

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        icons = {
          -- eye = untracked (not in git yet), eye-closed = ignored by .gitignore
          git = { untracked = "󰈈", ignored = "󰈉" },
        },
        sources = {
          explorer = {
            ignored = true, -- show ignored files (dimmed, with the eye-closed icon)
            actions = preview_actions,
            win = {
              list = { keys = vim.tbl_extend("force", nav_keys, preview_keys) },
              input = { keys = nav_keys },
            },
            -- the float follows the cursor while it is open
            on_change = function(_, item)
              if preview.win and preview.win:valid() then
                preview_open(item)
              end
            end,
            -- never leave a float behind when the explorer closes
            on_close = preview_close,
          },
        },
      },
    },
  },
}
