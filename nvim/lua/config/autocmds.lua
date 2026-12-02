-------------------------------------------------------------------------------
-- autocmds
-------------------------------------------------------------------------------
-- All autocmds this config defines live here, in a single group that is
-- cleared on every (re)source so <Leader>rc cannot duplicate them.
local config_group = vim.api.nvim_create_augroup("UserConfig", { clear = true })

-- Enable cursorline only on the active buffer: 'cursorline' is window-local,
-- so keep the global value on and explicitly turn it off in every window that
-- is not focused (re-checked on focus/window changes).
vim.opt.cursorline = true
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter", "VimEnter" }, {
  desc = "Show cursorline only in the current window",
  group = config_group,
  callback = function()
    local cur = vim.api.nvim_get_current_win()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      vim.wo[win].cursorline = (win == cur)
    end
  end,
})

-- Autohighlight yank text: flash the yanked region for 500ms. TextYankPost
-- fires for yanks and for deletes/changes that move text into a register.
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text for 500ms",
  group = config_group,
  callback = function()
    vim.hl.on_yank({ timeout = 500 })
  end,
})

-- Don't autocomment next line: drop the formatoptions flags that filetypes
-- set for auto-commenting (o/O or <CR> inside a comment).
vim.api.nvim_create_autocmd("FileType", {
  desc = "Disable auto-commenting of new lines",
  group = config_group,
  pattern = "*",
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
})
