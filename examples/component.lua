require("html")

local function Card(title_text, body_text)
  return article({ _class = "card", style = { border = "1px solid #ddd", padding = "12px", border_radius = "8px" } },
    h3(title_text),
    p(body_text)
  )
end

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("LuaDom Components")
  ),
  body(
    h1("Reusable Components"),
    div({ style = { display = "grid", gap = "12px" } },
      Card("One", "This is the first card."),
      Card("Two", "This is the second card."),
      Card("Three", "This is the third card.")
    )
  )
)

print(renderPretty(page))
