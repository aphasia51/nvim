-- blink 从 labelDetails 提供拆分字段，旧版 gopls 只返回 item.detail。
local function go_columns(ctx)
  local detail = type(ctx.item.detail) == "string" and ctx.item.detail or ""
  local source = detail:match('%(from "([^"]+)"%)$') or ctx.label_description
  detail = vim.trim(detail:gsub('%s*%(from "[^"]+"%)$', ""))
  local signature = vim.trim(ctx.label_detail)
  if signature == "" or (ctx.kind == "Method" and detail:match("^func%s*%b()%s*[%w_]+%s*%(")) then
    signature = detail
  end

  if ctx.kind ~= "Function" and ctx.kind ~= "Method" then
    return "", "", detail ~= "" and detail or (signature ~= "" and signature or source), false
  end

  signature = vim.trim((signature:gsub("^func%s*", "")))
  -- 只有参数组后还有方法名和另一组参数时，第一组才是接收者。
  local receiver, method, rest = signature:match("^(%b())%s*([%w_]+)%s*(%b().*)$")
  if ctx.kind == "Method" and method == ctx.label then
    receiver = vim.trim(receiver:sub(2, -2)):gsub("^[%w_]+%s+", "")
    signature = rest
  else
    receiver = ctx.item.go_receivers and ctx.item.go_receivers[ctx.label]
  end

  local generics = signature:match("^(%b[])") or ""
  local params, results = vim.trim(signature:sub(#generics + 1)):match("^(%b())%s*(.*)$")
  if not params then
    return ctx.label_detail, receiver or "", detail ~= "" and detail or source, false
  end
  return generics .. params, receiver or "", results ~= "" and results or receiver or source, results ~= ""
end

local width = vim.api.nvim_strwidth
local max_menu_width = 80

local function content_width()
  -- 给图标、列间距、内边距和边框预留空间。
  return math.max(3, math.min(max_menu_width, vim.api.nvim_win_get_width(0)) - 8)
end

local function trailing_ellipsis(text, limit)
  if width(text) <= limit then
    return text
  end
  local chars = vim.fn.split(text, [[\zs]])
  local remaining = limit - 3
  for i, char in ipairs(chars) do
    remaining = remaining - width(char)
    if remaining < 0 then
      return table.concat(chars, "", 1, i - 1) .. "..."
    end
  end
  return text
end

-- blink 先绘制图标列。在这一步测量整批候选，所有类型共用同一个右边界。
local menu_width = 0
local full_rows = {}
local selection_ns = vim.api.nvim_create_namespace("go_completion_selected")
local preview

local function close_preview()
  if preview and vim.api.nvim_win_is_valid(preview) then
    vim.api.nvim_win_close(preview, true)
  end
  preview = nil
end

-- 浮层锚定候选项所在的缓冲区行，列表滚动时也跟着该行移动。
local function update_selection(event)
  local menu = require("blink.cmp.completion.windows.menu")
  local win = menu.win:get_win()
  local idx = menu.selected_item_idx
  local item = idx and menu.items[idx]
  local chunks = item and full_rows[item]
  if not win or not chunks or event.match == "BlinkCmpMenuClose" then
    close_preview()
    return
  end

  local parts = {}
  for i, chunk in ipairs(chunks) do
    parts[i] = chunk[1]
  end
  local text = table.concat(parts)
  local columns = math.min(vim.o.columns, math.max(width(text) + 1, vim.api.nvim_win_get_width(win)))
  vim.api.nvim__redraw({ win = win, valid = true, flush = true })
  local pos = vim.fn.screenpos(win, idx, 1)
  if pos.row == 0 then
    close_preview()
    return
  end
  local config = {
    relative = "editor",
    row = pos.row - 1,
    col = math.min(pos.col - 1, vim.o.columns - columns),
    width = columns,
    height = 1,
    border = "none",
    style = "minimal",
    focusable = false,
    mouse = false,
    zindex = vim.api.nvim_win_get_config(win).zindex + 1,
  }
  local buf
  if preview and vim.api.nvim_win_is_valid(preview) then
    buf = vim.api.nvim_win_get_buf(preview)
    vim.api.nvim_win_set_config(preview, config)
  else
    buf = vim.api.nvim_create_buf(false, true)
    vim.bo[buf].bufhidden = "wipe"
    config.noautocmd = true
    preview = vim.api.nvim_open_win(buf, false, config)
    vim.wo[preview].winhighlight = "Normal:BlinkCmpMenuSelection,NormalNC:BlinkCmpMenuSelection"
  end
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, { text })
  vim.api.nvim_buf_clear_namespace(buf, selection_ns, 0, -1)
  local col = 0
  for _, chunk in ipairs(chunks) do
    local finish = col + #chunk[1]
    if finish > col then
      vim.api.nvim_buf_set_extmark(buf, selection_ns, 0, col, { end_col = finish, hl_group = chunk[2] })
    end
    col = finish
  end
  vim.wo[preview].wrap = width(text) > columns
  if vim.wo[preview].wrap then
    local height = vim.api.nvim_win_text_height(preview, {}).all
    vim.api.nvim_win_set_height(preview, math.min(height, vim.o.lines - vim.o.cmdheight))
  end
end

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("GoCompletionSelection", { clear = true }),
  pattern = { "BlinkCmpListSelect", "BlinkCmpMenuPositionUpdate", "BlinkCmpMenuClose" },
  callback = update_selection,
})

