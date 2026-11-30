-------------------------------------------------------------------------------
-- plugins
-------------------------------------------------------------------------------
-- Plugin config modules, loaded in order: UI (sets the colorscheme) first,
-- then code, completion (blink.cmp must set up before servers attach),
-- treesitter and LSP.

require("plugins.ui")
require("plugins.code")
require("plugins.completion")
require("plugins.treesitter")
require("plugins.lsp")
