# Content and rendering pipeline

`content.blood` and `text.blood` transform raw Markdown files and structured `data/` files into the validated,
JSON-serializable `press.Page` and `press.Entry` values handed to themes.

![Bloodpress content and Markdown rendering pipeline](diagrams/content-pipeline.excalidraw)

## Front-matter parsing and validation

`parse_page()` runs on every `.md` file directly inside `content/posts/` (`is_post = true`) and `content/`
(`is_post = false`). Both directories are scanned non-recursively and sorted alphabetically.

1. **Line endings & fence detection:** Normalizes `\r\n` and `\r` to `\n`, requires a leading `---\n`, and locates the
   closing `---` with `find_closing_front_matter()`. A `---` line closes front matter only when followed immediately by
   `\n` or end-of-file, so horizontal rules or dashes inside quoted YAML values do not truncate the header.
2. **Strict key checking:** When `strict_front_matter = true`, every top-level key must appear in the 17 base keys
   (`BASE_PAGE_KEYS`) or the project's `fields` list from `bloodpress.toml`:
   `title`, `date`, `slug`, `url`, `summary`, `description`, `intro`, `art`, `scene`, `cover`, `layout`, `tags`,
   `categories`, `category`, `draft`, `hidemeta`, `disableShare`.
   Note that `category` is accepted for compatibility, while `tags` and `categories` populate `page.tags` and
   `page.categories`.
3. **Boolean flags:** `draft`, `hidemeta`, and `disableShare` pass through `flag()`, which accepts only `"true"`,
   `"false"` (case-insensitive), null, or missing. Values like `yes` or `1` stop the build so a draft can never leak.
4. **Calendar dates:** `parse_date()` requires strict `YYYY-MM-DD` formatting with leap-year-aware `days_in_month()`
   and `0 < year < 10_000`.
5. **Routes & safety:** Posts route to `/posts/<slug>/`. Standalone pages use `url` (prefixed with `/` and suffixed
   with `/`) when set, otherwise `/<slug>/`. When `slug` is omitted, `page_slug()` slugifies the filename without `.md`.
   Any route containing `..`, `//`, `?`, `#`, `%`, or `\` fails immediately.
6. **Covers & extra fields:** `cover` must be a YAML map containing only `image` (required), `alt`, and optional
   Markdown `caption`, rendered into `<figure class="cover">`. `art`, `scene`, and any custom key listed in `fields`
   are copied (when non-empty) into `page.extra`.

> [!IMPORTANT]
> Duplicate routes are checked across **both** posts and standalone pages using a shared `seen_routes: Map<str, str>`.
> For posts, `check_media()` runs when `!parsed.hidden` (so future-dated posts are validated while drafts are skipped).
> For standalone pages, drafts are skipped before `check_media()` runs.

## Shortcode shielding and Markdown rendering

`render_body()` turns the Markdown body after the closing `---` into HTML plus a list of custom `press.Shortcode`
records. It scans line-by-line **before** running the Markdown parser:

- **Fenced code blocks:** `open_fence()` and `closes_fence()` follow CommonMark rules for `` ``` `` and `~~~` (up to 3
  leading spaces, matching fence character, closing length at least equal to opening length, and no backticks inside a
  backtick fence's info string). Everything inside fences is passed through verbatim.
- **Indented code blocks:** Lines starting with 4 or more spaces or a tab (`\t`) are never scanned for shortcodes.
- **Built-in shortcodes:** Standalone lines matching `{{< figure ... >}}`, `{{< video ... >}}`, or `{{< audio ... >}}`
  are rendered immediately to HTML, stored in `blocks`, and replaced by `<!--bp-builtin-N-->` placeholders so the
  Markdown parser cannot wrap or alter their tags.
- **Custom shortcodes:** Any other standalone `{{< name args >}}` line is replaced by `<!--bp-shortcode-N-->` and
  recorded as a `press.Shortcode { index, raw, name, args, file }`. Themes can expand these markers; built-in themes
  fail the build on any unexpanded shortcode.

Once shortcodes are shielded, the body flows through six passes:

```text
text
 -> emoji()             # ":wave:" -> 👋, ":smile:" -> 😄
 -> md.to_html_with()   # GFM, unsafe_html: true, heading_ids: true
 -> smart()             # press.smart_quotes() (skips tags, <code>, <pre>)
 -> restore built-ins   # replace <!--bp-builtin-N--> with figure/video/audio HTML
 -> highlight()         # syntax.start(lang) + syntax.lex_line() on code blocks
 -> link_headings()     # append <a hidden class="anchor" ...>#</a> to <hN id="...">
```

### Syntax highlighting tokens

`highlight()` (`text.blood`) finds `<pre><code class="language-...">`, decodes HTML entities, lexes each line with
Blood's `syntax` package, and wraps spans in CSS classes matched by `theme/bloodpress.css`:

| `syntax.Tone` | CSS class |
| --- | --- |
| `Keyword`, `Operator` | `code-keyword` |
| `StringLit`, `Constant` | `code-string` |
| `Comment`, `Info` | `code-comment` |
| `Number` | `code-number` |
| `Type`, `Function`, `Property` | `code-name` |
| `Addition` | `code-added` |
| `Deletion` | `code-removed` |

### Word count and reading time

`count_words()` (`text.blood`) counts whitespace-separated tokens outside `<...>` HTML tags. Reading time rounds up at
213 words per minute:

$$\text{minutes} = \left\lfloor \frac{\text{word\_count} + 212}{213} \right\rfloor$$

## Media extraction

`media()` (`content.blood`) scans rendered `cover` and `body` HTML for `<img`, `<source`, `<video`, and `<audio` tags
and extracts each `src="..."` attribute. For `<img>` and `<source>`, even an empty `src` is recorded so missing
attributes are caught. With `strict_media = true`, `check_media()` (`site.blood`) verifies every URL starts with `/`
(never `//` or an external scheme) and exists on disk under `static/` after percent-decoding.

## Sorting and taxonomy grouping

Posts are sorted newest-first using `press.days_from_date(d)` (tie-broken by `path`); standalone pages are sorted
alphabetically by `path`.

`build_terms()` (`site.blood`) builds `site.tags` and `site.categories` in three steps:

1. **Case-insensitive grouping:** Trims each term and groups post indices in an `OrderedMap` keyed by lowercase text,
   preserving the first-seen display spelling. Any term whose `slugify()` result is empty (like `"+++"`) stops the build.
2. **Exact-slug priority:** Terms where `lowercase == slugify(display)` claim their base slug first, so `"C#"`
   (`c-sharp`) or `"C++"` (`c-plus-plus`) can never displace `"C"` (`c`).
3. **Deterministic collision suffixes:** Remaining terms are sorted; if a slug is already taken, Bloodpress appends
   `-2`, `-3`, and so on.

## Data file conversion

Top-level files in `data/` (non-recursive, skipping dotfiles) are converted to JSON strings for `site.data`:

| Extension | Converter | Notes |
| --- | --- | --- |
| `.yaml`, `.yml` | `yaml_to_json()` | Resolves YAML aliases; preserves explicitly quoted scalars as JSON strings even if numeric or boolean-like |
| `.toml` | `toml_to_json()` | Serializes `DateTime` values as their raw string; reports `file:line: msg` on syntax errors |
| `.json` | `validate_json()` | Parses with `std.json.Value.parse()` to catch malformed JSON while preserving the original text |
