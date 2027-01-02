# Source Transcription Template

Use this skeleton for a source-language paper or supplementary-material transcription note. Fill every placeholder from the source itself, keep the body in the source language, and leave commentary to the companion deep-dive note.

## Frontmatter

```yaml
---
title: <full source title>
date: <YYYY-MM-DD>
published: <YYYY-MM-DD>
authors:
  - name: <author name>
    email: "<email printed in the source, or empty string>"
journal: "<venue, volume, article (year)>"
doi: <DOI or arXiv id>
resource_root: <figure attachment directory>
---
```

List every author in source order. Copy each email from the source, including corresponding-author footnotes; leave `email` as `""` when the source lists none, and never infer an email from an author's name or affiliation.

Set `resource_root` only when the vault's conventions place this note's figures in a dedicated attachment directory; use the path form the vault requires.

## Body

- Start with the source title as the H1 heading, followed by the paper's abstract or opening text in the source language.
- Keep the source's section order and headings; preserve formulas as LaTeX (`$...$` inline and `$$...$$` display) and tables as Markdown tables.
- Embed each extracted figure at the point it appears in the source using the embed format `eisvogel` requires, and include its caption in the source language.
- Link the original source document and follow the vault's conventions for source notes, attachments, and links.

## Final checklist

- [ ] Metadata is verified against the source.
- [ ] `authors` lists every author in source order, with each `email` copied from the source or left empty when absent.
- [ ] Body stays in the source language with no commentary, translation, or errata.
- [ ] Formulas, tables, figure captions, and section order match the source.
- [ ] Every referenced attachment exists and the source document is linked.
- [ ] Markdown follows `code-style` and `eisvogel`.
