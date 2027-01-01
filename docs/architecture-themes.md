# Themes, SDK and isolation

Bloodpress treats themes as pure functions from `press.Site` to `press.Output`. This page explains how default assets
and the SDK are embedded, how `own.blood` compiles custom `theme.blood` files without I/O rights, and how `press/`
renders colors, pages, and feeds.

![Capability-less custom theme compilation and embedding diagram](diagrams/theme-compilation.excalidraw)

## Embedding default assets and the SDK

To ship a standalone binary that can compile custom themes offline from any directory, `embed.blood` runs as a build-time
generator (`blood run bloodpress.embed.main`):

1. Reads `theme/bloodpress.css`, `theme/bloodpress.js`, and `theme/license.txt` and writes them as raw-string constants
   (`DEFAULT_CSS`, `DEFAULT_JS`, `LICENSE`) into `press/default_assets.blood`.
2. Reads `press/press.blood`, `press/shades.blood`, `press/themes.blood`, and the freshly generated
   `press/default_assets.blood` and packs them into `bloodpress.embedded.PRESS` inside `embedded.blood`.

Both generated files are checked into the repository so `blood build` needs no extra codegen step.

## Isolated theme compilation

When `bloodpress.toml` sets `theme` to a file ending in `.blood`, `site.blood` delegates to `bloodpress.own.render()`
(`own.blood`).

### The 3-package workspace

`workspace_files()` constructs an isolated Blood workspace in memory containing:

| Member | Capabilities | Dependencies | Role |
| --- | --- | --- | --- |
| `press` | `caps: []` | `std` only | Embedded copy of the pure `press` SDK + default assets |
| `theme` | `caps: []` | `press` (`caps: []`) | The blog's `theme.blood` source |
| `runner` | `caps: [.Fs, .Env, .Stdio]` | `press` (`caps: []`), `theme` (`caps: []`) | Tiny JSON bridge calling `theme.render(site)` through a capability-less helper |

Inside `runner/main.blood`, `run_theme` intentionally omits any `needs { ... }` clause:

```blood
priv fn run_theme(site: press.Site) -> press.Output { theme.render(site) }
```

Because both `theme` and `run_theme` have zero capabilities, the Blood compiler itself rejects any theme attempting to
use `Fs`, `Env`, `Net`, `Process`, `Stdio`, or foreign `extern` services.

### Caching, locking, and atomic swaps

- **Cache path:** Uses `$XDG_CACHE_HOME/bloodpress/theme-<xxh64>` (falling back to `$HOME/.cache/bloodpress/theme-<xxh64>`).
  The `Xxh64` key hashes every workspace file's path and contents plus the installed Blood compiler version, so
  editing `theme.blood`, changing the embedded SDK or runner, or upgrading Blood invalidates the cache automatically.
- **Concurrency:** `std.sys.Fs.with_lock("$folder/lock", .Exclusive, ...)` serializes parallel builds targeting the
  same theme hash.
- **Atomic compilation:** Invokes `blood build --dev runner.main -o $bin.new` (trying `blood` on `PATH`, then
  `$HOME/.blood/bin/blood`) and renames `$bin.new` to `runner` only after a zero exit code.
- **Cleanup:** `tidy()` removes sibling `theme-*` cache folders whose modification time is more than one hour old.
- **JSON IPC:** Encodes `press.Site` to `in-<id>.json`, runs `runner` with both file paths as CLI arguments, reads
  `out-<id>.json`, decodes `press.Output`, and deletes both temporary JSON files on success or failure.

### Timeouts and output sanitization

- **Compile timeout:** `COMPILE_LIMIT_NS = 60s`.
- **Execution timeout:** `RUN_LIMIT_NS = 30s` (catches infinite loops inside `theme.render`).
- **Path rewriting:** Replaces `theme/theme.blood` with the user's configured filename (e.g. `theme.blood`) so compiler
  diagnostics point directly to the author's file.
- **CI command escaping:** `quoted()` replaces `::` with `: :` and `##[` with `# #[` so untrusted theme errors cannot
  inject GitHub Actions workflow commands.
- **Helpful capability hint:** When compiler stderr mentions `service_wiring` or `capability`, Bloodpress appends a
  plain-English reminder that themes only transform `press.Site` into `press.Output`.

> [!WARNING]
> Capability isolation is a **language-level** guarantee enforced by the Blood compiler, not an OS sandbox. Because
> Blood is still young, always run pull requests from forks on `pull_request` (without secrets), never
> `pull_request_target`.

## OKLab palette generation

