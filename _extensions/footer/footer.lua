--- @module footer
--- Quarto filter extension: a configurable multi-row, multi-column footer.
--- Configure with `page: footer:` in _quarto.yml or page front matter.

local config = require('./_modules/config')
local html = require('./_modules/html')
local deps = require('./_modules/dependencies')

--- HTML formats other than slides.
--- @return boolean
local function is_supported_format()
  return quarto.doc.is_format("html") and not quarto.doc.is_format("revealjs")
end

--- Inject the footer after the page body when configured.
--- @param meta table
--- @return nil
function Meta(meta)
  if not is_supported_format() then return nil end

  local ok, err = pcall(function()
    local cfg = config.load(meta)
    if not cfg then return end
    deps.add_once()
    quarto.doc.include_text("after-body", html.render(cfg))
  end)

  if not ok then
    quarto.log.warning("footer: " .. tostring(err))
  end
  return nil
end
