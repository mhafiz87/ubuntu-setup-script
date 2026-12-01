# Neovim Design

## Folder Structure

```
nvim/
├── init.lua              -- entrypoint: options, keymaps, then plugin modules
├── lua/
│   ├── config/
│   │   ├── options.lua   -- vim.opt / vim.g settings
│   │   └── keymaps.lua   -- plain (non-plugin) keymaps
│   └── plugins/          -- one file per topic, loaded in order
└── design.md
```

### Decisions

- **Package manager:** native `vim.pack` (Neovim 0.12+), no lazy.nvim.
- **`init.lua` stays a thin entrypoint:** it only requires `config.options`,
  `config.keymaps`, then the plugin modules, in that order. No settings
  inline.
- **`lua/config/`** holds all non-plugin settings:
  - `options.lua` — `vim.g.mapleader`, `vim.opt.*`
  - `keymaps.lua` — plain keymaps that don't belong to a plugin
- **`lua/plugins/`** is topic-based (not one-file-per-plugin). Planned
  topics: `ui.lua`, `code.lua`, `completion.lua`, `lsp.lua`. Topics are
  loaded in dependency order (UI first, completion before LSP attach).

All Lua files are intentionally empty for now — the config is built up
section by section as this document evolves.

## Options

- <Leader> is " "
- use space instead of tab
- use system clipboard
- default 4 space per tab

## Keymaps

- set "jk" to exit from insert and command mode


