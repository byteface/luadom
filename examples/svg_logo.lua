require("svg")

local logo = svg({ width = 320, height = 120, viewBox = "0 0 320 120" },
  defs(
    linearGradient({ id = "grad", x1 = "0%", y1 = "0%", x2 = "100%", y2 = "0%" },
      stop({ offset = "0%", stopColor = "#22c55e" }),
      stop({ offset = "100%", stopColor = "#3b82f6" })
    )
  ),
  rect({ x = 10, y = 10, width = 300, height = 100, rx = 16, fill = "url(#grad)" }),
  text({ x = 160, y = 70, fill = "#0b1020", textAnchor = "middle", fontSize = 32, fontFamily = "system-ui, sans-serif" }, "LuaDom")
)

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("SVG Logo")
  ),
  body(
    h1("SVG Logo"),
    raw(renderPretty(logo))
  )
)

print(renderPretty(page))
