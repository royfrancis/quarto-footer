--- Column content renderers: image, brand, title, text, links, badges, socials.
--- @module footer._modules.blocks

local U = require('./utils')
local icons = require('./icons')

local M = {}

--- Render an <img>, optionally with a dark-mode variant.
--- @param spec any string path or map { src, dark, alt, width, height }
--- @param class string CSS class for the img elements
--- @return string
local function picture(spec, class)
  local src, dark, alt, width, height
  if U.type(spec) == "map" then
    src = U.url(spec.src or spec.light)
    dark = U.url(spec.dark)
    alt = U.str(spec.alt)
    width, height = U.length(spec.width), U.length(spec.height)
  else
    src = U.url(spec)
  end
  if not src then return "" end

  local vars = U.vars()
  vars:set("width", width)
  vars:set("height", height)
  local style = U.attr("style", vars:render())
  local function img(path, extra)
    return string.format('<img class="%s%s" src="%s" alt="%s"%s loading="lazy">',
      class, extra, U.esc(path), U.esc(alt or ""), style)
  end

  if dark then
    return img(src, " quarto-footer-light-only") .. img(dark, " quarto-footer-dark-only")
  end
  return img(src, "")
end

--- Render the opening and closing tags for a link or a plain span.
--- @param item table
--- @param class string
--- @return string open
--- @return string close
local function wrapper(item, class)
  local href = U.url(item.href)
  if not href then
    return string.format('<span class="%s">', class), "</span>"
  end
  local target = U.str(item.target)
  local rel = ""
  if target == "_blank" then rel = ' rel="noopener noreferrer"' end
  return string.format('<a class="%s" href="%s"%s%s>', class, U.esc(href), U.attr("target", target), rel), "</a>"
end

--- Render one entry of a `links` list.
--- @param item any string or map { text, href, icon, image, html, badge, target }
--- @return string
local function link_item(item)
  if U.type(item) ~= "map" then item = { text = item } end
  local open, close = wrapper(item, "quarto-footer-link")
  local parts = { icons.render(item.icon) }
  if item.image then
    table.insert(parts, picture(item.image, "quarto-footer-link-img"))
  end
  local text = U.html(item.text)
  if text then table.insert(parts, '<span class="quarto-footer-link-text">' .. text .. "</span>") end
  local custom = U.raw(item.html)
  if custom then table.insert(parts, custom) end
  local badge = U.html(item.badge)
  if badge then table.insert(parts, '<span class="quarto-footer-pill">' .. badge .. "</span>") end
  return "<li>" .. open .. table.concat(parts) .. close .. "</li>"
end

--- Render a `links` list.
--- @param col table
--- @param title string|nil used as the nav landmark label
--- @return string
local function links(col, title)
  local items = {}
  for _, item in ipairs(U.as_list(col.links)) do
    table.insert(items, link_item(item))
  end
  if #items == 0 then return "" end
  local inline = U.str(col["links-layout"]) == "inline" and " quarto-footer-inline" or ""
  return string.format('<nav%s><ul class="quarto-footer-links%s">%s</ul></nav>',
    U.attr("aria-label", title), inline, table.concat(items))
end

--- Render a `badges` list (pill with optional status dot).
--- @param col table
--- @return string
local function badges(col)
  local out = {}
  for _, item in ipairs(U.as_list(col.badges)) do
    if U.type(item) ~= "map" then item = { text = item } end
    local open, close = wrapper(item, "quarto-footer-badge")
    local dot = ""
    local dot_color = U.css(item.dot)
    if dot_color then
      dot = string.format('<span class="quarto-footer-dot" style="background:%s"></span>', U.esc(dot_color))
    end
    local text = U.html(item.text) or ""
    table.insert(out, open .. dot .. icons.render(item.icon) .. "<span>" .. text .. "</span>" .. close)
  end
  if #out == 0 then return "" end
  return '<div class="quarto-footer-badges">' .. table.concat(out) .. "</div>"
end

--- Render a `socials` list of icon or image links.
--- @param col table
--- @return string
local function socials(col)
  local out = {}
  for _, item in ipairs(U.as_list(col.socials)) do
    if U.type(item) == "map" then
      local href = U.url(item.href)
      local label = U.str(item.label) or U.str(item.icon) or U.str(item.title)
      local inner = U.raw(item.html)
        or (item.image and picture(item.image, "quarto-footer-social-img") or icons.render(item.icon))
      if not href and item.html ~= nil and inner ~= "" then
        table.insert(out, "<li>" .. inner .. "</li>")
      elseif href and inner ~= "" then
        local target = U.str(item.target)
        local rel = target == "_blank" and ' rel="noopener noreferrer"' or ""
        table.insert(out, string.format('<li><a href="%s"%s%s%s%s>%s</a></li>',
          U.esc(href), U.attr("target", target), rel, U.attr("aria-label", label), U.attr("title", label), inner))
      end
    end
  end
  if #out == 0 then return "" end
  local style = U.str(col["socials-style"])
  local class = (style == "circle" or style == "square") and (" quarto-footer-style-" .. style) or ""
  return string.format('<ul class="quarto-footer-socials%s">%s</ul>', class, table.concat(out))
end

--- Render the full inner HTML of a column.
--- Order is fixed: html-before, image/brand, title, text, html, links, badges, socials, html-after.
--- @param col table column config map
--- @return string
function M.column(col)
  local out = { U.custom(col["html-before"]) }

  local image = col.image and picture(col.image, "quarto-footer-logo") or ""
  local brand = U.html(col.brand)
  if image ~= "" or brand then
    local brand_html = brand and ('<div class="quarto-footer-brand">' .. brand .. "</div>") or ""
    local href = U.url(col["image-href"] or col["brand-href"])
    local inner = image .. brand_html
    if href then
      inner = string.format('<a class="quarto-footer-brandlink" href="%s">%s</a>', U.esc(href), inner)
    end
    table.insert(out, '<div class="quarto-footer-brandrow">' .. inner .. "</div>")
  end

  local title = U.html(col.title)
  if title then
    table.insert(out, '<div class="quarto-footer-title" role="heading" aria-level="2">' .. title .. "</div>")
  end

  local text = U.html(col.text)
  if text then
    table.insert(out, '<div class="quarto-footer-text">' .. text .. "</div>")
  end

  table.insert(out, U.custom(col.html))
  table.insert(out, links(col, U.str(col.title)))
  table.insert(out, badges(col))
  table.insert(out, socials(col))
  table.insert(out, U.custom(col["html-after"]))
  return table.concat(out)
end

return M
