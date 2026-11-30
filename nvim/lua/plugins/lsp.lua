-------------------------------------------------------------------------------
-- plugins: LSP
-------------------------------------------------------------------------------

vim.pack.add { { src = "https://github.com/neovim/nvim-lspconfig" } }

-- Servers to enable; nvim-lspconfig ships the default config for each name and
-- vim.lsp.enable() starts a server lazily, on its first matching buffer.
-- Shell linting comes from bashls calling the shellcheck binary (Essentials).
local lsp_list = {
  "lua_ls",
  "basedpyright",
  "ruff",
  "marksman",
  "taplo",
  "bashls",
  "yamlls",
}
for _, name in ipairs(lsp_list) do
  vim.lsp.enable(name)
end

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
})

vim.lsp.config("bashls", {
  filetypes = { "sh", "bash", "zsh" },
})

-- Highlight the current variable and all its usages in the buffer.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_buf_conf", { clear = true }),
  callback = function(event_context)
    local client = vim.lsp.get_client_by_id(event_context.data.client_id)
    if not client then
      return
    end

    local bufnr = event_context.buf

    if client.server_capabilities.documentHighlightProvider then
      local gid = vim.api.nvim_create_augroup("lsp_document_highlight", { clear = true })
      vim.api.nvim_create_autocmd("CursorHold", {
        group = gid,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.document_highlight()
        end,
      })

      vim.api.nvim_create_autocmd("CursorMoved", {
        group = gid,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.clear_references()
        end,
      })
    end
  end,
  nested = true,
  desc = "Configure buffer keymap and behavior based on LSP",
})
