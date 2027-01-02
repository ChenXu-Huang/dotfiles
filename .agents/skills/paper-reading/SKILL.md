---
name: paper-reading
description: Produce a deep-dive (精读) reading note for a research paper in an Obsidian vault, reconstructing the paper's question, argument, derivations, assumptions, verification, and limits instead of summarizing it section by section. Use when the user asks to read, 精读, 拆解, 讲透, 总结, or annotate a paper, or asks for a reading note, paper deep dive, companion commentary note, or an explanation of a paper's central argument.
---

# Paper Reading

## Output

Produce a companion deep-dive note that lets a technically literate reader reconstruct and trust the paper's central argument without reopening the paper. This is commentary, not transcription: a source-language transcription of the paper or its supplementary material belongs in its own note, linked with wikilinks and kept free of commentary.

Default format: an Obsidian note in the user's language (normally Chinese in the vault), with YAML frontmatter, LaTeX math, tables, and wikilinks. The vault's agent instructions name the quality-bar exemplar; treat that exemplar and its companion paper note as an example of rigor and structure, not as a rigid template.

Load the `code-style` and `eisvogel` skills before writing the note: `code-style` owns the Markdown language rules, and `eisvogel` owns the vault's front-matter, table, A4 image, and Obsidian link conventions.

## Workflow

### Ground the source

- Locate the paper file or link and its source-language transcription note. If the transcription note is missing or incomplete, load the `pdf-to-md` skill and create or refresh it first; read the transcription rather than copying raw PDF text, and check the main text, figure captions, appendices, supplementary material, and any published erratum.
- Record metadata from the source itself: title, authors, publication date, journal/venue, DOI or arXiv ID. Verify it instead of recalling it.
- Search the vault for the paper's transcription note and for related notes, experiments, follow-ups, or earlier deep dives; link them with wikilinks.
- Classify the paper (theory, experiment, method/software, review) and note what the paper explicitly does not do: no experiment, no finite-statistics treatment, no implementation, restricted regime, and so on.

### Extract the spine before writing

Work this out in scratch notes first, not in the final note:

- What question does the paper actually ask? Look for the more fundamental question behind its stated goal (the exemplar asks what counts as "storing quantum information" and whether it can be verified with minimal trust, not how efficient or long-lived a memory is).
- What is the answer in one sentence? What is the key conceptual move, mechanism, or construction that makes it work?
- What is trusted, free, assumed, and ruled out? Preserve the quantifier structure: soundness versus completeness, existence versus explicit construction, sufficient versus necessary.
- What would a skeptical reader attack? Where does the argument stop being valid?
- What does the paper not claim? State limits before praise.

Compress the spine into the opening blockquote: the question, the answer, and a three-sentence summary. Every later section should serve this spine.

### Reconstruct, do not summarize

Follow `references/note-template.md` for the section skeleton and prompts. Core rules:

- Mirror the paper's logic, not its section order. The reading map should show what each paper section accomplishes and where the paper's scope ends.
- Define every symbol in a notation table before use; resolve symbol collisions, transposes, normalizations, and sign conventions explicitly.
- Give intuition before formalism, then derive central results step by step. Do not paste an equation without explaining why each step is valid and why the author chose that construction.
- Include a worked example with actual numbers, and check limiting cases and thresholds where they illuminate the result.
- Translate theory into operational terms: protocol, resource cost, measurement settings, statistical trade-offs, and interfaces to later work. When the paper has no experiment, say so explicitly and write an "experimentalizable construction" or "how to test this" section; never imply experiments that were not performed.
- Compare alternatives in tables. Make the trust boundary and assumption list explicit, and separate a one-sided certification from a two-sided characterization.
- Distinguish the paper's claims from your own inferences, reconstructions, or follow-up literature.

### Verify independently

- Re-derive every nontrivial identity, equation, and numerical example; check dimensions, signs, limits, and consistency across sections.
- For quantitative papers, write a reproducible check script in the vault's designated temporary location as required by the vault's agent instructions, run it, and report the results. Read `references/verification.md` for the checks to include and how to report them.
- If a check fails, resolve whether it is your algebra error, a source typo, or a genuine ambiguity. Record it in the errata or doubts section instead of omitting it.
- Do not invent a verification table when the paper has nothing quantitative to check; state that none was applicable instead.

### Finish the note

- Add frontmatter, aliases, tags, a grouped terminology table, errata and reading traps, and related notes.
- Follow the loaded `code-style` and `eisvogel` rules when writing the note: one source line per paragraph and per list item, no manual line wrapping, no hand-written numbering prefixes in headings, LF line endings, a final newline, and the eisvogel front-matter, table-width, A4 image-width, and Obsidian link conventions.
- Run the final checklist at the end of `references/note-template.md`.
- In the final reply, give the note path, a one-paragraph takeaway, verification status, and any unresolved doubts.

## Vault conventions

- Follow the vault's agent instructions for note placement, naming, attachment storage, temporary artifacts, and the quality-bar exemplar.
- Keep the deep dive a companion to the source-language transcription note and link the transcription from the deep dive's `paper` frontmatter field.
- Keep notes Obsidian-compatible and update referencing notes when a note moves.

## Adapt by paper type

| Paper type | Emphasize | Useful checks |
| --- | --- | --- |
| Theory | Definitions, assumptions, theorem and proof skeleton, key construction, counterexamples | Re-derive identities; test special cases and boundary values; numerical or symbolic sanity checks |
| Experiment | Device and protocol, calibration and data analysis, error budget, loopholes, supplementary controls and attacks | Recompute headline numbers from reported data; check efficiency and rate conventions; distinguish measured from assumed |
| Method or software | Problem setup, algorithm and workflow, complexity and cost, benchmarks, failure modes | Reproduce a minimal example or benchmark; compare claims against baselines |
| Review or perspective | Taxonomy, definitions, connections between subfields, open problems | Check that the map is faithful to cited work; do not force a single-theorem narrative |

## Anti-patterns

- Replacing the argument with a section-by-section abstract or press-release summary.
- Copying equations without defining symbols or explaining steps.
- Inflating claims: calling a test faithful, complete, device-independent, or optimal without defining the quantifiers; treating one failed witness as proof that a device is classical; attributing follow-up results to the paper.
- Hiding normalization differences, sign conventions, transposed symbols, or errata.
- Fabricating an experiment section for a theory paper or a verification table for unchecked claims.
- Mixing commentary into the source-language transcription note.
- Inventing citations, dates, or numerical values.
