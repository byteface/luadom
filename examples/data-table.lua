require("html")

local rows = {
  { name = "Ada", lang = "Lisp", stars = 5 },
  { name = "Ken", lang = "Go", stars = 4 },
  { name = "Linus", lang = "C", stars = 5 },
}

local function row(r)
  return tr(td(r.name), td(r.lang), td(r.stars))
end

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("LuaDom Data Table")
  ),
  body(
    h1("Team"),
    table({ border = "1" },
      thead(tr(th("Name"), th("Lang"), th("Stars"))),
      tbody(
        row(rows[1]),
        row(rows[2]),
        row(rows[3])
      )
    )
  )
)

print(renderPretty(page))
