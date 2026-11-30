-------------------------------------------------------------------------------
-- plugins: code
-------------------------------------------------------------------------------

vim.pack.add { { src = "https://github.com/folke/lazydev.nvim", ft = "lua" } }
require("lazydev").setup({
  library = {
    -- Add paths for vim.pack plugins if they aren't auto-detected
    -- { path = "luvit-meta/library", words = { "vim%.uv" } },
    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
  },
})