local function measure(ctx)
  local params, receiver, right, has_result
  if ctx.item.client_name == "gopls" then
    params, receiver, right, has_result = go_columns(ctx)
  else
    params, receiver, right = ctx.label_detail, "", ctx.label_description
  end
  local arrow = receiver ~= "" and " → " or ""
  local gap = right ~= "" and 1 or 0
  local name = ctx.label
  local available = content_width()
  local excess = width(name .. params .. arrow .. receiver .. right) + gap - available
  if excess > 0 then
    full_rows[ctx.item] = {
      { " " .. ctx.kind_icon .. ctx.icon_gap .. " ", ctx.kind_hl },
      { name, "BlinkCmpLabel" },
      { params, "BlinkCmpLabelDetail" },
      { arrow .. receiver .. (gap == 1 and " " or "") .. right, "BlinkCmpLabelDescription" },
    }
  end
  local function shorten(text)
    if excess <= 0 or text == "" then
      return text
    end
    local length = width(text)
    local clipped = trailing_ellipsis(text, math.max(3, length - excess))
    excess = excess - (length - width(clipped))
    return clipped
  end

  receiver = shorten(receiver)
  if excess > 0 and arrow ~= "" then
    -- 先让出整个接收者后缀，再考虑截断参数。
    excess = excess - width(arrow .. receiver)
    arrow, receiver = "", ""
  end
  if not has_result then
    right = shorten(right)
  end
  params = shorten(params)
  if has_result then
    right = shorten(right)
  end
  name = shorten(name)

  local left = name .. params .. arrow .. receiver
  local length = width(left .. right)
  menu_width = math.max(menu_width, length + gap)
  ctx.go_row = { left = left, right = right, length = length, name_end = #name, params_end = #name + #params }
  return ctx.kind_icon .. ctx.icon_gap
end

return {
  columns = function(context)
    menu_width = 0
    full_rows = {}
    if vim.bo[context.bufnr].filetype == "go" then
      return { { "go_icon" }, { "label", "go_right", gap = 0, overlap_components = true } }
    end
    return { { "kind_icon" }, { "label" }, { "label_description" } }
  end,
  components = {
    go_icon = {
      text = measure,
      highlight = function(ctx)
        return { { group = ctx.kind_hl, priority = 20000 } }
      end,
    },
    go_right = {
      text = function(ctx)
        local row = ctx.go_row
        return row.right ~= "" and string.rep(" ", menu_width - row.length) .. row.right or ""
      end,
      highlight = "BlinkCmpLabelDescription",
    },
    label_description = {
      width = {
        max = function()
          return math.min(30, math.max(1, math.floor((content_width() - 1) / 3)))
        end,
      },
    },
    label = {
      width = {
        fill = true,
        max = function(context)
          if vim.bo[context.bufnr].filetype ~= "go" then
            return math.max(1, math.floor((content_width() - 1) * 2 / 3))
          end
        end,
      },
      text = function(ctx)
        local row = ctx.go_row
        if not row then
          return ctx.label .. ctx.label_detail
        end
        return row.left
      end,
      highlight = function(ctx, text)
        local row = ctx.go_row
        local name_end = row and row.name_end or #ctx.label
        local params_end = row and row.params_end or name_end + #ctx.label_detail
        return {
          { 0, name_end, group = "BlinkCmpLabel" },
          { name_end, params_end, group = "BlinkCmpLabelDetail" },
          { params_end, #text, group = "BlinkCmpLabelDescription" },
        }
      end,
    },
  },
}
