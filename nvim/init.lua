-------------------------------------------------------------------------------
-- options
-------------------------------------------------------------------------------
-- leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- enable mouse support in all modes
vim.opt.mouse = "a"

-- termguicolors
vim.opt.termguicolors = true

-- show current line numbers
vim.opt.nu = true
-- relative line numbers
vim.opt.rnu = true

-- use global clipboard
vim.opt.clipboard = "unnamedplus"

-- autocomplete
vim.opt.completeopt = "fuzzy,menu,menuone,noinsert,noselect,popup"

-- search
vim.opt.ignorecase = true

-- minimal number of screen lines to keep above and below the cursor
vim.opt.scrolloff = 8
-- minimal number of screen columns to keep to the left and to the right of the cursor
vim.opt.sidescrolloff = 8

-- disable wrap
vim.opt.wrap = false

-- guicursor
vim.opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50,\z
a:blinkwait700-blinkoff400-blinkon250-Cursor/lCursor,\z
sm:block-blinkwait175-blinkoff150-blinkon175"

-- tab / indent
vim.opt.smartindent = true
vim.opt.expandtab = true  -- use spaces instead of tab
vim.opt.shiftwidth = 4  -- tab size
vim.opt.softtabstop = 4  -- tab size

-- split
vim.opt.splitbelow = true
vim.opt.splitright = true

-- signcolumn (always)
vim.opt.signcolumn = "auto:2-3"

-- updatetime
vim.o.updatetime = 250

-- timeout
vim.opt.timeoutlen = 250

-- persist undo
vim.opt.undolevels = 10000
vim.opt.undofile = true
vim.opt.undodir = vim.fn.getcwd() .. "/.nvim/undo"

-- show tab as '>', trailing whitespace as '━', nbsp as '+'
vim.opt.list = true
vim.opt.listchars = "tab:<->,trail:-,nbsp:+,extends:→,precedes:←"
vim.api.nvim_set_hl(0, "NonText", { fg = "#908caa" })

-- window
vim.opt.winborder = "rounded"

-- autocomplete
vim.opt.completeopt = "fuzzy,menu,menuone,noinsert,noselect,popup"

-- command line completion
vim.opt.wildmode = "longest:full,full"
vim.opt.wildoptions = "fuzzy,pum,tagfile"


-------------------------------------------------------------------------------
-- keymap
-------------------------------------------------------------------------------
-- bound 'jk' to escape from input mode ⤵
vim.keymap.set("i", "jk", "<Esc>")

-- bound 'jk' to exit terminal ⤵
vim.keymap.set("t", "jk", "<C-\\><C-n>")

-- don't copy the replaced text after pasting. ⤵
vim.keymap.set("v", "p", '"_dP')

-- move current line with context aware (move and reindent) ⤵
-- moves a visually selected block of lines, (:m '>+1<CR>)
-- then re-selects the moved block, re-indents it, (gv=)
-- and re-selects it again for further actions. (gv)
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv", { silent = true })  -- down
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv", { silent = true })  -- up

-- https://www.reddit.com/r/neovim/comments/13y3thq/comment/jmm7tut/?utm_source=share&utm_medium=web3x&utm_name=web3xcss&utm_term=1&utm_content=share_button ⤵
-- Keep cursor at the current position after yanking ⤵
vim.keymap.set("v", "y", "ygv<esc>")

-- keep cursor in the middle when move 1/2 page ⤵
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- better up/down when there's a wrapped line ⤵
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr=true })
vim.keymap.set({ "n", "x" }, "<Down>", "v:count == 0 ? 'gj' : 'j'", { expr=true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr=true })
vim.keymap.set({ "n", "x" }, "<Up>", "v:count == 0 ? 'gk' : 'k'", { expr=true })

-- better indenting ⤵
vim.keymap.set("v", "<", "<gv")  -- (indent then reselect)
vim.keymap.set("v", ">", ">gv")  -- (indent then reselect)

-- toggle case and maintain cursor position ⤵
vim.keymap.set("n", "~", "~h")

-- keep cursor current position when [J]oining line below with current one ⤵
vim.keymap.set("n", "J", "mzJ`z", { desc = "move line below to the end of current line"})

