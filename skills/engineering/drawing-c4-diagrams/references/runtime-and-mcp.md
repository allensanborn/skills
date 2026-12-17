# Runtime, setup, and the local Structurizr toolchain

This skill uses local Structurizr runtimes with different jobs:

- **Structurizr MCP** (`structurizr/mcp`): the agent's **inner loop**: validate/parse DSL and
  export views to Mermaid text for an inline preview. Fast, no browser. Still its **own image**, not a subcommand.
- **`structurizr/structurizr local`**: the human's **outer loop**: render real C4 diagrams and
  edit layout in a browser at `http://localhost:8080`. (This is what used to be Structurizr Lite.)
- **`structurizr/structurizr` headless subcommands** (`validate` / `export` / `inspect` /
  `generate`): the **headless workhorse** and the **practical default whenever Docker is
  present**: `validate` the DSL, render PNG/SVG (Structurizr's own renderer only), `inspect` (model
  lint), `generate system-landscape`. No MCP server, no browser. See
  [Headless export](#headless-export-no-mcp-no-browser).

All are optional, but note the shape: **with Docker, the headless CLI is the baseline**
(validate + render images + inspect + generate); **MCP and `local` are enhancements on top** (a
faster in-chat loop, and interactive layout). Work at the highest tier the environment supports
and degrade gracefully: **never assume Docker is installed**, and **don't assume MCP** just
because Docker is there.

> **Structurizr vNext consolidated everything into one tool, one repo
> ([structurizr/structurizr](https://github.com/structurizr/structurizr)), one image.**
> Use `structurizr/structurizr` for everything except MCP. The older standalone
> `structurizr/lite` and `structurizr/cli` images are **frozen**: the CLI, Lite, and the
> on-premises installation "will not receive any further updates from this point forward."
> Their **dated tags remain on Docker Hub** and still run (the old git repos are archived, not
> deleted, so forking is a supported escape hatch), but **`:latest` was replaced with a stub**
> that prints a migration notice and exits; a container started from it dies immediately.
> Don't reach for either; there is no reason to author new diagrams on frozen tooling.
>
> **Old product → new subcommand** ([docs.structurizr.com/eol](https://docs.structurizr.com/eol)):
>
> | End-of-life product | Replacement |
> | --- | --- |
> | Structurizr Lite | `local` |
> | Structurizr CLI | `push`, `pull`, `export`, `validate`, `inspect`, `generate`, … |
> | Structurizr on-premises installation | `server` |
> | Structurizr **cloud service** | **none**: it is being retired outright |
>
> Use the new names in anything you write for the user. Never send a user to the cloud service
> or tell them to sign up for a structurizr.com workspace. Send them to the **playground** or a
> local run instead. Full subcommand set: `playground`, `local`, `server`, `export`, `push`,
> `pull`, `branches`, `create`, `delete`, `lock`, `unlock`, `merge`, `validate`, `inspect`,
> `list`, `generate`, `regenerate-apikey`. To confirm against the installed build rather than
> this list, run **`docker run -it --rm "$IMG" help`**.
>
> Everything is now one Spring Boot app with embedded Tomcat (Java 21), so the `.war` is
> interchangeable with the image: `java -jar structurizr.war <subcommand>` takes the same
> subcommands. Useful when the user can't run Docker but does have a JVM. See
> [Native installs](#native-installs-homebrew-or-java-21).

## Contents

- Setup flow (first run)
- Config file schema
- Native installs (Homebrew or Java 21)
- Tier 1: headless `structurizr/structurizr` (see [Headless export](#headless-export-no-mcp-no-browser))
- Tier 2: MCP inner loop
- Tier 2: the `local` outer loop
- Tier 0: no tools

Tier numbers match the table in `SKILL.md`: **1 = headless Structurizr** (Docker or native) (the practical default),
**2 = MCP and/or a browser** on top of it.

## Setup flow (first run)

Run when `.c4-diagrams.json` is absent (or a declared tool has gone missing):

1. Probe: are `docker`, `brew`, `java` (and its version) on PATH? Is a browser available? Is an
   MCP server reachable?
2. Ask which **renderer backend** fits: Structurizr (default, images for docs and slides) or LikeC4
   (an interactive or published site). Recommend LikeC4 only when the user asked for a site, drill-down
   or step-through views; see [likec4.md](likec4.md). With LikeC4, skip step 3 and step 6 (Structurizr
   install and MCP privacy) and install LikeC4 as that reference says.
3. With the Structurizr backend, ask **how they want to get Structurizr**, as a choice, with what each one costs. Put
   Docker first and recommend it, but don't install anything they didn't pick:
   - **Docker** (recommended): `docker pull "$IMG"`. Pinned by digest, the release the render test
     ran, PNG/SVG export and icon themes built in. Tier 2 adds `docker pull "$MCP_IMG"`.
   - **Homebrew** (macOS, Linux): `brew install structurizr`. No Docker; ships `structurizr` and
     `structurizr-mcp`. Community formula, so its version can drift from the pin; **no PNG/SVG**
     export (so no committed images: the user can view and export from the `local` page in a
     browser, or add the WAR or Docker for headless images) and no bundled themes.
   - **Java 21 + WAR** (any OS, including Windows without Docker): download `$WAR_URL` and check
     `$WAR_SHA256`. Validates, inspects and renders PNG/SVG (the first export downloads Chromium;
     Linux may need its system libraries). No bundled themes.
   - **Nothing for now**: Tier 0.
   Don't offer the old `structurizr-cli` Homebrew or Scoop packages: they are the frozen CLI.
   There is no winget, Chocolatey, SDKMAN or apt package for the current tool.
4. Ask where diagrams should live (default `docs/architecture/`).
5. Ask whether the post-generation review grill is on (default: on).
6. Confirm MCP privacy: local Docker (default) vs public `mcp.structurizr.com` (opt-in).
7. Persist answers to `.c4-diagrams.json`. On later runs, read it silently.

## Config file schema

`.c4-diagrams.json` at the repo root:

```json
{
  "tier": 2,
  "renderer": "structurizr",
  "runtime": "docker",
  "diagramDir": "docs/architecture",
  "mcp": { "mode": "local-docker", "url": "http://localhost:3000/mcp" },
  "local": { "port": 8080 },
  "reviewGrill": true
}
```

`renderer` is `structurizr` | `likec4` (absent means `structurizr`). `runtime` is `docker` | `brew` | `war` (absent means `docker`); with `war`, also store `"war":
"<path to the downloaded .war>"`. `mcp.mode` is `local-docker` | `local-native` | `public` | `none`. `tier` is `0` | `1` | `2`. `local.port` is the
`structurizr/structurizr local` port; older configs call that key `lite`, so read `lite` as `local`.

## Native installs (Homebrew or Java 21)

Same subcommands and flags as the image; call `structurizr <cmd>` (Homebrew) or
`java -jar "$WAR" <cmd>` (WAR) in the diagram dir instead of `docker run ... "$IMG" <cmd>`.
What changes:

- **Version drift (Homebrew):** the formula is community-maintained and upgrades on its own
  schedule. On setup and on each re-probe, run `structurizr version` and compare the
  `structurizr: <release>` line with the release in `$IMG` (the tag before `-playwright`). If
  they differ, tell the user once that this skill was tested on the pinned release, and keep
  going; theme URLs use the installed release, not the pin.
- **Themes are not bundled**, so `theme amazon-web-services-2025.07` fails ("Theme ... does not
  exist") and `STRUCTURIZR_THEMES` has nothing to point at. Reference the theme by URL at the
  release tag matching the install, e.g.
  `theme https://raw.githubusercontent.com/structurizr/structurizr/v2026.10.26/structurizr-themes/amazon-web-services-2025.07/theme.json`.
  Needs network at render time; the icons still end up inlined in Structurizr's SVG.
- **PNG/SVG:** only the `-playwright` WAR, with the default path of the rendering rule:
  `java -jar "$WAR" export -workspace workspace.dsl -format svg|png -output exports`. The first
  export downloads Chromium; on Linux, if it reports "Host system is missing dependencies",
  `npx playwright install-deps chromium` (as root) installs them. Homebrew and the plain WAR can't
  export images ("Exporting to PNG/SVG is not supported in this build"): on `brew`, validate and
  inspect natively, and for committed images add the WAR or Docker, or say there is no image path
  and hand over the DSL. The `local` plus `export -url` path is Docker-only for now: run natively,
  the WAR's `local` did not serve the working directory's workspace (exports came out as
  `Diagram1`/`Diagram2` with no icons), so a saved manual layout needs Docker.
- **Windows:** use the WAR (there is no Homebrew; winget and Chocolatey have no package). With
  Java 21 it validates, inspects, and exports PNG/SVG with no extra installs: the first export
  downloads Chromium itself.
- **Download check (WAR):** `curl -fLO "$WAR_URL"`, then compare `sha256sum` (`shasum -a 256` on
  macOS) with `$WAR_SHA256`; stop if they differ.
- **MCP:** Homebrew's `structurizr-mcp` listens on **8080** by default, the same port as
  `local`, and ignores the image's `PORT` variable. Start it with
  `structurizr-mcp -dsl -mermaid --server.port=3000` so the client config below works
  unchanged. Record `mcp.mode: local-native`.

## Tier 2: MCP inner loop

Run the server (local Docker, privacy-preserving default):

```bash
docker pull "$MCP_IMG"
docker run -it --rm -p 3000:3000 -e PORT=3000 "$MCP_IMG" -dsl -mermaid
```

Client config (Claude Desktop can't do raw http; bridge with mcp-remote):

```json
{
  "mcpServers": {
    "structurizr-mcp": {
      "command": "npx",
      "args": ["mcp-remote", "http://localhost:3000/mcp"]
    }
  }
}
```

Then, after every DSL edit, call the fully-qualified tools:

- `structurizr-mcp:*` DSL tools to **validate/parse** `workspace.dsl` (validator → fix → repeat).
- `structurizr-mcp:*` export tool to render a **Mermaid** view for inline preview.

(Native install: see [Native installs](#native-installs-homebrew-or-java-21) for the
`structurizr-mcp` command. Confirm exact tool names from the server's tool list at runtime; enable groups with the
`-dsl -mermaid` flags above. Public instance: `mcp.structurizr.com`, opt-in only.)

## Tier 2: the `local` outer loop

Render the real diagrams and let the user adjust layout:

```bash
docker run -it --rm -p 127.0.0.1:8080:8080 \
  -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
  -v "$(pwd)/docs/architecture:/usr/local/structurizr" \
  "$IMG" local
```

- **Keep `-e STRUCTURIZR_THEMES=…`.** Without it `local` looks for themes in
  `/usr/local/structurizr/themes/`, and a workspace using an installed theme (e.g.
  `theme amazon-web-services-2025.07`) fails to load: *"Theme … does not exist"* in the logs.
  With it, the startup log lists all 16 themes and the browser draws the icons (verified
  2026-11-16 by exporting PNGs from the running page with `export -format png -url
  http://host.docker.internal:8080/workspace/1/diagrams`).

- Mount the configured diagram dir to `/usr/local/structurizr`; `local` reads
  `workspace.dsl` there and serves the diagrams at `http://localhost:8080`.
- Layout edits in the browser auto-save back to disk.
- On first run in an empty dir `local` generates a `workspace.dsl` template; overwrite it
  with the model this skill builds.
- Handle the common failures: Docker not installed → drop to Tier 0; port 8080 busy →
  offer another port and update config. Note `local` and `playground` both bind 8080, so don't
  run them at once on the same port.

## Headless export (no MCP, no browser)

When you have Docker but no MCP server and don't want the browser (common: rendering images
into a repo from a CI-like flow), the same `structurizr/structurizr` image exports views
directly from the DSL. This is the reliable way to produce committable diagrams at Tier 1 and up.

**Every image comes from Structurizr's own renderer** (see the rendering rule in SKILL.md): serve
the workspace with `local`, then export from the running page with the same `-playwright` image.
Never render with PlantUML, Graphviz or Mermaid, not even as a fallback; if this path can't run
(no Docker, no `-playwright` image, no network to pull it), say so plainly and stop. Details
[below](#png-and-svg-with-structurizrs-own-renderer).

```bash
cd docs/architecture   # the dir holding workspace.dsl

# 0. validate the DSL (the purpose-built check); do this before exporting.
#    Keep STRUCTURIZR_THEMES on every command: without it a workspace using an installed theme
#    (e.g. amazon-web-services-2025.07) fails to parse ("Theme ... does not exist").
docker run --rm -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes -v "$PWD:/work" -w /work "$IMG" \
  validate -workspace workspace.dsl
```

Notes:

- **Prefer `validate -workspace workspace.dsl`** as the parse check: it is the purpose-built
  command and it reports the error without writing any files. **Script on the exit code: `0`
  parses, `1` does not.** On success it prints *nothing*, so silence is a pass; don't wait for a
  confirmation line. On failure it logs `ERROR com.structurizr.command.ValidateCommand -- <message>
  at line N of <file>`, which names the offending line (verified on v2026.10.26). A failed `export` (non-zero exit, or
  a `StructurizrDslParserException` in the output) is an equally valid **validation signal** when
  you were going to export anyway. Treat either exactly like an MCP validation failure and fix
  the DSL. `validate` catches parse errors; `inspect` is the separate **model lint** on top.
- Structurizr's Mermaid uses HTML `<div>` labels and is a text preview only: don't render it to an
  image or commit it. For diagrams embedded in a repo README, commit the **SVG** from Structurizr's renderer.
- Never use `theme default`: its host died with the cloud service; export logs an EOL warning
  and renders unstyled. Write base styles; for provider icons use an **installed** theme (needs
  `-e STRUCTURIZR_THEMES=/usr/local/structurizr-themes`); see
  [structurizr-dsl.md](structurizr-dsl.md#cloud-icon-themes-aws-azure-gcp-oci-kubernetes).
- **Everything in the prebuilt image is free except `server`.** vNext moved to an **open core**
  model. Free and open source: the CLI functionality (`push`, `pull`, `export`, …), `local`, and
  `playground`. Only `server` (standing up **your own** Structurizr server) is gated. Per
  [docs.structurizr.com/binaries](https://docs.structurizr.com/binaries): *"All Structurizr
  commands are free to use from these binaries except for `server`, which requires a license."*
  So `validate`, `export`, `inspect`, `merge`, `generate` **and** the client commands
  `create`/`push`/`pull`/`list` that talk to someone else's server all cost nothing.
- **What "open core" gates:** the server core is open source; the **closed extensions** are the
  enterprise features: authentication, cloud data storage, Elasticsearch integration, Redis for
  distributed sessions, and the workspace admin API. Building `server` from source is free; the
  **prebuilt** binaries need a license, priced per installation by unique users/year
  (Small 1–20 £300/mo, Medium 21–50 £600/mo, Large 51–100 £900/mo, Enterprise 101+ by quote,
  billed annually). Don't quote these as current without checking; pricing drifts.
- **`server` does not start from the prebuilt image without a license.** The announcement's
  quickstart labels the `server` subcommand "open core version", which is
  misleading: on v2026.10.26 the container boots, prints its config, logs the lines below, and
  exits 1.

  ```text
  No license found
   - check the structurizr.license property has been configured
   - request your 14-day trial license at https://trial.structurizr.com
  ```

  So set `structurizr.license`, use the **14-day trial at trial.structurizr.com**, or build the
  open core from source. Tell the user up front, before they mount a data directory. For the multi-workspace / enterprise landscape-generation pipeline see
  [multi-system-and-enterprise.md](multi-system-and-enterprise.md).
- **`filtered` views and `perspectives`**: no headless export writes both a filtered view and its
  base, and none draws perspectives. Author explicit views instead; see
  [structurizr-dsl.md](structurizr-dsl.md) (*Filtered views*).

### PNG and SVG with Structurizr's own renderer

`export -format png|svg` runs Structurizr's own renderer (the same Dagre layout as `local`) in headless
Chromium via Playwright, either straight from the DSL (`-workspace`, the default) or against a running
`local` (`-url`, for a saved manual layout or `perspectives`). **The default `structurizr/structurizr` tags cannot do it**: they accept the
flag, then fail with *"Exporting to PNG/SVG is not supported in this build"*. Since 2026.04.19
Structurizr publishes an official **`<release>-playwright`** tag (Microsoft's Playwright Java base +
the same war + the bundled themes) that can. Pin the release:

```bash
IMG=…   # the IMG line from SKILL.md, Pinned images
cd docs/architecture
run() { docker run --rm --ipc=host -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
          -v "$PWD:/work" -w /work "$IMG" "$@"; }
run export -workspace workspace.dsl -format png -output exports   # to look at and measure
run export -workspace workspace.dsl -format svg -output exports   # to commit
```

With a saved manual layout or `perspectives`, export from a running `local` instead. The server
listens on localhost only (architecture can be sensitive), gets a name of its own so a leftover
server can't answer for it, and the wait gives up after two minutes:

```bash
name=c4-local-$$
docker run -d --rm --name "$name" -p 127.0.0.1:8080:8080 -e STRUCTURIZR_THEMES=/usr/local/structurizr-themes \
  -v "$PWD:/usr/local/structurizr" "$IMG" local || { echo "local did not start (port 8080 busy?)"; exit 1; }
for i in $(seq 60); do
  curl -fs http://localhost:8080 >/dev/null && break
  [ -n "$(docker ps -q -f name="^$name$")" ] || { docker logs "$name"; echo "local exited"; exit 1; }
  sleep 2
done
curl -fs http://localhost:8080 >/dev/null || { docker stop "$name"; echo "local not ready after 120s"; exit 1; }
# host.docker.internal is Docker Desktop; on Linux add --add-host=host.docker.internal:host-gateway
run export -format svg -url http://host.docker.internal:8080/workspace/1/diagrams -output exports
docker stop "$name"
```

Commit the SVGs (and not the PNGs) unless the diagrams go somewhere SVG won't display, such as
slides, chat or email; then commit PNG instead. Delete the `*-key.*` legends you don't use.

`STRUCTURIZR_THEMES` only matters if the DSL uses an installed theme (e.g. AWS icons); it is harmless
otherwise. In zsh, pass `-e` and its value as separate words: a `$T="-e …"` variable is not
word-split, the variable never arrives and `validate` fails with *"Theme … does not exist"*.

Gotchas (all hit for real):

- **A deployment-view relationship must not end on a deployment node** (only on container /
  software-system instances or infrastructure nodes). One such edge makes the whole view collapse to a
  2000x2000 pile of overlapping boxes, with no error, whatever the `autolayout` direction. State
  "provisioned by X" in the node's description instead, or point the edge at an infrastructure node.
- **Check the output size.** A fallback of exactly 2000x2000 means the layout failed; the exporter
  still reports success.
- **Each image (PNG or SVG) carries a render-time footer**, so every re-render changes every image even when the
  model did not. Restore unchanged images (`git checkout`) before committing, or accept the noise.
- Verified on `2026.10.26-playwright` (2026-11-13), including an AWS-themed deployment view whose
  icons render in the PNG, the SVG (base64-embedded) and the key. The earlier build-from-source
  recipe (Maven stage + `mcr.microsoft.com/playwright/java`) is only needed for an unreleased
  commit. Output files are named `<view-key>.png` / `.svg`, plus `<view-key>-key.*` for the legend.

## Image source: Structurizr's own renderer only

There is one renderer for images: Structurizr's own, on the pinned `-playwright` image, reached by
`export -workspace` (default), by `local` plus `export -url`, or by the browser at
`http://localhost:8080` for interactive tweaks. The `local` route uses Structurizr's Dagre layout plus
any saved manual layout, and it is the **only** way
`perspectives` appear (PNG/SVG shows `filtered` views but drops their base). Cost: hand-tuned layout
can drift. **vNext rebuilt this**: Dagre was upgraded and properly integrated into the renderer
(notably better at routing arrows and their labels around elements), and **server-side Graphviz
autolayout was dropped from the UI**. If a past attempt was abandoned because the automatic layout
was a mess, it is worth re-trying. Don't offer Graphviz as a UI layout option; it still exists but
is no longer wired into the UI.

**Never render an image with PlantUML, Graphviz or Mermaid, not even as a fallback.** Their layout is
far worse on anything dense, and PlantUML SVGs carry a `<?plantuml …?>` processing instruction that
some hosts reject. If `local` and the `-playwright` export can't run, say so plainly and stop; at
Tier 0, point the user at `playground.structurizr.com`. Mermaid is allowed only as an inline text
preview in chat or a Tier 0 paste-in.

## Tier 0: no tools

Still useful: author and eyeball-validate the DSL, produce a **Mermaid** export as text,
and tell the user to paste the DSL into the playground at **`https://playground.structurizr.com`**
(or the Mermaid into any Mermaid renderer). Offer to move up a tier via the setup flow.

The playground is the **free, open-source** DSL editor; it is *not* the cloud service, which is
end-of-life, so it is the right thing to point a no-tools user at. The old `structurizr.com/dsl`
URL 302-redirects there; use the canonical `playground.structurizr.com` when you write it out.

With Structurizr installed (Docker or native), the same playground runs **locally**: worth offering when the DSL is sensitive and
you'd rather it never left the machine:

```bash
docker run -it --rm -p 127.0.0.1:8080:8080 "$IMG" playground
```
