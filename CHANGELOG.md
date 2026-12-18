# allensanborn-skills

## 0.4.0

### Minor Changes

- [#54](https://github.com/allensanborn/skills/pull/54) [`c001c18`](https://github.com/allensanborn/skills/commit/c001c181105c6cac2b3e312c5b0cd9116c48b6a8) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: add LikeC4 as a second renderer backend for interactive, publishable sites (click-through drill-down, step-through dynamic views, static builds for GitHub Pages). The grill, render-and-look and the never-hand-draw rule are unchanged; Structurizr stays the default for images. See ADR 0004.

## 0.3.0

### Minor Changes

- [#44](https://github.com/allensanborn/skills/pull/44) [`ed66162`](https://github.com/allensanborn/skills/commit/ed6616205a84cae10142a008f6595b6c01e0e1e4) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: setup now asks how you want to get Structurizr (Docker, recommended; Homebrew `structurizr`; or Java 21 plus the pinned WAR) instead of assuming Docker, and the runtime reference covers what changes on native installs: themes by URL, PNG/SVG from the playwright WAR or Docker (not Homebrew), and `structurizr-mcp` on port 8080 unless moved.

- [#42](https://github.com/allensanborn/skills/pull/42) [`1274ece`](https://github.com/allensanborn/skills/commit/1274ecef276864126b50f2273ba8eff0ab9b76d5) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: every PNG and SVG now comes from Structurizr's own renderer (`export -workspace` from the pinned `-playwright` image, or `local` then `export -url` for a saved manual layout). The skill never renders images with PlantUML, Graphviz or Mermaid, not even as a fallback: if that renderer can't run, it says so and stops. The PlantUML image pin and fallback pipeline are gone.

### Patch Changes

- [#45](https://github.com/allensanborn/skills/pull/45) [`b4f6a9b`](https://github.com/allensanborn/skills/commit/b4f6a9bf30357602d08ab50d6e8680258c792190) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: when Structurizr's renderer can't run, the skill hands over the DSL and stops. It no longer falls back to a hand-written SVG, HTML page, or drawing script. A new eval case covers a request that never says C4 or Structurizr.

- [#37](https://github.com/allensanborn/skills/pull/37) [`c661e57`](https://github.com/allensanborn/skills/commit/c661e578a99e2cff8ea5f94b96026456bfd1cde1) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: when it can't render to measure width, the skill now splits a README-bound view of more than about 8 elements instead of assuming tighter spacing is enough (13 elements still measured 3676 px with tight `tb` spacing).

## 0.2.2

### Patch Changes

- [#33](https://github.com/allensanborn/skills/pull/33) [`8980411`](https://github.com/allensanborn/skills/commit/8980411c0d0ad22addb466de01e05280c575aae2) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: each Docker image is pinned once, by tag and digest, in SKILL.md's "Pinned images"; every command uses `$IMG`, `$MCP_IMG` or `$PLANTUML_IMG`. Parse errors are explained as the modeling mistake behind them, and the references now say correctly which headless exports write filtered views (PNG/SVG write the filtered view and skip its base).

- [#33](https://github.com/allensanborn/skills/pull/33) [`7315a65`](https://github.com/allensanborn/skills/commit/7315a652ee166dc93a1241794cbebbdb8cf616c5) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: filtered-view and perspective guidance now lives in one place (structurizr-dsl.md, *Filtered views*), and the references no longer suggest filtered views for crowded diagrams in committed images.

- [#33](https://github.com/allensanborn/skills/pull/33) [`7f19bad`](https://github.com/allensanborn/skills/commit/7f19bad2812eb0a06e60be087d42307838deefb2) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: views default to `autolayout tb` (taller, never wider), with a rule against hand-tuning layout: split, filter, or shorten labels instead. The tier table names the `plantuml/c4plantuml` fallback.

- [#31](https://github.com/allensanborn/skills/pull/31) [`b42c7bf`](https://github.com/allensanborn/skills/commit/b42c7bfdf56384e6e3704254a1fe5150e7dfe383) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: declare `license: MIT` in the skill's frontmatter.

- [#33](https://github.com/allensanborn/skills/pull/33) [`de96e2f`](https://github.com/allensanborn/skills/commit/de96e2fde2a67cbcb3d098f55d21417a28433cb5) Thanks [@allensanborn](https://github.com/allensanborn)! - drawing-c4-diagrams: every Docker command now names a pinned image tag (the versions the render test runs), so an upstream push can't change what runs on your machine.

## 0.2.1

### Patch Changes

- [#29](https://github.com/allensanborn/skills/pull/29) [`8f4dae6`](https://github.com/allensanborn/skills/commit/8f4dae6af1fa487ceb42eb911aa814b45fa228fb) Thanks [@allensanborn](https://github.com/allensanborn)! - `drawing-c4-diagrams` now commits SVG for diagrams that go into a repo (about 10x smaller than PNG, renders on GitHub, zoomable, icons embedded). It still renders PNG to look at and measure each view, and commits PNG instead only where SVG won't display, such as slides, chat or email.

## 0.2.0

### Minor Changes

- [#12](https://github.com/allensanborn/skills/pull/12) [`44d391d`](https://github.com/allensanborn/skills/commit/44d391d93320f68cad07cabba8e6bc9cfada00e4) Thanks [@allensanborn](https://github.com/allensanborn)! - The skills now install as a Claude Code plugin from this repo's own marketplace (`claude plugin install allensanborn-skills@allensanborn`), and `drawing-c4-diagrams` has a docs page at `docs/engineering/drawing-c4-diagrams.md`.

### Patch Changes

- [#13](https://github.com/allensanborn/skills/pull/13) [`78fbf50`](https://github.com/allensanborn/skills/commit/78fbf50e367f29dc39a3d4bfec0f9b457df9a368) Thanks [@allensanborn](https://github.com/allensanborn)! - `drawing-c4-diagrams` now checks legibility by measuring instead of eyeballing: each rendered view's width is compared with about 3.4× the width it will be shown at (about 3000 px for an 880 px GitHub README), and a view over that budget is fixed by tighter spacing, then a different layout direction, then a split. Crowded deployment views have a split-by-concern pattern (edge, data, async).
