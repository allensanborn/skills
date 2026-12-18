# The LikeC4 backend

Use this backend when the user wants the model as an **interactive site** (click-through drill-down, step-through dynamic views, a static site to publish, views embedded in another page) rather than images for docs. Everything upstream of rendering is unchanged: the scoping grill, one C4 level at a time, render-and-look, the review grill. Why it exists and what was verified: [ADR 0004](../../../../.agents/adr/0004-likec4-backend.md).

## Contents

- [Install and pin](#install-and-pin)
- [C4 in LikeC4 DSL](#c4-in-likec4-dsl)
- [Views](#views)
- [Inner loop: validate](#inner-loop-validate)
- [Outer loop: preview and build](#outer-loop-preview-and-build)
- [Embedding views](#embedding-views)
- [Generated models](#generated-models)
- [Zones and pinned layouts](#zones-and-pinned-layouts)
- [Gotchas](#gotchas)

## Install and pin

LikeC4 is an npm package (MIT). Add it to the project with its own package manager and lockfile, pinned to the version this reference was checked against, never a global or `latest` install:

```bash
npm install --save-dev likec4@1.62.0
npx likec4 --version
```

If the project pins tools another way (devbox, Nix, mise), install Node through that and run `npx likec4` inside it.

## C4 in LikeC4 DSL

LikeC4 has no built-in C4 kinds: declare them once in `specification`, then nest elements in `model` the way C4 nests them. Identifiers are letters, digits and underscores; use camelCase.

```text
specification {
  element person {
    style { shape person }
  }
  element external {
    style { color muted }
  }
  element system
  element container
  element component
  element store {
    style { shape storage }
  }
  tag pii
}
model {
  customer = person 'Customer'
  stripe = external 'Stripe' 'Card payments'
  shop = system 'Shop' {
    web = container 'Web app' {
      #pii
      description 'Django'
      link https://example.com/runbook 'Runbook'
      metadata {
        owner 'payments team'
      }
      checkout = component 'Checkout'
    }
    db = store 'Postgres'
  }
  customer -> shop.web 'buys from'
  shop.web -> shop.db 'reads and writes'
  shop.web.checkout -> stripe 'charges cards'
}
```

The C4 rules from [c4-model.md](c4-model.md) and [patterns-and-pitfalls.md](patterns-and-pitfalls.md) hold unchanged: externals outside the system, a container is a separately running thing, every relationship labelled. Infrastructure still belongs off the static views.

## Views

```text
views {
  view index {
    title 'System context'
    include *
  }
  view containers of shop {
    include *
  }
  view web of shop.web {
    include *
  }
  view pii {
    title 'Where personal data lives'
    include * where tag is #pii
    style element.tag = #pii {
      color red
    }
  }
  dynamic view checkoutFlow {
    title 'Checkout'
    customer -> shop.web 'submits order'
    shop.web -> stripe 'charges card'
  }
}
```

- `view <key> of <element>` scopes a view to an element; the built site lets the reader click from a context view into it (drill-down).
- `include * where tag is #x` filters by tag; `style element.tag = #x { ... }` highlights inside one view.
- Dynamic-view steps are numbered and the site plays them step by step. Steps need not be relationships in the model.

## Inner loop: validate

```bash
npx likec4 validate <model-dir>
```

It prints `Valid` or the errors. Explain an error in C4 terms, as the Structurizr path does. A valid model can still hold an empty or overloaded view, so render-and-look still runs.

## Outer loop: preview and build

```bash
npx likec4 start <model-dir>                    # local preview with live reload
npx likec4 build <model-dir> -o dist --base /<repo>/ --use-hash-history -t '<title>'
```

- `--base` is the subpath the site is served from (for GitHub project pages, `/<repo>/`).
- `--use-hash-history` makes routes `#/view/<key>/`, so deep links work on hosts without an SPA fallback, such as GitHub Pages.
- `--output-single-file` writes one self-contained HTML file.
- **Render and look:** open the built site, or screenshot it headless (a local browser through `playwright-core` works without downloading one), and check each view against the [review checklist](diagram-review-checklist.md). A wide context view still gets split.

## Embedding views

`likec4 build` also writes `likec4-views.js`, a web component for putting views inside another page:

```html
<script type="module" src="c4/likec4-views.js"></script>
<likec4-view view-id="containers" browser="true"></likec4-view>
```

Attributes: `view-id`, `browser` (click opens the full view browser), `dynamic-variant`, `color-scheme`. Give the element a height in CSS.

## Generated models

When the model comes from structured data (a component vocabulary, a threat list, a service catalogue), generate the `.c4` file with a script and never hand-edit it. The script and its input are the source of truth; the generated file carries a `GENERATED` header. Run the grill on the input vocabulary (what each element is, which system owns it, where boundaries fall), because that is where the C4 decisions are made. Validate the generated file on every build.

## Zones and pinned layouts

When many views draw slices of one model, readers need the same structure on every page. Two LikeC4 features give it; both were checked on 1.62.0.

**Zones as view groups.** A view can frame elements in named groups. Use the same groups, in the same order, on every view of a family, so a frame always tells the reader what kind of thing a box is:

```text
view checkoutRisk {
  group 'Front door' {
    color slate
    include shop.web
  }
  group 'Data' {
    color slate
    include shop.db
  }
  exclude shop
  autoLayout TopBottom
}
```

An element's system is drawn as an implicit frame, and one frame cannot sit in two groups: the first group that includes one of its containers swallows the rest. When zones cut across systems, `exclude` the systems in those views and keep the system frames on the context and container views.

**Pinned positions from generated snapshots.** Auto layout orders groups by each view's relationships, so group order varies from view to view, and no view rule pins it. LikeC4 manual layouts can: a snapshot is the laid-out view as JSON in `<model-dir>/.likec4/<view-id>.likec4.snap` (folder set by `manualLayouts.outDir`), and both `likec4 build` and `likec4 gen react` use it instead of auto layout. Snapshots can be written by a script:

1. Delete existing snapshots, then `npx likec4 export json <model-dir> -o auto.json`: every view laid out, with node boxes (`x`, `y`, `width`, `height`, `labelBBox`), relationship `points` (a cubic Bezier chain: start point, then three points per segment) and `labelBBox`.
2. Move each group and all its descendants to a fixed slot, and recompute `bounds`.
3. Rewrite relationship `points` yourself. LikeC4 draws the stored points as given and does not re-route them when boxes move. Points inside a moved group can be shifted with it; relationships between groups need new routes. Routing long ones through the gaps between groups and a channel outside the grid keeps them off the boxes.
4. Write each view to `<view-id>.likec4.snap`, keeping its `hash`.

Treat the snapshots as build output: regenerate them on every build from a fresh export, and do not commit them, or the next export lays out from your own pinned layout.

## Gotchas

- **Sequence layout and nesting.** A dynamic view that uses both a component and its own container warns "Sequence view does not support nested actors". Fold the component into its container for that view.
- **Over-broad highlighting.** Tagging every element a concern touches tends to tag nearly everything, and a view where everything is red says nothing. Highlight where the concern primarily sits and leave the rest neutral.
- **Single-file hosts.** The `--output-single-file` bundle contains raw U+FFFD and NUL characters inside JavaScript template literals. Hosts that reject them accept the escaped forms `\uFFFD` and `\x00`, which mean the same thing there.
- **Not verified here:** image export (`likec4 export png`), a lint like Structurizr's `inspect`, and cloud icon themes. For README or slide images, prefer the Structurizr backend.
