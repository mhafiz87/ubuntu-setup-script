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
