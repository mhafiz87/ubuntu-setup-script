-------------------------------------------------------------------------------
-- ui
-------------------------------------------------------------------------------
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
