---
name: drawing-c4-diagrams
description: Create and refine C4-model software architecture diagrams as Structurizr DSL (or as a LikeC4 model when the user wants an interactive, publishable site), validated and rendered locally, and interrogate the user Socratically so they engage with and defend the design instead of passively accepting generated output. Use whenever the user wants to diagram, visualize, or document software architecture; mentions C4, system context / container / component diagrams, Structurizr, "draw the architecture", "architecture diagram", or pastes a whiteboard/hand-drawn/existing diagram image to turn into a diagram.
license: MIT
---

# Drawing C4 diagrams

Turn a user's architecture (described in words or pasted as an image) into correct
[C4 model](references/c4-model.md) diagrams, expressed as **Structurizr DSL** (one text
model, many diagrams, no drift), validated and rendered **locally**. When the user wants an
interactive site instead of images, the same workflow targets the **LikeC4** backend
([references/likec4.md](references/likec4.md)). The point of this
skill is not to hand over pretty boxes: it is to **make the user think**. You grill them
about audience, scope, abstractions, and boundaries so the diagram means something.

Assume Claude already knows software architecture. Add only C4-specific rigor and the
local Structurizr toolchain.

## Workflow

Copy this checklist and work top to bottom:

```text
- [ ] 0. Load capability config (or run setup), pick the renderer backend, and locate the workspace
- [ ] 1. SCOPE: pre-generation grill (hard to skip)
- [ ] 2. AUTHOR: generate/extend Structurizr DSL (from words or a pasted image)
- [ ] 3. VALIDATE + PREVIEW: inner loop (MCP if connected, else headless `validate`)
- [ ] 4. RENDER: outer loop (`structurizr/structurizr local` at :8080), if the user wants it
- [ ] 5. REVIEW: render-and-look (always) + post-generation grill (skippable), then export
```

## 0. Capabilities and setup

This skill works at three capability tiers and **degrades gracefully**: never assume a
tool is installed.

| Tier | Needs | You can |
| --- | --- | --- |
| **0: always** | nothing | author + eyeball-validate DSL, export **Mermaid** as text, tell the user to paste it into the playground at **`playground.structurizr.com`** |
| **1: +Structurizr** (the practical default) | Docker (recommended), or a native install: Homebrew `structurizr` or Java 21 + the WAR | **headless** `structurizr`: `validate` (parse check), render **PNG/SVG** (Structurizr's own renderer via the official `<release>-playwright` image, the only image source; see the rendering rule below), cloud provider **icons** (AWS/Azure/GCP/OCI/K8s themes bundled in the image; native installs reference them by URL), `inspect` (model lint), `generate system-landscape`, `playground` (local editor). **No MCP or browser required.** Native installs differ (Homebrew can't render images; themes by URL): see the runtime reference. |
| **2: +MCP and/or browser** | Tier 1 + MCP / a browser | **MCP** (`structurizr/mcp`): fast in-chat validate + Mermaid text preview (inner loop). **`structurizr/structurizr local`**: interactive render + layout tweaks at `http://localhost:8080` (outer loop). |

> **Naming:** Structurizr vNext consolidated Lite, the CLI, and the on-premises install into the
> single `structurizr/structurizr` image; they are now the `local`, `export`/`validate`/…, and
> `server` subcommands. The **cloud service is end-of-life with no replacement**; never point a
> user at it. See [references/runtime-and-mcp.md](references/runtime-and-mcp.md) for the full map.

