-- Snacks explorer, set up to look and behave like the neo-tree config it replaced. Overrides only: <leader>fe (root
-- dir) / <leader>fE (cwd) come from LazyVim's editor.snacks_explorer extra (vim.g.lazyvim_explorer in options.lua).

-- Flash in the explorer: type part of a visible name, then the label. With `open` the entry is confirmed too (file
-- opens, folder toggles), like neo-tree's <C-s> quick_jump. _move is the call LazyVim's own picker flash action uses.
local function flash(picker, open)
  require("flash").jump({
    search = { multi_window = false }, -- the explorer list only
    action = function(match)
      picker.list:_move(picker.list:row2idx(match.pos[1]), true, true)
      if open then
        picker:action("confirm")
      end
    end,
  })
end

-- The list is a float inside the sidebar split, so vim-tmux-navigator's <C-h>/<C-j>/<C-k> land in the editor from
-- it. Do what they did from neo-tree: go to the window on that side of the sidebar, or else to that tmux pane.
local function navigate(dir, pane)
  return function(picker)
    local root = picker.layout.root.win
    local win = vim.api.nvim_win_call(root, function()
      return vim.fn.win_getid(vim.fn.winnr(dir))
    end)
    if win ~= root then
      vim.api.nvim_set_current_win(win)
    elseif vim.env.TMUX then
      vim.system({ "tmux", "select-pane", "-" .. pane })
    end
  end
end

return {
  "folke/snacks.nvim",
  keys = { { "<leader>e", false }, { "<leader>E", false } }, -- ecolog owns <leader>e as its which-key group
  opts = {
    explorer = { replace_netrw = false }, -- oil owns `nvim <dir>` (neo-tree had hijack_netrw_behavior = "disabled")
    picker = {
      sources = {
        explorer = {
          -- 40 columns on the left like neo-tree; the search box shows only on `/`; the <C-p> preview covers the
          -- editor window instead of squeezing into the sidebar
          layout = { preset = "sidebar", preview = "main", hidden = { "preview" }, auto_hide = { "input" } },
          -- neo-tree's filtered_items. A glob matches the end of the absolute path, so "/name" is that exact name
          -- (a bare ".env" would also match .secrets.env). include wins over hidden and gitignored; exclude also
          -- applies while searching.
          include = { "/.claude", "/settings.local.json", "/.github", "/.env", "/.env.*", "/.mcp.json" },
          exclude = { ".DS_Store" },
          icons = {
            -- tree = { vertical = "│ ", middle = "│ ", last = "└ " }, -- neo-tree's guides instead of ├╴/└╴
            git = { -- neo-tree's symbols (staged from LazyVim's neo-tree extra); snacks shows one per file
              staged = "\u{F0C52}",
              added = "\u{271A}",
              deleted = "\u{2716}",
              modified = "\u{F444}",
              renamed = "\u{F0055}",
              untracked = "\u{F128}",
              ignored = "\u{F474}",
              unmerged = "\u{E727}",
            },
          },
          actions = {
            flash_jump = function(picker)
              flash(picker, false)
            end,
            flash_open = function(picker)
              flash(picker, true)
            end,
            navigate_left = navigate("h", "L"),
            navigate_down = navigate("j", "D"),
            navigate_up = navigate("k", "U"),
          },
          win = {
            list = {
              keys = {
                -- s/S are flash, as in buffers; splits are snacks' <C-v>/<C-s> as in every other picker
                ["s"] = { "flash_jump", desc = "Flash: jump" },
                ["S"] = { "flash_open", desc = "Flash: open / toggle" },
                ["t"] = "tab", -- neo-tree's open in new tab
                ["<c-p>"] = "toggle_preview", -- your neo-tree <C-p>; P stays off as it was there
                ["P"] = false,
                ["<Esc>"] = false, -- snacks closes the explorer on <Esc>, neo-tree never did (q still closes it)
                ["Y"] = "explorer_yank", -- LazyVim's neo-tree Y (y does the same)
                ["O"] = "explorer_open", -- LazyVim's neo-tree O (o does the same)
                ["R"] = "explorer_update", -- neo-tree's refresh (u does the same)
                ["z"] = "explorer_close_all", -- neo-tree's z (Z does the same); snacks keys never wait for zz
                ["<c-h>"] = { "navigate_left", desc = "Go to Left Window/Tmux Pane" },
                ["<c-j>"] = { "navigate_down", desc = "Go to Lower Window/Tmux Pane" },
                ["<c-k>"] = { "navigate_up", desc = "Go to Upper Window/Tmux Pane" },
              },
            },
          },
        },
      },
    },
  },
}
