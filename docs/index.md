# Bloodpress

Turns a folder of Markdown into a static blog, with themes written in Blood. Made for the projects of
[vss-island](https://github.com/vss-island) and built with the same care as
[Kozuki](https://github.com/vss-island/kozuki).

```sh
bloodpress init my-blog    # scaffold a starter blog
bloodpress serve my-blog   # preview while you write
bloodpress check my-blog   # catch broken links, missing media and typos
bloodpress build my-blog   # write the finished site
```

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

| You want to | Read |
| --- | --- |
| Install Bloodpress and start a blog | [Build your first blog](start.md) |
| Deploy to GitHub Pages or Cloudflare Pages | [Publish it](publish.md) |
| Write posts, covers, archives and shortcodes | [Posts, pages and shortcodes](write/posts.md) |
| Customize colors or write a `theme.blood` | [Write a theme in Blood](write/theme.md) |
| Look up a setting in `bloodpress.toml` | [Settings](settings.md) |
| Check every type and helper in `press` | [Theme SDK](sdk.md) |
| See all CLI verbs and flags | [Command line](command-line.md) |
| Understand a build error | [When a build stops](mistakes.md) |
