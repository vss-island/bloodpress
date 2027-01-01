# Bloodpress

Turns a folder of Markdown into a static blog, with themes written in Blood. Made for the projects of
[vss-island](https://github.com/vss-island) and built with the same care as
[Kozuki](https://github.com/vss-island/kozuki).

Install it on an Apple silicon Mac (macOS 15 or newer) or on Linux (x64 or arm64). There are
[other ways to install](start.md#install) too.

```sh
curl -fsSL https://raw.githubusercontent.com/vss-island/bloodpress/main/install.sh | sh
```

Then make a blog:

```sh
bloodpress init my-blog    # scaffold a starter blog
bloodpress serve my-blog   # preview while you write
bloodpress check my-blog   # catch broken links, missing media and typos
bloodpress build my-blog   # write the finished site
```

![How Bloodpress builds your blog](diagrams/how-it-works.excalidraw)

## What you get

- **Plain HTML.** Every page works without JavaScript and ships with RSS feeds, a sitemap, `robots.txt` and a 404 page.
- **Themes in Blood.** Pick one of eight presets, tweak colors and CSS, or render custom HTML, layouts and shortcodes with
  the pure `press` SDK.
- **Themes without rights.** A custom `theme.blood` is compiled with no I/O capabilities, so the Blood compiler itself
  refuses access to files, the network or other programs.
- **Mistakes stop the build.** Duplicate slugs, missing or external media, unknown front-matter keys, broken internal
  links and unsafe output folders are caught before you publish.
- **Subfolder ready.** Set `address = "https://example.com/blog"` and every stylesheet, script, icon, feed and internal
  link points inside `/blog/`.
- **Live preview.** `bloodpress serve` rebuilds on every request and reloads your open page when you save a post or
  change `theme.blood`.

## Find your way

::: cards
- [Build your first blog](start.md) Install Bloodpress, scaffold a project, preview live, and run your first build.
- [Publish it](publish.md) Deploy to GitHub Pages or Cloudflare Pages with the composite Action.
- [Posts, pages and shortcodes](write/posts.md) Folder layout, front matter, covers, shortcodes, tags, and media checks.
- [Write a theme in Blood](write/theme.md) Customize a built-in preset with OKLab colors or render custom HTML with `press`.
- [How Bloodpress fits together](architecture.md) Architecture overview, clickable pipeline diagram, and module map.
- [Settings](settings.md) Every key in `bloodpress.toml`, defaults, built-in themes, menus, and params.
- [Theme SDK](sdk.md) Every struct, method, and helper in the pure `press` namespace.
- [Command line](command-line.md) All CLI verbs, flags, manifest notes, and exit codes.
- [When a build stops](mistakes.md) Quick diagnosis for duplicate routes, strict checks, and theme errors.
:::
