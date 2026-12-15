-- 从缓冲区开头扫描，跳过 Go 注释、字符串和字符字面量。
-- 不能只统计括号数量：注释和 JSON 示例中也可能包含花括号。
local function needs_closing_brace(buf, row, open_col)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local opening = open_col
  for index = 1, row do
    opening = opening + #lines[index] + 1
  end

  local text = table.concat(lines, "\n")
  local index, depth = 1, 0
  while index <= #text do
    local char = text:sub(index, index)
    local pair = text:sub(index, index + 1)
    if pair == "//" then
      index = text:find("\n", index + 2, true) or (#text + 1)
    elseif pair == "/*" then
      local ending = text:find("*/", index + 2, true)
      index = ending and (ending + 2) or (#text + 1)
    elseif char == '"' or char == "'" or char == "`" then
      local quote = char
      index = index + 1
      while index <= #text do
        char = text:sub(index, index)
        if char == "\\" and quote ~= "`" then
          index = index + 2
        elseif char == quote then
          index = index + 1
          break
        else
          index = index + 1
        end
      end
    else
      if index == opening then
        depth = 1
      elseif depth > 0 then
        if char == "{" then
          depth = depth + 1
        elseif char == "}" then
          depth = depth - 1
          if depth == 0 then
            return false
          end
        end
      end
      index = index + 1
    end
  end
  return depth > 0
end

local function close_struct(buf, win)
  if vim.api.nvim_get_current_buf() ~= buf or vim.api.nvim_get_current_win() ~= win then
    return
  end

  local cursor = vim.api.nvim_win_get_cursor(win)
  local row, col = cursor[1] - 1, cursor[2]
  local line = vim.api.nvim_get_current_line()
  -- 空捕获取得左括号在行内的字节位置（从 1 开始）。
  local open_col = line:sub(1, col):match("%f[%w]struct%s*(){%s*$")
  if not open_col or not needs_closing_brace(buf, row, open_col) then
    return
  end

  -- 与接受建议共用一次撤销；光标停在新增的右括号之前。
  vim.cmd("undojoin")
  vim.api.nvim_buf_set_text(buf, row, open_col, row, open_col, { "}" })
  vim.api.nvim_win_set_cursor(win, { row + 1, open_col })
end

return {
  {
    "zbirenbaum/copilot.lua",
    event = function()
      return { "InsertEnter" }
    end,
    opts = function()
      LazyVim.cmp.actions.ai_accept = function()
        local suggestion = require("copilot.suggestion")
        if not suggestion.is_visible() then
          return
        end

        local buf, win = vim.api.nvim_get_current_buf(), vim.api.nvim_get_current_win()
        local is_struct = false
        LazyVim.create_undo()
        suggestion.accept(function(item)
          is_struct = vim.bo[buf].filetype == "go" and item.text:match("%f[%w]struct%s*{%s*$") ~= nil
          return item
        end)
        if is_struct then
          -- Copilot 异步写入建议；在它安排的写入完成后再补括号。
          vim.schedule(function()
            close_struct(buf, win)
          end)
        end
        return true
      end
    end,
  },
}
