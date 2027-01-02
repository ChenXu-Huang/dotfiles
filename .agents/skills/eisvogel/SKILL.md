---
name: eisvogel
description: Template and PDF conventions for Obsidian vault notes and Markdown compiled through this repository's Pandoc md2pdf defaults and eisvogel template. Use first when working in an Obsidian vault (a directory containing `.obsidian/`); also use when the Markdown being edited has eisvogel front-matter entries such as `titlepage`, `toc`, `toc-depth`, `toc-title`, `abstract`, or `resource_root`, or when a task explicitly references md2pdf, eisvogel, Pandoc PDF compilation, or files under `.config/pandoc/`.
---

# Eisvogel

This skill covers documents compiled to PDF through the repository's Pandoc pipeline: `.config/pandoc/defaults/md2pdf.yaml`, the eisvogel templates in `.config/pandoc/templates/`, and the `convert.lua` filter in `.config/pandoc/defaults/`. Markdown language rules live in the `code-style` skill's Markdown reference.

## Front matter

- Set `title` on every compiled document: the template uses it on the title page and requires it for the abstract.
- Set `titlepage: true` to render the eisvogel title page.
- Enable the table of contents with `toc: true`; optional keys are `toc-depth` (default `3`) and `toc-title`. Never hand-write a table of contents.
- Write the abstract under `abstract` as a block scalar; it renders after the title page and before the table of contents.
- Use `resource_root` to override the image resource base directory; see Images.

```yaml
---
title: Note title
titlepage: true
toc: true
toc-depth: 3
abstract: |
  First paragraph of the abstract.

  Second paragraph.
---
```

## Tables

- In a Markdown table, the number of `-` characters in the second row (the delimiter row) sets the relative width of each column in the compiled PDF; increase or decrease the dashes to match the cell content instead of using a fixed `---` for every column.

## Images

- Embed images as `![[path|width]]` and give every image an explicit width chosen for its share of an A4 page: use a percentage of the text width (for example `![[fig.jpg|60%]]`) or a physical length, keeping related figures at a consistent scale instead of relying on the image's native size.
- Resolve the image base directory from the YAML front-matter `resource_root` when set (absolute paths as-is; relative paths joined to the project root), otherwise `<project root>/assets/`, where the project root is the nearest ancestor containing `.git` or the document's directory when no such ancestor exists.
- Join the embed path to that base after stripping leading slashes and one optional leading `assets/` segment, so `![[assets/fig.jpg]]` and `![[fig.jpg]]` both resolve to `<base>/fig.jpg`.

## Obsidian links and block IDs

- A trailing block ID `^tag` in a paragraph, list item, or quote is removed from the PDF and becomes the internal anchor `block-tag`.
- A block reference `[[#^tag|label]]` becomes an internal PDF link to that anchor; without an alias the label is the tag itself.
- A heading link `[[#Heading|label]]` becomes an internal link when the document has a matching heading and otherwise renders as the label text; other note links `[[note|label]]` render as plain text (the alias, or the target when no alias is given).
