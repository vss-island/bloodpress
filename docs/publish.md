# Publish it

The composite GitHub Action in this repository builds your blog and outputs the generated folder path. It caches the
compiled `bloodpress` binary between runs, and installs Blood automatically whenever the cache misses or your blog uses
a custom `.blood` theme.

## GitHub Pages

Add `.github/workflows/site.yml` to your blog repository:

```yaml
name: Site
on:
  push:
    branches: [main]
  pull_request:
  workflow_dispatch:
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: vss-island/bloodpress@v0.1.0 # pin to a commit SHA for reproducibility
        id: site
      - uses: actions/upload-pages-artifact@v3
        with:
          path: ${{ steps.site.outputs.path }}

  publish:
    if: github.ref == 'refs/heads/main'
    needs: build
    runs-on: ubuntu-24.04
    permissions:
      pages: write
      id-token: write
    environment:
      name: github-pages
      url: ${{ steps.deployment.outputs.page_url }}
    steps:
      - uses: actions/deploy-pages@v4
        id: deployment
```

Turn on GitHub Pages in your repository settings with **GitHub Actions** as the source.

### Project sites in a subfolder

If GitHub Pages serves your blog at `https://username.github.io/blog`, set that full address in `bloodpress.toml`:

```toml
address = "https://username.github.io/blog"
```

Bloodpress automatically prefixes stylesheets, scripts, favicons, RSS feeds, menu links, post links and root-relative
Markdown links/images with `/blog/`.

## Cloudflare Pages

Pass `out` to build into the folder Cloudflare Pages publishes, or run `bloodpress build --out public` in your build
command:

```yaml
- uses: vss-island/bloodpress@v0.1.0
  with:
    directory: .
    out: public
```

## Action inputs and outputs

| Name | Kind | Default | Meaning |
| --- | --- | --- | --- |
| `directory` | input | `.` | Folder containing `bloodpress.toml` |
| `out` | input | `""` | Output folder override (uses `bloodpress.toml`'s `out` if empty) |
| `path` | output | | Path to the finished site folder |

> [!WARNING]
> Because a custom `theme.blood` is code compiled during the build, trigger untrusted pull requests with
> `pull_request` (no secrets), never `pull_request_target`.
