local dom = require("luadom")

local function assert_eq(actual, expected, label)
  if actual ~= expected then
    error((label or "assert_eq failed") .. "\nexpected: " .. tostring(expected) .. "\nactual:   " .. tostring(actual))
  end
end

local function run()
  local el = dom.div()
  assert_eq(el.nodeType, dom.__node_constants.ELEMENT_NODE, "element nodeType")
  assert_eq(el.nodeName, "div", "element nodeName")

  local txt = dom.text("hi")
  assert_eq(txt.nodeType, dom.__node_constants.TEXT_NODE, "text nodeType")
  assert_eq(txt.nodeName, "#text", "text nodeName")
  assert_eq(txt.nodeValue, "hi", "text nodeValue")

  local frag = dom.fragment("a")
  assert_eq(frag.nodeType, dom.__node_constants.DOCUMENT_FRAGMENT_NODE, "fragment nodeType")

  return true
end

return run
