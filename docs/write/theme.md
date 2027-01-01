# Write a theme in Blood

Bloodpress ships with eight color presets, and you can go further by adding a `theme.blood` file next to
`bloodpress.toml`.

```toml
theme = "theme.blood"
```

Your theme is compiled when the blog is built, so you need [Blood](https://github.com/anomalyco/blood#get-started)
0.0.30 and Clang 16 or newer (Clang 18 or newer on Linux arm64; Apple Clang 17 or newer on macOS arm64). The eight built-in themes work without them, and the
[GitHub Action](../publish.md) installs Blood for you.

## Start from a built-in preset

Every theme file lives in `namespace theme` and exports `pub fn render(site: press.Site) -> press.Output`. The simplest
theme customizes one of the built-in presets:

```blood
namespace theme

pub fn render(site: press.Site) -> press.Output {
    press.lagoon()
        .colors("#0b6e8a", "#ffe3a0")
        .css(".bp-hero { border-left: 4px solid var(--accent); }")
        .render(site)
}
```

The built-in presets are `press.blood()`, `paper()`, `forest()`, `ember()`, `lagoon()`, `cobalt()`, `obsidian()` and
`orchid()`.

![OKLab palette generation flow](../diagrams/oklab-palette.excalidraw)

> [!TIP]
> Picking any `#rrggbb` accent automatically rotates all 15 light and dark CSS tokens in OKLab space while keeping
> relative luminance fixed for readable contrast. See
> [OKLab palette generation](../architecture-themes.md#oklab-palette-generation) for the exact math.

| Method | What it does |
| --- | --- |
| `.accent(hex)` | Sets the primary accent color (`#rrggbb`); OKLab shades keep light/dark text readable |
| `.glow(hex)` | Sets the secondary highlight color (`#rrggbb`) |
| `.colors(accent, glow)` | Sets both accent and glow colors |
| `.css(text)` | Appends CSS after the default stylesheet |
| `.head(html)` | Inserts HTML into `<head>` |
| `.header(html)` | Replaces the default header |
| `.footer(html)` | Replaces the default footer |
| `.greeting(html)` | Replaces the home page greeting card |
| `.home_before_posts(html)` | Inserts HTML between the greeting and recent posts |
| `.home_after_posts(html)` | Inserts HTML after the recent posts list |
| `.fonts(display, body, mono)` | Overrides `--font-display`, `--font-body` and `--font-mono` |

## Build a completely custom theme

For full control over HTML, layouts, interactive maps or custom shortcodes, construct a `press.Output` directly:

```blood
namespace theme

pub fn render(site: press.Site) -> press.Output {
    let out = press.Output.new()
    let rows = ""
    for p in site.posts {
        rows.push("<li><a href=\"${press.escape_attr(site.href(p.path))}\">${press.escape_html(p.title)}</a></li>")
    }
    let home = "<!doctype html><html><title>${press.escape_html(site.config.title)}</title><ul>$rows</ul></html>"
    out.add_page("/", home)
    out.add("index.xml", press.render_feed(site, site.config.title, "/", site.posts))
    out
}
```

- Use `site.href(path)` for internal links and asset URLs so your theme works in subfolders too.
- Use `press.rewrite_root_urls(p.body, site.base_path())` when rendering Markdown HTML that may contain `/images/...`
  or `/posts/...`.
- Read data files from `data/` with `site.data_json("projects")` and SVG/HTML snippets from `partials/` with
  `site.partial(...)` or `site.partials_in(...)`.
- Expand custom shortcodes by replacing `<!--bp-shortcode-${sc.index}-->` in `p.body` using `p.shortcodes`, and call
  `out.fail_with(...)` for unknown shortcodes or missing data.

See the full API in [Theme SDK](../sdk.md).

## Safety

Your `theme.blood` is compiled in an isolated workspace where the `theme` package declares `caps: []` and is called
from a function with no capabilities. The Blood compiler refuses any theme that tries to read files, inspect
environment variables, open network connections, spawn processes, print to stdio or call foreign `extern` services.

Builds also enforce compile and execution timeouts, and escape GitHub Actions workflow commands (`::`, `##[`) in error
output.

> [!NOTE]
> This is a language-level limit rather than an OS sandbox, and Blood is young. Run pull requests from forks using the
> `pull_request` event (without secrets), never `pull_request_target`.
>
> For how the isolated 3-package workspace, cache locking, and timeouts work, read
> [Themes, SDK and isolation](../architecture-themes.md).
