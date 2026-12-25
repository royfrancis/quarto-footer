--- Icon rendering for Bootstrap Icons and FontAwesome classes.
--- @module footer._modules.icons

local U = require('./utils')

local M = {}

--- Render an icon element.
--- A bare name (`github`) maps to Bootstrap Icons (`bi bi-github`). A value with
--- a space or a `fa-` prefix (`fa-brands fa-mastodon`) is used verbatim as classes.
--- @param name any
--- @return string html ('' if no icon)
function M.render(name)
  local s = U.str(name)
  if not s then return "" end
  s = s:gsub("[^%w%s%-_]", "")
  if s == "" then return "" end
  local classes
  if s:find("%s") or s:find("^fa%-") or s:find("^bi%-") then
    classes = s
  else
    classes = "bi bi-" .. s
  end
  return string.format('<i class="quarto-footer-icon %s" aria-hidden="true"></i>', classes)
end

return M
