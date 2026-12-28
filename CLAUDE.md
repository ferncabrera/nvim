# Neovim config (LazyVim)

Personal LazyVim 16 config on Neovim 0.13, macOS + Ghostty + tmux. `review.md` is the last full audit.

## Conventions

- Extend LazyVim specs with `opts = function(_, opts)` or an `opts` table. Never use `config = function()`
  unless it calls `require(<plugin>).setup(opts)` — a bare `config` replaces lazy.nvim's setup and silently
  drops `opts` (this bit `dial.lua` and `flash.lua` before).
- Enable extras in `lazyvim.json` (`:LazyExtras`) instead of copying an extra's spec into `lua/plugins/`.
  Override only what differs (see `explorer.lua`, `dial.lua`).
- Prefer what LazyVim and lspconfig already do: change servers through documented options (`settings`,
  `filetypes`, `init_options`) and keep their root detection. Write a `root_dir`/`cmd` function only when nothing
  native covers it (postgres_lsp's fallback config is the one case).
- `lua/config/options.lua` runs before lazy.nvim: no `require` of plugins, no `vim.lsp.enable()` there.
  LSP servers go in `lua/plugins/nvim-lspconfig.lua` `opts.servers` (Mason installs them).
- Formatters go in `lua/plugins/conform.lua` `opts.formatters_by_ft`: conform never runs a Mason-installed tool
  that is not listed there, and a filetype with nothing listed falls back to its LSP (`:LazyFormatInfo` shows
  which one runs). Linters go in `lua/plugins/lint.lua` (gate path-specific ones with `condition`).
- Mason tools no extra installs are listed in `lua/plugins/mason.lua` `ensure_installed`. mason-lspconfig
  auto-enables every installed language server, so `:MasonUninstall` what you stop using (or set
  `enabled = false` in `opts.servers`).
- SQL is Postgres: postgres-language-server on every `.sql` buffer (syntax + migration lint; `pgls-fallback.jsonc`,
  DB connection off, unless the project has its own `postgres-language-server.jsonc`) and `pg_format` in conform.
  No sqlfluff (no dialect, never ran) and no eugene (pgls covers its rules).
- Compose files are `yaml.docker-compose` (`options.lua`) so docker-language-server attaches (Compose only,
  telemetry off); Dockerfiles use dockerls + hadolint + dockerfmt.
- Rust: rust-analyzer comes from rustup (`rustup component add rust-analyzer rust-src`), not Mason; clippy on
  save (`lua/plugins/rust.lua`).
- Lua: EmmyLua Analyzer (`vim.g.lazyvim_lua_lsp = "emmylua_ls"` in `options.lua`), not LuaLS. lazydev supplies the
  Neovim and plugin types, so add no `.emmyrc.json` or `.luarc.json`. It is stricter than LuaLS; most of what it
  reports here is loosely typed plugin APIs. stylua still formats.
- `lua/config/autocmds.lua` owns the custom highlight groups (single `ColorScheme` handler driven by
  kanagawa's palette); do not hardcode colours per light/dark elsewhere. `'background'` is the theme switch
  (`dragon` dark / `lotus` light).
- `lua/fern/` holds small shared helpers (`git.lua`, `scroll.lua` = no scrolling past EOF, `winsep.lua` = tmux-style
  active window border, `discipline.lua`).
- Window separators copy tmux's pane borders, colours and active-pane rule included (`WinSeparator*` in
  `kanagawa.lua`, `pane-*border-style` in `~/.config/tmux/tmux.conf`): change both together.
- Run `stylua lua init.lua` (Mason's stylua, `stylua.toml`: 2 spaces, width 120) before committing.
- No credentials in Lua. Env values come from ecolog (`<leader>e` group); secrets stay masked in completion.

## Deliberate choices (do not "fix")

- Minimal custom statusline (`options.lua`) + incline per window; lualine stays disabled.
- `relativenumber` off, inlay hints off, diagnostics `virtual_text` off (tiny-inline-diagnostic shows the
  cursor line), `q` disabled / `Q` records macros, `jj`/`jk` escape.
- Format on save off (`vim.g.autoformat = false`): `<leader>uf` / `<leader>uF` turn it on globally / for the
  buffer, `<leader>cf` formats on demand.
- blink: `<Tab>` = `select_and_accept` (super-tab preset), `<A-1..0>` accept by index, borderless menu,
  heavy source list gated by filetype/context rather than removed.
- Explorers: snacks explorer (`<leader>fe`; `explorer.lua` keeps the old neo-tree look and keys, flash on `s`/`S`,
  `<C-h/j/k>` reach tmux panes) and oil (`-`, owns `nvim <dir>`); `<leader>e` belongs to ecolog.
- Overlapping diagnostics are accepted (hadolint + dockerls on Dockerfiles, actionlint + zizmor on workflows);
  do not add logic to suppress them.
- `<leader>t` is the personal group: Claude (`ta/tA`), diagnostics (`tq/tQ`), git/diff (`tb`, `td`,
  diffview `tv/tV/th/tH`), paths (`tc/tf/tp/to/t.`), substitute (`ts/tS`), db (`tD`), toggles
  (`tg/ti/tm/tt`, `tB` scrollbar, `tM` minimap, `tu` undotree). Every custom key gets a `desc` where it is
  defined and an icon in `lua/plugins/which-key.lua` (glyphs as `\u{XXXX}` escapes).
- Claude Code runs in a tmux popup session (`claude-<path slug>`), not in an nvim terminal; no
  claudecode.nvim.
