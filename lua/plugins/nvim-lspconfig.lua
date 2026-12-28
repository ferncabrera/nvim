return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      -- Lua (vim.g.lazyvim_lua_lsp in lua/config/options.lua): LazyVim's settings, minus one rule that misfires here.
      -- EmmyLua types `vim.g.x` from its first assignment, so it calls every `if vim.g.x then` toggle "always falsy".
      -- Neovim turns the same rule off for its own runtime.
      emmylua_ls = { settings = { emmylua = { diagnostics = { disable = { "unnecessary-if" } } } } },
      -- Postgres (postgres-language-server): every .sql buffer gets Postgres syntax errors and its migration lint
      -- (lock timeouts, statements after ACCESS EXCLUSIVE, non-concurrent indexes, column type changes, dropped
      -- columns/tables, ...) as you type. lspconfig only starts it in a workspace with a
      -- postgres-language-server.jsonc; without one it now runs with pgls-fallback.jsonc (repo root), which keeps the
      -- database connection off (the built-in default connects to postgres:postgres@127.0.0.1:5432). A project that
      -- adds its own config with a database also gets completion, hover and type checking.
      postgres_lsp = {
        workspace_required = false,
        root_markers = { "postgres-language-server.jsonc", ".git" },
        cmd = function(dispatchers, config)
          local cmd = { "postgres-language-server", "lsp-proxy" }
          local root = config.root_dir
          if not (root and vim.uv.fs_stat(root .. "/postgres-language-server.jsonc")) then
            cmd[#cmd + 1] = "--config-path=" .. vim.fn.stdpath("config") .. "/pgls-fallback.jsonc"
          end
          return vim.lsp.rpc.start(cmd, dispatchers, { cwd = root })
        end,
      },
      -- Docker: dockerls (completion, hover) + hadolint (lint.lua) + dockerfmt (conform.lua) on Dockerfiles, and
      -- Docker's own docker-language-server on Compose files only (rename, go-to-definition, outline, hover, inlay
      -- hints, formatting), replacing Microsoft's compose service from lang.docker. It stays off Dockerfiles: there it
      -- hovers images through Docker Scout (network) and repeats hadolint. Compose buffers are yaml.docker-compose
      -- (lua/config/options.lua); before that, neither compose server ever attached.
      docker_language_server = {
        filetypes = { "yaml.docker-compose" },
        init_options = { telemetry = "off" }, -- upstream default sends usage and crash reports to Docker
      },
      docker_compose_language_service = { enabled = false },
      -- helm-ls logs every INFO event to stderr, which Neovim records as [ERROR] in lsp.log (2,949 lines in ten weeks)
      helm_ls = { settings = { ["helm-ls"] = { logLevel = "warn" } } },
      -- GitHub Actions security audit (template injection, excessive permissions, unpinned actions, ...). lspconfig
      -- attaches it only to workflow, composite action and dependabot files; actionlint (lint.lua) checks the syntax.
      -- Only its offline audits run unless a GitHub token (GH_TOKEN / GITHUB_TOKEN) is set in the environment.
      zizmor = {},
      -- HTML tag/attribute completion and hover, plus CSS/JS inside <style>/<script>. prettier still formats (conform).
      html = {},
      -- text/tex/org grammar server: needs a JRE that is not installed; tracebacks on every .txt buffer.
      textlsp = { enabled = false },
      -- emmet abbreviations were diluting vtsls items in TSX; keep it to markup/CSS.
      emmet_language_server = { filetypes = { "html", "css", "scss", "less", "astro" } },
      -- eslint-lsp uses pull diagnostics: Neovim pulls after every didChange (150 ms debounce). Type-aware
      -- lint of one file costs ~0.6 s in open_ims, so send didChange less often. ESLint code actions and
      -- format-on-save flush pending changes first, so they are not stale; they lag the buffer <= 1 s.
      eslint = { flags = { debounce_text_changes = 1000 } },
      vtsls = {
        settings = {
          -- tsserver can return thousands of auto-import entries per keystroke; blink caps the list at 200.
          vtsls = { experimental = { completion = { entriesLimit = 250 } } },
          typescript = {
            preferences = {
              -- project-dependent: differs from "shortest" only when tsconfig has baseUrl/paths
              importModuleSpecifier = "project-relative",
              -- only matters for verbatimModuleSyntax / consistent-type-imports projects
              preferTypeOnlyAutoImports = true,
              includePackageJsonAutoImports = "on",
            },
          },
          -- javascript.* is copied from typescript.* by LazyVim's vtsls extra
        },
      },
      -- lspconfig's root detection is kept: for Tailwind v4 (no config file) it falls back to the git root, so
      -- the server also attaches in repos and monorepo packages without Tailwind. Accepted over a custom root_dir.
      tailwindcss = {
        settings = {
          tailwindCSS = {
            -- completion/hover/lint inside cn()/clsx()/cva() calls, not only in class="..."
            classFunctions = { "cn", "clsx", "cva", "cx", "tw", "twMerge" },
            -- the server's full default exclude list + the SCSS modules it probed 20,602 times as a "config"
            files = {
              exclude = {
                "**/.git/**",
                "**/.hg/**",
                "**/.svn/**",
                "**/node_modules/**",
                "**/.yarn/**",
                "**/.venv/**",
                "**/venv/**",
                "**/.next/**",
                "**/.parcel-cache/**",
                "**/.svelte-kit/**",
                "**/.turbo/**",
                "**/__pycache__/**",
                "**/*.module.scss",
              },
            },
          },
        },
      },
      -- plain CSS/SCSS: property/value completion, hover, diagnostics, documentColor. Listing it here makes
      -- LazyVim install css-lsp through mason-lspconfig; the scss parser is added in lua/plugins/treesitter.lua.
      cssls = {
        settings = {
          css = { validate = true, lint = { unknownAtRules = "ignore" } }, -- @tailwind / @apply / @layer
          scss = { validate = true, lint = { unknownAtRules = "ignore" } },
        },
      },
    },
    inlay_hints = { enabled = false },
    diagnostics = {
      virtual_text = false,
      -- LazyVim default; the previous `true` contradicted its own comment and redrew underlines/signs mid-word.
      -- `signs = true` / `underline = true` are intentionally absent: the booleans replaced LazyVim's icon
      -- table (signs.text) and the gutter fell back to E/W/I/H.
      update_in_insert = false,
    },
  },
}
