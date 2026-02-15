require("html")

local page = html(
  head(
    meta({ charset = "utf-8" }),
    meta({ name = "viewport", content = "width=device-width, initial-scale=1" }),
    title("Hello World")
  ),
  body(
    div({
      _class = "container",
      style = {
        font_family = "system-ui, -apple-system, Segoe UI, sans-serif",
        padding = "24px",
      },
    },
      h1("Hello World"),
      p("This page was generated with luadom."),
      p("Props use Lua tables, so style/class can be structured.")
    )
  )
)

local html_out = renderPretty(page)

local file = io.open("index.html", "w")
file:write(html_out)
file:close()

print("Wrote to index.html")
