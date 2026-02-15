--- Core DOM implementation.
-- @module dom
local M = {}

local tinsert = table.insert
local tconcat = table.concat
local tremove = table.remove
local tsort = table.sort

local Node = {}
Node.__index = Node

Node.ELEMENT_NODE = 1
Node.ATTRIBUTE_NODE = 2
Node.TEXT_NODE = 3
Node.CDATA_SECTION_NODE = 4
Node.ENTITY_REFERENCE_NODE = 5
Node.ENTITY_NODE = 6
Node.PROCESSING_INSTRUCTION_NODE = 7
Node.COMMENT_NODE = 8
Node.DOCUMENT_NODE = 9
Node.DOCUMENT_TYPE_NODE = 10
Node.DOCUMENT_FRAGMENT_NODE = 11
Node.NOTATION_NODE = 12

M.Node = Node

--- Create an element node.
-- @function element
-- @tparam string tag
-- @tparam[opt] table attrs
-- @tparam[opt] any ... children
-- @treturn table node

--- Create a text node.
-- @function text
-- @tparam any value
-- @treturn table node

--- Create a raw (unescaped) node.
-- @function raw
-- @tparam any value
-- @treturn table node

--- Create a document fragment node.
-- @function fragment
-- @tparam any ... children
-- @treturn table node

--- Render a node to HTML.
-- @function render
-- @tparam table node
-- @tparam[opt] table opts
-- @treturn string

--- Render a node to HTML (pretty).
-- @function renderPretty
-- @tparam table node
-- @tparam[opt] table opts
-- @treturn string

local tag_validation_mode = "warn"

local html_tags = {
  a = true, abbr = true, address = true, area = true, article = true, aside = true,
  audio = true, b = true, base = true, bdi = true, bdo = true, blockquote = true,
  body = true, br = true, button = true, canvas = true, caption = true, cite = true,
  code = true, col = true, colgroup = true, data = true, datalist = true, dd = true,
  del = true, details = true, dfn = true, dialog = true, div = true, dl = true, dt = true,
  em = true, embed = true, fieldset = true, figcaption = true, figure = true, footer = true,
  form = true, h1 = true, h2 = true, h3 = true, h4 = true, h5 = true, h6 = true, head = true,
  header = true, hgroup = true, hr = true, html = true, i = true, iframe = true, img = true,
  input = true, ins = true, kbd = true, label = true, legend = true, li = true, link = true,
  main = true, map = true, mark = true, menu = true, meta = true, meter = true, nav = true,
  noscript = true, object = true, ol = true, optgroup = true, option = true, output = true,
  p = true, picture = true, pre = true, progress = true, q = true, rp = true, rt = true,
  ruby = true, s = true, samp = true, script = true, section = true, select = true, slot = true,
  small = true, source = true, span = true, strong = true, style = true, sub = true,
  summary = true, sup = true, table = true, tbody = true, td = true, template = true,
  textarea = true, tfoot = true, th = true, thead = true, time = true, title = true,
  tr = true, track = true, u = true, ul = true, var = true, video = true, wbr = true,
  svg = true, math = true,
}

local void_elements = {
  area = true,
  base = true,
  br = true,
  col = true,
  embed = true,
  hr = true,
  img = true,
  input = true,
  link = true,
  meta = true,
  param = true,
  source = true,
  track = true,
  wbr = true,
}

function M.setTagValidation(mode)
  if mode == "warn" or mode == "error" or mode == "off" then
    tag_validation_mode = mode
  end
end

local function is_custom_element(tag)
  return tag:find("-", 1, true) ~= nil
end

local function validate_tag(tag)
  if tag_validation_mode == "off" then
    return
  end
  if html_tags[tag] or is_custom_element(tag) then
    return
  end
  if tag_validation_mode == "error" then
    error("Non-standard HTML tag: " .. tag)
  else
    io.stderr:write("Warning: non-standard HTML tag: " .. tag .. "\n")
  end
end

local function is_node(value)
  return type(value) == "table" and value.__node == true
end

local append_children

local function to_class_list(value)
  if value == nil then
    return {}
  end
  if type(value) == "string" then
    local parts = {}
    for part in value:gmatch("%S+") do
      tinsert(parts, part)
    end
    return parts
  end
  if type(value) == "table" then
    local parts = {}
    for k, v in pairs(value) do
      if type(k) == "number" then
        if v ~= nil and v ~= false then
          tinsert(parts, tostring(v))
        end
      else
        if v then
          tinsert(parts, tostring(k))
        end
      end
    end
    return parts
  end
  return { tostring(value) }
end

local function has_class(attrs, class_name)
  if not attrs then
    return false
  end
  local value = attrs.class or attrs._class
  for _, c in ipairs(to_class_list(value)) do
    if c == class_name then
      return true
    end
  end
  return false
