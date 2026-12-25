--- Helpers for metadata access, sanitising and HTML output.
--- @module footer._modules.utils

local M = {}

--- Trim whitespace.
--- @param s string
--- @return string
local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

--- Classify a metadata value as 'map', 'list', 'text', 'bool' or 'nil'.
--- @param v any
--- @return string
function M.type(v)
  if v == nil then return "nil" end
  local t = pandoc.utils.type(v)
  if t == "table" then return "map" end
  if t == "List" then return "list" end
  if t == "boolean" then return "bool" end
  if t == "Inlines" or t == "Blocks" or t == "string" or t == "number" or t == "Inline" or t == "Block" then
    return "text"
  end
  return t
end

--- Convert a metadata value to a trimmed plain string (nil if empty).
--- @param v any
--- @return string|nil
function M.str(v)
  if v == nil then return nil end
  if type(v) == "boolean" then return tostring(v) end
  local s = trim(pandoc.utils.stringify(v))
  if s == "" then return nil end
  return s
end

--- Convert a link, path or CSS value to a string. Quarto reads metadata as
--- markdown and turns `--`, `...` and straight quotes into typographic
--- characters, so they are changed back. Targets of markdown links are
--- strings that were not changed, and stay as they are.
--- @param v any
--- @return string|nil
function M.plain(v)
  local s = M.str(v)
  if not s or type(v) == "string" then return s end
  return (s:gsub("—", "---"):gsub("–", "--"):gsub("…", "..."):gsub("“", '"'):gsub("”", '"'):gsub("‘", "'"):gsub("’", "'"))
end

--- Escape text for HTML text and attribute contexts.
--- @param s any
--- @return string
function M.esc(s)
  if s == nil then return "" end
  s = tostring(s)
  s = s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&#39;")
  return s
end

--- Build an HTML attribute string, or '' when the value is empty.
--- @param name string
--- @param value any
--- @return string
function M.attr(name, value)
  if value == nil or value == "" then return "" end
  return string.format(' %s="%s"', name, M.esc(value))
end

--- Sanitise a value destined for an inline CSS custom property.
--- Allows colors, lengths, var()/calc()/gradients; rejects anything that could
--- break out of the declaration or load external resources.
--- @param v any
--- @return string|nil
function M.css(v)
  local s = M.plain(v)
  if not s then return nil end
  local lower = s:lower()
  if s:find("[^%w%s#%%%.,%(%)%-_/%+%*]") or lower:find("url", 1, true)
    or lower:find("expression", 1, true) or lower:find("import", 1, true) then
    quarto.log.warning("footer: ignoring unsafe or unsupported CSS value '" .. s .. "'")
    return nil
  end
  return s
end

--- Sanitised CSS length; bare numbers become px.
--- @param v any
--- @return string|nil
function M.length(v)
  local s = M.css(v)
  if s and s:match("^%d+%.?%d*$") then return s .. "px" end
  return s
end

--- Read a color-like option that may be a string or a {light, dark} map.
--- @param v any
--- @return string|nil light
--- @return string|nil dark
function M.pair(v)
  if M.type(v) == "map" then
    return M.css(v.light), M.css(v.dark)
  end
  return M.css(v), nil
end

--- Whether a file or directory exists.
--- @param path string
--- @return boolean
local function exists(path)
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

--- Resolve an asset or link path so it works from any page depth.
--- Quarto rewrites metadata paths that point to existing project files so they
--- are relative to the current document; those are kept as they are. Other
--- relative paths (e.g. pages not yet rendered) are anchored at the project root.
--- @param v any
--- @return string|nil
function M.url(v)
  local s = M.plain(v)
  if not s then return nil end
  if s:lower():match("^javascript:") then return nil end
  if s:match("^%a[%w+.-]*:") or s:match("^//") or s:match("^/") or s:match("^#") then
    return s
  end

  local doc = quarto.doc.input_file
  if doc then
    local file = s:gsub("[?#].*$", "")
    if exists(pandoc.path.join({ pandoc.path.directory(doc), file })) then
      return s
    end
  end

  s = s:gsub("^%./", "")
  local offset = quarto.project.offset or "."
  return offset .. "/" .. s
end

