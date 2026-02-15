local dom = require("luadom")

local function run()
  local node = dom.script(dom.raw("if (a < b) { console.log(\"ok\"); }"))
  local out = dom.render(node)
  if not out:find("<script>", 1, true) or not out:find("if (a < b)", 1, true) then
    error("raw content was escaped or missing: " .. out)
  end
  return true
end

return run
