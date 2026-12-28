local function bin(root, name)
  if name == "tsrs" then
    -- pnpm exposes Vite+'s dependencies beside the package, not at the workspace root.
    local bundled = vim.fs.joinpath(root, "node_modules/vite-plus/node_modules/.bin/tsrs")
    if vim.fn.executable(bundled) == 1 then
      return bundled
    end
  end
  return vim.fs.joinpath(root, "node_modules", ".bin", name)
end

local function local_server(name, ...)
  local args = { ... }
  return {
    root_dir = function(bufnr, on_dir)
      for root in vim.fs.parents(vim.api.nvim_buf_get_name(bufnr)) do
        if vim.fn.executable(bin(root, "vp")) == 1 then
          if vim.fn.executable(bin(root, name)) == 1 then
            on_dir(root)
          end
          return
        end
      end
    end,
    cmd = function(dispatchers, config)
      local cmd = { bin(config.root_dir, name), unpack(args) }
      return vim.lsp.rpc.start(cmd, dispatchers, { cwd = config.root_dir })
    end,
  }
end

vim.lsp.config("oxlint", local_server("vp", "lint", "--lsp"))
vim.lsp.config("oxfmt", local_server("vp", "fmt", "--lsp"))

local tsrs = local_server("tsrs", "--lsp", "--stdio")
tsrs.filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }
tsrs.on_attach = function(client)
  -- Leave formatting to Oxfmt.
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end
vim.lsp.config("tsrs", tsrs)
vim.lsp.enable({ "oxlint", "oxfmt", "tsrs" })
