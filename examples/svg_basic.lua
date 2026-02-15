require("svg")

local icon = svg({ width = 120, height = 120, viewBox = "0 0 120 120" },
  rect({ x = 5, y = 5, width = 110, height = 110, fill = "#111827", rx = 12 }),
  circle({ cx = 60, cy = 60, r = 28, fill = "#38bdf8" }),
  line({ x1 = 20, y1 = 60, x2 = 100, y2 = 60, stroke = "#f8fafc", strokeWidth = 4 }),
  text({ x = 60, y = 95, fill = "#f8fafc", textAnchor = "middle", fontSize = 12 }, "luadom")
)

local page = html(
  head(
    meta({ charset = "utf-8" }),
    title("SVG Basic")
  ),
  body(
    h1("SVG Basic"),
    raw(renderPretty(icon))
  )
)

print(renderPretty(page))
