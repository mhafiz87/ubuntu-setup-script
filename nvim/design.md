# Neovim Design

## Folder Structure

```
nvim/
├── init.lua              -- entrypoint: options, keymaps, then plugin modules
├── lua/
│   ├── config/
│   │   ├── options.lua   -- vim.opt / vim.g settings
│   │   ├── keymaps.lua   -- plain (non-plugin) keymaps
│   │   └── autocmds.lua  -- autocmd definitions
│   ├── plugins/          -- one file per topic, loaded in order
│   └── utility/
│       └── helper.lua
└── design.md
```

### Decisions

- **Package manager:** native `vim.pack` (Neovim 0.12+), no lazy.nvim.
- **`init.lua` stays a thin entrypoint:** it only requires `config.options`,
  `config.keymaps`, `config.autocmds`, then the plugin modules, in that
  order. No settings inline.
- **`lua/config/`** holds all non-plugin settings:
  - `options.lua` — `vim.g.mapleader`, `vim.opt.*`
  - `keymaps.lua` — plain keymaps that don't belong to a plugin
  - `autocmds.lua` — all autocmd definitions, in one `UserConfig` group
- **`lua/plugins/`** is topic-based (not one-file-per-plugin). Planned
  topics: `ui.lua`, `code.lua`, `completion.lua`, `lsp.lua`. Topics are
  loaded in dependency order (UI first, completion before LSP attach).

The Lua files are built up section by section as this document evolves:
each decision below lands in the file it belongs to.

## Options

- <Leader> is " "
- enable `vim.loader` for faster startup
- use smartindent
- use space instead of tab
- use system clipboard
- default 4 space per tab
- enable mouse
- enable line number and relative line number
- show line number and relative line number in netrw too — netrw forces
  `nonu nornu` via its default `g:netrw_bufsettings`, so that variable is
  overridden with the same list plus `nu rnu`
- vertical and horizontal scrolloff =  8
- default cursor uses block and blink wvery 250ms,
  - visual don't blink
  - insert uses line
- split right, and below
- persist undo; save undo file in `<working-directory>/.cache/nvim/undo`
- disable wrap
- treat word with "-" as a single word
- when search, ignore case, case sensitive when uppercase in search
- enable termguicolors
- highlight matches search
- command-line completion: use wildmenu with fuzzy matching in a popup menu
- wildmode "longest:full,full" — first Tab completes longest prefix,
  further Tabs cycle through matches
- ignore case when completing file names
- wildignore build artifacts and dependency dirs
- folding use (treesitter) and set foldlevel to 99
- show matching brackets for 250 milliseconds
- set updatetime to 300 for faster completion
- set timeoutlen to 500
- set ttimeoutlen to 0
- floating window border: rounded

## AutoCMD

- enable cursorline only on the active buffer
- show tabline only when 2 or more buffers open
- don't autocomment next line
- autohighlight yank text for 500ms

## Keymaps

- set "jk" to exit from insert and command mode
- set "<Leader>rc" to reload the config: clears the Lua module cache for the
  `config.*` / `plugins.*` modules, then re-sources init.lua. (`:restart`
  is still the safer choice after plugin changes.)
- set default yank and paste to always yank to clipboard — covered by
  `clipboard = "unnamedplus"` in Options (y/p already read/write the system
  clipboard; no keymaps needed)

### Diagnostics (`keymaps.lua`)

- show the diagnostic in a floating window after every jump
  (`vim.diagnostic.config` jump.float — covers built-in [d/]d [D/]D and
  the custom severity jumps below)
- set "gl" to show the current line's diagnostics in a float
- set "<Leader>q" to push buffer diagnostics to the quickfix list and open it
- set "[e"/"]e" to jump to prev/next ERROR only, "[w"/"]w" for WARNING only
  (via vim.diagnostic.jump; goto_prev/goto_next are removed in 0.11+)

### Quality of life (`keymaps.lua`)

- set "<Esc>" in normal mode to clear the search highlight (`nohlsearch`)
- search jumps land centered: "n" "N" "*" "#" each followed by "zz"
- "<" / ">" in visual mode re-indent and stay in visual mode (reselect with
  gv), so pressing them repeatedly keeps re-applying
- "p" in visual mode pastes over the selection without the deleted selection
  overwriting the yank register (`"_dP`)
- "J" joins lines but keeps the cursor where it was, not at the join point
- set "U" to redo (single-key; <C-R> keeps working)
- set "<A-j>" / "<A-k>" to move the current line down/up in normal, insert and
  visual modes (visual: moves the block and re-indents it)
- set "<C-CR>" in insert mode to open a new line below without leaving insert,
  "<C-S-CR>" for above (kitty-protocol keycodes; herdr compatibility to be
  verified live, like Ctrl+Space was)
- set "<Leader>cd" to change the working directory to the current file's
  directory (`:cd %:p:h`)
