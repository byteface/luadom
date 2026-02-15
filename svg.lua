--- SVG tag globals (DSL).
-- @module svg
local dom = require("luadom")

--- Overview
-- Enables SVG tag functions (e.g., `svg`, `circle`, `rect`).
-- SVG attribute sugar is supported (e.g., `strokeWidth`, `textAnchor`).
-- @section overview

-- Provide globals for SVG tags (similar to html.lua), without extra collisions.
_G.svg = dom.tag("svg")
_G.render = _G.render or dom.render
_G.renderPretty = _G.renderPretty or dom.renderPretty
_G.raw = _G.raw or dom.raw

setmetatable(_G, {
  __index = function(_, key)
    if type(key) == "string" then
      return dom[key]
    end
    return nil
  end,
})

return dom
