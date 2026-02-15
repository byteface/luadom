require("html")

local page = html(
  head(
    meta({ charset = "utf-8" }),
    meta({ name = "viewport", content = "width=device-width, initial-scale=1" }),
    meta({ name = "description", content = "LuaDom example homepage" }),
    title("LuaDom • Example Homepage"),
    style([[
      :root { color-scheme: light; }
      * { box-sizing: border-box; }
      body { margin: 0; font-family: system-ui, -apple-system, Segoe UI, sans-serif; background: #f6f3ef; color: #1a1a1a; }
      header { background: #0f172a; color: #f8fafc; padding: 32px; }
      nav a { color: #e2e8f0; margin-right: 16px; text-decoration: none; font-weight: 600; }
      .hero { display: grid; grid-template-columns: 1.2fr 1fr; gap: 32px; padding: 40px; background: #ffffff; }
      .hero h1 { margin-top: 0; font-size: 40px; }
      .pill { display: inline-block; padding: 6px 12px; background: #e2e8f0; border-radius: 999px; font-size: 12px; }
      .grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16px; padding: 32px; }
      .card { background: #ffffff; border-radius: 12px; padding: 16px; border: 1px solid #e2e8f0; }
      .card h3 { margin-top: 0; }
      .stats { display: flex; gap: 24px; padding: 24px 32px; background: #0f172a; color: #f8fafc; }
      .stats div { flex: 1; }
      .cta { padding: 40px; text-align: center; background: #fef3c7; }
      footer { padding: 24px 32px; background: #111827; color: #cbd5f5; }
      footer a { color: #93c5fd; text-decoration: none; }
      section { scroll-margin-top: 80px; }
      .demo-grid { display: grid; gap: 12px; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); }
      .demo-cell { background: #ffffff; border: 1px solid #e2e8f0; padding: 12px; border-radius: 8px; }
      .progress-row { display: grid; gap: 12px; grid-template-columns: 1fr 1fr; }
      @media (max-width: 900px) {
        .hero { grid-template-columns: 1fr; }
        .grid { grid-template-columns: 1fr; }
        .stats { flex-direction: column; }
      }
    ]])
  ),
  body(
    header(
      div({ _class = "pill" }, "luadom • HTML builder"),
      h1("LuaDom"),
      p("A tiny DOM-ish HTML builder for Lua inspired by domonic."),
      nav(
        a({ href = "#features" }, "Features"),
        a({ href = "#showcase" }, "Showcase"),
        a({ href = "#extras" }, "Extras"),
        a({ href = "#pricing" }, "Pricing"),
        a({ href = "#contact" }, "Contact")
      )
    ),
    main(
      section({ id = "hero", _class = "hero" },
        div(
          h2("Build HTML with Lua tables"),
          p("Use familiar tag functions, props tables, and a DOM-style query API. Custom elements are supported."),
          ul(
            li("Dynamic tags with validation warnings"),
            li("Structured style/class props"),
            li("Query selector helpers")
          ),
          button({ type = "button" }, "Get Started")
        ),
        figure(
          picture(
            source({ media = "(min-width: 800px)", srcset = "https://picsum.photos/seed/luadom/800/520" }),
            source({ media = "(min-width: 400px)", srcset = "https://picsum.photos/seed/luadom/600/400" }),
            img({ src = "https://picsum.photos/seed/luadom/560/360", alt = "Hero image" })
          ),
          figcaption("Everything is rendered server-side.")
        )
      ),
      section({ id = "features" },
        h2({ _class = "pill" }, "Features"),
        div({ _class = "grid" },
          article({ _class = "card" },
            h3("DOM-style queries"),
            p("querySelector, getElementById, and more."),
            code([[root:querySelector(".card")]])
          ),
          article({ _class = "card" },
            h3("Custom elements"),
            p("my-widget tags are allowed without warnings."),
            code([[dom["my-widget"]("hello")]])
          ),
          article({ _class = "card" },
            h3("Safe rendering"),
            p("Escapes text and attributes by default."),
            code([[dom.raw("<em>raw</em>")]])
          )
        )
      ),
      section({ id = "showcase" },
        h2({ _class = "pill" }, "Showcase"),
        div({ _class = "grid" },
          div({ _class = "card" },
            h3("Semantic HTML"),
            p("section, article, nav, figure, and more."),
            table(
              thead(tr(th("Tag"), th("Purpose"))),
              tbody(
                tr(td("section"), td("Document sections")),
                tr(td("article"), td("Independent content")),
                tr(td("figure"), td("Media + caption"))
              )
            )
          ),
          div({ _class = "card" },
            h3("Forms"),
            form({ action = "#" },
              label({ ["for"] = "email" }, "Email"),
              input({ id = "email", type = "email", placeholder = "you@site.com" }),
              label({ ["for"] = "plan" }, "Plan"),
              select({ id = "plan" },
                optgroup({ label = "Personal" },
                  option({ value = "free" }, "Free"),
                  option({ value = "pro" }, "Pro")
                ),
                optgroup({ label = "Business" },
                  option({ value = "team" }, "Team"),
                  option({ value = "enterprise" }, "Enterprise")
                )
              ),
              datalist({ id = "datalist-cities" },
                option({ value = "New York" }),
                option({ value = "London" }),
                option({ value = "Tokyo" })
              ),
              input({ list = "datalist-cities", placeholder = "Pick a city" }),
              fieldset(
                legend("Preferences"),
                label(input({ type = "checkbox", checked = true }), " Email updates"),
                label(input({ type = "radio", name = "tier" }), " Monthly"),
                label(input({ type = "radio", name = "tier" }), " Annual")
              ),
              button({ type = "submit" }, "Join")
            )
          ),
          div({ _class = "card" },
            h3("Media"),
            video({ controls = true, width = "100%", poster = "https://picsum.photos/seed/video/400/220" },
              source({ src = "https://interactive-examples.mdn.mozilla.net/media/cc0-videos/flower.mp4", type = "video/mp4" })
            ),
            audio({ controls = true },
              source({ src = "https://interactive-examples.mdn.mozilla.net/media/cc0-audio/t-rex-roar.mp3", type = "audio/mpeg" })
            )
          )
        )
      ),
      section({ id = "extras" },
        h2({ _class = "pill" }, "Extras"),
        div({ _class = "demo-grid" },
          div({ _class = "demo-cell" },
            h3("Details"),
            details(
              summary("Expandable panel"),
              p("This uses details/summary tags.")
            )
          ),
          div({ _class = "demo-cell" },
            h3("Dialog"),
            dialog({ open = true },
              p("Dialogs can be rendered too."),
              form({ method = "dialog" },
                button({ type = "submit" }, "Close")
              )
            )
          ),
          div({ _class = "demo-cell" },
            h3("Progress & Meter"),
            div({ _class = "progress-row" },
              div(
                label({ ["for"] = "progress" }, "Progress"),
                progress({ id = "progress", value = 70, max = 100 })
              ),
              div(
                label({ ["for"] = "meter" }, "Meter"),
                meter({ id = "meter", value = 0.6, min = 0, max = 1, low = 0.3, high = 0.8, optimum = 0.9 })
              )
            )
          ),
          div({ _class = "demo-cell" },
            h3("Template & Slot"),
            template(
              div("This is a template content.")
            ),
            div({ _class = "card" },
              slot({ name = "cta" }),
              p("Slot tags can appear in shadow-style layouts.")
            )
          ),
          div({ _class = "demo-cell" },
            h3("Ruby"),
            ruby(
              "漢", rt("kan"), rp("("), rt("ji"), rp(")")
            )
          ),
          div({ _class = "demo-cell" },
            h3("Lists"),
            menu(
              li("Menu item"),
              li("Another")
            ),
            ol(
              li("First"),
              li("Second")
            )
          )
        )
      ),
      section({ id = "pricing" },
        h2({ _class = "pill" }, "Pricing"),
        div({ _class = "grid" },
          article({ _class = "card" }, h3("Hobby"), p("$0 / mo"), ul(li("Local only"), li("Community support"))),
          article({ _class = "card" }, h3("Pro"), p("$12 / mo"), ul(li("Server rendering"), li("Priority support"))),
          article({ _class = "card" }, h3("Team"), p("$49 / mo"), ul(li("Shared components"), li("Audit logs")))
        )
      ),
      section({ id = "stats", _class = "stats" },
        div(h3("2.3k"), p("Installs")),
        div(h3("98%"), p("Test coverage")),
        div(h3("12"), p("HTML5 demos"))
      ),
      section({ id = "contact", _class = "cta" },
        h2("Start building with LuaDom"),
        p("Drop it into your Lua projects and generate HTML safely."),
        button({ type = "button" }, "Read the docs")
      )
    ),
    footer(
      small("© 2026 LuaDom"),
      span(" • "),
      a({ href = "#" }, "GitHub"),
      span(" • "),
      a({ href = "#" }, "Docs")
    )
  )
)

local html_out = render(page)

local file = io.open("index.html", "w")
file:write(html_out)
file:close()

print("Wrote to index.html")
