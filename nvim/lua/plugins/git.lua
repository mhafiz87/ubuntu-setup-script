-------------------------------------------------------------------------------
-- git
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- gitsigns: git changes in the signcolumn, blame, hunk staging
-------------------------------------------------------------------------------
-- Default setup plus the documented recommended hunk keymaps (buffer-local,
-- set in on_attach). <Leader>h = git hunks group.
vim.pack.add({
  { src = "https://github.com/lewis6991/gitsigns.nvim" },
})

require("which-key").add({ { "<leader>h", group = "git hunks" } })

require("gitsigns").setup({
  on_attach = function(bufnr)
    local gs = require("gitsigns")

    local function map(mode, lhs, rhs, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, lhs, rhs, opts)
    end

    -- navigation (skip when inside a real diff window, where ]c/[c are
    -- built-in); zz so the hunk lands centered, like the other [ ] jumps
    map("n", "]c", function()
      if vim.wo.diff then return "]c" end
      vim.schedule(function()
        gs.nav_hunk("next")
        vim.cmd("normal! zz")
      end)
      return "<Ignore>"
    end, { desc = "Next git hunk" })

    map("n", "[c", function()
      if vim.wo.diff then return "[c" end
      vim.schedule(function()
        gs.nav_hunk("prev")
        vim.cmd("normal! zz")
      end)
      return "<Ignore>"
    end, { desc = "Prev git hunk" })

    -- actions
    map({ "n", "v" }, "<leader>hs", ":Gitsigns stage_hunk<cr>", { desc = "Stage hunk" })
    map({ "n", "v" }, "<leader>hr", ":Gitsigns reset_hunk<cr>", { desc = "Reset hunk" })
    map("n", "<leader>hS", gs.stage_buffer, { desc = "Stage buffer" })
    map("n", "<leader>hu", gs.undo_stage_hunk, { desc = "Undo stage hunk" })
    map("n", "<leader>hR", gs.reset_buffer, { desc = "Reset buffer" })
    map("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
    map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, { desc = "Blame line" })
    map("n", "<leader>td", gs.toggle_deleted, { desc = "Show/delete deleted lines" })

    -- text object: select around/inside a hunk
    map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<cr>", { desc = "Select hunk" })
  end,
})
