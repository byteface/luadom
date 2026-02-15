local dom = require("luadom")
require("html")

local doc = dom.Document:new("Document Class")

local main = dom.document.createElement("main")
main:appendChild(dom.document.createElement("h1")):textContent("Document Class")
main:appendChild(dom.document.createElement("p")):textContent("This uses dom.Document:new().")

local svg_el = dom.document.createElementNS("http://www.w3.org/2000/svg", "svg")
svg_el:setAttribute("width", 120)
svg_el:setAttribute("height", 40)
svg_el:appendChild(dom.document.createElement("rect")):setAttribute("width", 120)
svg_el:appendChild(dom.document.createElement("rect")):setAttribute("height", 40)
main:appendChild(svg_el)

local body = doc.body
body:appendChild(main)

print(dom.renderPretty(doc))
