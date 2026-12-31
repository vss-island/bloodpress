---
title: Hello, Bloodpress!
date: "2026-12-31"
slug: hello-bloodpress
summary: Writing a blog with Markdown and a theme written in Blood.
tags: [Blood, Blogging]
categories: [Notes]
---

Welcome to the example blog!

```blood
namespace theme

pub fn render(site: press.Site) -> press.Output {
    press.lagoon()
        .colors("#0b6e8a", "#ffe3a0")
        .render(site)
}
```

Everything is plain HTML, CSS and a tiny progressive script, with an RSS feed, sitemap, tags and dark mode ready out of the box.
