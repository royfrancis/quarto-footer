--- Dependency registration for the footer stylesheet.
--- @module footer._modules.dependencies

local M = {}
local added = false

--- Register the CSS dependency exactly once per document render.
--- @return nil
function M.add_once()
  if added then return end
  added = true
  quarto.doc.add_html_dependency({
    name = "quarto-footer",
    version = "1.2.0",
    stylesheets = { "footer.css" },
  })
end

return M
