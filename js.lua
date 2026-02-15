--- JS-style timers and DOM helpers.
-- @module js
local M = {}

local dom = require("dom")
local has_socket, socket = pcall(require, "socket")

--- Overview
-- JS-style helpers for timers, console output, and document creation.
-- @section overview

--- Contents
-- Timers (`setTimeout`, `setInterval`), `console`, and `document` helpers.
-- @section contents

local function now_ms()
  if has_socket and socket.gettime then
    return socket.gettime() * 1000
  end
  return os.clock() * 1000
end

local function sleep_ms(ms)
  if ms <= 0 then
    return
  end
  if has_socket and socket.sleep then
    socket.sleep(ms / 1000)
    return
  end
  local target = os.clock() + (ms / 1000)
  while os.clock() < target do
  end
end

local timers = {}
local next_id = 0

local function schedule(fn, ms, interval)
  next_id = next_id + 1
  timers[next_id] = {
    id = next_id,
    fn = fn,
    time = now_ms() + (ms or 0),
    interval = interval,
  }
  return next_id
end

--- Run a function once after delay (ms).
-- @tparam function fn
-- @tparam number ms
function M.setTimeout(fn, ms)
  return schedule(fn, ms, nil)
end

--- Run a function repeatedly every delay (ms).
-- @tparam function fn
-- @tparam number ms
function M.setInterval(fn, ms)
  return schedule(fn, ms, ms or 0)
end

--- Clear a timeout.
-- @tparam number id
function M.clearTimeout(id)
  timers[id] = nil
end

M.clearInterval = M.clearTimeout

--- Manually tick timers.
function M.tick()
  local now = now_ms()
  for id, t in pairs(timers) do
    if now >= t.time then
      local ok, err = pcall(t.fn)
      if not ok then
        io.stderr:write("Timer error: " .. tostring(err) .. "\n")
      end
      if t.interval ~= nil then
        local delay = t.interval or 0
        if delay <= 0 then
          -- fire on every tick
          t.time = now
        else
          t.time = now + delay
        end
      else
        timers[id] = nil
      end
    end
  end
end

--- Run a timer loop for N milliseconds.
-- @tparam number duration_ms
function M.run(duration_ms)
  local deadline = duration_ms and (now_ms() + duration_ms) or nil
  while true do
    M.tick()
    if deadline and now_ms() >= deadline then
      break
    end
    sleep_ms(10)
  end
end

local function join_args(...)
  local parts = {}
  for i = 1, select("#", ...) do
    local v = select(i, ...)
    parts[#parts + 1] = tostring(v)
  end
  return table.concat(parts, " ")
end

--- Console helpers (log/warn/error).
-- @table console
M.console = {
  log = function(...) print(join_args(...)) end,
  warn = function(...) io.stderr:write(join_args(...) .. "\n") end,
  error = function(...) io.stderr:write(join_args(...) .. "\n") end,
}

--- Document helpers (createElement, createTextNode, etc.)
-- @table document
M.document = {
  createElement = function(tag) return dom.element(tag) end,
  createElementNS = function(_, tag) return dom.element(tag) end,
  createTextNode = function(text) return dom.text(text) end,
  createDocumentFragment = function(...) return dom.fragment(...) end,
  createComment = function(text) return dom.raw("<!-- " .. tostring(text) .. " -->") end,
  createHTMLDocument = function(title)
    local doc = dom.element("html")
    local head = dom.element("head")
    local body = dom.element("body")
    if title then
      head:appendChild(dom.element("title", title))
    end
    doc:appendChild(head)
    doc:appendChild(body)
    doc.head = head
    doc.body = body
    return doc
  end,
}

M.Document = {}
M.Document.__index = M.Document

function M.Document:new(title)
  local doc = M.document.createHTMLDocument(title)
  setmetatable(doc, M.Document)
  doc.nodeType = dom.Node.DOCUMENT_NODE
  doc.nodeName = "#document"
  return doc
end

return M
