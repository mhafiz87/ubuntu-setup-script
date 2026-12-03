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
-- on_jump recentres the view for the same set of jumps.
vim.diagnostic.config({
  jump = {
    float = true,
    on_jump = function()
      vim.cmd("normal! zz")
    end,
  },
})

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

-------------------------------------------------------------------------------
-- quality of life
-------------------------------------------------------------------------------
-- Search highlight (hlsearch is on globally) clears without a command.
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Search jumps land centered on screen.
for _, key in ipairs({ "n", "N", "*", "#" }) do
  vim.keymap.set("n", key, key .. "zz", { desc = "Search jump (centered)" })
end

-- Re-indent and stay selected, so pressing < or > again keeps re-applying.
vim.keymap.set("v", "<", "<gv", { desc = "Indent left, stay selected" })
vim.keymap.set("v", ">", ">gv", { desc = "Indent right, stay selected" })

-- Paste over a selection without the deleted text overwriting the yank.
vim.keymap.set("v", "p", '"_dP', { desc = "Paste over selection, keep yank" })

-- Join lines, but keep the cursor where it was instead of at the join point.
vim.keymap.set("n", "J", "mzJ`z", { desc = "Join lines, keep cursor" })

-- Single-key redo (<C-R> keeps working too).
vim.keymap.set("n", "U", "<C-R>", { desc = "Redo" })

-- Move lines up/down with Alt (LazyVim's canonical set: count-aware,
-- re-indents, works from normal/insert/visual).
vim.keymap.set("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
vim.keymap.set("i", "<A-j>", "<Esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
vim.keymap.set("i", "<A-k>", "<Esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move block down" })
vim.keymap.set("v", "<A-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move block up" })

-- Open a new line without leaving insert. Needs kitty-protocol keycodes
-- (same caveat as Ctrl+Space: verify in herdr, and note <S-Tab> works
-- there, so extended keys should arrive fine).
vim.keymap.set("i", "<C-CR>", "<C-o>o", { desc = "New line below, stay in insert" })
vim.keymap.set("i", "<C-S-CR>", "<C-o>O", { desc = "New line above, stay in insert" })

-- Adopt the current file's directory as the editor's cwd.
vim.keymap.set("n", "<Leader>cd", function()
  local dir = vim.fn.expand("%:p:h")
  if dir ~= "" and vim.fn.isdirectory(dir) == 1 then
    vim.cmd.cd(dir)
  else
    vim.notify("No file directory to cd into", vim.log.levels.WARN)
  end
end, { desc = "Change cwd to file dir" })
