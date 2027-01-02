# Deep-Dive Note Template

Use this skeleton as a checklist of what the note must accomplish, not as a form to fill mechanically. Write in the note language (normally Chinese). Keep the opening compression, reading map, trust and assumption boundary, errata, terminology, and related notes even when other sections are merged or renamed.

## Frontmatter

```yaml
---
title: <expressive, claim-bearing title>
date: <YYYY-MM-DD>
type: reading-note
titlepage: true
paper: "[[<paper-note>]]"
published: <YYYY-MM-DD>
journal: "<Venue, volume, article (year)>"
doi: <DOI or arXiv id>
aliases:
  - <alternative title or searchable handle>
tags:
  - <topic>
---
```

## Opening

Write an expressive title and a single blockquote that states the question the paper really asks, the answer, and a three-sentence compression of the whole argument. Add one short bridge paragraph telling the reader how the note proceeds. The canonical Chinese heading for this part is absent; it sits directly under the H1.

## Reading map

Canonical label: `阅读地图`.

Include a table with columns for the note/paper part, the paper section, what the paper does there, and the resulting conclusion. Add a row for what the paper does not do (no experiment, no finite statistics, restricted dimension, and so on). When the paper is theory-only, clearly mark any section where the note substitutes an "experimentalizable construction" for missing experimental data.

## Picture and intuition

Canonical labels: `物理图像` for physics papers, or `问题图像` / `核心直觉` for other fields.

Cover the concrete motivating scenario, why the naive approach fails, and the central definition in plain language. State the key distinction that separates the paper's concept from a tempting near-miss (for example, entanglement-breaking versus merely noisy; a resource property versus a performance metric). If a table compares the paper's framework with a neighboring one, include a paragraph or extra rows on where the analogy breaks; a mirror is not an identity. Put the trust boundary here or in its own section.

## Formal reconstruction

Canonical labels: `数学推导` for theory papers, or `形式化重构` / `论证重建` for others.

- Start with a notation and conventions table covering every symbol used in the note, including collisions and normalization choices.
- Present definitions and assumptions with their motivation, then state each central theorem or claim precisely.
- Walk through the proof in logical steps. For each step say what tool is used and why the author needed it; explain constructions that look arbitrary.
- Work a concrete example end to end with intermediate numbers, then compare to thresholds, limiting cases, or the paper's stated bound.
- Separate what is proved, what is only constructed on paper, and what is left open. Preserve quantifiers: for all versus there exists, soundness versus completeness, necessary versus sufficient.

## Independent verification

Canonical label: `数值复核` or `复核`.

If the paper makes quantitative claims, link the check script stored according to the vault's agent instructions and report a table of what was checked, the expected or observed result, and the maximum error. Mention random sanity checks, edge cases, and any failed check with its resolution. If the paper is purely conceptual, omit this section or state explicitly that no numerical verification was applicable; never fabricate checks.

## Operational or experimental section

Canonical labels: `可实验化的构造` for theory papers, or `实验细节` / `实验实现` for experimental papers.

For theory papers, describe the protocol step by step, the resources or measurement settings required, trade-offs such as fewer settings versus lower variance, and interfaces to later experiments. Flag normalization or convention differences when comparing numerical values across papers. For experimental papers, cover the apparatus and protocol, data analysis, calibration and systematic errors, error budget, loopholes, and what was measured versus assumed. Include a comparison table with alternative methods, thresholds, and failure modes.

## Boundaries and open questions

Canonical labels: `边界与开放问题`.

State what the result certifies and what it does not, including the scope in subspace, modes, or parameter regime. List assumptions explicitly (independent and identically distributed inputs, single use of the channel, finite dimension, ideal statistics, trusted inputs, and so on). Explain limitations such as existence proofs without efficiency, a single witness versus a complete family, or one-sided conclusions. Separate open problems stated by the paper from your own questions.

## Errata and doubts

Canonical labels: `勘误与存疑`.

Use a table with columns for location, what the source or transcription says, and what it should be. Keep two categories distinct: actual transcription or typesetting errors, and reading traps that look wrong but are correct; explain the trap so the next reader does not get stuck on it. Check whether an apparent error changes any conclusion.

## Terminology

Canonical label: `术语对照`.

Give grouped bilingual tables for terms in the note, with columns for the original term, the translation, and a short contextual explanation or symbol. Group by theme so a reader can scan related terms together.

## Related notes

Canonical label: `相关笔记`.

Link the source paper note, experimental or follow-up notes, other deep dives, and background notes with wikilinks. Keep the links consistent with the frontmatter `paper` field.

## Final checklist

- [ ] Frontmatter is valid YAML, metadata is checked against the source, and every wikilink resolves.
- [ ] Opening states the real question, the answer, and a three-sentence compression.
- [ ] Reading map shows the paper's logic and its omissions.
- [ ] Every symbol is defined before use; normalization, sign, and transpose conventions are explicit.
- [ ] Central claims are derived and explained, not merely quoted; quantifiers are preserved.
- [ ] Worked example numbers are recomputed; quantitative claims have a linked check script and a results table.
- [ ] Paper claims and the note-taker's inferences are clearly separated.
- [ ] Trust boundary, assumptions, and what the paper does not certify are explicit.
- [ ] Negative results are not overstated; existence and universality statements are stated correctly.
- [ ] Boundaries, limitations, and open questions are present.
- [ ] Errata are distinguished from reading traps.
- [ ] Terminology table and related notes are complete.
- [ ] Source-language transcription remains in its own note, free of commentary.
- [ ] Markdown follows `code-style`: one line per paragraph or list item, no manual wrapping, no numbering prefixes in headings, LF endings, final newline.
- [ ] Front matter, table column widths, A4 image widths, and Obsidian embeds and links follow `eisvogel`.
