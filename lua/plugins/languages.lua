return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Replace LazyVim's default list with Go/JS and supporting file formats.
      opts.ensure_installed = {
        "go",
        "gomod",
        "gowork",
        "gosum",
        "javascript",
        "jsdoc",
        "typescript",
        "tsx",
        "html",
        "json",
        "yaml",
        "bash",
        "lua",
        "luadoc",
        "luap",
        "vim",
        "vimdoc",
        "query",
        "regex",
        "diff",
        "markdown",
        "markdown_inline",
      }
    end,
  },
  {
    "windwp/nvim-ts-autotag",
    -- Replace LazyFile so unrelated files do not load the tag editor.
    event = function()
      return {}
    end,
    ft = {
      "astro",
      "blade",
      "dot",
      "elixir",
      "eruby",
      "glimmer",
      "handlebars",
      "hbs",
      "heex",
      "html",
      "htmlangular",
      "htmldjango",
      "javascript",
      "javascript.jsx",
      "javascript.glimmer",
      "javascriptreact",
      "liquid",
      "markdown",
      "ocaml.mlx",
      "php",
      "rescript",
      "rust",
      "svelte",
      "templ",
      "twig",
      "typescript",
      "typescript.tsx",
      "typescript.glimmer",
      "typescriptreact",
      "vento",
      "vue",
      "xml",
    },
  },
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      opts.formatters_by_ft.fish = nil
    end,
  },
  {
    "mfussenegger/nvim-lint",
    event = function()
      return { "VeryLazy" }
    end,
    init = function()
      LazyVim.on_very_lazy(function()
        -- Wait for the plugin's configuration before checking the initial file.
        vim.schedule(function()
          local buf = vim.api.nvim_get_current_buf()
          if
            vim.bo[buf].buftype == ""
            and vim.api.nvim_buf_get_name(buf) ~= ""
            and vim.fn.exists("#nvim-lint#BufReadPost") == 1
          then
            vim.api.nvim_exec_autocmds("BufReadPost", { group = "nvim-lint", buffer = buf })
          end
        end)
      end)
    end,
    opts = function(_, opts)
      opts.linters_by_ft.fish = nil
    end,
  },
  {
    "neovim/nvim-lspconfig",
    event = function()
      return { "VeryLazy" }
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      -- 统一使用 Treesitter 折叠，避免 gopls 的范围把右花括号留在外面。
      folds = { enabled = false },
      servers = {
        gopls = {
          settings = {
            gopls = {
              -- 完整 Staticcheck 的 nilness 分析在此项目中持续占用 CPU；保留 gopls 基础诊断。
              staticcheck = false,
              usePlaceholders = false,
              hints = {
                parameterNames = true,
                assignVariableTypes = false,
                compositeLiteralFields = false,
                compositeLiteralTypes = false,
                constantValues = false,
                functionTypeParameters = false,
                rangeVariableTypes = false,
              },
            },
          },
        },
      },
      diagnostics = {
        virtual_text = false,
        virtual_lines = false,
        float = {
          border = "rounded",
          source = "if_many",
        },
      },
    },
  },
}
