# Usage

## HTML DSL

```lua
require("html")

local page = html(
  head(title("Hi")),
  body(div("Hello"))
)

print(render(page))
```

## SVG DSL

```lua
require("svg")

local icon = svg({ width = 20, height = 20, viewBox = "0 0 20 20" },
  circle({ cx = 10, cy = 10, r = 8 })
)

print(render(icon))
```

## JS Helpers

```lua
local js = require("js")

js.setTimeout(function() print("hi") end, 10)
js.console.log("hello")

local el = js.document.createElement("div")
```
