-- nvim-scrollbar v2: one floating bar per window. The vscode preset's three lanes everywhere (Git | search, marks,
-- cursor | diagnostics, drawn over the thumb), gvim's solid two-column thumb for markdown. Click anywhere on a bar to
-- jump there, click a mark to go to its line, drag the thumb ('mouse' is "a" in LazyVim). Coloured as v1 was: the
-- track is see-through, so the window shows through around the thumb, and the thumb takes the cursorline colour;
-- marks keep the theme's DiagnosticVirtualText*, GitSigns*, Search, Special and Comment (cursor dot) colours. The
-- groups live in the ColorScheme handler in lua/config/autocmds.lua. Toggles: <leader>tB scrollbar, <leader>tM
-- overview minimap (hidden until asked for).

-- Floats are never sources (that needs `scrollbar.floats`), so pickers, previews, incline, blink, noice and notify
-- get no bar. These lists add to the plugin defaults for normal windows: `nofile` covers Trouble, the dashboard,
-- DBUI and the snacks explorer's sidebar split; `acwrite` is oil; the filetypes catch the rest.
local excluded_buftypes = { "nofile", "prompt", "quickfix", "help", "acwrite" } -- "terminal" is a default
local excluded_filetypes = {
  "checkhealth",
  "dap-repl",
  "dapui_breakpoints",
  "dapui_console",
  "dapui_scopes",
  "dapui_stacks",
  "dapui_watches",
  "dbout",
  "dbui",
  "diff",
  "DiffviewFileHistory",
  "DiffviewFiles",
  "gitsigns-blame",
  "grug-far",
  "help",
  "octo",
  "oil",
  "qf",
  "snacks_dashboard",
  "snacks_layout_box",
  "snacks_picker_list",
  "snacks_picker_preview",
  "snacks_terminal",
  "snacks_win",
  "trouble",
  "undotree",
}

-- A table keyed by name adds to the plugin defaults; a plain list would replace them
local function keyed(list)
  local set = {}
  for _, name in ipairs(list) do
    set[name] = true
  end
  return set
end

return {
  "petertriho/nvim-scrollbar",
  branch = "refactor/v2", -- v2 replaces v1 on main on 2026-11-16: then delete this line and :Lazy update
  event = "LazyFile",
  dependencies = { "lewis6991/gitsigns.nvim" }, -- hunk marks are ready for the first render
  opts = {
    exclude = { buftypes = keyed(excluded_buftypes), filetypes = keyed(excluded_filetypes) },
    -- cursor, diagnostic, search (native / and ?, no hlslens) and letter marks are on by default
    providers = { gitsigns = true },
    scrollbar = {
      -- The vscode preset's layout (Git inner, every other mark in the middle, diagnostics outer; track and thumb
      -- across all three), except that the marks sit over the thumb rather than under it, so the part of the file on
      -- screen shows its marks (the cursor dot included). A click on the track jumps to that part of the file.
      layout = {
        columns = {
          { "track", "thumb", { types = { "GitAdd", "GitChange", "GitDelete" } } },
          { "track", "thumb", "marks" },
          { "track", "thumb", { types = { "Error", "Warn", "Info", "Hint" } } },
        },
      },
      track = { highlight = "Normal" }, -- see-through (below); this is the background the marks are drawn on
      unit = "screenline", -- thumb and marks follow wrapped lines and closed folds (profiles inherit it)
      overlap = {
        -- 0.12 has no 'wrapcolumn', so the default reservation leaves wrapped text under the bar. This pads the wrap
        -- points instead (experimental). Unwrapped windows, and a Neovim with 'wrapcolumn', behave as with `true`.
        reserve = "virtual_text",
        -- The window shows through the track and the empty cells unchanged, so the cursorline and full-width
        -- backgrounds (render-markdown code blocks) run to the edge. The thumb and mark groups set their own blend,
        -- so they stay solid.
        show_through = 100,
      },
      hide_if_all_visible = true, -- nothing at all when the whole buffer fits in the window
      profiles = {
        { match = { filetypes = { "markdown" } }, preset = "gvim" }, -- two solid thumb columns over a track, no marks
      },
    },
    minimap = {
      enabled = true,
      show = false, -- hidden until <leader>tM
      -- `visibility` keeps its default, "all": "active" hid the minimap whenever focus left its window (the file tree,
      -- or the scrollbar during a drag). Every split shows its own minimap while it is on.
      preset = "overview", -- the whole buffer fitted into the float; click or drag it to move
      width = 15, -- cells (the preset's is 10); each covers 8 source columns, so the map reaches the colorcolumn (120)
      -- See-through background: 30% of the text underneath shows through the empty cells (0 = opaque, 100 = fully
      -- see-through); the dots stay solid. The viewport band (ScrollbarMinimapViewport, in lua/config/autocmds.lua)
      -- blends the same 30%, so it reads as a light cursorline tint over that text.
      background_blend = 30,
    },
  },
  config = function(_, opts)
    require("scrollbar").setup(opts)

    -- `get` reads the master flag that :ScrollbarToggle / :MinimapToggle flip, so the state stays right
    Snacks.toggle({
      name = "scrollbar",
      get = function()
        return require("scrollbar.renderer").is_visible()
      end,
      set = function(state)
        require("scrollbar")[state and "show" or "hide"]()
      end,
    }):map("<leader>tB") -- personal group; see lua/plugins/which-key.lua
    Snacks.toggle({
      name = "minimap",
      get = function()
        return require("scrollbar.minimap.renderer").is_visible()
      end,
      set = function(state)
        require("scrollbar.minimap")[state and "show" or "hide"]()
      end,
    }):map("<leader>tM")
  end,
}
