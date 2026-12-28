-- EmmyLua (vim.g.lazyvim_lua_lsp in lua/config/options.lua) reports control flow (if, else, for, closures) as `Module`
-- symbols; LuaLS used `Package`, the only kind LazyVim and Trouble hide for Lua. Without this, <leader>ss and
-- <leader>cs list every `if`.
return {
  {
    "LazyVim/LazyVim",
    opts = {
      kind_filter = {
        -- LazyVim's Lua list without "Module"; delete once https://github.com/LazyVim/LazyVim/pull/7324 is released
        lua = {
          "Class",
          "Constructor",
          "Enum",
          "Field",
          "Function",
          "Interface",
          "Method",
          "Namespace",
          "Property",
          "Struct",
          "Trait",
        },
      },
    },
  },
  {
    "folke/trouble.nvim",
    opts = { modes = { symbols = { filter = { ["not"] = { ft = "lua", kind = { "Module", "Package" } } } } } },
  },
}
