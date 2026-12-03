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
  -- renders signatures/types with semantic highlights inside the menu label
  { src = "https://github.com/xzbdmw/colorful-menu.nvim" },
})

require("blink.cmp").setup({
  -- Ctrl+Space manually shows the menu. Terminals encode it differently:
  -- kitty-protocol ones send <C-space>, classic ones send NUL (<C-@>), and
  -- our chain (herdr -> ssh -> WSL) sends key 2 with Ctrl+Shift (<C-S-2>),
  -- which otherwise falls back to typing a literal "2". All three spellings
  -- are bound.
  -- blink v1 keymap schema is [keys] = { commands }: the key on the left,
  -- the commands to run on the right.
  keymap = {
    preset = "default",
    ["<C-space>"] = { "show", "fallback" },
    ["<C-@>"] = { "show", "fallback" },
    ["<C-S-2>"] = { "show", "fallback" },
  },

  completion = {
    -- fuzzy-match on the text before AND after the cursor
    range = "full",
    menu = {
      auto_show = true,
      -- colorful-menu.nvim, per its official blink.cmp recipe: it folds
      -- label_description into label and colorizes the markup, so the menu
      -- draws kind icon + one rich label column + source name.
      draw = {
        columns = { { "kind_icon" }, { "label", "source_name", gap = 1 } },
        components = {
          label = {
            text = function(ctx)
              return require("colorful-menu").blink_components_text(ctx)
            end,
            highlight = function(ctx)
              return require("colorful-menu").blink_components_highlight(ctx)
            end,
          },
        },
      },
    },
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
  -- (no border config needed: blink's windows default to vim.o.winborder)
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
