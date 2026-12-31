# Command line

```text
bloodpress build [DIR]        Build the blog in DIR (default: this folder)
bloodpress build --out OUT    Write the built site to OUT instead of bloodpress.toml's out
bloodpress build --drafts     Include draft and future-dated posts
bloodpress check [DIR]        Validate content, media, links and theme without writing files
bloodpress serve [DIR]        Preview at http://localhost:3000 with live reload
bloodpress serve --port PORT  Use another port
bloodpress serve --drafts     Include draft and future-dated posts while previewing
bloodpress init [DIR]         Create a starter blog in DIR, keeping pages that are already there
bloodpress --version          Show the version
bloodpress --help             Show this help text
```

## Notes

- `build` tracks generated files in `.bloodpress-files` inside the output folder and removes only stale files from
  previous builds (plus empty parent directories), leaving unrelated files and `.git` untouched. An existing folder
  without `.bloodpress-files` must be empty, apart from `.git`.
- Built files can be read by every user (less your `umask`), so a web server can run under its own account.
- `serve` binds only to `127.0.0.1` and rebuilds on each request. If `address` includes a subfolder (such as
  `https://example.com/blog`), routes are served under `/blog/` as well.
- `init` refuses to overwrite a directory that already contains `bloodpress.toml`, and keeps pages that are already there.

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Success |
| `1` | Build, validation, theme or server error |
| `2` | Invalid command-line arguments |
