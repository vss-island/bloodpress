# <img src="docs/images/logo.svg" alt="" width="36" height="36" align="center"> Bloodpress

[![Documentation](https://img.shields.io/badge/docs-vsslog.dev-blue)](https://vsslog.dev/bloodpress/)
[![CI status](https://github.com/vss-island/bloodpress/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/vss-island/bloodpress/actions/workflows/test.yml?query=branch%3Amain)
[![Language: Blood](https://img.shields.io/badge/language-Blood-dc1f3a?logo=data%3Aimage%2Fsvg%2Bxml%3Bbase64%2CPHN2ZyB4bWxucz0iaHR0cDovL3d3dy53My5vcmcvMjAwMC9zdmciIHZpZXdCb3g9IjMzMCAyODUgMzY0IDQ2MCI%2BPHBhdGggZD0iTTQ5NC43NSAzMDcuMzdBMjAgMjAgMCAwIDEgNTI5LjI1IDMwNy4zN0w2NDguMjQgNTA5Ljk5QTE1OCAxNTggMCAxIDEgMzc1Ljc2IDUwOS45OVoiIGZpbGw9IiNmZmYiLz48L3N2Zz4%3D)](https://blood-lang.org)
[![Latest release](https://img.shields.io/github/v/release/vss-island/bloodpress)](https://github.com/vss-island/bloodpress/releases/latest)
[![License](https://img.shields.io/github/license/vss-island/bloodpress)](https://github.com/vss-island/bloodpress/blob/main/LICENSE)

Bloodpress turns a folder of Markdown posts into a static blog. It is written in
[Blood](https://github.com/anomalyco/blood) and lets you write your theme in Blood too —
from tweaking two colors to rendering completely custom HTML, layouts and shortcodes.

**[Read the documentation](https://vsslog.dev/bloodpress/)**, a site that [Kozuki](https://github.com/vss-island/kozuki) builds from [`docs/`](docs/index.md).

- Guides: [Quick start](docs/start.md) · [Publish](docs/publish.md) · [Posts & shortcodes](docs/write/posts.md) · [Themes in Blood](docs/write/theme.md)
- Architecture: [Overview](docs/architecture.md) · [Build & live preview](docs/architecture-build.md) · [Content pipeline](docs/architecture-content.md) · [Themes & isolation](docs/architecture-themes.md)
- Reference: [Settings](docs/settings.md) · [Theme SDK](docs/sdk.md) · [CLI](docs/command-line.md) · [When a build stops](docs/mistakes.md)

Like [Kozuki](https://github.com/vss-island/kozuki), a custom `theme.blood` is compiled
with **no I/O capabilities**: the compiler itself rejects a theme that tries to read files,
touch the network, or run commands.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/vss-island/bloodpress/main/install.sh | sh
```

This puts the latest release in `~/.local/bin`, on Apple silicon Macs (macOS 15 or newer) and Linux (x64 and arm64).
Run it again to upgrade.

A blog with its own `theme.blood` also needs [Blood](https://github.com/anomalyco/blood#get-started) 0.0.30 and
Clang 16 or newer (Clang 18 or newer on Linux arm64; Apple Clang 17 or newer on macOS arm64), because the theme is compiled when the blog is built. The built-in themes need neither.

[Other ways to install](docs/start.md#install) cover picking a version or folder, and building from source.

## Quick start

```sh
bloodpress init my-blog    # scaffold bloodpress.toml, content/ and a first post
bloodpress serve my-blog   # preview at http://localhost:3000 with live reload
bloodpress check my-blog   # validate front matter, dates, media and theme
bloodpress build my-blog   # write the finished site to my-blog/site
```

Pass `--out DIR` to `build` to write somewhere else, `--drafts` to `build` or `serve`
to include drafts and future-dated posts, and `--port PORT` to `serve` to pick another port.

Try the example from this repository, which has its own theme and so needs Blood:

```sh
git clone https://github.com/vss-island/bloodpress && cd bloodpress
bloodpress build example
```

## Configuration (`bloodpress.toml`)

```toml
title = "My Blog"
logo_title = "My Blog"                  # optional; defaults to title
description = "Notes and essays."
author = "Your Name"
address = "https://example.com"         # for canonical URLs, subfolders, RSS, sitemap and robots.txt
language = "en"
favicon = "/favicon.svg"                # optional; auto-detected in static/ if omitted
theme = "blood"                         # built-in preset, or a path like "theme.blood"
source = "content"                      # default
posts = "posts"                         # subfolder inside source; default
out = "site"                            # default
static = "static"                       # copied verbatim; default
assets = "assets"                       # css/ and js/ hashed automatically; default
partials = "partials"                   # loaded into site.partials; default
data = "data"                           # .yaml/.yml/.toml/.json converted for site.data; default
posts_per_home = 5                      # default
strict_media = true                     # fail on missing or external media; default
strict_front_matter = true              # fail on unknown front-matter keys; default
strict_links = true                     # fail on broken internal links or anchors; default
fields = ["art", "scene"]               # extra allowed front-matter keys

[greeting]
title = "Hi there!"
body = "Welcome to my blog."

[[menu]]
label = "About"
url = "/about/"
icon = "menu/about.svg"                 # optional partial name

[[social]]
name = "GitHub"
url = "https://github.com/you"

[params]
tagline = "Writing things down."
```

Built-in themes: `blood`, `paper`, `forest`, `ember`, `lagoon`, `cobalt`, `obsidian`, `orchid`.

## Writing posts and pages

Put posts in `content/posts/*.md` and standalone pages in `content/*.md`:

```md
---
title: "Hello World"
date: "2026-12-31"
slug: hello-world
summary: Short summary for lists and feeds.
description: Optional longer meta description.
tags: [Blood, Notes]
categories: [Tech]
cover:
  image: /images/cover.webp
  alt: Cover description
  caption: Optional *Markdown* caption
---

Write standard GitHub-flavored Markdown with syntax-highlighted code blocks.

{{< figure src="/images/demo.gif" alt="Demo" caption="Shown with a caption." >}}
{{< video src="/videos/clip.mp4" >}}
{{< audio src="/audio/clip.mp3" >}}
```

- `draft: true` hides a post until you pass `--drafts`. Values other than `true` and `false` stop the build.
- Future-dated posts wait for the first build on or after that date (their media is still checked).
- `layout: archives` renders a year-grouped archive page.
- `hidemeta: true` and `disableShare: true` hide reading metadata or share buttons on a page.
- Any other line shortcode like `{{< projects "agents" >}}` is preserved for custom Blood themes as
  `<!--bp-shortcode-N-->` in `page.body` with metadata in `page.shortcodes`. Built-in themes reject
  unknown shortcodes so typos never disappear silently.

## Write a theme in Blood

Create `theme.blood` next to `bloodpress.toml` and set `theme = "theme.blood"`.

### Extend a built-in theme

```blood
namespace theme

pub fn render(site: press.Site) -> press.Output {
    press.lagoon()
        .colors("#0b6e8a", "#ffe3a0")
        .css(".bp-hero { border-left: 4px solid var(--accent); }")
        .render(site)
}
```

Available builders on `press.Theme`:
`.accent(hex)`, `.glow(hex)`, `.colors(accent, glow)`, `.css(text)`, `.head(html)`,
`.header(html)`, `.footer(html)`, `.greeting(html)`, `.home_before_posts(html)`,
`.home_after_posts(html)`, `.fonts(display, body, mono)`.

### Build a completely custom theme

`render(site: press.Site) -> press.Output` receives the full site model — config,
posts, pages, tags, categories, hashed CSS/JS asset URLs, partials, and parsed `data/`
JSON — and returns the files to write (or errors to stop the build):

- `site.param(key)`, `site.partial(key)`, `site.partials_in(prefix)`
- `site.script(name)`, `site.data_raw(name)`, `site.data_json(name)`, `site.url(path)`, `site.base_path()`, `site.href(path)`
- `press.rewrite_root_urls(html, base)`
- `page.extra_str(key)`
- `press.json_get`, `press.json_str`, `press.json_list`, `press.json_items`
- `press.escape_html`, `press.escape_attr`, `press.json_text`, `press.url_encode`, `press.slugify`, `press.fill`
- `press.iso_date`, `press.long_date`, `press.rfc822_date`, `press.smart_quotes`, `press.clean_svg`
- `press.share_buttons`, `press.social_icon`, `press.render_feed`, `press.render_sitemap`, `press.render_robots`
- `out.add(path, text)`, `out.add_page(route, html)`, `out.fail_with(message)`

### Theme safety

`theme.blood` is compiled in an isolated workspace with `caps: []` and called from a
capability-less function. The Blood compiler rejects themes that attempt to use
`Fs`, `Env`, `Net`, `Process`, `Stdio`, or foreign extern services. Builds also enforce
a compile and execution timeout.

This is a language-level limit rather than an OS sandbox, and Blood is young, so build
untrusted pull requests with `pull_request` (no secrets), never `pull_request_target`.

## Deploy with GitHub Actions

```yaml
steps:
  - uses: actions/checkout@v4
  - uses: vss-island/bloodpress@v0.1.1
    id: site
  - uses: actions/upload-pages-artifact@v3
    with:
      path: ${{ steps.site.outputs.path }}
```

Or pass `out: public` to build into a directory Cloudflare Pages publishes.

## Developing Bloodpress

Default theme files live in `theme/` and the pure theme SDK lives in `press/`.
After editing either folder, regenerate the embedded sources and run the checks:

```sh
blood run bloodpress.embed.main
blood check
blood lint
blood test
```

### Release a new version

1. Change the version in `package.blood` and `main.blood`, and the `bloodpress@v...` references in `README.md` and
   `docs/publish.md`. Merge that to `main`.
2. Tag the merged commit with the same version:

   ```sh
   git fetch origin main &&
     git tag -a v1.2.3 -m "Bloodpress 1.2.3" origin/main &&
     git push origin v1.2.3
   ```

The [release workflow](.github/workflows/release.yml) then runs the tests, builds and tries the binaries, and publishes
them as a GitHub release, where `install.sh` finds them. If a job fails because GitHub had no free runner, rerun the
failed jobs.

## License

[MIT](LICENSE).
