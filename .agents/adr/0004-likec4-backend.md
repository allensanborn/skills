# drawing-c4-diagrams: LikeC4 as a second renderer backend

Decided 2026-12-17 by the maintainer. Narrows [ADR 0003](0003-structurizr-renderer-only.md) to the Structurizr backend; everything else in 0003 stands.

## Context

The skill's value is the modeling and the grill: pinning audience, scope, boundaries and abstraction level, then holding one model that every view comes from. ADR 0003's rule, that images come only from Structurizr's own renderer, protects that single model from hand-drawn copies that drift.

Some users want the model as an interactive site rather than images in a README: click from the system context into containers and components, step through a runtime flow, publish the result as static pages. Structurizr's static outputs do not serve that well:

- Its SVG exports carry generated ids (`j_11`, `v-100`) rather than model ids, so a page cannot reliably attach behaviour to an element.
- Perspectives and filtered views, the natural way to overlay a concern, appear only in a running `local` server, never in an export (see `references/runtime-and-mcp.md`).
- The `local` server is not a static site, so it cannot be published to GitHub Pages.

Under ADR 0003 the only options were to stop, or to hand-build a viewer with another diagram library, which is exactly the drift ADR 0003 exists to prevent.

## Decision

The skill has two renderer backends behind one modeling workflow:

| Backend | Pick it when | Model file | Validate | Render |
| --- | --- | --- | --- | --- |
| **Structurizr** (default) | Images for docs, READMEs, slides; deployment views with cloud icon themes | `workspace.dsl` | `validate` on the pinned image | PNG/SVG from the pinned `-playwright` image (ADR 0003) |
| **LikeC4** | An interactive site: drill-down, step-through dynamic views, a static site to publish, views embedded in another page | `*.c4` | `likec4 validate` | `likec4 build` (static site) or `likec4 start` (local preview) |

The configured backend lives in `.c4-diagrams.json` as `renderer` (absent means `structurizr`). The setup flow asks once, recommending Structurizr unless the user asked for an interactive or published site.

What does not change, for either backend:

- The scoping grill is hard to skip; the review grill is skippable; render-and-look always runs.
- Every view comes from the backend's own renderer reading the one model. Never PlantUML, Graphviz or Mermaid images, never a hand-written SVG or a drawing script, never a second diagram library drawing the same model.
- One model per system. With LikeC4 the model may be generated from structured data (a vocabulary file, a threat list); then the generator and its input are the source, the generated `.c4` is never hand-edited, and the grill applies to the input vocabulary.

## Evidence

Checked on `likec4` 1.62.0 (npm, MIT), 2026-12-17, on a generated model of 33 elements across three systems with 64 dynamic views:

- `likec4 validate <dir>` is a working parse and semantic check and the inner loop.
- `likec4 build <dir> -o <out> --base <path> --use-hash-history` writes a static site that serves from a subpath; hash history keeps deep links working on hosts with no SPA fallback, such as GitHub Pages.
- Dynamic-view steps need not be model relationships. In sequence layout, a component and its own container in one view gives the warning "Sequence view does not support nested actors"; fold the component into its container for that view.
- The build ships a `<likec4-view view-id=... browser>` web component (`likec4-views.js`; attributes `view-id`, `browser`, `dynamic-variant`, `color-scheme`) for embedding views in another page.
- `--output-single-file` writes one self-contained HTML file. It contains raw U+FFFD and NUL characters inside JavaScript template literals, which some hosts reject; escaping them as `\uFFFD` and `\x00` is equivalent in that position.

- Script-written manual-layout snapshots (`.likec4/<view>.likec4.snap`, the laid-out view from `likec4 export json`) are honoured by `likec4 build` and `likec4 gen react`; LikeC4 keeps the stored relationship points, so a script that moves boxes must re-route the relationships it affects.

Not checked: LikeC4's image export (`likec4 export png`), any lint equivalent to Structurizr's `inspect`, and cloud icon themes.

## Consequences

- `SKILL.md` gains a backend choice in step 0 and backend-specific lines in steps 3 and 4; the rendering rule names "the configured backend's own renderer".
- New reference `references/likec4.md`: C4-to-LikeC4 mapping, commands, and the gotchas above.
- `.c4-diagrams.example.json` and the config schema gain `renderer`.
- New eval `drawing-c4-diagrams-18`: an interactive-site request still gets the scoping grill, picks the LikeC4 backend, validates with `likec4 validate`, and does not hand-build a viewer.
