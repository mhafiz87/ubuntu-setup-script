-------------------------------------------------------------------------------
-- ui
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- themes: tokyonight (Storm palette)
-------------------------------------------------------------------------------
-- tokyonight.nvim ships one colorscheme per style; "tokyonight-storm" is
-- the Storm palette. setup() is intentionally skipped — defaults + the
-- direct colorscheme call keep ui.lua declarative. Applied first so
-- every plugin below derives its highlights from this palette.
vim.pack.add({
  { src = "https://github.com/folke/tokyonight.nvim" },
})

vim.cmd.colorscheme("tokyonight-storm")
-- First UI plugin topic. Plugins are declared with native vim.pack
-- (https://neovim.io/doc/user/packages.html); the lockfile
-- nvim-pack-lock.json stays out of git.

-------------------------------------------------------------------------------
-- which-key: shows the keymap tree as you type, helix-style
-------------------------------------------------------------------------------
vim.pack.add({ "https://github.com/folke/which-key.nvim" })

require("which-key").setup({
  -- v3 schema: single top-level preset flag (was presets.helix in v2)
  preset = "helix",
  win = {
    -- dock the popup to the bottom-right corner; row already defaults to
    -- math.huge (bottom edge), col = math.huge pins it right
    col = math.huge,
  },
})

-------------------------------------------------------------------------------
-- hydra mode: [. and ]. open a repeatable navigation popup
-------------------------------------------------------------------------------
-- show({ loop = true }) keeps the popup open after each action until <Esc>.
-- Family: [b/]b buffers, [c/]c git hunks (gitsigns, git buffers only),
-- [d/]d diagnostics and [q/]q quickfix.
-- [d/]d already exist as built-in Neovim diagnostic maps with descriptions,
-- so which-key lists them automatically; only buffers and quickfix are new.
vim.keymap.set("n", "[b", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "]b", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "[q", function()
  vim.cmd("silent! cprevious")
  vim.cmd("normal! zz")
end, { desc = "Previous quickfix entry" })
vim.keymap.set("n", "]q", function()
  vim.cmd("silent! cnext")
  vim.cmd("normal! zz")
end, { desc = "Next quickfix entry" })

vim.keymap.set("n", "[.", function()
  require("which-key").show({ keys = "[", loop = true })
end, { desc = "Hydra: backward navigation" })
vim.keymap.set("n", "].", function()
  require("which-key").show({ keys = "]", loop = true })
end, { desc = "Hydra: forward navigation" })
