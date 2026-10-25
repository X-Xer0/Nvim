-- Small JSON state helper.
-- Used for remembered theme/font choices; never for editor options.

local M = {}

local path = vim.fs.joinpath(vim.fn.stdpath('state'), 'minimal.json')

function M.path()
  return path
end

function M.read()
  local ok, lines = pcall(vim.fn.readfile, path)
  if not ok or type(lines) ~= 'table' or #lines == 0 then
    return {}
  end
  local ok_decode, data = pcall(vim.json.decode, table.concat(lines, '\n'))
  if not ok_decode or type(data) ~= 'table' then
    return {}
  end
  return data
end

function M.write(data)
  vim.fn.mkdir(vim.fn.stdpath('state'), 'p')
  local ok, encoded = pcall(vim.json.encode, data)
  if not ok then
    return false
  end
  return pcall(vim.fn.writefile, { encoded }, path)
end

function M.get(key, default)
  local value = M.read()[key]
  if value == nil then
    return default
  end
  return value
end

function M.update(patch)
  local data = M.read()
  for key, value in pairs(patch) do
    data[key] = value
  end
  return M.write(data)
end

return M
