# Build your first blog

You need [Blood](https://github.com/anomalyco/blood#get-started) 0.0.28 and Clang 16 or newer.

## Install

Clone the repository and build the binary into a folder on your `PATH`:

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

## Preview while you write

```sh
bloodpress serve my-blog
```

Open `http://localhost:3000`. Whenever you save a post, configuration file or `theme.blood`, the open page reloads
automatically. If something has a mistake, the browser shows the error message instead.

Pass `--drafts` to preview draft and future-dated posts, or `--port 8080` to use another port.

## Check and build

```sh
bloodpress check my-blog   # validates everything without writing files
bloodpress build my-blog   # writes the site to my-blog/site
```

Pass `--out public` to write to another directory.

## Try the example

This repository includes a small blog with a custom `theme.blood` in [`example/`](../example/bloodpress.toml):

```sh
bloodpress build example
```
