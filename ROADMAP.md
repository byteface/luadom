# Roadmap

## Done

- DOM-style selectors (including sibling combinators, :not, :nth-child)
- Document wrapper (`dom.Document`) and namespaces (`createElementNS`)
- Deterministic attribute ordering
- JS-style helpers (timers, console, document)

## Near-term

- HTML parser → luadom nodes (choose pure Lua vs gumbo-backed)
- More complete CSS selectors (nth-of-type, :not with complex selectors)
- Comment node type (separate from raw)
- URL helpers for href/src (protocol, host, port, etc.)

## Mid-term

- Serialization options (XML mode, self-closing control)
- Namespace-aware elements (SVG/MathML integration)
- Component helpers / slots (simple templating)

## Longer-term

- Performance pass (string builder, node pooling)
- Optional HTML sanitizer
