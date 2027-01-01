# Build your first blog

::: steps
1. **Install** Bloodpress into `~/.local/bin` (see [Install](#install)).
2. **Scaffold** a starter blog with `bloodpress init my-blog`.
3. **Preview** with live reload at `http://localhost:3000`.
4. **Check and build** your finished HTML, feeds, and assets.
5. **Try the example** blog with a custom `theme.blood`.
:::

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/vss-island/bloodpress/main/install.sh | sh
```

This downloads the latest release, verifies its checksum and puts `bloodpress` in `~/.local/bin`. Run it again to
upgrade. There are binaries for Apple silicon Macs (macOS 15 or newer) and for Linux on x64 and arm64.

Set `BLOODPRESS_VERSION` to install a specific version (0.1.1 or newer), or `BLOODPRESS_INSTALL_DIR` to use another folder:

```sh
curl -fsSL https://raw.githubusercontent.com/vss-island/bloodpress/main/install.sh |
  BLOODPRESS_VERSION=0.1.1 BLOODPRESS_INSTALL_DIR=~/bin sh
```

> [!NOTE]
> A blog with its own `theme.blood` also needs [Blood](https://github.com/anomalyco/blood#get-started) 0.0.30 and
> Clang 16 or newer (Clang 18 or newer on Linux arm64; Apple Clang 17 or newer on macOS arm64), because the theme is compiled when the blog is built. The built-in themes need neither.

If your shell can't find `bloodpress` afterwards, add its folder to your `PATH` in your shell's startup file, such as
`~/.zshrc` or `~/.bashrc`:

```sh
export PATH="$HOME/.local/bin:$PATH"
```

Then open a new terminal.

To uninstall, delete `~/.local/bin/bloodpress`, and `~/.cache/bloodpress` if you used a custom theme.

### Build from source

With Blood and Clang installed, clone the repository and build the binary into a folder on your `PATH`:

```sh
git clone https://github.com/vss-island/bloodpress && cd bloodpress
mkdir -p ~/.local/bin
blood build -o ~/.local/bin/bloodpress
```

## Create a blog

`init` creates a starter configuration, an About page, a chronological archive page and a first post:

```sh
bloodpress init my-blog
```

You get:

```text
my-blog/
  bloodpress.toml
  content/
    about.md
    archives.md
    posts/
      hello-world.md
  static/
```

> [!TIP]
> `init` refuses to overwrite a folder that already has `bloodpress.toml`, and keeps any existing Markdown files inside
> `content/` untouched.

## Preview while you write

```sh
bloodpress serve my-blog
```

Open `http://localhost:3000`. Whenever you save a post, configuration file or `theme.blood`, the open page reloads
automatically. If something has a mistake, the browser shows the error message instead and auto-reloads as soon as you
fix it.

Pass `--drafts` to preview draft and future-dated posts, or `--port 8080` to use another port.

## Check and build

::: code-group
```sh [Validate only]
bloodpress check my-blog   # validates everything without writing files
```

```sh [Build site]
bloodpress build my-blog   # writes the site to my-blog/site
```

```sh [Custom output]
bloodpress build my-blog --out public
```

```sh [Include drafts]
bloodpress build my-blog --drafts
```
:::

## Try the example

The repository includes a small blog with a custom `theme.blood` in [`example/`](../example/bloodpress.toml). With Blood
installed, clone the repository and run this inside it:

```sh
bloodpress build example
```

> [!NOTE]
> Ready to dig deeper? Learn how `build()`, `write()`, and live reload work under the hood in
> [Build pipeline and live preview](architecture-build.md), or deploy with [Publish it](publish.md).
