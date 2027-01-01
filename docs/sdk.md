# Theme SDK

A custom `theme.blood` imports the pure `press` namespace. It depends only on `std` and has no capabilities.

## Data types

<div class="filterable" data-label="Filter types">

| Type | Fields |
| --- | --- |
| `press.Site` | `config`, `posts`, `pages`, `tags`, `categories`, `assets`, `partials`, `data`, `year`, `today` |
| `press.Config` | `title`, `logo_title`, `description`, `author`, `address`, `language`, `favicon`, `posts_per_home`, `menu`, `greeting`, `socials`, `params` |
| `press.Page` | `title`, `description`, `summary`, `intro`, `path`, `date`, `cover`, `layout`, `is_post`, `hide_meta`, `hide_share`, `tags`, `categories`, `extra`, `body`, `minutes`, `word_count`, `shortcodes`, `source_file` |
| `press.Date` | `year: i32`, `month: u64`, `day: u64` |
| `press.Term` | `name`, `slug`, `posts: Vec<u64>` (indices into `site.posts`) |
| `press.Shortcode` | `index`, `raw`, `name`, `args`, `file` |
| `press.Assets` | `stylesheet: str`, `scripts: Vec<Entry>` |
| `press.Entry` | `key: str`, `value: str` |
| `press.File` | `path: str`, `text: str` |
| `press.Output` | `files: Vec<File>`, `errors: Vec<str>` |

</div>

## Methods

- `site.param(key) -> str` — looks up a `[params]` value.
- `site.partial(key) -> Option<str>` — reads a file loaded from `partials/`.
- `site.partials_in(prefix) -> Vec<Entry>` — returns all partials under `prefix` with `prefix` stripped from each key.
- `site.script(name) -> str` — returns the hashed URL of `assets/js/<name>.js`.
- `site.data_raw(name) -> Option<str>` — returns the raw JSON string for `data/<name>.*`.
- `site.data_json(name) -> Option<std.json.Value>` — parses `data/<name>.*` as JSON.
- `site.base_path() -> str` — returns the subfolder path of `config.address` (e.g. `"/blog"` or `""`).
- `site.href(path) -> str` — prefixes root-relative URLs with `site.base_path()`.
- `site.url(path) -> str` — joins `config.address` and `path` without doubling subfolders.
- `page.extra_str(key) -> str` — reads `art`, `scene`, or any custom field listed in `fields`.
- `Output.new()`, `Output.err(message)` — construct an output.
- `out.add(path, text)` — write a file at a relative path such as `"404.html"` or `"index.xml"`.
- `out.add_page(route, html)` — write a clean route (`"/"` -> `"index.html"`, `"/about/"` -> `"about/index.html"`).
- `out.fail_with(message)` — record an error that stops the build.

## Helper functions

- **HTML & URLs:** `press.escape_html`, `press.escape_attr`, `press.json_text`, `press.url_encode`, `press.slugify`,
  `press.rewrite_root_urls(html, base)`, `press.fill(template, values)` (single-pass `{{key}}` replacement).
- **Dates & prose:** `press.iso_date`, `press.long_date`, `press.rfc822_date`, `press.days_from_date`,
  `press.smart_quotes`.
- **SVG & JSON:** `press.clean_svg(file, source, ship)`, `press.json_get`, `press.json_str`, `press.json_list`,
  `press.json_items`.
- **Components & feeds:** `press.social_icon(name)`, `press.share_buttons(title, permalink, list_class)`,
  `press.render_feed(site, title, path, posts)`, `press.render_sitemap(site, entries)`, `press.render_robots(site)`.

> [!TIP]
> For how `press` is embedded into the binary, compiled alongside a user's `theme.blood` with `caps: []`, and used to
> generate OKLab color tokens, read [Themes, SDK and isolation](architecture-themes.md).
