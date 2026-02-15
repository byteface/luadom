--- Public API for luadom.
-- @module luadom
local core = require("dom")
local js = require("js")

local M = {}
for k, v in pairs(core) do
  M[k] = v
end

M.setTimeout = js.setTimeout
M.setInterval = js.setInterval
M.clearTimeout = js.clearTimeout
M.clearInterval = js.clearInterval
M.tickTimers = js.tick
M.runTimers = js.run
M.console = js.console
M.document = js.document
M.Document = js.Document

M.__node_constants = {
  ELEMENT_NODE = core.Node.ELEMENT_NODE,
  ATTRIBUTE_NODE = core.Node.ATTRIBUTE_NODE,
  TEXT_NODE = core.Node.TEXT_NODE,
  CDATA_SECTION_NODE = core.Node.CDATA_SECTION_NODE,
  ENTITY_REFERENCE_NODE = core.Node.ENTITY_REFERENCE_NODE,
  ENTITY_NODE = core.Node.ENTITY_NODE,
  PROCESSING_INSTRUCTION_NODE = core.Node.PROCESSING_INSTRUCTION_NODE,
  COMMENT_NODE = core.Node.COMMENT_NODE,
  DOCUMENT_NODE = core.Node.DOCUMENT_NODE,
  DOCUMENT_TYPE_NODE = core.Node.DOCUMENT_TYPE_NODE,
  DOCUMENT_FRAGMENT_NODE = core.Node.DOCUMENT_FRAGMENT_NODE,
  NOTATION_NODE = core.Node.NOTATION_NODE,
}

setmetatable(M, {
  __index = function(_, tag)
    return function(...)
      return core.element(tag, ...)
    end
  end,
})

--- Tag factory for custom tags.
-- @tparam string tag
function M.tag(tag)
  return function(...)
    return core.element(tag, ...)
  end
end

return M
