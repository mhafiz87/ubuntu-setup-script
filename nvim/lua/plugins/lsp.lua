-------------------------------------------------------------------------------
-- lsp
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- mason: browse and install LSPs, DAPs, linters and formatters
-------------------------------------------------------------------------------
-- The :Mason window is the catalog UI; packages install into
-- ~/.local/share/nvim/mason (outside the repo, so nothing to track here).
-- Server choices remain in setup.sh's lsp step for now; wiring nvim to
-- Mason-managed servers is a later decision.
vim.pack.add({
  { src = "https://github.com/mason-org/mason.nvim" },
})

require("mason").setup()

-------------------------------------------------------------------------------
-- nvim-lspconfig: server definitions, enabled via native vim.lsp.enable()
-------------------------------------------------------------------------------
-- Servers are installed outside nvim by setup.sh's lsp step; the binaries
-- live on PATH in ~/.local/bin and in the active nvm bin dir.
vim.pack.add({
  { src = "https://github.com/neovim/nvim-lspconfig" },
})

-- Every server from design.md's LSP table except copilot, which is left to
-- blink.cmp.
vim.lsp.enable({
  "lua_ls",        -- lua-language-server
  "basedpyright",  -- basedpyright-langserver (Python)
  "ruff",          -- ruff server (Python lint/format)
  "marksman",      -- Markdown
  "taplo",         -- TOML
  "yamlls",        -- yaml-language-server
  "bashls",        -- bash-language-server
})
