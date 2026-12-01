-------------------------------------------------------------------------------
-- leader keys
-------------------------------------------------------------------------------
-- Must be set before any mapping using <Leader> is defined, which is why
-- this file is required first from init.lua.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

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

-- highlight the line the cursor is on
vim.opt.cursorline = true

-- treat hyphenated words as single words, so w/b/e jump over foo-bar
vim.opt.iskeyword:append("-")
