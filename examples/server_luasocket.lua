local socket = require("socket")
require("html")

local function handler()
  local page = html(
    head(
      meta({ charset = "utf-8" }),
      title("LuaDom + LuaSocket")
    ),
    body(
      h1("LuaDom Server (LuaSocket)"),
      p("Hello from a tiny LuaSocket server."),
      p("Try refreshing this page.")
    )
  )
  return renderPretty(page)
end

local server = assert(socket.bind("127.0.0.1", 8080))
print("Listening on http://127.0.0.1:8080")

while true do
  local client = server:accept()
  client:settimeout(1)
  client:receive("*l") -- read request line

  local body = handler()
  local response = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: "
    .. #body .. "\r\n\r\n" .. body
  client:send(response)
  client:close()
end
