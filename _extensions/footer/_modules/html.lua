--- Assemble the footer HTML.
--- @module footer._modules.html

local U = require('./utils')
local blocks = require('./blocks')
local layout = require('./layout')

local M = {}

local BREAKPOINTS = { sm = true, md = true, lg = true, xl = true }
local ALIGN = { left = "start", center = "center", right = "end" }
local VALIGN = { top = "start", center = "center", bottom = "end", stretch = "stretch" }

--- Render the cover image (optionally with dark variant) and overlay.
--- @param f table footer config map
--- @return string
local function cover(f)
  local spec = f.image
  if spec == nil then return "" end
  local src, dark
  if U.type(spec) == "map" then
    src, dark = U.url(spec.src or spec.light), U.url(spec.dark)
  else
    src = U.url(spec)
  end
  if not src then return "" end

  local vars = U.vars()
  vars:set("object-position", U.css(f["image-position"]))
  vars:set("object-fit", U.css(f["image-fit"]))
  local style = U.attr("style", vars:render())
  local function img(path, extra)
    return string.format('<img class="quarto-footer-cover%s" src="%s" alt="" aria-hidden="true"%s>',
      extra, U.esc(path), style)
  end

  local out = dark and (img(src, " quarto-footer-light-only") .. img(dark, " quarto-footer-dark-only")) or img(src, "")
  if f["image-overlay"] ~= nil then
    out = out .. '<div class="quarto-footer-overlay" aria-hidden="true"></div>'
  end
  return out
end

--- Render one column.
--- @param col table
--- @return string
local function column(col)
  local align = ALIGN[U.str(col.align) or ""]
  local valign = VALIGN[U.str(col.valign) or ""]
  local classes = "quarto-footer-col"
  if align then classes = classes .. " quarto-footer-align-" .. U.str(col.align) end
  local vars = U.vars()
  vars:set("align-self", valign)
  return string.format('<div class="%s"%s>%s</div>', classes, U.attr("style", vars:render()), blocks.column(col))
end

--- Render one row: a full-width band (background, text colors) wrapping an
--- inner container (width, padding, borders) that holds the column grid.
--- @param row table { cfg, columns }
--- @return string
local function render_row(row)
  local cfg = row.cfg
  local wide, medium = layout.templates(cfg, row.columns)

  local band = U.vars()
  band:set_pair("--ftr-bg", cfg.background)
  band:set_pair("--ftr-color", cfg.color)
  band:set_pair("--ftr-link", cfg["link-color"])

  local inner = U.vars()
  inner:set_border("--ftr-bt", cfg["border-top"])
  inner:set_border("--ftr-bb", cfg["border-bottom"])
  inner:set("--ftr-padding", U.css(cfg.padding))

  local grid = U.vars()
  grid:set("--ftr-cols", wide)
  grid:set("--ftr-cols-md", medium)
  grid:set("--ftr-gap", U.css(cfg.gap))
  grid:set("--ftr-valign", VALIGN[U.str(cfg.valign) or ""])

  local classes = "quarto-footer-row"
  local align = U.str(cfg.align)
  if ALIGN[align or ""] then classes = classes .. " quarto-footer-align-" .. align end

  local cols = {}
  for _, col in ipairs(row.columns) do
    table.insert(cols, column(col))
  end
  return string.format('<div class="quarto-footer-band"%s>%s<div class="quarto-footer-inner"%s><div class="%s"%s>%s</div></div>%s</div>',
    U.attr("style", band:render()), U.custom(cfg["html-before"]), U.attr("style", inner:render()), classes,
    U.attr("style", grid:render()), table.concat(cols), U.custom(cfg["html-after"]))
end

--- Render the full footer.
--- @param config table output of config.load
--- @return string
function M.render(config)
  local f = config.cfg

  local bp = U.str(f.breakpoint)
  if not BREAKPOINTS[bp or ""] then bp = "lg" end
  local fluid = U.str(f.container) == "fluid"

  local vars = U.vars()
  vars:set_pair("--ft-bg", f.background)
  vars:set_pair("--ft-color", f.color)
  vars:set_pair("--ft-link", f["link-color"])
  vars:set_pair("--ft-overlay", f["image-overlay"])
  vars:set_border("--ft-bt", f["border-top"])
  vars:set("--ft-max", U.css(f["max-width"]))

  local rows = {}
  for _, row in ipairs(config.rows) do
    table.insert(rows, render_row(row))
  end

  local classes = string.format("quarto-footer quarto-footer-bp-%s%s%s", bp, fluid and " quarto-footer-fluid" or "",
    f.image ~= nil and " quarto-footer-has-cover" or "")

  -- Quarto emits its own page-footer before our include; move ours above it.
  local mover = "<script>(function(){var s=document.currentScript,f=s&&s.previousElementSibling,"
    .. "n=document.querySelector('footer.footer');"
    .. "if(f&&n&&n.parentNode===f.parentNode){n.parentNode.insertBefore(f,n);}})();</script>"

  return string.format('<footer class="%s"%s>%s%s</footer>%s',
    classes, U.attr("style", vars:render()), cover(f),
    U.custom(f["html-before"]) .. table.concat(rows) .. U.custom(f["html-after"]), mover)
end

return M
