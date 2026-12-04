-- conform.nvim is LazyVim's formatter: <leader>cf, and on save once <leader>uf / <leader>uF turn that on (off by
-- default, see lua/config/options.lua). It only runs what `formatters_by_ft` lists for a filetype (a Mason install
-- alone is never used); a filetype with nothing listed falls back to its language server. These add to the lists
-- from LazyVim and the extras (stylua, shfmt, prettier, ...); :LazyFormatInfo shows which one runs in a buffer.
return {
  "stevearc/conform.nvim",
  opts = function(_, opts)
    local by_ft = opts.formatters_by_ft
    by_ft.dockerfile = { "dockerfmt" } -- instead of dockerls; continuation lines get 4 spaces (dockerfmt's default)
    -- Postgres: pg_format keeps `::` casts, comments and $$ bodies, and formats what it cannot fully parse. lang.sql's
    -- sqlfluff never ran here: it needs a .sqlfluff/pyproject.toml above the file, parsed with --dialect=ansi, exited
    -- 1 on "unfixable violations" and took ~4 s on a 1,000-line migration. pg_format needs ~6 s for the 5,500-line
    -- initial schema, hence the longer timeout for SQL buffers only.
    by_ft.sql = { "pg_format", timeout_ms = 10000 }
    by_ft.mysql, by_ft.plsql = nil, nil -- lang.sql gave these sqlfluff too; pg_format is Postgres-only
    by_ft.zsh = { "shfmt" } -- shfmt detects zsh from .zsh / .zshrc itself
    -- rust-analyzer formats as well, but only once it is running; rustfmt reads the edition from Cargo.toml
    by_ft.rust = { "rustfmt" }
    -- 4-space indent and uppercase keywords are pg_format's defaults and match the migrations; also keep data types
    -- uppercase (INT, TEXT[]) and write `fn(args)` without the default space before the parenthesis
    opts.formatters.pg_format = { prepend_args = { "--type-case", "2", "--no-space-function" } }
  end,
}
