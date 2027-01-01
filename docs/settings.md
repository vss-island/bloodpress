# Settings

All settings live in `bloodpress.toml`. Only `title` is required. Unknown or mistyped keys stop the build.

<div class="filterable" data-label="Filter settings">

| Setting | Default | Meaning |
| --- | --- | --- |
| `title` | | Site title |
| `logo_title` | `title` | Brand label shown in the header |
| `description` | `""` | Site description for `<meta>` tags, feeds and JSON-LD |
| `author` | `""` | Author name for structured post metadata |
| `address` | `""` | Full site URL (e.g. `"https://example.com"` or `"https://example.com/blog"`). Enables canonical links, sitemap, `robots.txt` and subfolder URL prefixing |
| `language` | `"en"` | HTML `lang` attribute and RSS `<language>` |
| `favicon` | auto-detected | Path under `static/` such as `"/favicon.svg"`. If omitted, checks `favicon.svg`, `favicon.ico`, `favicon.png`, `icons/favicon.svg` and `icons/favicon.ico` |
| `theme` | `"blood"` | Built-in theme name, or a path ending in `.blood` |
| `source` | `"content"` | Folder containing standalone pages and `posts` |
| `posts` | `"posts"` | Subfolder inside `source` containing blog posts |
| `out` | `"site"` | Output folder; must not overlap the project root or any input folder |
| `static` | `"static"` | Folder copied verbatim into the output, without hidden files other than `.well-known/` |
| `assets` | `"assets"` | Optional folder with `css/*.css` and `js/*.js` to minify/hash |
| `partials` | `"partials"` | Optional folder loaded into `site.partials` |
| `data` | `"data"` | Optional folder of `.yaml`, `.yml`, `.toml` and `.json` files loaded into `site.data` |
| `posts_per_home` | `5` | Number of recent posts shown on the home page (must be at least `1`) |
| `strict_media` | `true` | Stop the build on missing or external media |
| `strict_front_matter` | `true` | Stop the build on unknown front-matter keys |
| `strict_links` | `true` | Stop the build on broken internal links or `#anchor` targets |
| `fields` | `[]` | Extra allowed front-matter keys exposed in `page.extra` |

</div>

## Built-in themes

| Name | Colors |
| --- | --- |
| `"blood"` | Crimson and ice |
| `"paper"` | Slate and crisp blue |
| `"forest"` | Forest green and pale gold |
| `"ember"` | Burnt orange and ice |
| `"lagoon"` | Teal lagoon and pale gold |
| `"cobalt"` | Cobalt blue and ice |
| `"obsidian"` | Dark stone and warm gold |
| `"orchid"` | Violet orchid and ice |

## Navigation, greeting, socials and params

```toml
[greeting]
title = "Hi there!"
body = "Welcome to my blog."

[[menu]]
label = "About"
url = "/about/"
icon = "menu/about.svg"   # optional partial key

[[social]]
name = "GitHub"
url = "https://github.com/you"

[params]
tagline = "Writing things down."
```

`[params]` accepts strings, integers and booleans (converted to strings for `site.param(...)`).
