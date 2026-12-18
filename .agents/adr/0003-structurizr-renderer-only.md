# drawing-c4-diagrams: images come only from Structurizr's own renderer

Decided 2026-12-06 by the maintainer, tracked in bead `skills-rkw`. Amended 2026-12-07: direct `export -workspace` is allowed too (see Amendment). Scoped 2026-12-17 by [ADR 0004](0004-likec4-backend.md): this rule governs the Structurizr backend; the LikeC4 backend renders from its own model under the same never-hand-draw rules.

## Decision

Every PNG and SVG the skill produces comes from Structurizr's own renderer: `structurizr/structurizr local` serves the workspace, and `export -format svg|png -url http://<local>:8080/workspace/1/diagrams` runs from the pinned `<release>-playwright` image (`$IMG`). The skill never renders an image with PlantUML, Graphviz or Mermaid, not even as a fallback. If that renderer can't run, the skill says so plainly and stops; at Tier 0 it points the user at `playground.structurizr.com`. Mermaid stays allowed only as an inline text preview in chat or a Tier 0 paste-in, never written to `exports/` or committed.

## Amendment (2026-12-07)

`export -format svg|png -workspace workspace.dsl` on the same `-playwright` image is also Structurizr's own renderer, and it is the default headless path: no server to start, and on the same workspace it produced the same files (view-key names, all 9 AWS icons embedded) as `local` plus `export -url`. The render test and `docs/architecture/README.md` already use it. `local` plus `export -url` stays the path when the user has saved a manual layout in `local` or needs `perspectives`, which only that path draws. The never-PlantUML, Graphviz or Mermaid rule is unchanged.

## Why

- PlantUML's layout is far worse than Structurizr's Dagre layout on anything dense, so a fallback produced diagrams the skill's own render-and-look pass would reject.
- PlantUML SVGs carry a `<?plantuml ...?>` processing instruction that some hosts reject.
- A silent fallback hides that the preferred renderer failed. Stopping and saying so lets the user fix Docker or the image instead of committing worse images.

## Consequences

- `PLANTUML_IMG` and its pin are removed from `SKILL.md`, `ci/check.sh` and the Dagger module; `MERMAID_IMG` goes too, since the render test no longer renders Mermaid.
- `evals/render/test.sh` keeps only the Structurizr SVG export check (installed-theme icons embed).
- Eval `drawing-c4-diagrams-6` now requires the Structurizr renderer or a plain statement that it can't render, never a PlantUML fallback.
- `docs/architecture` drops the PlantUML and mermaid-cli containers.
- Supersedes the PlantUML fallback described in the earlier recipe; ADR 0001's Mermaid preview in the MCP inner loop is unchanged.
