# How Bloodpress fits together

Bloodpress is a small, zero-magic static blog engine written in [Blood](https://github.com/anomalyco/blood). A single
binary reads a folder of Markdown and TOML, runs either a built-in theme or a capability-less custom `theme.blood`,
checks every invariant in memory, and writes a clean output tree tracked by a manifest.

![Bloodpress build and write pipeline diagram](diagrams/build-pipeline.excalidraw)

## Design philosophy

- **Pure boundary between engine and theme.** The engine (`bloodpress`) handles filesystem I/O, TOML/YAML parsing,
  Markdown rendering, media/link checks, and the dev server. Themes live strictly behind the pure `press` SDK, receiving
  a `press.Site` value and returning a `press.Output` value.
- **Compiler-enforced theme safety.** Custom `theme.blood` files are compiled inside an isolated workspace where the
  `theme` and `press` packages declare `caps: []`. Trying to use `Fs`, `Env`, `Net`, `Process`, `Stdio`, or `extern`
  services fails at compile time.
- **Fail fast before touching disk.** `build()` performs every parse, render, path-safety, static-conflict, and link
  check in memory. `write()` only runs once the full `Built` value passes validation — and `check` and `serve` skip
  `write()` altogether.
- **Safe incremental cleanup.** Outputs are tracked in `.bloodpress-files` using a two-phase manifest write, so stale
  pages are pruned without ever deleting unrelated files or `.git`.
- **Single binary with embedded sources.** `embed.blood` packs both the default assets (`theme/`) and the pure SDK
  (`press/`) directly into the compiled binary so `bloodpress` works from any working directory.

## Deep dives

::: cards
- [Build pipeline and live preview](architecture-build.md) How `config.blood`, `site.blood`, and `serve.blood` guard paths, hash assets, check links, write atomically, and live-reload the browser.
- [Content and rendering pipeline](architecture-content.md) How `content.blood` and `text.blood` validate YAML front matter, shield shortcodes, render GFM Markdown, highlight code, and convert `data/` files to JSON.
- [Themes, SDK and isolation](architecture-themes.md) How `own.blood` compiles custom themes with `caps: []`, how `embed.blood` packages `press/`, and how OKLab palette rotation keeps themes readable.
:::

## Module map

<div class="filterable" data-label="Filter modules">

| File | Namespace | Capabilities | Responsibility |
| --- | --- | --- | --- |
| `main.blood` | `bloodpress` | `std.sys.Host` | CLI parser (`build`, `check`, `serve`, `init`), blog scaffolder, and exit codes (`0`, `1`, `2`) |
| `config.blood` | `bloodpress` | Pure | `Config.parse()`, strict 24-key TOML validation, `address` checks, and `Config.to_press()` |
| `site.blood` | `bloodpress` | `Fs`, `Clock`, `Env`, `Process` | `build()` orchestrator, overlap guards, assets/partials/data/static collection, taxonomy builder, link checker, and atomic `write()` |
| `content.blood` | `bloodpress` | Pure | Front-matter parser, boolean/date/route guards, shortcode shielder, Markdown pipeline, heading anchors, media scanner, YAML/TOML/JSON converters |
| `text.blood` | `bloodpress` | Pure | `emoji()`, `smart()`, `syntax`-backed `highlight()`, `count_words()`, `squeeze_css()`, `slugify()`, and `folder()` |
| `own.blood` | `bloodpress.own` | `Fs`, `Env`, `Process` | Isolated 3-package workspace builder, `Xxh64` cache + exclusive lock, compile/run timeouts, and error sanitization |
| `serve.blood` | `bloodpress` | `Fs`, `Env`, `Process`, `Net`, `Poll`, `Clock` | `Preview` `http.App` layer on `127.0.0.1:port`, per-request rebuilds, `Xxh64` state fingerprint, and 1-second reload poller |
| `embed.blood` | `bloodpress.embed` | `Fs` (generator tool) | Packs `theme/*` into `press/default_assets.blood` and `press/*` into `embedded.blood` |
| `embedded.blood` | `bloodpress.embedded` | Pure (generated) | Raw-string copies of `press/*.blood` shipped inside the binary |
| `press/press.blood` | `press` | Pure (`caps: []`) | Public SDK structs (`Site`, `Page`, `Output`, ...), URL helpers, `slugify`, `fill`, dates, `smart_quotes`, JSON helpers, icons, feeds, sitemap, robots |
| `press/shades.blood` | `press.shades` | Pure (`caps: []`) | Perceptual OKLab hue-rotation generator producing 15 paired light/dark CSS tokens |
| `press/themes.blood` | `press` | Pure (`caps: []`) | 8 built-in presets, fluent `Theme` builders, and the default HTML/RSS/sitemap/JSON-LD renderer |
| `press/default_assets.blood` | `press` | Pure (generated) | `DEFAULT_CSS`, `DEFAULT_JS`, and `LICENSE` embedded from `theme/` |

</div>

## Dependency boundaries

`package.blood` keeps dependencies minimal and explicitly grants capabilities only to `http`:

- **Pure Blood deps (no capabilities):** `md`, `yaml`, `toml`, `html`, `syntax`.
- **Network/server dep:** `http` (with `.Clock`, `.Fs`, `.Net`, `.Process`, `.Random`, `.Scheduler` and scoped grants
  for `http.schedule`, `http.tls`, and `http.tls.io`).
- **Custom theme runtime:** `press` and `theme` depend solely on `std` with `caps: []`.