end

local function to_style_table(style)
  if type(style) == "table" then
    return style
  end
  return {}
end

local function class_list_from_attrs(attrs)
  if not attrs then
    return {}
  end
  return to_class_list(attrs.class or attrs._class)
end

local function set_class_list(attrs, list)
  if not attrs then
    return
  end
  if #list == 0 then
    attrs.class = nil
    return
  end
  attrs.class = tconcat(list, " ")
end

local function ensure_attrs(node)
  if not node.attrs then
    node.attrs = {}
  end
  return node.attrs
end

local function normalize_child(child)
  if child == nil or child == false then
    return nil
  end
  if is_node(child) then
    return child
  end
  if type(child) == "string" or type(child) == "number" then
    local node = { __node = true, kind = "text", text = child }
    setmetatable(node, Node)
    node.nodeType = Node.TEXT_NODE
    node.nodeName = "#text"
    node.nodeValue = tostring(child)
    return node
  end
  if type(child) == "table" then
    local node = { __node = true, kind = "fragment", children = {} }
    setmetatable(node, Node)
    append_children(node, child)
    return node
  end
  local node = { __node = true, kind = "text", text = tostring(child) }
  setmetatable(node, Node)
  node.nodeType = Node.TEXT_NODE
  node.nodeName = "#text"
  node.nodeValue = tostring(child)
  return node
end

local function get_attr_value(attrs, key)
  if not attrs then
    return nil
  end
  if key == "class" then
    return attrs.class or attrs._class
  end
  if key == "for" then
    return attrs["for"] or attrs.for_
  end
  if key:sub(1, 5) == "data-" then
    local data_key = key:sub(6):gsub("-", "_")
    if type(attrs.data) == "table" then
      return attrs.data[data_key]
    end
  end
  return attrs[key]
end

local function parse_simple_selector(token)
  local simple = { tag = "*", id = nil, classes = {}, attrs = {} }
  local i = 1

  local tag = token:match("^[a-zA-Z][%w%-]*")
  if tag then
    simple.tag = tag
    i = #tag + 1
  elseif token:sub(1, 1) == "*" then
    simple.tag = "*"
    i = 2
  end

  while i <= #token do
    local c = token:sub(i, i)
    if c == "#" then
      local id = token:match("^#([%w%-%_]+)", i)
      if id then
        simple.id = id
        i = i + #id + 1
      else
        i = i + 1
      end
    elseif c == "." then
      local cls = token:match("^%.([%w%-%_]+)", i)
      if cls then
        tinsert(simple.classes, cls)
        i = i + #cls + 1
      else
        i = i + 1
      end
    elseif c == "[" then
      local close = token:find("%]", i + 1)
      if close then
        local content = token:sub(i + 1, close - 1)
        local attr, op, val = content:match("^%s*([%w%-%_]+)%s*([%*%^%$]?=)%s*['\"]?(.-)['\"]?%s*$")
        if attr then
          tinsert(simple.attrs, { name = attr, value = val, op = op or "=" })
        else
          local name = content:match("^%s*([%w%-%_]+)%s*$")
          if name then
            tinsert(simple.attrs, { name = name, value = nil, op = "exists" })
          end
        end
        i = close + 1
      else
        i = i + 1
      end
    else
      i = i + 1
    end
  end

  return simple
end

local function split_selector_groups(selector)
  local groups = {}
  local buf = {}
  local in_bracket = false
  local in_quote = nil

  for i = 1, #selector do
    local c = selector:sub(i, i)
    if in_quote then
      if c == in_quote then
        in_quote = nil
      end
      tinsert(buf, c)
    elseif c == "\"" or c == "'" then
      in_quote = c
      tinsert(buf, c)
    elseif c == "[" then
      in_bracket = true
      tinsert(buf, c)
    elseif c == "]" then
      in_bracket = false
      tinsert(buf, c)
    elseif c == "," and not in_bracket then
      local part = tconcat(buf, ""):gsub("^%s+", ""):gsub("%s+$", "")
      if part ~= "" then
        tinsert(groups, part)
      end
      buf = {}
    else
      tinsert(buf, c)
    end
  end

  local last = tconcat(buf, ""):gsub("^%s+", ""):gsub("%s+$", "")
  if last ~= "" then
    tinsert(groups, last)
  end

  return groups
end

