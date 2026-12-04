-- Mason tools this config uses that no LazyVim extra installs, so a fresh machine gets them too. Language servers are
-- installed by mason-lspconfig from the servers in lua/plugins/nvim-lspconfig.lua; extras add their own tools.
return {
  "mason-org/mason.nvim",
  opts = function(_, opts)
    vim.list_extend(opts.ensure_installed, {
      "dockerfmt", -- conform: Dockerfile
      "pgformatter", -- conform: SQL (pg_format)
      "actionlint", -- nvim-lint: GitHub workflows
    })
    -- lang.sql installs sqlfluff for its SQL formatter and linter, both replaced (conform.lua, lint.lua)
    opts.ensure_installed = vim.tbl_filter(function(tool)
      return tool ~= "sqlfluff"
    end, opts.ensure_installed)
  end,
}
