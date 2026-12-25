--- Grid track computation for footer rows.
--- @module footer._modules.layout

local U = require('./utils')

local M = {}

--- Convert a width entry to a grid track. Unitless numbers are `fr` weights.
--- @param v any
--- @return string|nil
local function track(v)
  local s = U.css(v)
  if not s then return nil end
  if s:match("^%d+%.?%d*$") then
    return string.format("minmax(0,%sfr)", s)
  end
  if s == "auto" then return "auto" end
  return string.format("minmax(0,%s)", s)
end

--- Compute the grid templates for a row.
--- Equal split by default; `widths` on the row and `width` on a column override.
--- @param row table row config map
--- @param columns table[] column config maps
--- @return string wide `grid-template-columns` for wide screens
--- @return string medium `grid-template-columns` for medium screens
function M.templates(row, columns)
  local widths = U.as_list(row.widths)
  if row.widths ~= nil and U.type(row.widths) ~= "list" then
    -- a single scalar like `widths: "4 2 2 2"`
    local s = U.str(row.widths) or ""
    widths = {}
    for w in s:gmatch("%S+") do table.insert(widths, w) end
  end

  if row.widths ~= nil and #widths < #columns then
    quarto.log.warning(string.format(
      "footer: 'widths' has %d entries for %d columns; the rest are 1fr. "
        .. "If this list is in _quarto.yml, Quarto drops duplicate list items: use the string form widths: \"4 2 2 2\".",
      #widths, #columns))
  end

  local tracks = {}
  for i, col in ipairs(columns) do
    tracks[i] = track(col.width) or track(widths[i]) or "minmax(0,1fr)"
  end

  local n = math.min(#columns, 2)
  return table.concat(tracks, " "), string.format("repeat(%d,minmax(0,1fr))", n)
end

return M