- every [ / ] navigation jump lands centered (zz), except buffer switching:
  diagnostics via `vim.diagnostic.config` jump.on_jump (covers built-in
  [d/]d [D/]D and [e/]e [w/]w), quickfix via zz after cprevious/cnext,
  gitsigns hunks via zz after nav_hunk

## Utility

### helper

- function to check current operating system, return "windows", "linux", "mac"

## Plugins

### Themes (`ui.lua`)

- use Tokyonight - Storm

### which key (`ui.lua`)

- use helix presets
- show at bottom right
- allow hydra mode when press '[', ']' — implemented as [. and ]. triggers
  (show with loop=true): [b/]b buffers, [c/]c git hunks, [d/]d diagnostics,
  [q/]q quickfix; the popup stays open until Esc

### treesitter (`code.lua`)

- use romus204/tree-sitter-manager.nvim
- ensure these are installed:
  - c, cpp, diff, gitignore, html, http, java, javascript, jsdoc, json, lua, luadoc, luap, markdown, markdown_inline, printf, python, query, regex, rust, sql, toml, typescript, vim, vimdoc, xml, yaml


### mason (`lsp.lua`)

- purpose so user can find available LSP, DAP, Linter, Formatter

### Autocomplete (`completion.lua`)

- uses [blink.cmp](https://github.com/saghen/blink.cmp) version 1
- uses `default` preset
- merge LSP capabilites as shown [here](https://cmp.saghen.dev/installation.html#merging-lsp-capabilities)
- integrate `xzbdmw/colorful-menu.nvim`
- completion
  - range: full
  - auto-brackets: false
  - don't select by default, auto insert disabled
- menu
  - auto-show: true
  - nvim-cmp style menu
  - columns: {{"kind_icon"}, {"label", "source_name", gap = 1}}
- enable ghost-text
- source: [lsp, path, snippets, buffer]
- Ctrl+Space manually shows the completion menu (blink keymap `show`), bound
  as `<C-space>`, `<C-@>` and `<C-S-2>` — terminals encode Ctrl+Space
  differently (kitty protocol / NUL / key 2 with Ctrl+Shift), and an unbound
  spelling falls through to typing a literal "2"

### LSP (`lsp.lua`)

- LSPs path:
  - $HOME/.local/bin
  - ~/.nvm/versions/node/v24.22.3/bin
- enable all LSPs found in both path, leave copilot to blink
- notes:

| Binary on PATH | Name to use in lspconfig | path |
| --- | --- | --- |
| lua-language-sever | lua_ls | $HOME/.local/bin |
| basedpyright-langserver | basedpyright |  $HOME/.local/bin |
| ruff | ruff |  $HOME/.local/bin |
| marksman | marksman |  $HOME/.local/bin |
| taplo | taplo |  $HOME/.local/bin |
| yaml-language-server | yamlls | $HOME/.nvm/versions/node/v24.22.3/bin |
| bash-language-server | bashls |  $HOME/.nvm/versions/node/v24.22.3/bin |
| copilot-language-server | copilot |  $HOME/.nvm/versions/node/v24.22.3/bin |

### Git (`git.lua`)

- integrate `gitsigns`
- default setup with the recommended hunk keymaps: ]c/[c navigation,
  <Leader>h{s,S,u,R,p,b} and <Leader>td, `ih` hunk text object

### Fuzzy finder (`finder.lua`)

- integrate [dmtrKovalenko/fff](https://github.com/dmtrKovalenko/fff) (fff) —
  Rust-backed file finder: fuzzy find_files, live grep (plain/regex/fuzzy/
  definition-only), frecency ranking, git status, preview window
- install via the official vim.pack recipe: PackChanged autocmd runs
  `require("fff.download").download_or_build_binary()` on install/update to
  fetch the prebuilt Rust binary (cargo fallback); `:FFFHealth` to verify
- `vim.g.fff = { lazy_sync = true }`; leave layout defaults — border follows
  the global `winborder` (rounded)
- keymaps (leader-based, "find" group in which-key):
  - `<Leader>ff` find files
  - `<Leader>fg` live grep
  - `<Leader>fw` grep word under cursor / visual selection
- picker navigation reference (fff built-ins, no config needed):
  - `<C-u>` / `<C-d>` — scroll the preview up/down while staying in the prompt
  - `<Leader>p` — focus the preview window (then native `zh`/`zl` scroll
    left/right, `<C-u>`/`<C-d>`, `gg`/`G` work); `<Leader>l` back to the list
  - `<C-s>` / `<C-v>` / `<C-t>` — open selection in split / vsplit / tab
  - `<Tab>` toggle multi-select; `<C-q>` send selected to quickfix
  - `<S-Tab>` cycle grep modes (plain/regex/fuzzy/definition-only)
  - `<C-A-n>`/`<A-Down>` and `<C-A-p>`/`<A-Up>` — next/prev file group (grep)
- AutoCMD: hide the tabline while the picker is open (`FFFOpen`/`FFFClose`
  User events) so it doesn't flicker with the 2+-buffers rule