**Backend.** The config's `renderer` is `structurizr` (the default; absent means this) or `likec4`.
Recommend Structurizr for images in docs, READMEs and slides, and for deployment views with cloud
icons. Recommend LikeC4 when the user asks for an interactive or published site: click-through
drill-down, step-through dynamic views, a static site for GitHub Pages, or views embedded in another
page. Ask once during setup and persist the answer. The scoping grill, render-and-look and the review
grill are the same on both. With `likec4`, follow [references/likec4.md](references/likec4.md) for the
DSL, the pinned npm install, `likec4 validate` (inner loop) and `likec4 build` (outer loop); the
Structurizr-only parts below (pinned images, MCP, `inspect`, PNG/SVG export) do not apply. The
decision is recorded in ADR 0004 (`.agents/adr/0004-likec4-backend.md` in this skill's repository).

**Rendering rule (never skip).** On the Structurizr backend, every PNG and SVG comes from Structurizr's own renderer on the pinned
`-playwright` image (`"$IMG"`, or the pinned WAR on the `war` runtime): `export -format svg|png -workspace workspace.dsl` by default, or, when
the user saved a manual layout in `local` or needs `perspectives`, start `structurizr/structurizr local`
and `export -format svg|png -url http://<local>:8080/workspace/1/diagrams`. **Never render an image with PlantUML, Graphviz or
Mermaid, not even as a fallback**: their layout is far worse, and PlantUML SVGs carry a
`<?plantuml …?>` processing instruction some hosts reject. **Never draw one yourself either**: no
hand-written SVG or HTML, no drawing script, no diagram library other than the configured backend. A
drawing is not a model, and it drifts from the DSL the moment either changes. On the LikeC4 backend
the same rules hold: every view comes from LikeC4's own `build` or `start` reading the one model,
never from a viewer you build with another library. If that renderer can't run, say so plainly, hand
over the DSL, and stop: the DSL is the deliverable, and at Tier 0 the user pastes it into
`playground.structurizr.com`. Mermaid is allowed only
as an inline text preview in chat or a Tier 0 paste-in, never written to `exports/` or committed.

**Pinned images.** This block is the only place image versions live. Every command in this skill
and its references runs `"$IMG"` or `"$MCP_IMG"`, never a bare image name or
`latest`. Each tool call is a fresh shell, so start every command with the line it needs, and
include that line in any command you give the user. The digest makes Docker refuse anything but the
image the render test (`evals/render/test.sh`) ran.

```bash
IMG=structurizr/structurizr:2026.10.26-playwright@sha256:77dc0c529d9bdf46a19da044d6a4f430369b8d85bf9142c1cfc3ed536de262c1
MCP_IMG=structurizr/mcp:2026.04.20@sha256:fc4ef98b7da925d62b08c71a90eb995a527fae30e2c04b39e3041f253c135539
# Native (Java 21) route only; same release as IMG, bump together. Check the hash before first use.
WAR_URL=https://download.structurizr.com/structurizr-2026.10.26-playwright.war
WAR_SHA256=8b885de886fb0bc564eb6691fe3780f81c64d8040bbda2400bd3d52cc11bf9b5
```

On first use, look for the config file `.c4-diagrams.json` at the repo root. If it is
missing, run the **setup flow** in [references/runtime-and-mcp.md](references/runtime-and-mcp.md):
probe for `docker`, `brew`, `java` and a browser, ask the user **how they want to get
Structurizr** (Docker, recommended because it is pinned and does everything; Homebrew; Java 21
plus the WAR; or nothing, Tier 0), ask where diagrams
should live (default `docs/architecture/`), and persist their answers. On later runs,
read the config silently; only re-prompt if it is missing or a declared tool has gone
away (re-probe on drift).

**Runtimes.** Commands in this skill are written for Docker. When the config's `runtime` is
`brew`, replace `docker run --rm -v "$PWD:/work" -w /work "$IMG"` with `structurizr`; when it is
`war`, with `java -jar "$WAR"`. Before the swap, read *Native installs* in
[references/runtime-and-mcp.md](references/runtime-and-mcp.md) for what changes (themes, PNG/SVG,
the MCP port).

**Privacy:** default the MCP server to **local Docker**, not the public
`mcp.structurizr.com`, because architecture DSL can be sensitive. The public server is opt-in.

**Output location:** the DSL source of truth is `<configured-dir>/workspace.dsl`
(default `docs/architecture/workspace.dsl`); exports go in `<configured-dir>/exports/`. On the
LikeC4 backend the source is `<configured-dir>/*.c4` and the built site goes where the user
publishes it (default `<configured-dir>/site/`).
Create the directory if missing. Never write diagram files outside it.

## 1. SCOPE: the pre-generation grill (hard to skip)

Before writing any DSL, interview the user with the **Section A** questions in
[references/grill-questions.md](references/grill-questions.md). Ask **one question at a
time**, each with a recommended answer, so the user can accept with a word, but do not
skip these. You are pinning what people always leave ambiguous:

- **audience & purpose**: who reads this, and what decision does it support?
- **the system in scope**: the single boundary this diagram is about.
- **workspace scope**: **one** system, or **many**? If the architecture spans multiple systems
  (especially across multiple teams/repos), size the scope (single-system vs one `unscoped` landscape
  workspace vs the decentralized **enterprise** pattern) *before* authoring, using
  [references/multi-system-and-enterprise.md](references/multi-system-and-enterprise.md). Structurizr's
  default is **one software system per workspace**.
- **the people/actors** who use it.
- **the external systems** it depends on.
- **which C4 level(s)** to draw now (start at System Context unless told otherwise).

This is the step that stops "boxes and lines that mean different things to different
people." Do not proceed to DSL until these are answered.

**If the user says "skip the grill"** (or "just give me the DSL"), don't ask, and don't silently guess
either: open with a short **Assumptions** list covering the same points (audience, system in scope,
one system or many, people, externals, level), then author. The scope stays visible and correctable
without a round trip. Skipping the grill never skips the render-and-look pass in step 5.

## 2. AUTHOR: generate the Structurizr DSL

Write or extend `workspace.dsl` following [references/structurizr-dsl.md](references/structurizr-dsl.md).
Build the model **one C4 level at a time** (System Context → Containers → Components);
render many views from the one model. For common architectures (SPA+API+DB, message
queues, microservices, external SaaS, serverless) and the DSL features that express them
cleanly (plus the modeling errors to catch), use
[references/patterns-and-pitfalls.md](references/patterns-and-pitfalls.md).

**If the user pastes an image**, follow [references/image-to-dsl.md](references/image-to-dsl.md):
assess its complexity and ask whether they want a one-pass conversion or to be grilled.
Simple image → one pass is fine. Complex image → strongly encourage the grill, and run
the **Section B interpretation grill** (confirm each element's C4 mapping; reject silent
Docker-container-vs-C4-container or infra-vs-software-system confusion) before emitting DSL.

## 3. VALIDATE + PREVIEW: the inner loop

After every DSL edit, validate and preview **before** showing the user (validator → fix →
repeat):

- **Validate:** with MCP connected, the `structurizr-mcp:*` DSL tools; otherwise (Tier 1) the headless
  `validate` below.
- **Explain a parse error in C4 terms, not just syntax.** Most DSL errors are a modeling mistake
  the parser happens to catch: a `container` outside its `softwareSystem` is a running part
  orphaned from the system it belongs to; a component outside a container has nothing to run in.
  Say what the model got wrong, then the fix.
- **Preview:** with MCP, export a **Mermaid** view inline (renders in chat/Markdown, no browser).
- **Verify each view isn't empty.** Parsing OK ≠ view correct: a misscoped `include`/`exclude`
  renders **0 elements**. Check the per-view element/relationship counts (from the exported
  `workspace.json`) before moving on.
- If Structurizr is installed, run **`structurizr inspect`** for the model-completeness lint (missing
  descriptions/technology, orphans, elements on no view, empty views). It needs no server; see
  [references/diagram-review-checklist.md](references/diagram-review-checklist.md) (*Inspections*).

See [references/runtime-and-mcp.md](references/runtime-and-mcp.md) for exact tool names and
fallbacks. If Structurizr is installed but MCP is not connected, use `validate` (here on the pinned image) as
the inner loop: it is the purpose-built parse check and writes no files. Give the user this command
too, with the real `IMG` line filled in:

```bash
IMG=…   # the IMG line from Pinned images, above
docker run --rm -v "$PWD:/work" -w /work "$IMG" validate -workspace workspace.dsl
```

A failed `export` (parser exception / non-zero exit) is the same signal when you were
exporting anyway. At Tier 0 (no Structurizr), validate by careful reading and give the user the DSL
plus a Mermaid export to paste into `playground.structurizr.com`.

**On the LikeC4 backend** the inner loop is `npx likec4 validate <model-dir>`, run after every edit,
with parse errors explained in C4 terms as above. It does not prove a view is useful, so the
render-and-look pass still runs on the built site ([references/likec4.md](references/likec4.md)).

## 4. RENDER: the outer loop (optional)

When the user wants the real, polished C4 render or to nudge layout, start
**`structurizr local`** (Docker or native, on the diagram dir, serves `http://localhost:8080`) per
[references/runtime-and-mcp.md](references/runtime-and-mcp.md). Layout tweaks auto-save
back to disk. Skip this entirely at Tier 0/1.

On the LikeC4 backend the outer loop is `npx likec4 start <model-dir>` for a local preview and
`npx likec4 build <model-dir> -o <site-dir> --base <path> --use-hash-history` for the static site
(see [references/likec4.md](references/likec4.md)). Look at every view in the built site before
handing it over.

## 5. REVIEW: the post-generation grill (skippable), then export

Review has **two passes**, both driven by [references/diagram-review-checklist.md](references/diagram-review-checklist.md):

1. **Render and look** (not optional): actually render the views (PNG, which you can view, or the live server)
   and eyeball them against the *Render and look* checklist. DSL validation passes on diagrams
   that are visually broken: empty views, a view that pulled in the whole landscape, hairballs,
   overlapping boxes, orphans. These are invisible in the source. Judge legibility at the size
   it will be **viewed**, not the size it was rendered: check each image's width against the
   budget in the checklist (about 3.4× the display width) and fix any view that's over it:
   tighter spacing first, then the other direction, then a split. If you can't render, split any
   README-bound view of more than about 8 elements rather than guessing that spacing is enough.
2. **The content grill**: walk the **Section C** review questions in the grill bank: challenge
   each box's abstraction level, demand a label + direction for every relationship, flag missing
   externals and omitted technology. Length scales with the diagram, not a fixed count.

The **content grill (pass 2) is skippable**: if the user says "skip the grill" (or set it off in
config), skip it. The **render-and-look pass (pass 1) is not**: always render and eyeball before
export, even when the grill is skipped. Both default on.

Finally, export the finished views into `<configured-dir>/exports/` and tell the user where
they are: PNG/SVG from Structurizr's own renderer (`export -workspace`, or `local` then `export -url`, from `"$IMG"`; the default
image tag can't do it; recipe in [references/runtime-and-mcp.md](references/runtime-and-mcp.md)). Render **PNG to look at and
measure** (you can view a PNG, not an SVG), but **commit SVG**: about 10x smaller, it renders on
GitHub, stays sharp when zoomed, and keeps installed-theme icons embedded. Commit PNG instead only
where SVG won't display (slides, chat, email), and never commit both. Don't commit Mermaid:
Structurizr's Mermaid uses HTML labels that render poorly on GitHub.

## References

- [references/c4-model.md](references/c4-model.md): the C4 model itself (abstractions, the four levels, supplementary diagrams, notation).
- [references/structurizr-dsl.md](references/structurizr-dsl.md): how to write correct Structurizr DSL.
- [references/patterns-and-pitfalls.md](references/patterns-and-pitfalls.md): modeling patterns for common architectures, DSL cookbook features, and errors to catch.
- [references/multi-system-and-enterprise.md](references/multi-system-and-enterprise.md): when an architecture is many systems / many teams (the scope decision, the per-system-workspace enterprise pattern, and the license-free landscape generation pipeline).
- [references/runtime-and-mcp.md](references/runtime-and-mcp.md): setup flow, the vNext subcommand map, the MCP inner loop, and the `local` render loop.
- [references/image-to-dsl.md](references/image-to-dsl.md): turning a pasted image into DSL (one-pass vs grilled, level-by-level).
- [references/grill-questions.md](references/grill-questions.md): the two-phase Socratic question bank.
- [references/diagram-review-checklist.md](references/diagram-review-checklist.md): the pre-ship review checklist.
- [references/likec4.md](references/likec4.md): the LikeC4 backend for interactive sites (DSL mapping, validate, build, embedding, generated models).
