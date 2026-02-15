local dom = require("luadom")

local function run()
  dom.setTagValidation("off")

  local svg = dom.svg({ width = 10, height = 10, viewBox = "0 0 10 10" },
    dom.circle({ cx = 5, cy = 5, r = 4, fill = "red", strokeWidth = 2 })
  )

  local out = dom.render(svg)
  if not out:find("<svg", 1, true) or not out:find("<circle", 1, true) or not out:find("stroke-width=", 1, true) then
    error("svg render failed: " .. out)
  end

  return true
end

return run
