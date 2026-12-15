-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- 插入模式下，连续按 jk 返回普通模式
vim.keymap.set("i", "jk", "<Esc>", { desc = "返回普通模式" })

-- 普通模式快捷键
vim.keymap.set("n", "Q", "<cmd>q<cr>", { desc = "退出当前窗口" })

-- 空格 + hjkl 切换窗口焦点，覆盖 LazyVim 的空格 l 插件管理器入口。
vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "聚焦左侧窗口" })
vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "聚焦下方窗口" })
vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "聚焦上方窗口" })
vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "聚焦右侧窗口" })

-- 空格 w 操作分屏；文件树的局部 < / > 仍用于调整侧栏。
vim.keymap.del("n", "<C-Left>")
vim.keymap.del("n", "<C-Right>")
vim.keymap.set("n", "<leader>w<lt>", "<cmd>vertical resize -2<cr>", { desc = "缩窄当前窗口" })
vim.keymap.set("n", "<leader>w>", "<cmd>vertical resize +2<cr>", { desc = "加宽当前窗口" })

-- 只移动两个分屏之间的边界，避免 :resize 从底部命令行借用高度。
local function resize_split_height(delta)
  if vim.api.nvim_win_get_config(0).relative ~= "" then
    return
  end
  local current = vim.fn.winnr()
  if vim.fn.winnr("j") ~= current then
    vim.fn.win_move_statusline(current, delta)
  else
    local above = vim.fn.winnr("k")
    if above ~= current then
      vim.fn.win_move_statusline(above, -delta)
    end
  end
end

vim.keymap.set("n", "<leader>w-", function() resize_split_height(-1) end, { desc = "降低当前分屏" })
vim.keymap.set("n", "<leader>w=", function() resize_split_height(1) end, { desc = "增高当前分屏" })
vim.keymap.set("n", "<leader>wx", "<C-w>x", { desc = "交换分屏" })
vim.keymap.set("n", "<leader>we", "<C-w>=", { desc = "均分窗口" })

-- 普通模式和 Visual 模式下跳转到行首
vim.keymap.set({ "n", "x" }, ",", "^", { desc = "跳转到行首" })
-- 普通模式交换 . 和 $；Visual 模式仍用 . 扩展到行尾
vim.keymap.set({ "n", "x" }, ".", "$", { desc = "跳转到行尾" })
vim.keymap.set("n", "$", ".", { desc = "重复上一次修改" })
