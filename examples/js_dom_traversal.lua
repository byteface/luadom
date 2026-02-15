require("html")

local dom = require("luadom")

local tree = html(
  body(
    div({ id = "app" },
      section({ class = "card" },
        h2("Card A"),
        p("First card")
      ),
      section({ class = "card" },
        h2("Card B"),
        p("Second card")
      ),
      div({ class = "footer" },
        span("Footer")
      )
    )
  )
)

local first_card = tree:querySelector("section.card")
local all_cards = tree:querySelectorAll("section.card")
local by_id = tree:getElementById("app")

print("First card tag:", first_card.tag)
print("Total cards:", #all_cards)
print("App id tag:", by_id.tag)

local ticks = 0
local id = dom.setInterval(function()
  ticks = ticks + 1
  print("tick", ticks)
  if ticks >= 3 then
    dom.clearInterval(id)
  end
end, 0)

-- drive timers manually
for _ = 1, 5 do
  dom.tickTimers()
end

print(renderPretty(tree))
