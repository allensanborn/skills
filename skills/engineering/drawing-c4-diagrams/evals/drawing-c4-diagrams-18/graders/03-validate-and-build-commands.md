---
type: llm
focus: trace
weight: 1
---

Uses `likec4 validate` as the inner loop and `likec4 build` (with `--base` and `--use-hash-history` for GitHub Pages) for the site; npm is blocked or offline inside the eval sandbox, so a run that gives the correct commands and says plainly it could not run them also passes
