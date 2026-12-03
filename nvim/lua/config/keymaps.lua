-------------------------------------------------------------------------------
-- exiting insert / command-line mode
-------------------------------------------------------------------------------
vim.keymap.set({ "i", "c" }, "jk", "<Esc>")

-------------------------------------------------------------------------------
-- config management
-------------------------------------------------------------------------------
-- Reload the config: drop cached config/plugins modules, then re-source
-- init.lua (a plain :source would hit Lua's require() cache and skip them).
-- Prefer :restart after plugin changes — re-sourcing cannot undo plugin side
-- effects (autocmds, servers) already applied.
vim.keymap.set("n", "<Leader>rc", function()
  for name in pairs(package.loaded) do
    if name:match("^config%.") or name:match("^plugins%.") then
      package.loaded[name] = nil
    end
  end
  vim.cmd("source $MYVIMRC")
end, { desc = "Reload config" })

-------------------------------------------------------------------------------
-- diagnostics
-------------------------------------------------------------------------------
-- Show the diagnostic in a float after every jump. All four built-in
-- [d/]d [D/]D mappings just call vim.diagnostic.jump({ count = ... }), so
-- this config applies to them as well as the severity jumps below.
vim.diagnostic.config({ jump = { float = true } })

-- Current line's diagnostics in a float (community-standard binding)
vim.keymap.set("n", "gl", function()
  vim.diagnostic.open_float({ scope = "line" })
end, { desc = "Diagnostics float" })

-- Push buffer diagnostics to the quickfix list and open it; pairs with the
-- [q/]q hydra navigation.
vim.keymap.set("n", "<Leader>q", function()
  vim.diagnostic.setqflist({ open = true })
end, { desc = "Diagnostics to quickfix" })

-- Severity-filtered navigation (goto_prev/goto_next are removed in 0.11+)
local function diag_jump(severity, count)
  return function()
    vim.diagnostic.jump({ count = count, severity = vim.diagnostic.severity[severity] })
  end
end

vim.keymap.set("n", "[e", diag_jump("ERROR", -1), { desc = "Prev error" })
vim.keymap.set("n", "]e", diag_jump("ERROR", 1), { desc = "Next error" })
vim.keymap.set("n", "[w", diag_jump("WARN", -1), { desc = "Prev warning" })
vim.keymap.set("n", "]w", diag_jump("WARN", 1), { desc = "Next warning" })