--- Render text metadata (inlines or blocks) to an HTML fragment.
--- Markdown links and images are re-anchored like `url`.
--- @param v any
--- @param raw boolean|nil custom HTML mode: turn hard line breaks (inserted by Quarto
---   between consecutive tags) into whitespace so `<br>` does not break out of elements like <svg>
--- @return string|nil
function M.html(v, raw)
  if v == nil then return nil end
  local t = pandoc.utils.type(v)
  local blocks
  if t == "Inlines" then
    blocks = { pandoc.Plain(v) }
  elseif t == "Blocks" then
    blocks = v
  else
    local s = M.str(v)
    return s and M.esc(s) or nil
  end
  local doc = pandoc.Pandoc(blocks):walk({
    LineBreak = function()
      if raw then return pandoc.SoftBreak() end
    end,
    Link = function(l)
      l.target = M.url(l.target) or l.target
      return l
    end,
    Image = function(i)
      i.src = M.url(i.src) or i.src
      return i
    end,
  })
  local out = trim(pandoc.write(doc, "html"))
  if out == "" then return nil end
  return out
end

--- Read a text file referenced from metadata. Tries the document directory
--- first (Quarto rewrites existing paths to be document-relative), then the project root.
--- @param path string
--- @return string|nil
function M.read_file(path)
  local candidates = {}
  local doc = quarto.doc.input_file
  if doc then table.insert(candidates, pandoc.path.join({ pandoc.path.directory(doc), path })) end
  local project = quarto.project.directory
  if project then table.insert(candidates, pandoc.path.join({ project, path })) end
  table.insert(candidates, path)
  for _, candidate in ipairs(candidates) do
    local f = io.open(candidate, "r")
    if f then
      local content = f:read("a")
      f:close()
      return content
    end
  end
  quarto.log.warning("footer: cannot read HTML file '" .. path .. "'")
  return nil
end

--- Custom HTML from a string (inline or block) or `{ file: path }`. Not sanitised.
--- @param v any
--- @return string|nil
function M.raw(v)
  if v == nil then return nil end
  if M.type(v) == "map" then
    local path = M.plain(v.file)
    return path and M.read_file(path) or nil
  end
  if type(v) == "string" then return v end
  return M.html(v, true)
end

--- Custom HTML wrapped in a full-width container, or '' when absent.
--- @param v any
--- @return string
function M.custom(v)
  local raw = M.raw(v)
  if not raw or raw:match("^%s*$") then return "" end
  return '<div class="quarto-footer-custom">' .. raw .. "</div>"
end

--- Collect `<prefix>-<n>` keys of a map in numeric order.
--- Pandoc maps iterate alphabetically, so `row-10` would precede `row-2`.
--- @param map table
--- @param prefix string
--- @return table[] list of { n = number, value = any }
function M.numbered(map, prefix)
  local out = {}
  for k, v in pairs(map) do
    local n = type(k) == "string" and k:match("^" .. prefix .. "%-(%d+)$")
    if n then table.insert(out, { n = tonumber(n), value = v }) end
  end
  table.sort(out, function(a, b) return a.n < b.n end)
  return out
end

--- Normalise a value that may be a single map or a list of maps/strings.
--- @param v any
--- @return table
function M.as_list(v)
  if v == nil then return {} end
  if M.type(v) == "list" then return v end
  return { v }
end

--- Collect an ordered list of CSS custom property declarations.
--- @return table
function M.vars()
  local list = {}
  return setmetatable(list, {
    __index = {
      --- Add `name: value;` when value is not nil.
      set = function(self, name, value)
        if value ~= nil and value ~= "" then
          table.insert(self, name .. ":" .. value .. ";")
        end
      end,
      --- Add a light/dark pair as `name` and `name-dark`.
      set_pair = function(self, name, v)
        local light, dark = M.pair(v)
        self:set(name, light)
        self:set(name .. "-dark", dark)
      end,
      --- Add a border option as `<prefix>-w`, `-s`, `-c` and `-c-dark`.
      set_border = function(self, prefix, v)
        if v == nil then return end
        if M.type(v) == "map" then
          self:set(prefix .. "-w", M.length(v.width))
          self:set(prefix .. "-s", M.css(v.style))
          self:set_pair(prefix .. "-c", v.color)
        else
          self:set(prefix .. "-w", M.length(v))
        end
      end,
      --- Render as an inline style attribute value.
      render = function(self)
        return table.concat(self)
      end,
    },
  })
end

return M
