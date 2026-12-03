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

-- default border for floating windows (:help 'winborder'); plugins that
-- set a border explicitly (e.g. blink.cmp) override this individually
vim.opt.winborder = "rounded"

-- netrw resets its buffers with g:netrw_bufsettings, whose stock value
-- contains nonu/nornu; same list, numbers on.
vim.g.netrw_bufsettings = "noma nomod nu nobl nowrap ro rnu"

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

-- flash the matching bracket for 500ms when typing or landing on one
vim.opt.showmatch = true
vim.opt.matchtime = 5 -- in tenths of a second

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

-------------------------------------------------------------------------------
-- command-line completion
-------------------------------------------------------------------------------
-- visual Tab completion on the cmdline (:e, :w, :b, ...)
vim.opt.wildmenu = true
-- first <Tab>: complete the longest common prefix; further <Tab>s: cycle
vim.opt.wildmode = "longest:full,full"
-- fuzzy matching, drawn as a popup menu instead of the old statusline row
vim.opt.wildoptions = { "fuzzy", "pum", "tagfile" }
-- filename completion ignores case (searching itself stays on smartcase)
vim.opt.wildignorecase = true
-- never suggest build output, dependencies or VCS junk
vim.opt.wildignore = {
  "**/*.o", "**/*.obj", "**/*.so", "**/*.dll", "**/*.exe",
  "**/*.class", "**/*.py[co]",
  "**/node_modules/**", "**/target/**", "**/dist/**", "**/build/**",
  "**/__pycache__/**", ".git/**",
  "**/*.log", "*.lock",
}

-------------------------------------------------------------------------------
-- timing
-------------------------------------------------------------------------------
-- idle time before CursorHold; completion and other plugin triggers react
-- as soon as typing pauses
vim.opt.updatetime = 300
-- time between keystrokes of a mapped sequence (which-key popups, jk)
vim.opt.timeoutlen = 500
-- time to wait for a terminal key code after Esc; 0 = act on Esc instantly
vim.opt.ttimeoutlen = 0

-------------------------------------------------------------------------------
-- folding
-------------------------------------------------------------------------------
-- treesitter-driven folds via the fold expression built into Neovim 0.12+
-- (no nvim-treesitter dependency yet; per-language parsers come with
-- plugins/code.lua later). foldlevel 99 keeps everything open on load.
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
