return {
  {
    "folke/which-key.nvim",
    opts = {
      delay = function(ctx)
        return ctx.plugin and 0 or 400
      end,
    },
  },
  {
    "saghen/blink.cmp",
    opts = {
      sources = { providers = { lsp = { transform_items = require("config.go_completion").transform } } },
      completion = {
        documentation = { auto_show = false },
        menu = {
          draw = require("config.go_completion_menu"),
        },
      },
    },
  },
  {
    "ibhagwan/fzf-lua",
    keys = {
      {
        "<D-M-S-j>",
        "<Down>",
        ft = "fzf",
        mode = "t",
        nowait = true,
        desc = "Next Search Result",
      },
      {
        "<D-M-S-k>",
        "<Up>",
        ft = "fzf",
        mode = "t",
        nowait = true,
        desc = "Previous Search Result",
      },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      attach_to_untracked = true,
      signs = {
        untracked = { text = "┆" },
      },
    },
    event = function()
      return { "VeryLazy" }
    end,
  },
  {
    "folke/todo-comments.nvim",
    event = function()
      return { "VeryLazy" }
    end,
  },
}
