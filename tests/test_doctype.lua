local dom = require("luadom")

local function run()
  local page = dom.html(dom.head(dom.title("t")), dom.body(dom.p("hi")))
  local out = dom.render(page)
  if not out:find("<!doctype html>", 1, true) then
    error("doctype missing: " .. out)
  end
  local out2 = dom.render(page, { doctype = false })
  if out2:find("<!doctype html>", 1, true) then
    error("doctype should be disabled: " .. out2)
  end
  return true
end

return run
