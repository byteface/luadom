local dom = require("luadom")

local function assert_eq(actual, expected, label)
  if actual ~= expected then
    error((label or "assert_eq failed") .. "\nexpected: " .. tostring(expected) .. "\nactual:   " .. tostring(actual))
  end
end

local function run()
  local doc = dom.Document:new("Title")
  assert_eq(doc.nodeType, dom.__node_constants.DOCUMENT_NODE, "document nodeType")
  assert_eq(doc.head.tag, "head", "document head")
  assert_eq(doc.body.tag, "body", "document body")
  return true
end

return run
