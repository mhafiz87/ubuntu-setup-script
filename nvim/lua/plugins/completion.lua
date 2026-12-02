-------------------------------------------------------------------------------
-- completion: blink.cmp
-------------------------------------------------------------------------------
-- Completion engine (v1): fuzzy matching, docs window, cmdline completion.
-- Loaded before lsp.lua so the capability merge at the bottom applies to
-- every LSP client that starts.

vim.pack.add({
  {
    src = "https://github.com/saghen/blink.cmp",
    version = vim.version.range("1.x"),
  },
  -- snippet library, auto-detected by blink's snippets source
  { src = "https://github.com/rafamadriz/friendly-snippets" },
})

require("blink.cmp").setup({
  keymap = { preset = "default" },

  completion = {
    -- fuzzy-match on the text before AND after the cursor
    range = "full",
    menu = { auto_show = true },
    list = {
      selection = {
        preselect = false,  -- do not pick a candidate automatically
        auto_insert = true, -- but show it inline when one is highlighted
      },
    },
    ghost_text = { enabled = true },
    accept = {
      -- keep bracket insertion out of completions (autopairs territory)
      auto_brackets = { enabled = false },
    },
  },

  -- fall back to nvim-cmp's highlight groups: cmp-style menu look
  appearance = { use_nvim_cmp_as_default = true },

  snippets = { preset = "default" },

  sources = {
    default = { "lsp", "path", "snippets", "buffer" },
  },
})

-- Merge blink's LSP capabilities into every client
-- https://cmp.saghen.dev/installation.html#merging-lsp-capabilities
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})