-- 'n' always search forward and 'N' always search backward
vim.keymap.set("n", "n", "'Nn'[v:searchforward].'zv'", { desc = "search forward", expr = true })
vim.keymap.set("x", "n", "'Nn'[v:searchforward]", { desc = "search forward", expr = true })
vim.keymap.set("o", "n", "'Nn'[v:searchforward]", { desc = "search forward", expr = true })
vim.keymap.set("n", "N", "'nN'[v:searchforward].'zv'", { desc = "search backward", expr = true })
vim.keymap.set("x", "N", "'nN'[v:searchforward]", { desc = "search backward", expr = true })
vim.keymap.set("o", "N", "'nN'[v:searchforward]", { desc = "search backward", expr = true })

-------------------------------------------------------------------------------
-- autocmds
-------------------------------------------------------------------------------

-- Don't auto commenting new lines
vim.api.nvim_create_autocmd("BufEnter", {
  pattern = "",
  command = "set fo-=c fo-=r fo-=o",
})

-- highlight copied text
vim.api.nvim_create_autocmd( "TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup( "YankHighlight", { clear = true} ),
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = "500" })
  end,
})

-- Auto Reload File If Content Changes From Outside
vim.api.nvim_create_autocmd({ "BufEnter", "CursorHold", "CursorHoldI", "FocusGained" }, {
  pattern = { "*" },
  command = "if mode() != 'c' | checktime | endif",
})

-- resize splits if window got resized
vim.api.nvim_create_autocmd({ "VimResized" }, {
  group = vim.api.nvim_create_augroup("resize_splits", { clear = true }),
  callback = function()
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})

-- go to last loc when opening a buffer
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("last_loc", { clear = true }),
  callback = function(event)
    local exclude = { "gitcommit" }
    local buf = event.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].lazyvim_last_loc then
      return
    end
    vim.b[buf].lazyvim_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("close_with_q", { clear = true }),
  pattern = {
    "PlenaryTestPopup",
    "checkhealth",
    "dbout",
    "gitsigns-blame",
    "grug-far",
    "help",
    "lspinfo",
    "neotest-output",
    "neotest-output-panel",
    "neotest-summary",
    "notify",
    "qf",
    "spectre_panel",
    "startuptime",
    "tsplayground",
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set("n", "q", function()
        vim.cmd("close")
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = "Quit buffer",
      })
    end)
  end,
})

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("wrap_spell", { clear = true }),
  pattern = { "text", "plaintex", "typst", "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = vim.api.nvim_create_augroup("json_conceal", { clear = true }),
  pattern = { "json", "jsonc", "json5" },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- auto-show diagnostic on hover
vim.api.nvim_create_autocmd({ "CursorHold" }, {
  callback = function()
    vim.diagnostic.open_float(nil, {
      scope = "cursor",
      focusable = false,
      border = "rounded",
      source = "if_many",
      close_events = {
        "CursorMoved",
        "CursorMovedI",
        "BufHidden",
        "InsertCharPre",
        "WinLeave",
      },
    })
  end,
})

-------------------------------------------------------------------------------
-- plugins
-------------------------------------------------------------------------------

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

vim.pack.add { { src = "https://github.com/catppuccin/nvim", name = "catppuccin" } }
vim.cmd.colorscheme( "catppuccin" )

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

-------------------------------------------------------------------------------
-- plugins: LSP
-------------------------------------------------------------------------------

vim.pack.add { { src = "https://github.com/neovim/nvim-lspconfig" } }

-- Servers to enable; nvim-lspconfig ships the default config for each name and
-- vim.lsp.enable() starts a server lazily, on its first matching buffer.
-- Shell linting comes from bashls calling the shellcheck binary (Essentials).
local lsp_list = {
  "lua_ls",
  "basedpyright",
  "ruff",
  "marksman",
  "taplo",
  "bashls",
  "yamlls",
}
for _, name in ipairs(lsp_list) do
  vim.lsp.enable(name)
end

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
    },
  },
})

vim.lsp.config("bashls", {
  filetypes = { "sh", "bash", "zsh" },
})

-- Highlight the current variable and all its usages in the buffer.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_buf_conf", { clear = true }),
  callback = function(event_context)
    local client = vim.lsp.get_client_by_id(event_context.data.client_id)
    if not client then
      return
    end

    local bufnr = event_context.buf

    if client.server_capabilities.documentHighlightProvider then
      local gid = vim.api.nvim_create_augroup("lsp_document_highlight", { clear = true })
      vim.api.nvim_create_autocmd("CursorHold", {
        group = gid,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.document_highlight()
        end,
      })

      vim.api.nvim_create_autocmd("CursorMoved", {
        group = gid,
        buffer = bufnr,
        callback = function()
          vim.lsp.buf.clear_references()
        end,
      })
    end
  end,
  nested = true,
  desc = "Configure buffer keymap and behavior based on LSP",
})
