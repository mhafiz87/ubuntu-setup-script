-------------------------------------------------------------------------------
-- entrypoint
-------------------------------------------------------------------------------
-- Compile and cache Lua modules on disk before requiring anything, so the
-- config, plugin and utility modules all benefit (see :h lua-loader).
vim.loader.enable()

-- Thin entrypoint: settings first (options.lua sets mapleader, which must be
-- defined before any mappings), then plugin modules in dependency order (UI
-- first). See design.md.
require("config.options")
require("config.keymaps")
require("config.autocmds")
require("plugins.ui")
require("plugins.code")
require("plugins.completion")
require("plugins.lsp")
require("plugins.git")
require("plugins.finder")
