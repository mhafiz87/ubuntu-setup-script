-------------------------------------------------------------------------------
-- leader keys
-------------------------------------------------------------------------------
-- Must be set before any mapping using <Leader> is defined, which is why
-- this file is required first from init.lua.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-------------------------------------------------------------------------------
-- autocmds
-------------------------------------------------------------------------------
-- Single group for every autocmd this config defines; cleared on each
-- (re)source so <Leader>rc cannot duplicate them.
local config_group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-------------------------------------------------------------------------------
-- clipboard
-------------------------------------------------------------------------------
-- use the system clipboard for all yank/paste operations
vim.opt.clipboard = "unnamedplus"

-------------------------------------------------------------------------------
-- tabs / indent
-------------------------------------------------------------------------------
vim.opt.expandtab = true   -- insert spaces instead of real tab characters
vim.opt.shiftwidth = 4     -- >> and << indent by 4
vim.opt.softtabstop = 4    -- <Tab> inserts / <BS> deletes 4 spaces
vim.opt.tabstop = 4        -- real tabs already in a file display as 4 columns

-------------------------------------------------------------------------------
-- editing behaviour
-------------------------------------------------------------------------------
vim.opt.smartindent = true -- auto-indent, smarter than cindent-less copying

-- mouse in all modes
vim.opt.mouse = "a"

-- line numbers: absolute for current line, relative elsewhere
vim.opt.nu = true
vim.opt.rnu = true

-- keep 8 lines / columns of context around the cursor
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-------------------------------------------------------------------------------
-- cursor
-------------------------------------------------------------------------------
-- block blinking every 250ms; steady block in visual; vertical line in insert.
-- In terminals only blinking vs steady is honored (rate comes from the
-- emulator); the exact timings apply to GUIs (Ghostty, kitty, Neovide).
vim.opt.guicursor = "n-c-sm:block-blinkwait0-blinkon250-blinkoff250,"
  .. "v:block-blinkwait0-blinkon0-blinkoff0,"
  .. "i-ci:ver25-blinkwait0-blinkon250-blinkoff250,"
  .. "r-cr:hor20"

-------------------------------------------------------------------------------
-- windows / splits
-------------------------------------------------------------------------------
-- new splits open to the right of / below the current window
vim.opt.splitright = true
vim.opt.splitbelow = true

-------------------------------------------------------------------------------
-- undo
-------------------------------------------------------------------------------
-- persist undo history per working directory, in .cache/nvim/undo under the
-- directory nvim was launched in (created on demand)
local undodir = vim.fn.getcwd() .. "/.cache/nvim/undo"
vim.fn.mkdir(undodir, "p")
vim.opt.undofile = true
vim.opt.undodir = { undodir }

-------------------------------------------------------------------------------
-- display / words
-------------------------------------------------------------------------------
-- don't wrap long lines
vim.opt.wrap = false

-- Highlight the cursor line, but only in the active window: 'cursorline' is
-- window-local, so keep the global value on and explicitly turn it off in
-- every window that is not focused (re-checked on focus/window changes).
vim.opt.cursorline = true
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter", "VimEnter" }, {
  desc = "Show cursorline only in the current window",
  group = config_group,
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      vim.wo[win].cursorline = (win == cur)
    end
  end,
})

-- treat hyphenated words as single words, so w/b/e jump over foo-bar
vim.opt.iskeyword:append("-")

-- 24-bit RGB colors (requires a truecolor-capable terminal)
vim.opt.termguicolors = true

-------------------------------------------------------------------------------
-- search
-------------------------------------------------------------------------------
-- ignore case, but honor case when the pattern contains uppercase letters
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- highlight all matches of the last used search pattern
vim.opt.hlsearch = true
