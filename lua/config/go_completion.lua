-- gopls 的方法补全没有接收者。按选择器查询类型，再读取该类型的方法声明。
local M = {}
local active

local function refresh(entry)
  if entry ~= active then
    return
  end
  local menu = require("blink.cmp.completion.windows.menu")
  if menu.context and menu.context.id == entry.id and menu.win:is_open() then
    menu.open_with_items(menu.context, menu.items)
  end
end

local function load_methods(client, buf, location, entry)
  client:request("workspace/executeCommand", {
    command = "gopls.package_symbols",
    arguments = { { URI = location.uri } },
  }, function(_, package)
    if active ~= entry or not package then
      return
    end
    for _, symbol in ipairs(package.Symbols or {}) do
      if
        package.Files[(symbol.file or 0) + 1] == location.uri
        and vim.deep_equal(symbol.selectionRange.start, location.range.start)
      then
        local files = {}
        for _, method in ipairs(symbol.children or {}) do
          if
            method.kind == vim.lsp.protocol.SymbolKind.Method and symbol.kind == vim.lsp.protocol.SymbolKind.Interface
          then
            entry.methods[method.name] = symbol.name
          elseif method.kind == vim.lsp.protocol.SymbolKind.Method then
            local uri = package.Files[(method.file or 0) + 1]
            files[uri] = files[uri] or {}
            files[uri][method.name] = method.selectionRange.start
          end
        end
        if next(entry.methods) then
          refresh(entry)
        end
        for uri, methods in pairs(files) do
          client:request("textDocument/documentSymbol", { textDocument = { uri = uri } }, function(_, symbols)
            if active ~= entry then
              return
            end
            for _, declaration in ipairs(symbols or {}) do
              local receiver, name = declaration.name:match("^%((.+)%)%.(.+)$")
              if name and vim.deep_equal(methods[name], declaration.selectionRange.start) then
                entry.methods[name] = receiver
              end
            end
            refresh(entry)
          end, buf)
        end
        return
      end
    end
  end, buf)
end

function M.transform(ctx, items)
  local item
  for _, candidate in ipairs(items) do
    if candidate.client_name == "gopls" and candidate.kind == vim.lsp.protocol.CompletionItemKind.Method then
      item = candidate
      break
    end
  end
  if not item then
    return items
  end

  local before = ctx.line:sub(1, ctx.cursor[2])
  local start, operand = before:match("()([%w_\128-\255]+)%s*%.%s*[%w_\128-\255]*$")
  local client = vim.lsp.get_client_by_id(item.client_id)
  if not start or not client then
    return items
  end
  if
    not active
    or active.id ~= ctx.id
    or active.buf ~= ctx.bufnr
    or active.client ~= client.id
    or active.row ~= ctx.cursor[1]
    or active.prefix ~= before:sub(1, start + #operand - 1)
  then
    active = {
      id = ctx.id,
      buf = ctx.bufnr,
      client = client.id,
      row = ctx.cursor[1],
      prefix = before:sub(1, start + #operand - 1),
      methods = {},
    }
    local entry = active
    client:request("textDocument/typeDefinition", {
      textDocument = { uri = vim.uri_from_bufnr(ctx.bufnr) },
      position = { line = ctx.cursor[1] - 1, character = vim.str_utfindex(before, client.offset_encoding, start - 1) },
    }, function(_, locations)
      if active == entry and locations and locations[1] then
        load_methods(client, ctx.bufnr, locations[1], entry)
      end
    end, ctx.bufnr)
  end
  for _, candidate in ipairs(items) do
    if candidate.client_id == client.id and candidate.kind == vim.lsp.protocol.CompletionItemKind.Method then
      candidate.go_receivers = active.methods
    end
  end
  return items
end

return M
