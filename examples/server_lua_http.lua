local http_server = require("http.server")
local http_headers = require("http.headers")
require("html")

local function handler()
  return html(
    head(
      meta({ charset = "utf-8" }),
      title("LuaDom + lua-http")
    ),
    body(
      h1("LuaDom Server (lua-http)"),
      p("Hello from lua-http."),
      p("Try refreshing this page.")
    )
  )
end

local server = http_server.listen {
  host = "127.0.0.1";
  port = 8081;
  onstream = function(_, stream)
    local req_headers = stream:get_headers()
    if req_headers then
      local res_headers = http_headers.new()
      res_headers:append(":status", "200")
      res_headers:append("content-type", "text/html; charset=utf-8")
      local body = renderPretty(handler())
      res_headers:append("content-length", tostring(#body))
      stream:write_headers(res_headers, false)
      stream:write_body_from_string(body)
    end
  end;
  onerror = function(_, context, op, err, errno)
    local msg = string.format("%s on %s: %s (%d)", op, context, err, errno)
    io.stderr:write(msg .. "\n")
  end;
}

assert(server:listen())
print("Listening on http://127.0.0.1:8081")
assert(server:loop())
