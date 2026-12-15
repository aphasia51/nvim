local M = {}

-- 将源代码追加为带语法高亮的文本块，查询位置始终使用原文的字节列。
local function append_line(chunks, lnum, trim)
  local line = vim.fn.getline(lnum)
  local start = trim and (line:find("%S") or (#line + 1)) or 1
  local display_col = 0
  local col = start - 1
  for char in line:sub(start):gmatch(".[\128-\191]*") do
    local captures = vim.treesitter.get_captures and vim.treesitter.get_captures(0, { lnum - 1, col })
      or vim.treesitter.get_captures_at_pos(0, lnum - 1, col)
    local hl, priority = "Folded", -1
    for _, capture in ipairs(captures) do
      local value = tonumber(capture.metadata and capture.metadata.priority) or 100
      if value >= priority then
        hl = "@" .. capture.capture .. "." .. vim.bo.filetype
        priority = value
      end
    end

    local display = char == "\t" and string.rep(" ", vim.bo.tabstop - display_col % vim.bo.tabstop) or char
    local previous = chunks[#chunks]
    if previous and previous[2] == hl then
      previous[1] = previous[1] .. display
    else
      chunks[#chunks + 1] = { display, hl }
    end
    display_col = display_col + vim.fn.strdisplaywidth(display)
    col = col + #char
  end
end

-- 花括号内只有一行非空内容时直接展示，多行时用省略号，始终补上结束括号。
function M.text()
  local first, last = vim.v.foldstart, vim.v.foldend
  local opening = vim.fn.getline(first)
  local closing = vim.fn.getline(last)
  local chunks = {}
  append_line(chunks, first, false)

  if opening:match("{%s*$") and closing:match("^%s*}") then
    local body = vim.fn.nextnonblank(first + 1)
    local following = body > 0 and vim.fn.nextnonblank(body + 1) or 0
    chunks[#chunks + 1] = { " ", "Folded" }
    if body > 0 and body < last then
      if following == 0 or following >= last then
        append_line(chunks, body, true)
      else
        chunks[#chunks + 1] = { "…", "Comment" }
      end
      chunks[#chunks + 1] = { " ", "Folded" }
    end
    append_line(chunks, last, true)
  else
    -- 导入列表、注释等其他折叠仍使用简洁摘要。
    chunks[#chunks + 1] = { " …", "Comment" }
  end
  return chunks
end

return M
