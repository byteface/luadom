local lapis = require("lapis")
require("html")

local app = lapis.Application()

app:get("/", function()
  local body = renderPretty(html(
    head(
      meta({ charset = "utf-8" }),
      title("LuaDom + Lapis")
    ),
    body(
      h1("LuaDom Server (Lapis)"),
      p("Hello from a Lapis app."),
      p("Try refreshing this page.")
    )
  ))

  return { layout = false, content_type = "text/html", body = body }
end)

return app
