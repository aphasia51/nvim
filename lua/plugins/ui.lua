local function resize_explorer(delta)
  return function(picker)
    -- 列表是侧栏内的浮窗，需要调整布局根窗口才能同步改变整个侧栏宽度。
    local win = picker.layout.root.win
    local width = vim.api.nvim_win_get_width(win)
    vim.api.nvim_win_set_width(win, math.max(20, math.min(vim.o.columns - 20, width + delta)))
    picker.layout:update()
  end
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            actions = {
              resize_narrow = { action = resize_explorer(-2), desc = "缩窄文件树" },
              resize_wide = { action = resize_explorer(2), desc = "加宽文件树" },
            },
            win = {
              list = {
                keys = {
                  ["<"] = "resize_narrow",
                  [">"] = "resize_wide",
                },
              },
            },
          },
        },
      },
    },
  },
  {
    "olimorris/onedarkpro.nvim",
    opts = {
      colors = {
        onedark = {
          -- 使用主题原本的绿、黄、红，取消 Git 标记默认的亮度压暗。
          git_add = "#98c379",
          git_change = "#e5c07b",
          git_delete = "#e06c75",
        },
      },
      highlights = {
        LazyBorder = { fg = "${green}", bg = "${bg}" },
        -- 覆盖 blink.cmp 的辅助信息高亮组
        -- 这些组默认链接到 PmenuExtra，我们直接定义它们以确保优先级
        BlinkCmpLabelDescription = { fg = "#808080" }, -- 用于右侧返回类型/来源（你当前 go_right 组件所用）
        BlinkCmpLabelDetail = { fg = "#808080" }, -- 可能用于参数详情等
        BlinkCmpSource = { fg = "#808080" }, -- 专用于“来源”信息的高亮组
      },
      options = {
        cursorline = true,
        transparency = false,
        lualine_transparency = false,
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "onedark",
    },
  },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      -- 统一各分区背景，模式名称使用对应彩色文字，其余前景色保持原样。
      -- 使用 lualine 原来的主题加载器，优先选择 onedarkpro 提供的配色。
      local theme = vim.deepcopy(require("lualine.utils.loader").load_theme("auto"))
      local background = theme.normal.c.bg
      for mode, sections in pairs(theme) do
        for section, colors in pairs(sections) do
          -- 模式原为深色文字配彩色底；统一深色背景后，将原底色用于模式文字。
          if section == "a" then
            colors.fg = mode == "inactive" and theme.normal.c.fg or colors.bg
          end
          colors.bg = background
        end
      end
      opts.options.theme = theme
      local mode_names = {
        NORMAL = "N",
        INSERT = "I",
        VISUAL = "V",
        ["V-LINE"] = "VL",
        ["V-BLOCK"] = "VB",
        REPLACE = "R",
        COMMAND = "C",
        TERMINAL = "T",
        SELECT = "S",
      }
      opts.sections.lualine_a = {
        {
          "mode",
          fmt = function(mode)
            return mode_names[mode] or mode
          end,
        },
      }
      opts.sections.lualine_b = {
        {
          "branch",
          icon = { "", color = { fg = "#c678dd" } },
          color = { fg = theme.normal.c.fg }, -- 与文件名使用相同的前景色，不随模式变化。
          padding = { left = 1, right = 1 },
        },
      }
      opts.options.section_separators = ""
      opts.options.component_separators = ""
      opts.sections.lualine_z = {}

      for _, component in ipairs(opts.sections.lualine_y) do
        if type(component) == "table" and (component[1] == "progress" or component[1] == "location") then
          component.color = { fg = component[1] == "progress" and "#61afef" or "#e5c07b" }
        end
      end

      for index, component in ipairs(opts.sections.lualine_c) do
        if type(component) == "table" and component[1] == "filetype" then
          component.padding = { left = 1, right = 0 }
          -- 图标自带一个尾随空格，去掉文件路径额外的左侧间距。
          local path = opts.sections.lualine_c[index + 1]
          if type(path) == "table" then
            path.padding = { left = 0, right = 1 }
          end
        end
      end

      local updates = require("lazy.status").updates
      for index = #opts.sections.lualine_x, 1, -1 do
        local component = opts.sections.lualine_x[index]
        if type(component) == "table" then
          if component[1] == updates then
            table.remove(opts.sections.lualine_x, index)
          end
        end
      end

      -- LazyVim 把 Copilot 放在第 2 项；其右侧留一个空格显示文件状态。
      opts.sections.lualine_x[2].padding = { left = 1, right = 1 }
      table.insert(opts.sections.lualine_x, 3, {
        function()
          local status = {}
          if vim.bo.modified then
            status[#status + 1] = "●"
          end
          if vim.bo.readonly then
            status[#status + 1] = "󰌾"
          end
          return table.concat(status, " ")
        end,
        padding = { left = 0, right = 1 },
      })
    end,
  },
}
