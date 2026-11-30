-------------------------------------------------------------------------------
-- plugins
-------------------------------------------------------------------------------
-- Plugin config modules, loaded in order: UI (sets the colorscheme) first,
-- then code, treesitter and LSP.

require("plugins.ui")
require("plugins.code")
require("plugins.treesitter")
require("plugins.lsp")
