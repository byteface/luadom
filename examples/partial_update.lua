local socket = require("socket")
require("html")

local function page()
  local body = html(
    head(
      meta({ charset = "utf-8" }),
      title("LuaDom Partial Update")
    ),
    body(
      h1("Partial Update Demo"),
      p("Click the button to fetch a server-rendered fragment."),
      button({ id = "load" }, "Load fragment"),
      div({ id = "target", style = { margin_top = "12px", padding = "8px", border = "1px solid #ddd" } },
        "Waiting..."
      ),
      script(raw([[
        document.getElementById("load").addEventListener("click", async () => {
          const res = await fetch("/partial");
          const html = await res.text();
          document.getElementById("target").innerHTML = html;
        });
      ]]))
    )
  )
  return renderPretty(body)
end

local function fragment()
  local chunk = div({ _class = "fragment" },
    h2("Hello from the server"),
    p("This HTML fragment was rendered by LuaDom."),
    small(os.date("%Y-%m-%d %H:%M:%S"))
  )
  return render(chunk)
end

local function respond(client, status, body, content_type)
  content_type = content_type or "text/html; charset=utf-8"
  local response = "HTTP/1.1 " .. status .. "\r\nContent-Type: " .. content_type .. "\r\nContent-Length: "
    .. #body .. "\r\n\r\n" .. body
  client:send(response)
end

local server = assert(socket.bind("127.0.0.1", 8090))
print("Listening on http://127.0.0.1:8090")

while true do
  local client = server:accept()
  client:settimeout(1)
  local line = client:receive("*l")

  if line then
    local method, path = line:match("^(%S+)%s+(%S+)")
    if method == "GET" and path == "/partial" then
      respond(client, "200 OK", fragment())
    else
      respond(client, "200 OK", page())
    end
  end

  client:close()
end
