local dom = require("luadom")

local function run()
  local fired = 0
  dom.setTimeout(function()
    fired = fired + 1
  end, 0)

  dom.tickTimers()
  if fired ~= 1 then
    error("setTimeout did not fire")
  end

  local interval_count = 0
  local id = dom.setInterval(function()
    interval_count = interval_count + 1
  end, 0)

  dom.tickTimers()
  dom.tickTimers()
  if interval_count < 2 then
    error("setInterval did not fire")
  end

  dom.clearInterval(id)
  local before = interval_count
  dom.tickTimers()
  if interval_count ~= before then
    error("clearInterval failed")
  end

  return true
end

return run
