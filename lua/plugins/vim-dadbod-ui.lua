-- the lang.sql extra provides cmd/dependencies/init (db_ui_* globals); only the key differs
return {
  "kristijanhusak/vim-dadbod-ui",
  keys = {
    {
      "<leader>D",
      function()
        -- If DBUI is not visible yet, close the snacks explorer first so the two side panels do not stack
        if vim.fn.bufwinnr("dbui") == -1 then
          for _, picker in ipairs(Snacks.picker.get({ source = "explorer" })) do
            picker:close()
          end
        end
        vim.cmd("DBUIToggle")
      end,
      desc = "Toggle DBUI",
    },
  },
}