local function parse_selector_group(group)
  local tokens = {}
  local buf = {}
  local in_bracket = false
  local in_quote = nil
  local next_combinator = nil
  local current_pseudo = nil
  local current_not = nil
  local i = 1

  while i <= #group do
    local c = group:sub(i, i)
    if in_quote then
      if c == in_quote then
        in_quote = nil
      end
      tinsert(buf, c)
    elseif c == "\"" or c == "'" then
      in_quote = c
      tinsert(buf, c)
    elseif c == "[" then
      in_bracket = true
      tinsert(buf, c)
    elseif c == "]" then
      in_bracket = false
      tinsert(buf, c)
    elseif not in_bracket and c == ":" then
      local pseudo = group:match("^:([%w%-]+)%(([^)]+)%)", i)
      if pseudo then
        local value = group:match("^:[%w%-]+%(([^)]+)%)", i)
        if pseudo == "not" then
          current_not = value
        else
          current_pseudo = { name = pseudo, value = value }
        end
        local len = #pseudo + #value + 3
        for _ = 1, len do
          i = i + 1
        end
        i = i - 1
      else
        local name = group:match("^:([%w%-]+)", i)
        if name then
          current_pseudo = { name = name, value = nil }
          i = i + #name
        end
      end
    elseif not in_bracket and (c == " " or c == ">" or c == "+" or c == "~") then
      local token = tconcat(buf, ""):gsub("^%s+", ""):gsub("%s+$", "")
      if token ~= "" then
        local simple = parse_simple_selector(token)
        simple.pseudo = current_pseudo
        simple.not_selector = current_not
        current_pseudo = nil
        current_not = nil
        tinsert(tokens, { simple = simple, combinator = next_combinator })
        buf = {}
        next_combinator = nil
      end
      if c == ">" then
        next_combinator = ">"
      elseif c == "+" then
        next_combinator = "+"
      elseif c == "~" then
        next_combinator = "~"
      elseif next_combinator ~= ">" then
        next_combinator = " "
      end
      while i + 1 <= #group and group:sub(i + 1, i + 1) == " " do
        i = i + 1
      end
    else
      tinsert(buf, c)
    end
    i = i + 1
  end

  local tail = tconcat(buf, ""):gsub("^%s+", ""):gsub("%s+$", "")
  if tail ~= "" then
    local simple = parse_simple_selector(tail)
    simple.pseudo = current_pseudo
    simple.not_selector = current_not
    tinsert(tokens, { simple = simple, combinator = next_combinator })
  end

  if tokens[1] then
    tokens[1].combinator = nil
  end

  return tokens
end

