# JS Module

`require("js")` provides server-side helpers.

- Timers: `setTimeout`, `setInterval`, `clearTimeout`, `clearInterval`
- Console: `console.log`, `console.warn`, `console.error`
- Document helpers: `document.createElement`, `createTextNode`, `createDocumentFragment`, `createComment`, `createHTMLDocument`

Example:

```lua
local js = require("js")

js.setTimeout(function() print("hi") end, 10)
js.console.log("hello")
local el = js.document.createElement("div")
```
