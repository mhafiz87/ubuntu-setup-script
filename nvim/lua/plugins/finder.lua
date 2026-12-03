-------------------------------------------------------------------------------
-- finder: fff (file search)
-------------------------------------------------------------------------------
-- Rust-backed file search toolkit: fuzzy find_files, live grep
-- (plain/regex/fuzzy/definition-only), frecency ranking, git status and a
-- preview window. Docs: https://github.com/dmtrKovalenko/fff

vim.pack.add({
  { src = "https://github.com/dmtrKovalenko/fff" },
})

-- First install/update: the plugin core is a native Rust binary, so fetch
-- the prebuilt release (falls back to a cargo build). :FFFHealth verifies.
vim.api.nvim_create_autocmd("PackChanged", {
  desc = "Download the fff native binary after install/update",
  callback = function(ev)
    local name, kind = ev.data.spec.name, ev.data.kind
    if name == "fff" and (kind == "install" or kind == "update") then
      if not ev.data.active then vim.cmd.packadd("fff") end
      require("fff.download").download_or_build_binary()
    end
  end,
})

-- Lazy init: the file scan/index spins up on first picker use.
-- Layout defaults are kept; border = nil follows vim.o.winborder (rounded).
vim.g.fff = { lazy_sync = true }

require("which-key").add({ { "<leader>f", group = "find" } })

vim.keymap.set("n", "<Leader>ff", function()
  require("fff").find_files()
end, { desc = "Find files" })

vim.keymap.set("n", "<Leader>fg", function()
  require("fff").live_grep()
end, { desc = "Live grep" })

vim.keymap.set("n", "<Leader>fw", function()
  require("fff").live_grep_under_cursor()
end, { desc = "Grep word under cursor / selection" })

-- The conditional tabline (autocmds.lua) flickers behind the picker: hide it
-- while fff is open, and re-apply the 2+-listed-buffers rule on close.
vim.api.nvim_create_autocmd("User", {
  desc = "Hide tabline while the fff picker is open",
  pattern = { "FFFOpen", "FFFClose" },
  callback = function(ev)
    if ev.match == "FFFOpen" then
      vim.go.showtabline = 0
      return
    end

    local n = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
        n = n + 1
      end
    end
    vim.go.showtabline = n >= 2 and 2 or 1
  end,
})
