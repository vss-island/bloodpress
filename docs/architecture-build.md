# Build pipeline and live preview

This page walks through `config.blood`, `site.blood`, and `serve.blood` — from reading `bloodpress.toml` to writing
files safely to disk or serving them with live reload.

## Configuration and output guards

`Config.parse()` (`config.blood`) normalizes line endings to `\n`, parses TOML, and rejects any key outside the 24
known settings. Structural checks enforce:

- `[[menu]]` and `[[social]]` must be arrays of tables (not single tables); each requires non-empty `label`/`name` and `url`.
- `[greeting]` and `[params]` must be tables. `[params]` accepts strings, integers, and booleans, stringifying all values into `Vec<press.Entry>`.
- `theme` defaults to `"blood"`. Any value ending in `.blood` sets `theme_file`; otherwise it must match one of the 8 names in `press.THEMES`.
- `address`, when non-empty, must begin with `http://` or `https://`, contain a host without `//`, spaces, `?`, or `#`, and has trailing slashes stripped.
- `posts_per_home` defaults to `5` and must be at least `1`.
- `strict_media`, `strict_front_matter`, and `strict_links` all default to `true`.

Before loading content, `build()` (`site.blood`) resolves both the project root and the output directory with
`real_path()`. That helper follows symlinks via `std.sys.Fs.resolve()`, walking up to the nearest existing parent when
trailing output directories do not exist yet. The build stops if `out`:

- equals the project root or contains it,
- overlaps or contains any of the 5 input folders (`source`, `static`, `assets`, `partials`, `data`), or
- contains `theme_file` when a custom `.blood` theme is configured.

`Config.to_press()` then strips filesystem paths and strictness flags, leaving a pure `press.Config` for themes.

## Assets, partials, data, and static

`build()` loads optional project directories in a deterministic order:

| Folder | Function | Traversal | What happens |
| --- | --- | --- | --- |
| `static/` (favicon) | `detect_favicon()` | Fixed list | When `favicon` is unset, checks `favicon.svg`, `favicon.ico`, `favicon.png`, `icons/favicon.svg`, and `icons/favicon.ico` in order |
| `assets/css/` | `read_custom_assets()` | Non-recursive, sorted `*.css` | Strips block comments, indentation, and blank lines via `squeeze_css()`, concatenates, hashes with `sha256[:16]`, emits `assets/css/stylesheet.<hash>.css` |
| `assets/js/` | `read_custom_assets()` | Non-recursive, sorted `*.js` | Copies verbatim, hashes with `sha256[:16]`, emits `js/<name>.<hash>.js` and records `(name, /js/...)` in `site.assets.scripts` |
| `partials/` | `collect_partials()` | Recursive, sorted per dir | Skips dotfiles; reads UTF-8 text into `site.partials` keyed by relative path (e.g. `menu/about.svg`) |
| `data/` | `collect_data()` | Non-recursive, sorted | Skips dotfiles; converts `.yaml`, `.yml`, `.toml` to JSON and validates `.json`, keyed by basename without extension |
| `static/` | `collect_static()` | Recursive | Rejects symlinks; skips dotfiles **except** top-level `.well-known/`; records `StaticFile { path, from }` to copy verbatim |

> [!NOTE]
> Post dates and `site.today` are computed in UTC via `std.time.wall_ns() / 86_400_000_000_000` and
> `std.time.civil_from_days()`. A post is considered future-dated when `press.days_from_date(d) > today_days`.

## Path and conflict checks

After the theme returns a `press.Output`, `build()` checks every emitted file before accepting the build:

