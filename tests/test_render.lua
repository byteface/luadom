local dom = require("luadom")

local function assert_eq(actual, expected, label)
  if actual ~= expected then
    error((label or "assert_eq failed") .. "\nexpected: " .. tostring(expected) .. "\nactual:   " .. tostring(actual))
  end
end

local function run()
  dom.setTagValidation("off")

  -- basic render
  local node = dom.div("hello")
  assert_eq(dom.render(node), "<div>hello</div>", "basic render")

  -- attributes + escaping (attribute order is not guaranteed)
  local node2 = dom.span({ id = "x", title = "a & b" }, "<tag>")
  local out2 = dom.render(node2)
  if not out2:find("<span ") or not out2:find("id=\"x\"") or not out2:find("title=\"a &amp; b\"") or not out2:find(">&lt;tag&gt;</span>") then
    error("attrs + escaping\nexpected attributes id/title and escaped text\nactual:   " .. out2)
  end

  -- class list + style table
  local node3 = dom.div({ class = { "a", "b" }, style = { padding = "4px", background_color = "#fff" } })
  local out3 = dom.render(node3)
  if not out3:find("class=\"a b\"") then
    error("class list not rendered correctly: " .. out3)
  end
  if not out3:find("style=\"", 1, true) or not out3:find("padding:4px", 1, true) or not out3:find("background-color:#fff", 1, true) then
    error("style table not rendered correctly: " .. out3)
  end

  -- void element
  local img = dom.img({ src = "x.png", alt = "x" })
  local out_img = dom.render(img)
  if not out_img:find("<img ", 1, true) or not out_img:find("src=\"x.png\"", 1, true) or not out_img:find("alt=\"x\"", 1, true) then
    error("void element\nexpected: <img ... src=... alt=...>\nactual:   " .. out_img)
  end

  -- fragment
  local frag = dom.fragment(dom.span("a"), dom.span("b"))
  assert_eq(dom.render(frag), "<span>a</span><span>b</span>", "fragment")

  -- pretty render
  local pretty = dom.renderPretty(dom.div(dom.span("a"), dom.span("b")))
  if not pretty:find("\n", 1, true) or not pretty:find("<div", 1, true) then
    error("pretty render failed: " .. pretty)
  end

  -- smoke: all standard tags render
  local standard_tags = {
    "a","abbr","address","area","article","aside","audio","b","base","bdi","bdo",
    "blockquote","body","br","button","canvas","caption","cite","code","col","colgroup",
    "data","datalist","dd","del","details","dfn","dialog","div","dl","dt","em","embed",
    "fieldset","figcaption","figure","footer","form","h1","h2","h3","h4","h5","h6",
    "head","header","hgroup","hr","html","i","iframe","img","input","ins","kbd","label",
    "legend","li","link","main","map","mark","menu","meta","meter","nav","noscript",
    "object","ol","optgroup","option","output","p","picture","pre","progress","q","rp",
    "rt","ruby","s","samp","script","section","select","slot","small","source","span",
    "strong","style","sub","summary","sup","table","tbody","td","template","textarea",
    "tfoot","th","thead","time","title","tr","track","u","ul","var","video","wbr","svg","math",
  }

  for _, tag in ipairs(standard_tags) do
    local node = dom[tag]({ id = "x", class = "t" }, "ok")
    local out = dom.render(node)
    if not out:find("<" .. tag, 1, true) then
      error("tag did not render: " .. tag)
    end
  end

  -- complex examples
  local video_node = dom.video({
    controls = true,
    autoplay = true,
    muted = true,
    loop = true,
    playsinline = true,
    preload = "metadata",
    poster = "poster.jpg",
    width = 640,
    height = 360,
  },
    dom.source({ src = "movie.mp4", type = "video/mp4" }),
    dom.track({ kind = "captions", src = "captions.vtt", srclang = "en", label = "English" })
  )
  local video_out = dom.render(video_node)
  if not video_out:find("<video", 1, true) or not video_out:find("controls", 1, true) or not video_out:find("<source", 1, true) then
    error("video render failed: " .. video_out)
  end

  local iframe_node = dom.iframe({
    src = "https://example.com",
    width = "100%",
    height = "400",
    loading = "lazy",
    referrerpolicy = "no-referrer",
    allow = "fullscreen",
    sandbox = "allow-scripts allow-same-origin",
    title = "Demo iframe",
  })
  local iframe_out = dom.render(iframe_node)
  if not iframe_out:find("<iframe", 1, true) or not iframe_out:find("sandbox", 1, true) then
    error("iframe render failed: " .. iframe_out)
  end

  -- non-standard/custom tag should still render
  local portal_node = dom.portal({ id = "p1", hidden = true }, "Portal content")
  local portal_out = dom.render(portal_node)
  if not portal_out:find("<portal", 1, true) then
    error("portal render failed: " .. portal_out)
  end

  return true
end

return run
