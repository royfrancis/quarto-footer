--- Warnings for misspelled options and values that are not possible.
--- @module footer._modules.check

local U = require('./utils')

local M = {}

local ALIGN = { "left", "center", "right" }
local VALIGN = { "top", "center", "bottom", "stretch" }

local PAIR = { keys = { "light", "dark" } }
local HTML = { keys = { "file" } }
local COVER = { keys = { "src", "light", "dark" } }
local IMAGE = { keys = { "src", "light", "dark", "alt", "width", "height" } }
local BORDER = { keys = { "width", "color", "style" }, maps = { color = PAIR } }

local LINK = {
  keys = { "text", "href", "icon", "image", "badge", "html", "target" },
  maps = { image = IMAGE, html = HTML },
}
local BADGE = { keys = { "text", "href", "icon", "dot", "target" } }
local SOCIAL = {
  keys = { "icon", "image", "href", "label", "title", "html", "target" },
  maps = { image = IMAGE, html = HTML },
}

local COLUMN = {
  keys = { "width", "align", "valign", "image", "image-href", "brand", "brand-href", "title", "text", "html",
    "html-before", "html-after", "links", "links-layout", "badges", "socials", "socials-style" },
  values = {
    align = ALIGN,
    valign = VALIGN,
    ["links-layout"] = { "stacked", "inline" },
    ["socials-style"] = { "plain", "circle", "square" },
  },
  maps = { image = IMAGE, html = HTML, ["html-before"] = HTML, ["html-after"] = HTML },
  lists = { links = LINK, badges = BADGE, socials = SOCIAL },
}
local ROW = {
  keys = { "widths", "background", "color", "link-color", "border-top", "border-bottom", "padding", "gap",
    "align", "valign", "html-before", "html-after" },
  values = { align = ALIGN, valign = VALIGN },
  maps = { background = PAIR, color = PAIR, ["link-color"] = PAIR, ["border-top"] = BORDER,
    ["border-bottom"] = BORDER, ["html-before"] = HTML, ["html-after"] = HTML },
  numbered = "column",
  child = COLUMN,
}
local FOOTER = {
  keys = { "background", "color", "link-color", "border-top", "image", "image-overlay", "image-position",
    "image-fit", "breakpoint", "container", "max-width", "html-before", "html-after" },
  values = { breakpoint = { "sm", "md", "lg", "xl" }, container = { "fixed", "fluid" } },
  maps = { background = PAIR, color = PAIR, ["link-color"] = PAIR, ["border-top"] = BORDER, image = COVER,
    ["image-overlay"] = PAIR, ["html-before"] = HTML, ["html-after"] = HTML },
  numbered = "row",
  child = ROW,
}

--- @param list string[]
--- @param value string
--- @return boolean
local function has(list, value)
  for _, v in ipairs(list) do
    if v == value then return true end
  end
  return false
end

--- Check a map and everything inside it.
--- @param map table
--- @param spec table
--- @param where string location shown in the warning
--- @return nil
local function check(map, spec, where)
  local keys = {}
  for key in pairs(map) do table.insert(keys, tostring(key)) end
  table.sort(keys)

  for _, key in ipairs(keys) do
    local value = map[key]
    local kind = U.type(value)
    local path = where .. " > " .. key
    if spec.numbered and key:match("^" .. spec.numbered .. "%-%d+$") then
      if kind == "map" then
        check(value, spec.child, path)
      elseif U.str(value) then
        quarto.log.warning(string.format("footer: '%s' is ignored because it has no options", path))
      end
    elseif not has(spec.keys, key) then
      local options = table.concat(spec.keys, ", ")
      if spec.numbered then
        options = string.format("%s-1, %s-2, ..., %s", spec.numbered, spec.numbered, options)
      end
      quarto.log.warning(string.format("footer: unknown option '%s' in '%s'. Options: %s", key, where, options))
    else
      local values = spec.values and spec.values[key]
      local s = values and U.str(value)
      if s and not has(values, s) then
        quarto.log.warning(string.format("footer: '%s' can't be '%s'. Values: %s", path, s, table.concat(values, ", ")))
      end
      if spec.maps and spec.maps[key] and kind == "map" then
        check(value, spec.maps[key], path)
      end
      if spec.lists and spec.lists[key] then
        for i, item in ipairs(U.as_list(value)) do
          if U.type(item) == "map" then check(item, spec.lists[key], path .. " " .. i) end
        end
      end
    end
  end
end

--- Check a whole footer definition.
--- @param footer table
--- @return nil
function M.footer(footer)
  check(footer, FOOTER, "page > footer")
end

return M
