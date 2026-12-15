-- Go 使用 Tab 缩进，显示宽度和每级缩进均为 4 列。
vim.bo.expandtab = false
vim.bo.tabstop = 4
vim.bo.shiftwidth = 4
vim.bo.softtabstop = 0

vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. " | setlocal expandtab< tabstop< shiftwidth< softtabstop<"
