return {
  "mfussenegger/nvim-lint",
  opts = function(_, opts)
    local by_ft = opts.linters_by_ft
    -- SQL lint comes from postgres-language-server (lua/plugins/nvim-lspconfig.lua), which also covers what eugene
    -- checked on migrations. lang.sql's sqlfluff ran without a dialect: it exited 2 with empty output on every run,
    -- so it never reported anything.
    for _, ft in ipairs({ "sql", "mysql", "plsql" }) do
      by_ft[ft] = vim.tbl_filter(function(name)
        return name ~= "sqlfluff"
      end, by_ft[ft] or {})
    end
    -- GitHub Actions workflows (actionlint also runs shellcheck over `run:` scripts). `yaml` covers every YAML
    -- buffer, including yaml.docker-compose and yaml.helm-values, hence the path check.
    by_ft.yaml = vim.list_extend(by_ft.yaml or {}, { "actionlint" })
    opts.linters.actionlint = {
      condition = function(ctx)
        return ctx.filename:find("/%.github/workflows/[^/]+%.ya?ml$") ~= nil
      end,
    }
    -- `zsh -n` syntax check: bashls and shellcheck do not handle zsh
    by_ft.zsh = vim.list_extend(by_ft.zsh or {}, { "zsh" })
  end,
}
