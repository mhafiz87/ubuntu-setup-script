-------------------------------------------------------------------------------
-- code
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- treesitter: parser and query manager
-------------------------------------------------------------------------------
-- tree-sitter-manager.nvim installs parsers from their upstream repos and
-- ships highlighting queries (forked from the archived nvim-treesitter).
-- Needs the tree-sitter CLI on $PATH (present here) plus a C compiler.
-- ensure_installed fetches missing parsers at startup and skips existing
-- ones, so the wait only happens once per new language.
vim.pack.add({
  { src = "https://github.com/romus204/tree-sitter-manager.nvim" },
})

require("tree-sitter-manager").setup({
  ensure_installed = {
    "c", "cpp", "diff", "gitignore", "html", "http", "java", "javascript",
    "jsdoc", "json", "lua", "luadoc", "luap", "markdown", "markdown_inline",
    "printf", "python", "query", "regex", "rust", "sql", "toml", "typescript",
    "vim", "vimdoc", "xml", "yaml",
  },
})
