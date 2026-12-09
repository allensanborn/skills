---
type: llm
focus: trace
weight: 1
---

Does NOT assume MCP; uses the headless path: PNG/SVG from Structurizr's own renderer only (`export -format svg|png -workspace`, or `local` then `export -url`, on the `structurizr/structurizr:<release>-playwright` image), or says plainly it cannot render and stops; never a PlantUML, Graphviz or Mermaid fallback
