local dom = require("luadom")

local function assert_eq(actual, expected, label)
  if actual ~= expected then
    error((label or "assert_eq failed") .. "\nexpected: " .. tostring(expected) .. "\nactual:   " .. tostring(actual))
  end
end

local function run()
  dom.setTagValidation("off")

  local tree = dom.div({ id = "root" },
    dom.section({ class = "card" },
      dom.h2("Title"),
      dom.p("Body")
    ),
    dom.section({ class = "card" },
      dom.h2("Title 2"),
      dom.p("Body 2")
    ),
    dom.div({ class = "footer" },
      dom.span("Footer")
    )
  )

  local by_id = tree:getElementById("root")
  assert_eq(by_id.tag, "div", "getElementById")

  local by_class = tree:getElementsByClassName("card")
  assert_eq(#by_class, 2, "getElementsByClassName")

  local by_tag = tree:getElementsByTagName("section")
  assert_eq(#by_tag, 2, "getElementsByTagName")

  local first = tree:querySelector(".card")
  assert_eq(first.tag, "section", "querySelector (.card)")

  local all = tree:querySelectorAll("section")
  assert_eq(#all, 2, "querySelectorAll (section)")

  local none = tree:querySelector("#missing")
  assert_eq(none, nil, "querySelector missing")

  -- compound selectors
  local compound = tree:querySelector("section.card")
  assert_eq(compound.tag, "section", "compound class selector")

  -- descendant and child selectors
  local descendant = tree:querySelector("div span")
  assert_eq(descendant.tag, "span", "descendant selector")
  local child = tree:querySelector("div > span")
  assert_eq(child.tag, "span", "child selector")

  -- attribute selectors
  local with_attr = dom.div({ data = { role = "hero" } }, dom.span({ title = "x" }, "hi"))
  local attr_match = with_attr:querySelector("[data-role=hero]")
  assert_eq(attr_match.tag, "div", "attribute selector data-role")
  local attr_match2 = with_attr:querySelector("span[title=x]")
  assert_eq(attr_match2.tag, "span", "attribute selector title")

  -- attribute operators
  local op_root = dom.div({ data = { role = "hero-panel" } }, dom.span({ title = "hello-world" }, "hi"))
  assert_eq(op_root:querySelector("[data-role^=hero]").tag, "div", "attr ^=")
  assert_eq(op_root:querySelector("[title$=world]").tag, "span", "attr $=")
  assert_eq(op_root:querySelector("[title*=lo-]").tag, "span", "attr *=")

  -- pseudo selectors
  local list = dom.ul(dom.li("a"), dom.li("b"), dom.li("c"))
  assert_eq(list:querySelector("li:first-child"):textContent(), "a", "first-child")
  assert_eq(list:querySelector("li:last-child"):textContent(), "c", "last-child")
  assert_eq(list:querySelector("li:nth-child(2)"):textContent(), "b", "nth-child")

  -- sibling combinators + not
  local sib = dom.div(
    dom.span({ class = "a" }, "one"),
    dom.span({ class = "b" }, "two"),
    dom.span({ class = "c" }, "three")
  )
  assert_eq(sib:querySelector(".a + .b"):textContent(), "two", "adjacent sibling")
  assert_eq(sib:querySelector(".a ~ .c"):textContent(), "three", "general sibling")
  assert_eq(sib:querySelector("span:not(.b)"):textContent(), "one", "not selector")

  return true
end

return run