All 8 built-in presets (`blood`, `paper`, `forest`, `ember`, `lagoon`, `cobalt`, `obsidian`, `orchid`) start from a
single tuned crimson palette (`BASE_ACCENT = "#cf0a26"`) containing 15 light/dark token pairs in `press/shades.blood`:
`bg`, `ink`, `soft`, `line`, `panel`, `link`, `accent`, `accent-soft`, `code-bg`, `code-ink`, `code-keyword`,
`code-string`, `code-comment`, `code-number`, and `code-name`.

When given a custom accent `#rrggbb`, `shade()` computes each token in perceptual OKLab space:

1. Converts sRGB channels to linear RGB and transforms `BASE_ACCENT`, target `accent`, and each base token into
   OKLab `(L, a, b)`.
2. Rotates the base token's `(a, b)` chroma vector by the hue angle from `BASE_ACCENT` to the target accent, damped by
   $\min\left(1, (m / 0.085)^{1.8}\right)$ so near-neutral accents like `paper` and `obsidian` stay tasteful instead
   of turning overly saturated.
3. Runs a 20-step binary search on lightness `L` to preserve the original token's relative luminance
   ($Y = 0.2126R + 0.7152G + 0.0722B$).
4. For each candidate `L`, `fitted()` runs a 20-step binary search on chroma scale `k` so the result stays strictly
   inside the sRGB `[0, 1]` gamut.
5. Emits `:root`, `:root[data-theme="dark"]`, and `@media(prefers-color-scheme:dark){:root[data-theme="auto"]{...}}`
   alongside `--glow`, `--code-added`, and `--code-removed`.

## Default renderer outputs

`Theme.render()` (`press/themes.blood`) checks that both `accent_hex` and `glow_hex` are valid `#rrggbb` strings and
rejects any unexpanded `p.shortcodes` on posts or pages. It then emits:

| Output path | Contents |
| --- | --- |
| `bloodpress/style.<sha256[:16]>.css` | Generated OKLab tokens + font overrides + `DEFAULT_CSS` + `extra_css` |
| `bloodpress/app.<sha256[:16]>.js` | `DEFAULT_JS` (theme toggle, back-to-top button, smooth anchor scrolling, and code copy buttons) |
| `bloodpress/license.txt` | Embedded license text |
| `index.html` | Greeting hero, `home_before_posts_html`, up to `posts_per_home` recent posts, `home_after_posts_html`, and `Organization` JSON-LD |
| `posts/<slug>/index.html` | Single post with `BreadcrumbList` & `BlogPosting` JSON-LD, tags, newer/older navigation, and share buttons |
| `<page>/index.html` | Standalone page, or year-grouped post archive when `layout: archives` |
| `posts/index.html`, `posts/index.xml` | Full post list and RSS 2.0 feed |
| `tags/`, `categories/` (+ per-term subpages) | Term clouds, per-term post lists, and per-term RSS 2.0 feeds |
| `404.html` | Missing-page view (excluded from page count) |
| `index.xml` | Root RSS 2.0 feed for all published posts |
| `sitemap.xml` | XML sitemap (emitted only when `config.address` is non-empty) |
| `robots.txt` | Allows crawlers and links to `sitemap.xml` when `config.address` is set (overridden if `static/robots.txt` exists) |

## Key pure SDK helpers

`press/press.blood` provides reusable, capability-free building blocks for custom themes:

- **URL rewriting:** `site.base_path()`, `site.href(path)`, `site.url(path)`, and `press.rewrite_root_urls(html, base)`
  (which rewrites root-relative `href="/..."` and `src="/..."` attributes while skipping `<code>` and `<pre>` blocks).
- **Single-pass templating:** `press.fill(template, values)` substitutes `{{key}}` in one pass so substituted values
  are never re-scanned.
- **Unicode-friendly slugs:** `press.slugify()` lowercases ASCII, preserves UTF-8 non-ASCII bytes (`>= 128`), and maps
  `+` to `-plus` and `#` to `-sharp`.
- **Calendar math:** `press.days_from_date()` implements Howard Hinnant's civil-to-days algorithm; `iso_date()`,
  `long_date()`, and `rfc822_date()` format dates without relying on platform locale APIs.
- **Typography & SVGs:** `press.smart_quotes()` converts straight quotes, `--`, and `...` outside HTML tags and code
  blocks; `press.clean_svg()` strips leading `{{/* ... */}}` comments and injects `ship.svg` while rejecting unknown
  `{{` directives.
- **JSON & social helpers:** `json_get`, `json_str`, `json_list`, `json_items`, `social_icon` (8 platforms plus a
  generic link icon), and `share_buttons` (7 targets).

See the full API reference in [Theme SDK](sdk.md).
