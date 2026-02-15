require("html")

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("LuaDom Basic")
  ),
  body(
    h1("Hello from LuaDom"),
    p("This is a minimal example."),
    ul(
      li("No prefixes"),
      li("Props via tables"),
      li("Rendered to a string")
    )
  )
)

print(renderPretty(page))
