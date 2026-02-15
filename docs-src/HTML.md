# HTML Module

`require("html")` enables a global tag DSL.

- Any tag name becomes a function: `div(...)`, `section(...)`, `main(...)`.
- Custom elements also work (e.g., `my_widget(...)` via `dom["my-widget"](...)`).
- Global collisions are handled: `table` and `select` are remapped (see README).

Example:

```lua
require("html")

local page = html(
  head(title("Hi")),
  body(
    div({ _class = "card" }, "Hello")
  )
)

print(render(page))
```