1. **Error list:** If `rendered.errors` is non-empty, all messages are joined with newlines and fail the build.
2. **Relative path safety:** `safe_rel_path()` rejects empty paths, leading `/`, backslashes (`\`), and any `..` segment.
3. **Duplicate outputs:** A `Set<str>` prevents two emitted files (or an emitted file and a hashed asset) from sharing the same path.
4. **Page count:** Counts emitted `.html` files excluding `404.html`.
5. **Static collisions:** Rejects any `static/` file whose relative path matches an emitted file — with one explicit exception: `static/robots.txt` overrides the generated `robots.txt` cleanly.

## Internal link and anchor checking

When `strict_links = true` (default), `check_links()` inspects every `<a ... href="...">` inside `intro + cover + body`
of all posts and pages:

1. HTML entities are decoded and whitespace trimmed.
2. External schemes (`http://`, `https://`, `mailto:`, `tel:`, `javascript:`, `data:`, `//`) are skipped.
3. Query strings are stripped; the `#fragment` and path are percent-decoded via `decode_path()`.
4. Root-relative links strip `site.base_path()` when present; relative links resolve against the current page's directory via `std.path.normalize()`.
5. `target_file()` checks the combined set of emitted files and `static/` files in order: exact path, `<target>/index.html`, `<target>.html`, or `index.html` when empty.
6. If a fragment is present (and is not `top`) on an `.html` target, `has_id()` scans the rendered HTML document for a matching `id="..."` or `id='...'` attribute (entity-decoded).

All broken links and anchors are collected and reported together in a single error.

## Atomic writes and the manifest

`write(b: Built)` manages the output directory using `.bloodpress-files` so stale pages disappear without putting user
files at risk:

::: steps
1. **Verify clean directory:** If the output folder exists without `.bloodpress-files`, every entry must be `.git` or the build fails.
2. **Build file sets & check foreign collisions:** Computes `written` (all emitted + static files), `stale` (safe relative paths from the previous manifest not in `keep`), and a lowercased `owned` set (for case-insensitive filesystems). `foreign()` verifies that nothing unowned occupies a path the build needs to write.
3. **Phase 1 manifest write:** Writes the **union** `written ∪ stale` to `.bloodpress-files` first. If the process stops halfway, nothing written or pending deletion is left untracked.
4. **Prune stale files:** Removes each stale file and walks upward with `prune_empty_parents()`, stopping at the output root.
5. **Write outputs:** Creates required parent folders, writes generated text files with `std.sys.Fs.write_atomic()` (world-readable less `umask`), and copies `static/` files with `std.sys.Fs.copy_file()`.
6. **Phase 2 manifest write:** Replaces `.bloodpress-files` with the final sorted `written` list.
:::

> [!TIP]
> `bloodpress check` calls `build()` and stops right before `write()`, so it validates config, front matter, media,
> theme compilation, static conflicts, and internal links without modifying any files.

## Live preview server (serve.blood)

`bloodpress serve` binds a `Preview` layer implementing `http.App` on `127.0.0.1:port` (default `3000`) via
`http.serve(port)`. Every response carries `cache-control: no-store`.

![Bloodpress live preview server request and reload loop](diagrams/dev-server.excalidraw)

### How live reload works

- **Per-request rebuilds:** Every incoming HTTP request calls `build(dir, "", include_drafts)` in memory — no output
  directory is created or modified.
- **State fingerprint:** `state_of(b)` computes an `Xxh64` hash over every emitted file's `(path, text)` and every
  static file's `(path, len, modified)`.
- **1-second polling script:** Served HTML pages (including 404 and 500 error pages) append a tiny inline script that
  skips polling when `document.hidden`, fetches `${base_path}/bloodpress/state` every 1,000 ms, and calls
  `location.reload()` as soon as the returned hash changes.
- **Subfolder routing:** When `address` includes a subfolder path (e.g. `/blog`), `answer()` strips `b.base_path` from
  incoming requests and serves the reload endpoint at `/blog/bloodpress/state` (while also accepting `/bloodpress/state`).
- **Path lookup and traversal guard:** Decodes URL segments, rejects any path containing `..` with 404, and checks
  `[want, want/index.html, want.html]` (or `[want + "index.html"]` for directory routes) against emitted files first,
  then `static_files`.
- **Self-healing error view:** If `build()` fails with a `Problem` or `IoError`, HTML requests return HTTP `500` with
  a dark `#18070a` error page containing the watcher script. Polling `/bloodpress/state` during an error returns `200`
  with a hash of the error message, so fixing the file automatically reloads the browser back to the live site.
- **MIME types:** `kind_of()` maps 18 extensions (`.html`, `.css`, `.js`, `.json`, `.svg`, `.png`, `.jpg`, `.jpeg`,
  `.gif`, `.webp`, `.avif`, `.mp4`, `.webm`, `.mp3`, `.woff2`, `.ico`, `.txt`, `.xml`), falling back to
  `application/octet-stream`.
