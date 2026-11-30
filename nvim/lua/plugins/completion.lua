-------------------------------------------------------------------------------
-- plugins: completion (blink.cmp + Copilot NES)
-------------------------------------------------------------------------------
-- Ported from a lazy.nvim spec: `dependencies` became plain vim.pack.add
-- entries (loaded before their consumers), `opts`/`config` became direct
-- setup() calls, and lazy load triggers were dropped (vim.pack defers the
-- rtp entry only; the setup calls run at startup anyway).

-- Snippet/icon/cmdline sources for blink.cmp. friendly-snippets is picked up
-- automatically by blink's snippets source when installed on the rtp.
vim.pack.add {
  { src = "https://github.com/rafamadriz/friendly-snippets" },
  { src = "https://github.com/xzbdmw/colorful-menu.nvim" },
  { src = "https://github.com/hrsh7th/cmp-cmdline" },
  -- blink.compat 2.* pairs with blink.cmp 1.* (per its README). It also
  -- provides the minimal `cmp` shim that cmp-cmdline requires on load.
  { src = "https://github.com/saghen/blink.compat", version = vim.version.range("2.*") },
}

-- Copilot: copilot.lua hosts the agent + NES UI, copilot-lsp is the NES
-- backend served through the `copilot_ls` LSP, blink-copilot feeds completions
-- into blink.cmp. Reference (NES + blink integration):
-- https://github.com/copilotlsp-nvim/copilot-lsp#blink-integration
vim.pack.add {
  { src = "https://github.com/copilotlsp-nvim/copilot-lsp" },
  { src = "https://github.com/zbirenbaum/copilot.lua" },
  { src = "https://github.com/fang2hou/blink-copilot" },
}

-- NES debounce, then start the NES backend (lazy, like the other servers).
vim.g.copilot_nes_debounce = 500
vim.lsp.enable("copilot_ls")

-- Sign in once with :Copilot auth. Ghost-text suggestions and the panel are
-- off; NES (next edit suggestion) plus blink-copilot completions are on.
require("copilot").setup({
  suggestion = { enabled = false },
  panel = { enabled = false },
  nes = {
    enabled = true,
    auto_trigger = true,
    keymap = {
      accept_and_goto_next = "<M-p>",
      dismiss = "<Esc>",
    },
  },
})

-- nvim-cmp source compatibility layer (proxies cmp-cmdline below).
require("blink.compat").setup()

vim.pack.add { { src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1.*") } }

---@module 'blink.cmp'
---@type blink.cmp.Config
require("blink.cmp").setup({
  keymap = {
    preset = "default",
    -- show/hide/select completion
    ["<C-space>"] = {
      "show_and_insert",
      "show_documentation",
      "hide_documentation",
    },
    ["<C-e>"] = { "hide" },
    ["<Esc>"] = { "cancel", "fallback" },
    ["<Enter>"] = { "select_and_accept", "fallback" },
    ["<C-y>"] = { "select_and_accept" },
    -- navigate options
    ["<Up>"] = { "select_prev", "fallback" },
    ["<Down>"] = { "select_next", "fallback" },
    ["<C-p>"] = { "select_prev" },
    ["<C-n>"] = { "select_next" },
    ["<M-p>"] = {
      function(cmp)
        if vim.b[vim.api.nvim_get_current_buf()].nes_state then
          cmp.hide()
          return (
            require("copilot-lsp.nes").apply_pending_nes()
            and require("copilot-lsp.nes").walk_cursor_end_edit()
          )
        end
        if cmp.snippet_active() then
          return cmp.accept()
        else
          return cmp.select_and_accept()
        end
      end,
    },
    ["<Tab>"] = {
      "select_next",
      "snippet_forward",
      "fallback",
    },
    ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    -- navigate documentation
    ["<C-b>"] = { "scroll_documentation_up", "fallback" },
    ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    ["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
  },

  appearance = {
    nerd_font_variant = "normal",
  },

  completion = {
    accept = {
      auto_brackets = {
        enabled = true,
      },
    },
    -- 'prefix' will fuzzy match on the text before the cursor
    -- 'full' will fuzzy match on the text before _and_ after the cursor
    -- example: 'foo_|_bar' will match 'foo_' for 'prefix' and 'foo__bar' for 'full'
    keyword = { range = "full" },
    documentation = {
      auto_show = true,
    },
    ghost_text = { enabled = true },
    list = {
      selection = {
        preselect = false,
        auto_insert = true,
      },
    },
    menu = {
      auto_show = true,
      draw = {
        -- without 'colorful-menu'
        -- columns = {
        --   { "label", "label_description", gap = 1 },
        --   { "kind_icon", "kind", "source_name", gap = 1 }
        -- },
        -- with 'colorful-menu'
        -- We don't need label_description now because label and label_description are already
        -- combined together in label by colorful-menu.nvim.
        columns = {
          { "kind_icon" },
          { "label", "source_name", gap = 1 },
        },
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
  },
  signature = { enabled = true },
  cmdline = {
    completion = {
      menu = {
        auto_show = true,
      },
      ghost_text = { enabled = true },
      list = {
        selection = {
          preselect = false,
          auto_insert = true,
        },
      },
    },
    keymap = {
      -- navigating options
      ["<Tab>"] = {
        function(cmp)
          if cmp.is_ghost_text_visible() and not cmp.is_menu_visible() then
            return cmp.accept()
          end
        end,
        "show_and_insert",
        "select_next",
      },
      ["<S-Tab>"] = { "show_and_insert", "select_prev" },
      ["<Up>"] = { "select_prev", "fallback" },
      ["<Down>"] = { "select_next", "fallback" },
      ["<C-n>"] = { "select_next", "fallback" },
      ["<C-p>"] = { "select_prev", "fallback" },
      ["<Right>"] = { "select_next", "fallback" },
      ["<Left>"] = { "select_prev", "fallback" },
      -- show|hide|accept completion
      ["<C-space>"] = { "show", "fallback" },
      ["<C-y>"] = { "select_and_accept" },
      ["<C-e>"] = { "cancel" },
    },
    sources = { "buffer", "cmdline" },
  },

  -- Default list of enabled providers; re-add "codecompanion" to the list and
  -- providers if the codecompanion plugin gets installed again.
  sources = {
    default = { "lazydev", "copilot", "lsp", "path", "snippets", "buffer" },
    providers = {
      lazydev = {
        name = "LazyDev",
        module = "lazydev.integrations.blink",
        -- make lazydev completions top priority (see `:h blink.cmp`)
        score_offset = 102,
      },
      copilot = {
        name = "copilot",
        module = "blink-copilot",
        score_offset = 101,
        async = true,
      },
      lsp = {
        name = "lsp",
        module = "blink.cmp.sources.lsp",
        score_offset = 100,
      },
      -- codecompanion = {
      --   name = "CodeCompanion",
      --   module = "codecompanion.providers.completion.blink",
      --   score_offset = 99,
      -- },
      path = {
        name = "path",
        module = "blink.cmp.sources.path",
        score_offset = 98,
      },
      buffer = {
        name = "buffer",
        module = "blink.cmp.sources.buffer",
        score_offset = 97,
      },
      cmdline = {
        name = "cmdline",
        module = "blink.compat.source",
        score_offset = 95,
        enabled = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
    },
  },

  -- (Default) Rust fuzzy matcher for typo resistance and significantly better
  -- performance; falls back to the lua implementation when unavailable.
  fuzzy = { implementation = "prefer_rust_with_warning" },
})
