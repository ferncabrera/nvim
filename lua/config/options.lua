-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- vim.opt.tabstop = 4 -- A TAB character looks like 4 spaces
-- vim.opt.softtabstop = 4 -- Number of spaces inserted instead of a TAB character
-- vim.opt.shiftwidth = 4 -- Number of spaces inserted when indenting
vim.o.breakindent = true -- Maintain indentation on wrapped lines

-- vim.g.lazyvim_picker = "fzf"
vim.g.lazyvim_picker = "snacks"
-- LazyVim's default for install_version 8, set so the choice is visible: imports the editor.snacks_explorer extra
-- (<leader>fe / <leader>fE); lua/plugins/explorer.lua makes it look and behave like the neo-tree it replaced
vim.g.lazyvim_explorer = "snacks"
-- Lua server: EmmyLua Analyzer instead of LazyVim's default LuaLS (opt-in since 16.1). Measured on this config in
-- December 2026: ready in 1.2 s instead of 2.6 s, completion while typing 2 ms instead of 18 ms, 0.5 GB instead of
-- 1.5 GB with every file here open. Neovim type-checks its own runtime with it, and lazydev.nvim gives it the same
-- plugin types as LuaLS. Remove the line to go back. Settings: lua/plugins/nvim-lspconfig.lua, lua/plugins/emmylua.lua.
vim.g.lazyvim_lua_lsp = "emmylua_ls"
-- No format on save unless asked for: <leader>uf turns it on everywhere, <leader>uF for the current buffer.
-- <leader>cf formats on demand either way.
vim.g.autoformat = false

-- Compose files: Neovim 0.12 detects them as plain `yaml`, and the compose language server (docker_language_server
-- in lua/plugins/nvim-lspconfig.lua) only attaches to `yaml.docker-compose`. yamlls, prettier (conform falls back to
-- the `yaml` part), treesitter and copilot.lua (yaml = off) still treat them as yaml. Patterns are implicitly
-- anchored to the file name: compose.yaml, compose.override.yml, docker-compose.yml, docker-compose.e2e.yaml.
vim.filetype.add({
  pattern = {
    ["compose%.ya?ml"] = "yaml.docker-compose",
    ["compose%.[%w_-]+%.ya?ml"] = "yaml.docker-compose",
    ["docker%-compose%.ya?ml"] = "yaml.docker-compose",
    ["docker%-compose%.[%w_-]+%.ya?ml"] = "yaml.docker-compose",
  },
})

function _G.Statusline_path()
  local bt = vim.bo.buftype
  if bt ~= "" then
    -- Non-file buffer (plugin, terminal, help, etc.): show the buffer name
    local name = vim.fn.expand("%:t")
    return name ~= "" and name or vim.fn.expand("%")
  end

  local path = vim.fn.expand("%:p")
  if path == "" then
    return ""
  end

  return "\u{E5FE} " .. vim.fn.fnamemodify(path, ":h") .. "/"
end

-- Macro recording indicator. 0.12 redraws the statusline when recording starts/stops, so no autocmd is
-- needed; the previous RecordingEnter handlers recoloured `StatusLine`, which this statusline never paints.
-- Rendered as a rounded pill (U+E0B6 / U+E0B4 edges) with a space either side.
function _G.Statusline_rec()
  local r = vim.fn.reg_recording()
  if r == "" then
    return ""
  end
  return " %#StatusLineRecEdge#\u{E0B6}%#StatusLineRec#󰑊 @" .. r .. "%#StatusLineRecEdge#\u{E0B4}%#StatusLineBG# "
end

-- ecolog's statusline integration (E/S icons, shelter state, var count, configured in ecolog.lua);
-- `ecolog.get_status()` only returned the env file basename.
function _G.Ecolog_statusline()
  local ok, sl = pcall(require, "ecolog.integrations.statusline")
  if not ok then
    return ""
  end
  local s = sl.get_statusline() -- already contains %#hl# markup and %* resets, cached 1 s
  return s ~= "" and s or "%#StatusLineEnv#noenv"
end

-- Statusline highlight groups live in the ColorScheme handler in lua/config/autocmds.lua
vim.o.statusline =
  "%#StatusLineBG# %#StatusLinePath#%{%v:lua.Statusline_path()%}%#StatusLineBG#%{%v:lua.Statusline_rec()%}%=\u{EBA3} %#StatusLineEnv#%{%v:lua.Ecolog_statusline()%} "
vim.o.winborder = "single"
vim.opt.wildoptions:append("fuzzy") -- fuzzy :b / :h / :set / user-command candidates in the cmdline menu

vim.o.relativenumber = false
vim.o.colorcolumn = "120"
