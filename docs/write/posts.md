# Posts, pages and shortcodes

Bloodpress reads Markdown files from `content/` (posts in `content/posts/`), static assets from `static/`, optional
custom styles/scripts from `assets/`, optional SVG or HTML snippets from `partials/`, and optional structured data from
`data/`.

## Folder layout

```text
my-blog/
  bloodpress.toml
  theme.blood         # optional custom theme
  content/
    about.md          # -> /about/
    archives.md       # -> /blog/ (when url: /blog/ and layout: archives)
    posts/
      hello-world.md  # -> /posts/hello-world/
  static/             # copied verbatim (images, fonts, favicon.svg, ...)
  assets/
    css/*.css         # concatenated, minified and content-hashed
    js/*.js           # content-hashed into /js/<name>.<hash>.js
  partials/           # loaded into site.partials for custom themes
  data/               # .yaml, .yml, .toml, .json converted for site.data
```

## Front matter

Every Markdown file starts with YAML front matter between `---` lines. Both Unix (`\n`) and Windows (`\r\n`) line
endings are supported.

| Key | Applies to | Meaning |
| --- | --- | --- |
| `title` | posts, pages | Title shown in the heading, `<title>`, feeds and social cards |
| `date` | posts | Publication date as `YYYY-MM-DD`; future dates wait until that day |
| `slug` | posts, pages | Address override (defaults to a slug of the filename) |
| `url` | pages | Full path override such as `"/blog/"` or `"/about"` |
| `summary` | posts, pages | Short summary for post lists and feeds |
| `description` | posts, pages | Longer meta description (falls back to `summary`) |
| `intro` | pages | Markdown line or two rendered right under the page title |
| `cover` | posts, pages | Map with `image` (required), `alt` and optional Markdown `caption` |
| `layout` | pages | Set to `"archives"` for a chronological year-grouped post archive |
| `tags` | posts | List or single string; merged case-insensitively by slug |
| `categories` | posts | List or single string; merged case-insensitively by slug |
| `category` | posts | Accepted without error for compatibility with older posts |
| `draft` | posts, pages | `true` hides the page unless `--drafts` is passed |
| `hidemeta` | posts | `true` hides date and reading time on the post page |
| `disableShare` | posts, pages | `true` hides share buttons on the page |
| `art`, `scene` | posts, pages | Stored in `page.extra` for custom themes |

Any other key stops the build unless you list it under `fields` in `bloodpress.toml` (or set
`strict_front_matter = false`).

> [!TIP]
> Custom front-matter fields listed in `fields` (plus `art` and `scene`) are passed to themes as `page.extra` and can
> be read with `page.extra_str(key)`. See [Content and rendering pipeline](../architecture-content.md) for the full
> validation flow.

## Covers

```yaml
cover:
  image: /images/hello-world.webp
  alt: A bright harbor at sunrise
  caption: Early morning before the first post.
```

## Shortcodes

Three shortcodes work out of the box when placed on a line of their own:

```md
{{< figure src="/images/demo.gif" alt="Demo" caption="Shown with a *Markdown* caption." >}}
{{< video src="/videos/clip.mp4" >}}
{{< audio src="/audio/clip.mp3" >}}
```

Lines inside fenced code blocks (`` ``` `` or `~~~`) or 4-space/tab indented code blocks are left untouched, so you can
safely show shortcode examples in documentation or tutorials.

Any other line shortcode such as `{{< projects "agents" >}}` is preserved in `page.body` as `<!--bp-shortcode-N-->`
with its details in `page.shortcodes`. Custom Blood themes can expand it; built-in themes stop the build so typos are
never dropped silently.

## Tags and categories

Tags and categories are grouped by URL slug (`press.slugify`). `"Go"` and `"go"` merge into a single `/tags/go/` page
without losing posts, and other punctuation becomes a dash. `"C"`, `"C#"` and `"C++"` stay apart, as
`/tags/c/`, `/tags/c-sharp/` and `/tags/c-plus-plus/` (and `"C/C++"` becomes `/tags/c-c-plus-plus/`).

## Media and link checks

- With `strict_media = true` (default), every `<img>`, `<video>`, `<audio>` and `<source>` must point to an existing
  file under `static/` (starting with `/`, never `//` or `https://`). Future-dated posts are checked too; drafts are
  skipped.
- With `strict_links = true` (default), every internal link and `#anchor` in Markdown is checked against the built
  pages and static files.

> [!NOTE]
> Both checks run in memory during `build()`, so `bloodpress check` catches broken media and links without touching your
> output directory. Learn more in [Build pipeline and live preview](../architecture-build.md#internal-link-and-anchor-checking).
