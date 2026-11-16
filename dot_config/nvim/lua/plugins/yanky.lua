-- Yank history (replaces neoclip, which needed Telescope + sqlite and was set up
-- without its options). History is kept in shada, so it survives restarts.
return {
  {
    "gbprod/yanky.nvim",
    event = "VeryLazy",
    opts = {
      ring = { history_length = 200, storage = "shada" },
      highlight = { on_put = false, on_yank = false },
    },
    keys = {
      { "<leader>yh", function() Snacks.picker.yanky() end, mode = { "n", "x" }, desc = "Open [Y]ank [H]istory" },
    },
  },
}
