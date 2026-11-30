-------------------------------------------------------------------------------
-- plugins: treesitter
-------------------------------------------------------------------------------

-- Parsers installed by tree-sitter-manager on startup (needs the tree-sitter CLI,
-- provided by the setup script's tree-sitter step).
local ts_parsers = {
  "arduino",
  "bash",
  "c",
  "cpp",
  "diff",
  "dockerfile",
  "git_config",
  "git_rebase",
  "gitattributes",
  "gitcommit",
  "gitignore",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "powershell",
  "python",
  "query",
  "toml",
  "vim",
  "vimdoc",
  "xml",
  "yaml",
  "zsh",
}

vim.pack.add { { src = "https://github.com/romus204/tree-sitter-manager.nvim" } }
require("tree-sitter-manager").setup({
  ensure_installed = ts_parsers,
})

-- Start treesitter explicitly and use its folds for every managed filetype.
-- ("codecompanion" only gets treesitter started, its parser is not installed.)
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
  pattern = vim.list_extend(vim.deepcopy(ts_parsers), { "codecompanion" }),
  callback = function()
    vim.treesitter.start()
    -- folds, provided by Neovim
    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo.foldmethod = "expr"
  end,
})

vim.pack.add { { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" } }
require("treesitter-context").setup({
  max_lines = 5,
})

vim.pack.add {
  { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", branch = "main" },
}

-- Disable entire built-in ftplugin mappings to avoid conflicts.
-- See https://github.com/neovim/neovim/tree/master/runtime/ftplugin for built-in ftplugins.
-- vim.g.no_plugin_maps = true

-- Or, disable per filetype (add as you like)
-- vim.g.no_python_maps = true
-- vim.g.no_ruby_maps = true
-- vim.g.no_rust_maps = true
-- vim.g.no_go_maps = true

local ts_repeat_move = require("nvim-treesitter-textobjects.repeatable_move")

-- Repeat movement with ; and ,
-- ensure ; goes forward and , goes backward regardless of the last direction
vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move_next)
vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_previous)

-- vim way: ; goes to the direction you were moving.
-- vim.keymap.set({ "n", "x", "o" }, ";", ts_repeat_move.repeat_last_move)
-- vim.keymap.set({ "n", "x", "o" }, ",", ts_repeat_move.repeat_last_move_opposite)

-- Make builtin f, F, t, T also repeatable with ; and ,
vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })

-- Jump between functions (like built-in [m/]m, but treesitter-aware and centered)
local function goto_function(fn, ...)
  local args = { ... }
  return function()
    require("nvim-treesitter-textobjects.move")[fn](table.unpack(args))
    vim.cmd("sleep 25m")
    vim.cmd("norm! zz")
  end
end
vim.keymap.set({ "n", "x", "o" }, "]m",
  goto_function("goto_next_start", "@function.outer", "textobjects"), { desc = "Next [m]ethod" })
vim.keymap.set({ "n", "x", "o" }, "]-",
  goto_function("goto_next_start", "@function.outer", "textobjects"), { desc = "Next [m]ethod" })
vim.keymap.set({ "n", "x", "o" }, "[m",
  goto_function("goto_previous_start", "@function.outer", "textobjects"), { desc = "Previous [m]ethod" })
vim.keymap.set({ "n", "x", "o" }, "[-",
  goto_function("goto_previous_start", "@function.outer", "textobjects"), { desc = "Previous [m]ethod" })
