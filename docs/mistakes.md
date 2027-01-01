# When a build stops

Bloodpress fails fast with the file name and reason whenever something would silently break your blog.

<div class="filterable" data-label="Filter build errors">

| Symptom | Where to look | Quick fix |
| --- | --- | --- |
| Two files write to the same route | [Duplicate addresses](#duplicate-addresses) | Change `slug` or `url` on one file |
| Route contains `?`, `#`, `%`, `\`, `..`, or `//` | [Addresses that can't work](#addresses-that-cant-work) | Use clean path segments |
| `draft: yes` or non-boolean switch | [Switches that aren't true or false](#switches-that-arent-true-or-false) | Set `true` or `false` |
| Output overlaps project or lacks `.bloodpress-files` | [Unsafe output folder](#unsafe-output-folder) | Pick a separate folder or remove old generated files |
| `static/` file collides with a generated page | [Static file conflicts with a page](#static-file-conflicts-with-a-page) | Rename one file (`static/robots.txt` is allowed) |
| Symlink inside `static/` | [Symbolic links in static](#symbolic-links-in-static) | Copy the real file into `static/` |
| External or missing image/video/audio `src` | [Missing or external media](#missing-or-external-media) | Save the file under `static/` and reference `/...` |
| Broken internal `<a href>` or `#anchor` | [Broken links and anchors](#broken-links-and-anchors) | Fix the target path or heading ID |
| Unknown front-matter key or `{{< ... >}}` | [Unknown front matter or shortcodes](#unknown-front-matter-or-shortcodes) | Add to `fields`, fence examples, or use a custom theme |
| Tag like `"+++"` produces empty slug | [Empty tag or category slug](#empty-tag-or-category-slug) | Use letters or digits in the tag name |
| `Blood isn't installed` | [Blood isn't installed](#blood-isnt-installed) | Install Blood and Clang, or use a built-in theme |
| Theme compile, capability, or timeout failure | [Custom theme errors](#custom-theme-errors) | Remove I/O/extern calls and fix reported lines |

</div>

## Duplicate addresses

Two posts with the same `slug` (or a page with the same `url`) stop the build so one page never overwrites another:

```text
content/posts/a.md and content/posts/b.md would both write to /posts/hello/. Give one of them a different slug or url
```

Give one file a different `slug` or `url`.

## Addresses that can't work

A `slug` or `url` can't contain `?`, `#`, `%`, `\`, `..` or `//`, because the page could not be reached there.

## Switches that aren't true or false

`draft`, `hidemeta` and `disableShare` have to be `true` or `false`. Anything else, such as `draft: yes`, stops the
build, so that a draft is never published by accident.

## Unsafe output folder

The output directory cannot be the project root, contain the project root or `theme.blood`, or overlap `content`,
`static`, `assets`, `partials` or `data`, including through symlinks or relative paths such as `--out ..` (paths are
resolved to real absolute paths before checking). An existing folder without a `.bloodpress-files` manifest must be
empty, apart from `.git`:

```text
"docs" has files that Bloodpress didn't make, such as notes.txt. Choose another folder, or remove the old generated files (keeping .git) and build again
```

If an older version of Bloodpress created the folder, remove only the old generated files (keeping `.git` if present)
and build again. Once `.bloodpress-files` exists, future builds remove only stale files recorded in that manifest.

A build also stops when the site needs the name of a file in the output folder that Bloodpress didn't make.

## Static file conflicts with a page

If a file in `static/` (such as `static/about/index.html` or `static/sitemap.xml`) has the same path as a generated
page or asset, the build stops instead of silently overwriting it. `static/robots.txt` is allowed so you can supply
your own `robots.txt`.

## Symbolic links in static

A symbolic link in `static/` stops the build. Put the file itself there. Hidden files are left out, except the
`static/.well-known/` folder.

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

## Blood isn't installed

```text
theme.blood is written in Blood, and Blood isn't installed. Get it from https://github.com/anomalyco/blood#get-started
```

The `bloodpress` binary includes the built-in themes, but a blog's own `theme.blood` is compiled when the blog is built.
Install [Blood](https://github.com/anomalyco/blood#get-started) 0.0.30 and Clang 16 or newer (Clang 18 or newer on Linux arm64; Apple Clang 17 or newer on macOS arm64), or set `theme` to a
built-in theme. Bloodpress looks for `blood` on your `PATH`, then in `~/.blood/bin`.

## Custom theme errors

- **Compile errors** point to your file (e.g. `theme.blood:3`) rather than the temporary build workspace.
- **Capability errors** mean `theme.blood` tried to use `Fs`, `Env`, `Net`, `Process`, `Stdio` or an `extern` service.
  Custom themes can only transform `press.Site` into `press.Output`.
- **Timeouts** stop themes that take too long to compile or loop indefinitely.
