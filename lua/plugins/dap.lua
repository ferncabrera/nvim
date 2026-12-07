-- TypeScript "Launch file" (lang.typescript): LazyVim runs .ts files with tsx when it is on PATH, otherwise with
-- ts-node, which is not installed. Node 24 runs TypeScript itself (type stripping), so fall back to node instead.
-- Files that use enums or namespaces need tsx (`npm install -g tsx`), which LazyVim then picks up by itself.
return {
  "mfussenegger/nvim-dap",
  optional = true,
  opts = function()
    for _, config in ipairs(require("dap").configurations.typescript or {}) do
      if config.runtimeExecutable == "ts-node" then
        config.runtimeExecutable = "node"
      end
    end
  end,
}