local function match_simple(node, simple)
  if node.kind ~= "element" then
    return false
  end
  if simple.tag ~= "*" and node.tag ~= simple.tag then
    return false
  end
  if simple.id and (not node.attrs or node.attrs.id ~= simple.id) then
    return false
  end
  for _, cls in ipairs(simple.classes) do
    if not has_class(node.attrs, cls) then
      return false
    end
  end
  if simple.not_selector then
    local not_simple = parse_simple_selector(simple.not_selector)
    if match_simple(node, not_simple) then
      return false
    end
  end
  if simple.pseudo then
    local parent = node.parent
    if simple.pseudo.name == "first-child" then
      if not parent or not parent.children or parent.children[1] ~= node then
        return false
      end
    elseif simple.pseudo.name == "last-child" then
      if not parent or not parent.children or parent.children[#parent.children] ~= node then
        return false
      end
    elseif simple.pseudo.name == "nth-child" then
      local n = tonumber(simple.pseudo.value)
      if not n or not parent or not parent.children or parent.children[n] ~= node then
        return false
      end
    end
  end
  for _, attr in ipairs(simple.attrs) do
    local value = get_attr_value(node.attrs, attr.name)
    if attr.op == "exists" then
      if value == nil or value == false then
        return false
      end
    else
      if value == nil then
        return false
      end
      local s = tostring(value)
      local v = tostring(attr.value)
      if attr.op == "=" and s ~= v then
        return false
      end
      if attr.op == "^=" and s:sub(1, #v) ~= v then
        return false
      end
      if attr.op == "$=" and s:sub(-#v) ~= v then
        return false
      end
      if attr.op == "*=" and not s:find(v, 1, true) then
        return false
      end
    end
  end
  return true
end

local function matches_chain(node, ancestors, chain)
  if not match_simple(node, chain[#chain].simple) then
    return false
  end

  local ancestor_index = #ancestors
  local i = #chain
  while i > 1 do
    local combinator = chain[i].combinator or " "
    local target = chain[i - 1].simple
    if combinator == ">" then
      local parent = ancestors[ancestor_index]
      if not parent or not match_simple(parent, target) then
        return false
      end
      ancestor_index = ancestor_index - 1
    elseif combinator == "+" then
      local parent = ancestors[ancestor_index]
      if not parent or not parent.children then
        return false
      end
      local prev = nil
      for _, c in ipairs(parent.children) do
        if c == node then
          break
        end
        if is_node(c) and c.kind == "element" then
          prev = c
        end
      end
      if not prev or not match_simple(prev, target) then
        return false
      end
    elseif combinator == "~" then
      local parent = ancestors[ancestor_index]
      if not parent or not parent.children then
        return false
      end
      local found = false
      for _, c in ipairs(parent.children) do
        if c == node then
          break
        end
        if is_node(c) and c.kind == "element" and match_simple(c, target) then
          found = true
        end
      end
      if not found then
        return false
      end
    else
      local found = false
      while ancestor_index > 0 do
        if match_simple(ancestors[ancestor_index], target) then
          found = true
          ancestor_index = ancestor_index - 1
          break
        end
        ancestor_index = ancestor_index - 1
      end
      if not found then
        return false
      end
    end
    i = i - 1
  end

  return true
end

local function matches_selector(node, ancestors, selector)
  if selector == "" then
    return false
  end
  local groups = split_selector_groups(selector)
  for _, group in ipairs(groups) do
    local chain = parse_selector_group(group)
    if #chain > 0 and matches_chain(node, ancestors, chain) then
      return true
    end
  end
  return false
end

local function escape_html(value)
  local s = tostring(value)
  s = s:gsub("&", "&amp;")
  s = s:gsub("<", "&lt;")
  s = s:gsub(">", "&gt;")
  s = s:gsub('"', "&quot;")
  s = s:gsub("'", "&#39;")
  return s
end

local function style_to_string(style)
  if type(style) ~= "table" then
    return tostring(style)
  end
  local parts = {}
  for k, v in pairs(style) do
    if v ~= nil and v ~= false then
      local key = tostring(k):gsub("_", "-")
      tinsert(parts, key .. ":" .. tostring(v))
    end
  end
  return tconcat(parts, ";")
end

local function class_to_string(value)
  if type(value) ~= "table" then
    return tostring(value)
  end
  local parts = {}
  for k, v in pairs(value) do
    if type(k) == "number" then
      if v ~= nil and v ~= false then
        tinsert(parts, tostring(v))
      end
    else
      if v then
        tinsert(parts, tostring(k))
      end
    end
  end
  return tconcat(parts, " ")
end

local function attrs_to_string(attrs)
  if type(attrs) ~= "table" then
    return ""
  end
  local parts = {}
  local keys = {}
  for k, _ in pairs(attrs) do
    tinsert(keys, k)
  end
  tsort(keys, function(a, b) return tostring(a) < tostring(b) end)
  for _, k in ipairs(keys) do
    local v = attrs[k]
    local key = k
    if key == "_class" then
      key = "class"
    elseif key == "for_" then
      key = "for"
    elseif key == "className" then
      key = "class"
    elseif key == "strokeWidth" then
      key = "stroke-width"
    elseif key == "strokeLinecap" then
      key = "stroke-linecap"
    elseif key == "strokeLinejoin" then
      key = "stroke-linejoin"
    elseif key == "strokeMiterlimit" then
      key = "stroke-miterlimit"
    elseif key == "strokeDasharray" then
      key = "stroke-dasharray"
    elseif key == "strokeDashoffset" then
      key = "stroke-dashoffset"
    elseif key == "strokeOpacity" then
      key = "stroke-opacity"
    elseif key == "fillOpacity" then
      key = "fill-opacity"
    elseif key == "fillRule" then
      key = "fill-rule"
    elseif key == "clipPath" then
      key = "clip-path"
    elseif key == "clipRule" then
      key = "clip-rule"
    elseif key == "stopColor" then
      key = "stop-color"
    elseif key == "stopOpacity" then
      key = "stop-opacity"
    elseif key == "textAnchor" then
      key = "text-anchor"
    elseif key == "dominantBaseline" then
      key = "dominant-baseline"
    elseif key == "fontFamily" then
      key = "font-family"
    elseif key == "fontSize" then
      key = "font-size"
    elseif key == "viewBox" then
      key = "viewBox"
    elseif key == "xlinkHref" then
      key = "xlink:href"
    end
    if key == "data" and type(v) == "table" then
      local data_keys = {}
      for dk, _ in pairs(v) do
        tinsert(data_keys, dk)
      end
      tsort(data_keys, function(a, b) return tostring(a) < tostring(b) end)
      for _, dk in ipairs(data_keys) do
        local dv = v[dk]
        if dv ~= nil and dv ~= false then
          local dkey = "data-" .. tostring(dk):gsub("_", "-")
          tinsert(parts, string.format(" %s=\"%s\"", dkey, escape_html(dv)))
        end
      end
    elseif v == true then
      tinsert(parts, " " .. tostring(key))
    elseif v ~= nil and v ~= false then
      if key == "style" then
        v = style_to_string(v)
      elseif key == "class" then
        v = class_to_string(v)
      end
      tinsert(parts, string.format(" %s=\"%s\"", tostring(key), escape_html(v)))
    end
  end
  return tconcat(parts, "")
end

local function is_attrs_table(t)
  if type(t) ~= "table" or is_node(t) then
    return false
  end
  for k, _ in pairs(t) do
    if type(k) ~= "number" then
      return true
    end
  end
  return false
end

append_children = function(node, children)
  for _, child in ipairs(children) do
    if child ~= nil and child ~= false then
      if is_node(child) then
        child.parent = node
        tinsert(node.children, child)
      elseif type(child) == "string" or type(child) == "number" then
        local text_node = { __node = true, kind = "text", text = child, parent = node }
        setmetatable(text_node, Node)
        text_node.nodeType = Node.TEXT_NODE
        text_node.nodeName = "#text"
        text_node.nodeValue = tostring(child)
        tinsert(node.children, text_node)
      elseif type(child) == "table" then
        for _, inner in ipairs(child) do
          if inner ~= nil and inner ~= false then
            if is_node(inner) then
              inner.parent = node
              tinsert(node.children, inner)
            else
              local inner_node = { __node = true, kind = "text", text = inner, parent = node }
              setmetatable(inner_node, Node)
              inner_node.nodeType = Node.TEXT_NODE
              inner_node.nodeName = "#text"
              inner_node.nodeValue = tostring(inner)
              tinsert(node.children, inner_node)
            end
          end
        end
      else
        local other_node = { __node = true, kind = "text", text = tostring(child), parent = node }
        setmetatable(other_node, Node)
        other_node.nodeType = Node.TEXT_NODE
        other_node.nodeName = "#text"
        other_node.nodeValue = tostring(child)
        tinsert(node.children, other_node)
      end
    end
  end
end

--- Create an element node.
-- @function element
-- @tparam string tag
-- @tparam[opt] table attrs
-- @tparam[opt] any ... children
-- @treturn table node
function M.element(tag, ...)
  validate_tag(tag)
  local args = { ... }
  local attrs = nil
  local start_idx = 1

  if #args >= 1 and is_attrs_table(args[1]) then
    attrs = args[1]
    start_idx = 2
  end

  local node = {
    __node = true,
    kind = "element",
    tag = tag,
    attrs = attrs,
    children = {},
  }
  setmetatable(node, Node)
  node.nodeType = Node.ELEMENT_NODE
  node.nodeName = tag

  if start_idx <= #args then
    local children = {}
    for i = start_idx, #args do
      tinsert(children, args[i])
    end
    append_children(node, children)
  end

  return node
end

--- Create a text node.
-- @function text
-- @tparam any value
-- @treturn table node
function M.text(value)
  local node = { __node = true, kind = "text", text = value }
  setmetatable(node, Node)
  node.nodeType = Node.TEXT_NODE
  node.nodeName = "#text"
  node.nodeValue = tostring(value)
  return node
end

--- Create a raw (unescaped) node.
-- @function raw
-- @tparam any value
-- @treturn table node
function M.raw(value)
  local node = { __node = true, kind = "raw", text = value }
  setmetatable(node, Node)
  node.nodeType = Node.COMMENT_NODE
  node.nodeName = "#raw"
  node.nodeValue = tostring(value)
  return node
end

--- Create a document fragment node.
-- @function fragment
-- @tparam any ... children
-- @treturn table node
function M.fragment(...)
  local node = { __node = true, kind = "fragment", children = {} }
  setmetatable(node, Node)
  node.nodeType = Node.DOCUMENT_FRAGMENT_NODE
  node.nodeName = "#document-fragment"
  append_children(node, { ... })
  return node
end

local function traverse(node, visit)
  if not is_node(node) then
    return
  end
  if visit(node) == true then
    return true
  end
  if node.children then
    for _, child in ipairs(node.children) do
      if traverse(child, visit) == true then
        return true
      end
    end
  end
  return false
end

local function traverse_with_ancestors(node, ancestors, visit)
  if not is_node(node) then
    return
  end
  if visit(node, ancestors) == true then
    return true
  end

  local added = false
  if node.kind == "element" then
    tinsert(ancestors, node)
    added = true
  end

  if node.children then
    for _, child in ipairs(node.children) do
      if traverse_with_ancestors(child, ancestors, visit) == true then
        if added then
          tremove(ancestors)
        end
        return true
      end
    end
  end

  if added then
    tremove(ancestors)
  end

  return false
end

local render_node

function Node:getElementById(id)
  local result = nil
  traverse(self, function(n)
    if n.kind == "element" and n.attrs and n.attrs.id == id then
      result = n
      return true
    end
    return false
  end)
  return result
end

--- Find the first matching element by CSS selector.
-- @function Node:querySelector
-- @tparam string selector
-- @treturn table|nil

--- Find all matching elements by CSS selector.
-- @function Node:querySelectorAll
-- @tparam string selector
-- @treturn table

--- DOM-style traversal helpers.
-- @function Node:parentNode
-- @treturn table|nil

function Node:getElementsByClassName(class_name)
  local results = {}
  traverse(self, function(n)
    if n.kind == "element" and has_class(n.attrs, class_name) then
      tinsert(results, n)
    end
    return false
  end)
  return results
end

function Node:getElementsByTagName(tag)
  local results = {}
  traverse(self, function(n)
    if n.kind == "element" and n.tag == tag then
      tinsert(results, n)
    end
    return false
  end)
  return results
end

--- Find the first matching element by CSS selector.
-- @tparam string selector
-- @treturn table|nil
function Node:querySelector(selector)
  local result = nil
  traverse_with_ancestors(self, {}, function(n, ancestors)
    if matches_selector(n, ancestors, selector) then
      result = n
      return true
    end
    return false
  end)
  return result
end

--- Find all matching elements by CSS selector.
-- @tparam string selector
-- @treturn table
function Node:querySelectorAll(selector)
  local results = {}
  traverse_with_ancestors(self, {}, function(n, ancestors)
    if matches_selector(n, ancestors, selector) then
      tinsert(results, n)
    end
    return false
  end)
  return results
end

local function is_simple_selector_string(selector)
  return not selector:find("[%s>,]")
end

function Node:matches(selector)
  if not is_simple_selector_string(selector) then
    return false
  end
  local simple = parse_simple_selector(selector)
  return match_simple(self, simple)
end

function Node:closest(selector)
  if not is_simple_selector_string(selector) then
    return nil
  end
  local simple = parse_simple_selector(selector)
  local current = self
  while current do
    if match_simple(current, simple) then
      return current
    end
    current = current.parent
  end
  return nil
end

function Node:contains(target)
  local found = false
  traverse(self, function(n)
    if n == target then
      found = true
      return true
    end
    return false
  end)
  return found
end

--- Append a child node.
-- @tparam any child
-- @treturn table|nil
function Node:appendChild(child)
  if not self.children then
    self.children = {}
  end
  local node = normalize_child(child)
  if node then
    node.parent = self
    tinsert(self.children, node)
  end
  return node
end

--- Remove a child node.
-- @tparam table child
-- @treturn table|nil
function Node:removeChild(child)
  if not self.children then
    return nil
  end
  for i, c in ipairs(self.children) do
    if c == child then
      tremove(self.children, i)
      c.parent = nil
      return c
    end
  end
  return nil
end

function Node:replaceChild(new_child, old_child)
  if not self.children then
    return nil
  end
  for i, c in ipairs(self.children) do
    if c == old_child then
      local node = normalize_child(new_child)
      if node then
        node.parent = self
        self.children[i] = node
      else
        tremove(self.children, i)
      end
      old_child.parent = nil
      return old_child
    end
  end
  return nil
end

local function clone_node(node, deep)
  if not is_node(node) then
    return nil
  end
  local copy = { __node = true, kind = node.kind }
  setmetatable(copy, Node)
  if node.kind == "element" then
    copy.tag = node.tag
    if node.attrs then
      local attrs = {}
      for k, v in pairs(node.attrs) do
        if type(v) == "table" then
          local t = {}
          for k2, v2 in pairs(v) do
            t[k2] = v2
          end
          attrs[k] = t
        else
          attrs[k] = v
        end
      end
      copy.attrs = attrs
    end
    copy.children = {}
    if deep then
      for _, child in ipairs(node.children or {}) do
        local cloned = clone_node(child, true)
        if cloned then
          cloned.parent = copy
          tinsert(copy.children, cloned)
        end
      end
    end
  elseif node.kind == "text" or node.kind == "raw" then
    copy.text = node.text
  elseif node.kind == "fragment" then
    copy.children = {}
    if deep then
      for _, child in ipairs(node.children or {}) do
        local cloned = clone_node(child, true)
        if cloned then
          cloned.parent = copy
          tinsert(copy.children, cloned)
        end
      end
    end
  end
  return copy
end

function Node:cloneNode(deep)
  return clone_node(self, deep == true)
end

function Node:getAttribute(name)
  return get_attr_value(self.attrs, name)
end

function Node:setAttribute(name, value)
  local attrs = ensure_attrs(self)
  if name == "class" or name == "_class" then
    attrs.class = value
    return
  end
  if name == "for" or name == "for_" then
    attrs["for"] = value
    return
  end
  if name:sub(1, 5) == "data-" then
    local key = name:sub(6):gsub("-", "_")
    attrs.data = attrs.data or {}
    attrs.data[key] = value
    return
  end
  attrs[name] = value
end

function Node:removeAttribute(name)
  if not self.attrs then
    return
  end
  if name == "class" or name == "_class" then
    self.attrs.class = nil
    self.attrs._class = nil
    return
  end
  if name == "for" or name == "for_" then
    self.attrs["for"] = nil
    self.attrs.for_ = nil
    return
  end
  if name:sub(1, 5) == "data-" then
    local key = name:sub(6):gsub("-", "_")
    if self.attrs.data then
      self.attrs.data[key] = nil
    end
    return
  end
  self.attrs[name] = nil
end

function Node:addClass(...)
  local attrs = ensure_attrs(self)
  local list = class_list_from_attrs(attrs)
  local set = {}
  for _, c in ipairs(list) do
    set[c] = true
  end
  for i = 1, select("#", ...) do
    local cls = select(i, ...)
    if cls and not set[cls] then
      tinsert(list, tostring(cls))
      set[cls] = true
    end
  end
  set_class_list(attrs, list)
end

function Node:removeClass(...)
  local attrs = ensure_attrs(self)
  local list = class_list_from_attrs(attrs)
  local remove = {}
  for i = 1, select("#", ...) do
    local cls = select(i, ...)
    if cls then
      remove[tostring(cls)] = true
    end
  end
  local kept = {}
  for _, c in ipairs(list) do
    if not remove[c] then
      tinsert(kept, c)
    end
  end
  set_class_list(attrs, kept)
end

function Node:toggleClass(cls, force)
  local attrs = ensure_attrs(self)
  local list = class_list_from_attrs(attrs)
  local set = {}
  for _, c in ipairs(list) do
    set[c] = true
  end
  local exists = set[cls] == true
  local should_add = force
  if should_add == nil then
    should_add = not exists
  end
  if should_add then
    if not exists then
      tinsert(list, tostring(cls))
    end
  else
    local kept = {}
    for _, c in ipairs(list) do
      if c ~= cls then
        tinsert(kept, c)
      end
    end
    list = kept
  end
  set_class_list(attrs, list)
  return should_add
end

function Node:hasClass(cls)
  return has_class(self.attrs, cls)
end

function Node:classList()
  local node = self
  return {
    add = function(_, ...) return node:addClass(...) end,
    remove = function(_, ...) return node:removeClass(...) end,
    toggle = function(_, cls, force) return node:toggleClass(cls, force) end,
    contains = function(_, cls) return node:hasClass(cls) end,
  }
end

function Node:parentNode()
  return self.parent
end

function Node:childNodes()
  return self.children or {}
end

function Node:firstChild()
  return self.children and self.children[1] or nil
end

function Node:lastChild()
  return self.children and self.children[#self.children] or nil
end

function Node:nextSibling()
  local parent = self.parent
  if not parent or not parent.children then
    return nil
  end
  for i, c in ipairs(parent.children) do
    if c == self then
      return parent.children[i + 1]
    end
  end
  return nil
end

function Node:previousSibling()
  local parent = self.parent
  if not parent or not parent.children then
    return nil
  end
  for i, c in ipairs(parent.children) do
    if c == self then
      return parent.children[i - 1]
    end
  end
  return nil
end

local function collect_text(node, parts)
  if not is_node(node) then
    return
  end
  if node.kind == "text" or node.kind == "raw" then
    tinsert(parts, tostring(node.text))
    return
  end
  for _, child in ipairs(node.children or {}) do
    collect_text(child, parts)
  end
end

function Node:textContent(value)
  if value == nil then
    local parts = {}
    collect_text(self, parts)
    return tconcat(parts, "")
  end
  if self.kind == "text" or self.kind == "raw" then
    self.text = value
    self.nodeValue = tostring(value)
    return
  end
  self.children = {}
  local node = normalize_child(value)
  if node then
    node.parent = self
    tinsert(self.children, node)
  end
end

function Node:innerHTML(value)
  if value == nil then
    if self.kind == "text" then
      return escape_html(self.text)
    elseif self.kind == "raw" then
      return tostring(self.text)
    end
    local parts = {}
    for _, child in ipairs(self.children or {}) do
      tinsert(parts, render_node(child))
    end
    return tconcat(parts, "")
  end
  if self.kind == "text" or self.kind == "raw" then
    self.text = value
    self.nodeValue = tostring(value)
    return
  end
  self.children = {}
  local raw_node = M.raw(value)
  raw_node.parent = self
  tinsert(self.children, raw_node)
end

function Node:outerHTML()
  return render_node(self)
end

function Node:toString()
  return render_node(self)
end

function Node:style()
  local attrs = ensure_attrs(self)
  if type(attrs.style) ~= "table" then
    attrs.style = to_style_table(attrs.style)
  end
  return attrs.style
end

function Node:dataset()
  local attrs = ensure_attrs(self)
  if type(attrs.data) ~= "table" then
    attrs.data = {}
  end
  return attrs.data
end

local function ensure_event_table(node)
  if not node.__events then
    node.__events = {}
  end
  return node.__events
end

function Node:addEventListener(event, handler)
  local events = ensure_event_table(self)
  events[event] = events[event] or {}
  tinsert(events[event], handler)
end

function Node:removeEventListener(event, handler)
  if not self.__events or not self.__events[event] then
    return
  end
  if handler == nil then
    self.__events[event] = nil
    return
  end
  local list = self.__events[event]
  for i, fn in ipairs(list) do
    if fn == handler then
      tremove(list, i)
      break
    end
  end
end

function Node:dispatchEvent(event, payload)
  if not self.__events or not self.__events[event] then
    return
  end
  for _, fn in ipairs(self.__events[event]) do
    local ok, err = pcall(fn, payload)
    if not ok then
      io.stderr:write("Event error: " .. tostring(err) .. "\n")
    end
  end
end

local function indent_lines(s, prefix)
  return s:gsub("([^\n]+)", prefix .. "%1")
end

local function has_element_children(node)
  for _, child in ipairs(node.children or {}) do
    if is_node(child) and (child.kind == "element" or child.kind == "fragment") then
      return true
    end
  end
  return false
end

render_node = function(node, opts, depth)
  if type(node) == "string" or type(node) == "number" then
    return escape_html(node)
  end
  if not is_node(node) then
    return ""
  end

  opts = opts or {}
  depth = depth or 0
  local pretty = opts.pretty == true
  local indent = opts.indent or "  "
  local newline = opts.newline or "\n"

  if node.kind == "text" then
    node.nodeValue = tostring(node.text)
    return escape_html(node.text)
  end
  if node.kind == "raw" then
    node.nodeValue = tostring(node.text)
    return tostring(node.text)
  end
  if node.kind == "fragment" then
    local parts = {}
    local sep = pretty and newline or ""
    for _, child in ipairs(node.children) do
      tinsert(parts, render_node(child, opts, depth))
    end
    return tconcat(parts, sep)
  end

  if node.kind == "element" then
    local attrs = attrs_to_string(node.attrs)
    if void_elements[node.tag] and #node.children == 0 then
      local output = "<" .. node.tag .. attrs .. ">"
      if depth == 0 and node.tag == "html" and opts.doctype ~= false then
        local prefix = "<!doctype html>"
        if pretty then
          return prefix .. newline .. output
        end
        return prefix .. output
      end
      return output
    end

    if not pretty then
      local parts = { "<" .. node.tag .. attrs .. ">" }
      for _, child in ipairs(node.children) do
        tinsert(parts, render_node(child, opts, depth + 1))
      end
      tinsert(parts, "</" .. node.tag .. ">")
      local output = tconcat(parts, "")
      if depth == 0 and node.tag == "html" and opts.doctype ~= false then
        return "<!doctype html>" .. output
      end
      return output
    end

    if #node.children == 0 then
      local output = "<" .. node.tag .. attrs .. "></" .. node.tag .. ">"
      if depth == 0 and node.tag == "html" and opts.doctype ~= false then
        return "<!doctype html>" .. newline .. output
      end
      return output
    end

    if not has_element_children(node) then
      local parts = { "<" .. node.tag .. attrs .. ">" }
      for _, child in ipairs(node.children) do
        tinsert(parts, render_node(child, opts, depth + 1))
      end
      tinsert(parts, "</" .. node.tag .. ">")
      local output = tconcat(parts, "")
      if depth == 0 and node.tag == "html" and opts.doctype ~= false then
        return "<!doctype html>" .. newline .. output
      end
      return output
    end

    local parts = { "<" .. node.tag .. attrs .. ">" }
    tinsert(parts, newline)
    for idx, child in ipairs(node.children) do
      local rendered = render_node(child, opts, depth + 1)
      local indented = indent_lines(rendered, indent:rep(depth + 1))
      tinsert(parts, indented)
      if idx < #node.children then
        tinsert(parts, newline)
      end
    end
    tinsert(parts, newline .. indent:rep(depth) .. "</" .. node.tag .. ">")
    local output = tconcat(parts, "")
    if depth == 0 and node.tag == "html" and opts.doctype ~= false then
      return "<!doctype html>" .. newline .. output
    end
    return output
  end

  return ""
end

--- Render a node to HTML.
-- @function render
-- @tparam table node
-- @tparam[opt] table opts
-- @treturn string
function M.render(node, opts)
  return render_node(node, opts, 0)
end

--- Render a node to HTML (pretty).
-- @function renderPretty
-- @tparam table node
-- @tparam[opt] table opts
-- @treturn string
function M.renderPretty(node, opts)
  opts = opts or {}
  opts.pretty = true
  return render_node(node, opts, 0)
end

return M
