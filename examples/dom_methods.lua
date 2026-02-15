local dom = require("luadom")
require("html")

local root = dom.document.createElement("div")
root:setAttribute("id", "root")
root:addClass("container")

local header = dom.document.createElement("header")
header:appendChild(dom.document.createElement("h1"))
header:querySelector("h1"):textContent("DOM Methods")

local card = dom.document.createElement("section")
card:addClass("card")
card:innerHTML("<p>Server-side DOM mutations</p>")

root:appendChild(header)
root:appendChild(card)

local found = root:querySelector("section.card")
print("Found section:", found:matches("section"))
print("Closest header:", found:closest("div").tag)
print("Contains card:", root:contains(found))

local list = dom.document.createElement("ul")
list:appendChild(dom.document.createElement("li")):textContent("first")
list:appendChild(dom.document.createElement("li")):textContent("second")
list:appendChild(dom.document.createElement("li")):textContent("third")
root:appendChild(list)

local second = list:childNodes()[2]
print("prev sibling:", second:previousSibling():textContent())
print("next sibling:", second:nextSibling():textContent())

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("LuaDom DOM Methods")
  ),
  body(
    raw(dom.renderPretty(root))
  )
)

print(renderPretty(page))
