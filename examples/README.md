# Examples

All examples assume you are running from the project root.

## Prerequisites (LuaRocks)

Some examples require LuaRocks to install dependencies.

macOS (Homebrew):

```sh
brew install lua
brew install luarocks
```

Linux/Unix:

Use the official LuaRocks install instructions (tarball build) from their site.

Windows:

Use the official LuaRocks Windows installer instructions.

Reference links:

```text
https://luarocks.org/
https://formulae.brew.sh/formula/luarocks
https://github.com/luarocks/luarocks/wiki/Installation-instructions-for-Windows/91bc512e3f7298e27ad1a8cbfab4c5075adf1187
```

## Basic

```sh
lua examples/basic.lua
```

## Hello World

```sh
lua examples/helloworld.lua
```

## Data Table

```sh
lua examples/data-table.lua
```

## JS + DOM Traversal

```sh
lua examples/js_dom_traversal.lua
```

## DOM Methods (Mutation)

```sh
lua examples/dom_methods.lua
```

## Events + Style/Dataset

```sh
lua examples/events_and_dom.lua
```

## Advanced Selectors

```sh
lua examples/selector_advanced.lua
```

## Document Class

```sh
lua examples/document_class.lua
```

## SVG Basic

```sh
lua examples/svg_basic.lua
```

## SVG Logo

```sh
lua examples/svg_logo.lua
```

## Homepage (Showcase)

```sh
lua examples/homepage.lua
```

## Partial Update (LuaSocket)

Install dependency:

```sh
luarocks install luasocket
```

Run:

```sh
lua examples/partial_update.lua
```

Open: http://127.0.0.1:8090

Click the button to fetch a server-rendered HTML fragment and update the page.

## Server (LuaSocket)

Install dependency:

```sh
luarocks install luasocket
```

Run:

```sh
lua examples/server_luasocket.lua
```

Open: http://127.0.0.1:8080

## Server (lua-http)

Install dependency:

```sh
luarocks install http
```

Run:

```sh
lua examples/server_lua_http.lua
```

Open: http://127.0.0.1:8081

## Server (Lapis)

Install dependency:

```sh
luarocks install lapis
```

Run (default dev server):

```sh
lapis server
```

Open: http://127.0.0.1:8080

Note: Lapis expects `server_lapis.lua` to be required by your app. You can point `LAPIS_APP` to it:

```sh
LAPIS_APP=examples.server_lapis lapis server
```
