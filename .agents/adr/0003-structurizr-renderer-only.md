# drawing-c4-diagrams: images come only from Structurizr's own renderer

Decided 2026-12-06 by the maintainer, tracked in bead `skills-rkw`.

## Decision

Every PNG and SVG the skill produces comes from Structurizr's own renderer: `structurizr/structurizr local` serves the workspace, and `export -format svg|png -url http://<local>:8080/workspace/1/diagrams` runs from the pinned `<release>-playwright` image (`$IMG`). The skill never renders an image with PlantUML, Graphviz or Mermaid, not even as a fallback. If that renderer can't run, the skill says so plainly and stops; at Tier 0 it points the user at `playground.structurizr.com`. Mermaid stays allowed only as an inline text preview in chat or a Tier 0 paste-in, never written to `exports/` or committed.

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
