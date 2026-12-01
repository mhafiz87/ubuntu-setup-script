-------------------------------------------------------------------------------
-- entrypoint
-------------------------------------------------------------------------------
-- Thin entrypoint: settings first (options.lua sets mapleader, which must be
-- defined before any mappings), then plugin modules. See design.md.
require("config.options")
require("config.keymaps")
