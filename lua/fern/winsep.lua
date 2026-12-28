-- tmux's pane borders for splits: the separators around the current window are drawn in WinSeparatorActive.
--
-- Neovim draws every separator in WinSeparator and has no highlight for the current window's. tmux colours the border
-- of the active pane (pane-active-border-style) and, when there are exactly two panes, only half of it: the first half
-- for the left/top pane, the rest for the other one (pane-border-indicators `colour`, its default), so the colour says
-- which side is active. This does the same with up to four one-cell-thin floats that repeat the line characters on top
-- of the separators. While Neovim is unfocused nothing is marked, because the active pane is then a tmux one.
local M = {}

local GROUP = "fern_winsep"

-- Line characters by connected sides (left 1 + right 2 + up 4 + down 8, from 0): Neovim's 'fillchars' defaults, the same
-- set as tmux's `pane-border-lines single`.
local GLYPHS = vim.fn.split("│───│┘└┴│┐┌┬│┤├┼", "\\zs")

local floats = {} ---@type table<string, { buf: integer, win: integer? }>
local current ---@type integer? the last split that had the cursor
local focused = true

--- The split a window belongs to: itself, or for a docked float (the explorer's list) the split it is anchored to.
--- nil for free floats (pickers, lazy.nvim): like a tmux popup, they leave the borders as they are.
local function split_of(win)
  local config = vim.api.nvim_win_get_config(win)
  while config.relative == "win" and config.win and vim.api.nvim_win_is_valid(config.win) do
    win = config.win
    config = vim.api.nvim_win_get_config(win)
  end
  return config.relative == "" and win or nil
end

--- `bottom` and `right` are the row and column just past the window, where its separators are.
local function rect(win)
  local top, left = unpack(vim.api.nvim_win_get_position(win))
  local bottom, right = top + vim.api.nvim_win_get_height(win), left + vim.api.nvim_win_get_width(win)
  return { top = top, left = left, bottom = bottom, right = right }
end

local function hide(side)
  local float = floats[side]
  if float and float.win and vim.api.nvim_win_is_valid(float.win) then
    vim.api.nvim_win_set_config(float.win, { hide = true })
  end
end

local function show(side, row, col, width, lines)
  local float = floats[side]
  if not float or not vim.api.nvim_buf_is_valid(float.buf) then -- loading a session wipes buffers
    float = { buf = vim.api.nvim_create_buf(false, true) }
    vim.bo[float.buf].undolevels = -1
    floats[side] = float
  end
  vim.api.nvim_buf_set_lines(float.buf, 0, -1, false, lines)
  local config = { relative = "editor", row = row, col = col, width = width, height = #lines, hide = false }
  if float.win and vim.api.nvim_win_is_valid(float.win) then
    if vim.api.nvim_win_get_tabpage(float.win) == vim.api.nvim_get_current_tabpage() then
      vim.api.nvim_win_set_config(float.win, config)
      return
    end
    vim.api.nvim_win_close(float.win, true)
  end
  -- zindex 1: everything else that floats (incline's labels sit on the separators) stays above the lines
  config = vim.tbl_extend("error", config, { style = "minimal", border = "none", focusable = false, zindex = 1 })
  config.noautocmd = true
  float.win = vim.api.nvim_open_win(float.buf, false, config)
  vim.wo[float.win].winhighlight = "NormalFloat:WinSeparatorActive"
  vim.wo[float.win].eventignorewin = "all"
end

function M.update()
  if not focused then
    return
  end
  local win = split_of(vim.api.nvim_get_current_win()) or current
  if not (win and vim.api.nvim_win_is_valid(win)) then
    return
  end
  current = win

  local rects, area = {}, { top = math.huge, left = math.huge, bottom = 0, right = 0 }
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(w).relative == "" then
      local r = rect(w)
      rects[#rects + 1] = r
      area.top, area.left = math.min(area.top, r.top), math.min(area.left, r.left)
      area.bottom, area.right = math.max(area.bottom, r.bottom), math.max(area.right, r.right)
    end
  end

  -- every separator cell in the tabpage, corners included
  local cells = {} ---@type table<integer, boolean>
  local function key(row, col)
    return row * 10000 + col
  end
  for _, r in ipairs(rects) do
    if r.right < area.right then
      for row = r.top, math.min(r.bottom, area.bottom - 1) do
        cells[key(row, r.right)] = true
      end
    end
    if r.bottom < area.bottom and vim.o.laststatus == 3 then -- otherwise a statusline separates stacked windows
      for col = r.left, math.min(r.right, area.right - 1) do
        cells[key(r.bottom, col)] = true
      end
    end
  end

  local function sep(row, col)
    return cells[key(row, col)] and 1 or 0
  end
  local function glyph(row, col)
    return GLYPHS[1 + sep(row, col - 1) + 2 * sep(row, col + 1) + 4 * sep(row - 1, col) + 8 * sep(row + 1, col)]
  end

  local a = rect(win)
  local halves = #rects == 2
  local side_by_side = halves and rects[1].top == rects[2].top
  local first = a.right < area.right or a.bottom < area.bottom -- the left or top one of two

  --- Draw the separator cells between two corners of the active window's surroundings that belong to it.
  local function draw(side, row1, col1, row2, col2)
    local glyphs, row0, col0 = {}, nil, nil
    for row = row1, row2 do
      for col = col1, col2 do
        local mine = cells[key(row, col)]
        if mine and halves then
          local pos, size = col - area.left, area.right - area.left
          if side_by_side then
            pos, size = row - area.top, area.bottom - area.top
          end
          mine = (pos <= math.floor(size / 2)) == first
        end
        if mine then
          row0, col0 = row0 or row, col0 or col
          glyphs[#glyphs + 1] = glyph(row, col)
        end
      end
    end
    if row0 == nil then
      hide(side)
    elseif col1 == col2 then
      show(side, row0, col0, 1, glyphs)
    else
      show(side, row0, col0, #glyphs, { table.concat(glyphs) })
    end
  end

  -- the vertical sides include the corners
  draw("left", a.top - 1, a.left - 1, a.bottom, a.left - 1)
  draw("right", a.top - 1, a.right, a.bottom, a.right)
  draw("top", a.top - 1, a.left, a.top - 1, a.right - 1)
  draw("bottom", a.bottom, a.left, a.bottom, a.right - 1)
end

function M.enable()
  local group = vim.api.nvim_create_augroup(GROUP, { clear = true })
  -- WinResized covers every other layout change; <C-w>r moves windows without firing any window event, so catch that
  -- on the next pause
  vim.api.nvim_create_autocmd({ "WinEnter", "WinResized", "CursorHold" }, { group = group, callback = M.update })
  vim.api.nvim_create_autocmd("FocusGained", {
    group = group,
    callback = function()
      focused = true
      M.update()
    end,
  })
  vim.api.nvim_create_autocmd("FocusLost", {
    group = group,
    callback = function()
      focused = false
      for side in pairs(floats) do
        hide(side)
      end
    end,
  })
  M.update()
end

return M
