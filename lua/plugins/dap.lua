-- lang.typescript's js-debug "Launch file" config runs `ts-node` unless `tsx` is on PATH; neither is installed
-- globally, so launching a .ts file failed. Pick the runtime at launch: a project's own tsx, then a global one, then
-- node, which runs .ts itself since 23.6 (the flag adds enums and the other syntax type stripping rejects).
local function ts_runtime()
  for dir in vim.fs.parents(vim.api.nvim_buf_get_name(0)) do
    local tsx = dir .. "/node_modules/.bin/tsx"
    if vim.fn.executable(tsx) == 1 then
      return tsx
    end
  end
  return vim.fn.executable("tsx") == 1 and "tsx" or "node"
end

return {
  "mfussenegger/nvim-dap",
  optional = true,
  opts = function()
    local dap = require("dap")
    for _, ft in ipairs({ "typescript", "typescriptreact" }) do
      for _, cfg in ipairs(dap.configurations[ft] or {}) do
        if cfg.runtimeExecutable == "ts-node" or cfg.runtimeExecutable == "tsx" then
          cfg.runtimeExecutable = ts_runtime -- nvim-dap evaluates function values when the session starts
          cfg.runtimeArgs = function()
            return ts_runtime() == "node" and { "--experimental-transform-types" } or nil
          end
        end
      end
    end
  end,
}
