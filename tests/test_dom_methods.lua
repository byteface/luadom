local dom = require("luadom")

local function assert_eq(actual, expected, label)
  if actual ~= expected then
    error((label or "assert_eq failed") .. "\nexpected: " .. tostring(expected) .. "\nactual:   " .. tostring(actual))
  end
end

local function run()
  dom.setTagValidation("off")

  -- document helpers
  local root = dom.document.createElement("div")
  root:setAttribute("id", "root")
  root:addClass("a", "b")
  assert_eq(root:getAttribute("id"), "root", "getAttribute")
  assert_eq(root:hasClass("a"), true, "hasClass")

  local child = dom.document.createElement("span")
  child:textContent("hello")
  root:appendChild(child)

  assert_eq(root:contains(child), true, "contains")
  assert_eq(child:closest("div").tag, "div", "closest")
  assert_eq(child:matches("span"), true, "matches")

  -- classList helper
  local cl = root:classList()
  cl:remove("a")
  assert_eq(root:hasClass("a"), false, "classList remove")
  cl:toggle("c")
  assert_eq(root:hasClass("c"), true, "classList toggle")

  -- sibling helpers
  local list = dom.ul(dom.li("one"), dom.li("two"), dom.li("three"))
  local second = list:childNodes()[2]
  assert_eq(second:previousSibling():textContent(), "one", "previousSibling")
  assert_eq(second:nextSibling():textContent(), "three", "nextSibling")
  assert_eq(list:firstChild():textContent(), "one", "firstChild")
  assert_eq(list:lastChild():textContent(), "three", "lastChild")

  -- innerHTML / textContent
  root:innerHTML("<em>raw</em>")
  local inner = root:innerHTML()
  if not inner:find("<em>", 1, true) then
    error("innerHTML getter failed: " .. inner)
  end

  -- clone
  local clone = root:cloneNode(true)
  assert_eq(clone.tag, "div", "cloneNode tag")

  -- style + dataset helpers
  root:style().padding = "1px"
  root:dataset().role = "panel"
  assert_eq(root:getAttribute("data-role"), "panel", "dataset")

  -- events
  local fired = 0
  root:addEventListener("ping", function() fired = fired + 1 end)
  root:dispatchEvent("ping")
  assert_eq(fired, 1, "dispatchEvent")

  -- document comment
  local comment = dom.document.createComment("note")
  if not dom.render(comment):find("<!-- note -->", 1, true) then
    error("createComment failed")
  end

  -- createElementNS
  local svg = dom.document.createElementNS("http://www.w3.org/2000/svg", "svg")
  assert_eq(svg.tag, "svg", "createElementNS")

  return true
end

return run
