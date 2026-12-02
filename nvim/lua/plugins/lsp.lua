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
