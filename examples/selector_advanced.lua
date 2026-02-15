require("html")

local page = html(
  body(
    div({ id = "root" },
      span({ class = "a" }, "one"),
      span({ class = "b" }, "two"),
      span({ class = "c" }, "three")
    ),
    div({ class = "note" },
      p("Selectors: .a + .b, .a ~ .c, span:not(.b), [title^=he]")
    )
  )
)

local root = page:querySelector("#root")
local adj = root:querySelector(".a + .b")
local gen = root:querySelector(".a ~ .c")
local notb = root:querySelector("span:not(.b)")

print("adjacent:", adj and adj:textContent() or "nil")
print("general:", gen and gen:textContent() or "nil")
print("not(.b):", notb and notb:textContent() or "nil")

print(renderPretty(page))
