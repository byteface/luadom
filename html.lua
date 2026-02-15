--- HTML tag globals (DSL).
-- @module html
local dom = require("luadom")

--- Overview
-- Enables a global tag DSL: any HTML tag becomes a function.
-- Use in small scripts; avoid in large apps to prevent global collisions.
-- @section overview

-- Option 1: explicit global assignment for common helpers
_G.dom = dom
_G.render = dom.render
_G.renderPretty = dom.renderPretty
_G.text = dom.text
_G.raw = dom.raw
_G.fragment = dom.fragment
_G.setTimeout = dom.setTimeout
_G.setInterval = dom.setInterval
_G.clearTimeout = dom.clearTimeout
_G.clearInterval = dom.clearInterval
_G.tickTimers = dom.tickTimers
_G.runTimers = dom.runTimers
_G.console = dom.console
_G.document = dom.document

-- Preserve standard globals that collide with tag names
_G.table_lib = _G.table
_G.select_fn = _G.select

-- Override collisions with tag functions for nicer DSL usage
_G.table = dom.tag("table")
_G.select = dom.tag("select")

-- Option 2: fallback so any unknown global tag resolves to dom.<tag>
-- This enables: div(...), h1(...), custom tags, etc.
setmetatable(_G, {
  __index = function(_, key)
    if type(key) == "string" then
      return dom[key]
    end
    return nil
  end,
})

return dom
