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
`static`, `assets`, `partials` or `data`, also when a link leads there. Because `bloodpress build` empties `out` first,
it also stops when a folder without a `.bloodpress` file has anything but `.git` in it:

```text
"docs" has files that Bloodpress didn't make, such as notes.txt, and a build would delete them.
```

Choose another folder. Bloodpress puts a file named `.bloodpress` in every folder that it makes, and each build then
deletes everything there except `.git`, so keep your own files somewhere else. If an older version made the folder,
delete the files in it once, but keep `.git` if there is one.

## Static files with the name of a page

A file such as `static/about/index.html` would replace the page `/about/`, so it stops the build. Only `robots.txt` can
be your own.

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
