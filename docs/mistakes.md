# When a build stops

Bloodpress fails fast with the file name and reason whenever something would silently break your blog.

## Duplicate addresses

Two posts with the same `slug` (or a page with the same `url`) stop the build so one page never overwrites another:

```text
content/posts/a.md and content/posts/b.md would both write to /posts/hello/. Give one of them a different slug or url
```

Give one file a different `slug` or `url`.

## Unsafe output folder

The output directory cannot be the project root, contain the project root or `theme.blood`, or overlap `content`,
`static`, `assets`, `partials` or `data`. Relative paths such as `--out ..` are resolved to real absolute paths before
checking. When writing, Bloodpress only removes stale files recorded in its previous `.bloodpress-files` manifest.

## Static file conflicts with a page

If a file in `static/` (such as `static/about/index.html` or `static/sitemap.xml`) has the same path as a generated
page or asset, the build stops instead of silently overwriting it.

## Missing or external media

With `strict_media = true`, every image, video or audio tag must point to an existing file in `static/` (for example
`/images/demo.gif`). External URLs and missing files stop the build for non-draft posts (including future-dated ones).

## Broken links and anchors

With `strict_links = true`, every internal `<a href="...">` link and `#anchor` in Markdown is checked against the built
pages and `static/` files. Disable with `strict_links = false` only if you intentionally link to routes outside the
blog.

## Unknown front matter or shortcodes

- Unrecognized front-matter keys stop the build unless added to `fields` in `bloodpress.toml` (or
  `strict_front_matter = false`).
- Unrecognized `{{< ... >}}` shortcodes stop built-in themes. If you meant to show an example, put it inside a fenced
  code block (`` ``` `` or `~~~`).

## Empty tag or category slug

Tags like `"+++"` contain no letters or digits for a URL and stop the build.

## Custom theme errors

- **Compile errors** point to your file (e.g. `theme.blood:3`) rather than the temporary build workspace.
- **Capability errors** mean `theme.blood` tried to use `Fs`, `Env`, `Net`, `Process`, `Stdio` or an `extern` service.
  Custom themes can only transform `press.Site` into `press.Output`.
- **Timeouts** stop themes that take too long to compile or loop indefinitely.
