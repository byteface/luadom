local dom = require("luadom")
require("html")

local doc = dom.document.createHTMLDocument("Events + DOM")
local root = dom.document.createElement("div")
root:setAttribute("id", "root")
root:addClass("wrapper")

local button = dom.document.createElement("button")
button:textContent("Server-side event button")

local server_event_fired = false
button:addEventListener("click", function(payload)
  dom.console.log("Clicked:", payload and payload.message or "no payload")
  server_event_fired = true
end)

button:dispatchEvent("click", { message = "hello" })

root:appendChild(button)
root:appendChild(dom.document.createComment("Server-side comment"))
root:appendChild(dom.document.createElement("p")):textContent("Server-side event fired: " .. tostring(server_event_fired))

local list = dom.document.createElement("ul")
for i = 1, 3 do
  local li = dom.document.createElement("li")
  li:textContent("Item " .. i)
  list:appendChild(li)
end
root:appendChild(list)

local styled = dom.document.createElement("div")
styled:style().background_color = "#f2f2f2"
styled:style().padding = "8px"
styled:dataset().role = "panel"
styled:textContent("Styled via style() and dataset() helpers")
root:appendChild(styled)

local first = list:querySelector("li:first-child")
local last = list:querySelector("li:last-child")
local second = list:querySelector("li:nth-child(2)")

if first then first:addClass("first") end
if last then last:addClass("last") end
if second then second:addClass("second") end

root:appendChild(dom.document.createElement("p")):textContent("outerHTML:")
root:appendChild(dom.document.createElement("pre")):textContent(root:outerHTML())

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("Events + DOM")
  ),
  body(
    raw(dom.renderPretty(root))
  )
)

print(renderPretty(page))
