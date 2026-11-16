-- Git in nvim:
--   lazygit (snacks.lazygit) for staging, committing and history
--   mini.diff (mini.lua) colors the line numbers, `gh` applies a hunk, <leader>md shows old+new
--   gitsigns (below) for ]c / [c, <leader>hp hunk preview, <leader>td deleted lines, line blame
--   diffview for whole-change review

-- Lazygit (snacks.lazygit; the lazygit.nvim plugin is gone)
vim.keymap.set('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Open floating LazyGit', silent = true })
vim.keymap.set('n', '<leader>gf', function() Snacks.lazygit.log() end, { desc = 'LazyGit log (all commits)', silent = true })
vim.keymap.set('n', '<leader>gfc', function() Snacks.lazygit.log_file() end, { desc = 'LazyGit log for the current file', silent = true })

return {
  -- I use gitsigns just for the current line blame
  {
    -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    ft = { "gitcommit", "diff" },
    init = function()
      -- load gitsigns only when a git file is opened
      vim.api.nvim_create_autocmd({ "BufRead" }, {
        group = vim.api.nvim_create_augroup("GitSignsLazyLoad", { clear = true }),
        callback = function()
          local buf_path = vim.fn.expand "%:p:h"
          if buf_path:match("^%w+://") then return end
          vim.fn.system("git -C " .. '"' .. buf_path .. '"' .. " rev-parse")
          if vim.v.shell_error == 0 then
            vim.api.nvim_del_augroup_by_name "GitSignsLazyLoad"
            vim.schedule(function()
              require("lazy").load { plugins = { "gitsigns.nvim" } }
            end)
          end
        end,
      })
    end,
    opts = {
      signs = {
        add = { text = "│" },
        change = { text = "│" },
        delete = { text = "󰍵" },
        topdelete = { text = "‾" },
        changedelete = { text = "~" },
        untracked = { text = "│" },
      },
      current_line_blame = true,
      signcolumn = false,  -- Toggle with `:Gitsigns toggle_signs`
      numhl      = false, -- Toggle with `:Gitsigns toggle_numhl`
      linehl     = false, -- Toggle with `:Gitsigns toggle_linehl`
      word_diff  = false, -- Toggle with `:Gitsigns toggle_word_diff`
      on_attach = function(bufnr)
        vim.keymap.set('n', '<leader>hp', require('gitsigns').preview_hunk, { buffer = bufnr, desc = 'Preview git hunk' })
        vim.keymap.set('n', '<leader>td', require("gitsigns").toggle_deleted, { desc = 'Toggle deleted', silent = true })

        -- don't override the built-in and fugitive keymaps
        local gs = package.loaded.gitsigns
        vim.keymap.set({ 'n', 'v' }, ']c', function()
          if vim.wo.diff then
            return ']c'
          end
          vim.schedule(function()
            gs.next_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to next hunk' })
        vim.keymap.set({ 'n', 'v' }, '[c', function()
          if vim.wo.diff then
            return '[c'
          end
          vim.schedule(function()
            gs.prev_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to previous hunk' })
      end,
    },
    config = function(_, opts)
      require("gitsigns").setup(opts)
    end,
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
    keys = {
      { '<leader>gdd', '<CMD>DiffviewOpen<CR>', desc = 'Open DiffView working tree' },
      { '<leader>gdm', '<CMD>DiffviewOpen HEAD..origin/main<CR>', desc = 'Open DiffView compare main with HEAD' },
      { '<leader>gdhh', '<CMD>DiffviewFileHistory<CR>', desc = 'Open DiffView History for Repo' },
      -- the `--follow` flag follows any file name change
      { '<leader>gdhf', '<CMD>DiffviewFileHistory --follow %<CR>', desc = 'Open DiffView History for current file' },
      { '<leader>gdhl', "<ESC><CMD>'<,'>DiffviewFileHistory --follow<CR>", mode = 'v', desc = 'Open DiffView History for selection' },
      { '<leader>gdhl', '<CMD>.DiffviewFileHistory --follow<CR>', desc = 'Open DiffView History for current line' },
    },
    opts = {
      enhanced_diff_hl = false,
      file_panel = {
        listing_style = "list"
      }
    },
  },
}
