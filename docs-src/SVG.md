# SVG Module

`require("svg")` enables SVG tags via the same DSL.

- Any SVG tag becomes a function: `svg(...)`, `circle(...)`, `rect(...)`, etc.
- SVG attribute sugar is supported (e.g., `strokeWidth`, `textAnchor`).

Example:

```lua
require("svg")

local icon = svg({ width = 20, height = 20, viewBox = "0 0 20 20" },
  circle({ cx = 10, cy = 10, r = 8, strokeWidth = 2 })
)

print(render(icon))
```
