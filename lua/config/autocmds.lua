-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- 按文件类型重设列宽，避免新缓冲区继承上一个文件的窗口参考线。
local function set_text_width(buf)
  if vim.bo[buf].buftype ~= "" then
    return
  end
  local markdown = vim.bo[buf].filetype == "markdown"
  vim.bo[buf].textwidth = markdown and 80 or 0
  vim.opt_local.colorcolumn = markdown and "80" or "100"
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("FiletypeTextWidth", { clear = true }),
  callback = function(event)
    set_text_width(event.buf)
  end,
})
-- VeryLazy 加载此文件时，首个文件的 FileType 事件可能已经触发。
set_text_width(vim.api.nvim_get_current_buf())

-- Go 在结束输入、切换文件或窗口失焦时保存，复用保存时的导包和格式化。
vim.api.nvim_create_autocmd({ "InsertLeave", "BufLeave", "FocusLost" }, {
  group = vim.api.nvim_create_augroup("GoAutoSave", { clear = true }),
  -- 允许 update 触发 BufWritePre，运行现有的格式化流程。
  nested = true,
  callback = function(event)
    local buf = event.buf
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    local opts = vim.bo[buf]
    local name = vim.api.nvim_buf_get_name(buf)
    if
      opts.filetype ~= "go"
      or opts.buftype ~= ""
      or not opts.modified
      or not opts.modifiable
      or opts.readonly
      or name == ""
      or name:match("^%a[%w+.-]*://")
    then
      return
    end

    local ok, err = pcall(vim.api.nvim_buf_call, buf, function()
      vim.cmd("silent update")
    end)
    if not ok then
      vim.notify("Go 自动保存失败：" .. tostring(err), vim.log.levels.ERROR)
    end
  end,
})

vim.api.nvim_create_autocmd("CursorHold", {
  group = vim.api.nvim_create_augroup("DiagnosticFloat", { clear = true }),
  callback = function()
    local line = vim.api.nvim_win_get_cursor(0)[1] - 1
    if #vim.diagnostic.get(0, { lnum = line }) == 0 then
      return
    end
    vim.diagnostic.open_float({
      scope = "line",
      focusable = false,
      close_events = {
        "CursorMoved",
        "CursorMovedI",
        "InsertEnter",
        "BufLeave",
      },
    })
  end,
})
