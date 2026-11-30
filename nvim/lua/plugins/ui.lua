-------------------------------------------------------------------------------
-- plugins: UI
-------------------------------------------------------------------------------

vim.pack.add { { src = "https://github.com/stevearc/oil.nvim" } }
require("oil").setup()

vim.pack.add { { src = "https://github.com/folke/which-key.nvim" } }
require("which-key").setup({
  preset = "helix",
  win = {
    border = "rounded",
    wo = {
      winblend = 50,
    },
  },
  spec = {
    mode = { "n" },
    { "<leader>a", group = "+[a]i" },
    { "<leader>b", group = "+[b]uffer" },
    { "<leader>d", group = "[d]iagnostics" },
    { "<leader>dg", group = "[d]ia[g]nostics" },
    { "<leader>f", group = "+[f]ind" },
    { "<leader>g", group = "+[g]it/mini.ali[g]n" },
    { "<leader>gh", group = "+[g]it [h]unk" },
    { "<leader>m", group = "+for[m]at" },
    { "<leader><leader>", group = "+flash" },
  },
})

-- which-key popups: buffer-local keymaps and hydra-style loops
vim.keymap.set("n", "<leader>?", function()
  require("which-key").show({ global = false })
end, { desc = "Buffer Local Keymaps (which-key)" })
vim.keymap.set("n", "<C-w>.", function()
  require("which-key").show({ keys = "<C-w>", loop = true })
end, { desc = "Enable hydra mode" })
vim.keymap.set("n", "<leader>dg.", function()
  require("which-key").show({ keys = "<leader>dg", loop = true })
end, { desc = "Enable hydra mode" })
vim.keymap.set("n", "].", function()
  require("which-key").show({ keys = "]", loop = true })
end, { desc = "Enable hydra mode" })
vim.keymap.set("n", "[.", function()
  require("which-key").show({ keys = "[", loop = true })
end, { desc = "Enable hydra mode" })

-- Theme highlight overrides: applied now and re-applied on every colorscheme
-- reload (replaces the `utils.update_theme_hl` helper from the lazy config).
local theme_hl = {}
local function update_theme_hl(group, opts)
  theme_hl[group] = opts
  vim.api.nvim_set_hl(0, group, opts)
end
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("theme_hl", { clear = true }),
  callback = function()
    for group, opts in pairs(theme_hl) do
      vim.api.nvim_set_hl(0, group, opts)
    end
  end,
})

vim.pack.add { { src = "https://github.com/folke/tokyonight.nvim", name = "tokyonight" } }
require("tokyonight").setup({
  highlight_groups = {
    Cursor = { fg = "#fcf0ea", bg = "#fcf0ea" },
  },
})
vim.cmd.colorscheme("tokyonight")
update_theme_hl("return_type", { italic = true })
update_theme_hl("@decorator", { italic = true })
update_theme_hl("@keyword", { italic = true })
update_theme_hl("@keyword.conditional", { italic = true })
update_theme_hl("@keyword.repeat", { italic = true })
update_theme_hl("@keyword.return", { italic = true })
update_theme_hl("@keyword.exception", { italic = true })
update_theme_hl("@keyword.import", { italic = true })

-- Disabled alternates (kept from the lazy config; to switch, install and
-- colorscheme the other theme and move the update_theme_hl calls):
--
--   vim.pack.add { { src = "https://github.com/rose-pine/neovim", name = "rose-pine" } }
--   require("rose-pine").setup({
--     highlight_groups = {
--       Cursor = { fg = "#fcf0ea", bg = "#fcf0ea" },
--     },
--   })
--   vim.cmd.colorscheme("rose-pine")
--
--   vim.pack.add { { src = "https://github.com/Mofiqul/vscode.nvim", name = "vscode" } }
--   local c = require("vscode.colors").get_colors()
--   require("vscode").setup({
--     italic_comments = true,   -- Enable italic comment
--     italic_inlayhints = true, -- Enable italic inlay type hints
--     underline_links = true,   -- Underline `@markup.link.*` variants
--     disable_nvimtree_bg = true,
--     terminal_colors = true,   -- Apply theme colors to terminal
--     color_overrides = {
--       vscLineNumber = "#FFFFFF",
--     },
--     group_overrides = {
--       Cursor = { fg = c.vscDarkBlue, bg = c.vscLightGreen, bold = true },
--     },
--   })
--   vim.cmd.colorscheme("vscode")
