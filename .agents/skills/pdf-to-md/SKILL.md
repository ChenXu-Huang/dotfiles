---
name: pdf-to-md
description: Convert a local PDF, scanned document, or supplementary material into a durable source-language Markdown transcription note in an Obsidian vault using MinerU, preserving metadata, formulas, tables, and figures. Use when the user asks to convert, transcribe, or import a PDF into Markdown, create or refresh a paper or supplementary-material transcription note, or extract a paper's text, equations, tables, and figures.
---

# PDF to Markdown

Turn a source PDF or similar document into a durable Markdown transcription note. The output is a transcription, not a summary or commentary: translations, errata, interpretation, and deep dives belong in a companion note produced by `paper-reading`.

## Workflow

### Locate the source and metadata

- Find the source file and the vault's existing transcription note, if any. Follow the vault's agent instructions for note location, naming, attachments, and temporary artifacts.
- Read the document's own first pages and metadata to record the title, authors, publication date, venue, and DOI or arXiv identifier; verify metadata from the source instead of recalling it.
- Record every author in source order with their name and email as printed in the source, including corresponding-author footnotes; match each email to the correct author, never infer an email from a name or affiliation, and leave the email field empty when the source gives none.
- Inspect an existing transcription note when one exists and update it rather than creating a duplicate.

### Parse with MinerU

- Load the `mineru` skill and follow its tier selection, temporary-output, parsing, and privacy rules.
- Convert the full document, not only a preview sample; check page coverage and re-parse missing or garbled pages with a different tier or page range when needed.
- Treat the MinerU output as draft material: verify formulas, tables, headings, numbers, figure captions, and reading order against the source before publishing the note.

### Write the transcription note

- Load the `code-style` and `eisvogel` skills before writing Markdown.
- Follow `references/transcription-template.md` for the front-matter skeleton and body shape.
- Keep the body in the source language, preserving section headings, equations as LaTeX, tables, and figure captions; do not insert commentary, translations, errata, or editorial conclusions.
- Place the source document and extracted figures where the vault's agent instructions require, link the source document from the note, and resolve every image embed or resource path.
- Size embedded figures for the PDF output as `eisvogel` requires, and verify that every generated image file exists where the note references it.

### Validate and hand off

- Confirm the note is not empty or truncated, every referenced attachment exists, metadata matches the source, and the author order and each email match the source with missing emails left empty.
- Report the transcription note path, pages and figures produced, and any validation caveats; never claim full coverage for a partial parse.
- If the user also wants analysis, hand off to the `paper-reading` skill after the transcription note is complete.
