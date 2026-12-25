--- Locate and normalise the `footer` metadata into ordered rows and columns.
--- @module footer._modules.config

local U = require('./utils')
local check = require('./check')

local M = {}

--- Read the footer configuration from document metadata (`page: footer:`).
--- A top-level `footer:` key is not usable: Quarto reserves it as a string
--- option for revealjs, so a map there fails validation.
--- `page: footer: false` (or no key) disables the footer.
--- @param meta table
--- @return table|nil config { cfg = map, rows = { { cfg = map, columns = { map... } }... } }
function M.load(meta)
  local page = meta.page
  local f = U.type(page) == "map" and page.footer or nil
  if f == nil or f == false then return nil end
  if U.type(f) ~= "map" then
    local s = U.str(f)
    if s and s ~= "false" and s ~= "none" then
      quarto.log.warning("footer: 'page: footer:' must be a map with row-1, row-2, ... keys")
    end
    return nil
  end
  check.footer(f)

  local rows = {}
  for _, row in ipairs(U.numbered(f, "row")) do
    if U.type(row.value) == "map" then
      local columns = {}
      for _, col in ipairs(U.numbered(row.value, "column")) do
        if U.type(col.value) == "map" then
          table.insert(columns, col.value)
        end
      end
      if #columns > 0 then
        table.insert(rows, { cfg = row.value, columns = columns })
      end
    end
  end

  if #rows == 0 and f["html-before"] == nil and f["html-after"] == nil then return nil end
  return { cfg = f, rows = rows }
end

return M
