---
name: documentation
description: Organize and maintain a repository's documentation as a right-sized system — README, docs index, architecture, how-to, reference, ADRs, and changelog — adding a layer only when the project's complexity earns it. Use when bootstrapping docs for a project, deciding where a document belongs, auditing or reorganizing existing docs, writing or updating README/ARCHITECTURE/guides/reference/ADR/changelog, or when the user asks how documentation should be structured, scaled down, or kept in sync with the code.
---

# Documentation

Documentation is a system, not a pile of Markdown. Two failures cost more than any missing page: a small project buried under a hierarchy nobody asked for, and a large project whose only entry point is a 900-line README. This skill sizes the system to the project, then keeps every artifact owned, reachable, and current.

The unit of design is the reader's question, not the file type. Every artifact below exists to answer one question for one audience; an artifact that answers no current question is removed, not filled in. The project's own `AGENTS.md`, `CONTRIBUTING.md`, tool configuration, and existing structure win over the defaults here — adjust to them rather than imposing a tree.

## Core rules

1. Right-size first. Start at the lowest tier that answers the real questions; promote only when a signal persists, not because a large project has a page for it.
2. One artifact, one job. When a page starts serving two audiences or two questions, split it by job or move the content to its owner.
3. One source of truth. Install steps, commands, defaults, and tables live in exactly one place; every other page links there instead of copying.
4. Everything reachable. The README is the root; from Tier 2 up `docs/README.md` is the map. No orphan pages, and no reader needs more than two hops to reach any page.
5. Docs are code. A change and the doc edits it requires land in the same commit. No "TODO: document later" stubs and no empty directories.
6. Facts over filler. Prefer a table, an example, or a command over prose; never document behavior the code does not have.
7. Current or gone. A page that contradicts the code is fixed or deleted in the change that made it stale; an accepted ADR is the one exception — its Context, Decision, and Consequences stay fixed, and only its Status and supersession links may change.

## Choose a tier

Tiers describe how much structure a project has earned, not how good it is. Pick the lowest one whose signals match; a project can sit between two tiers as long as the contract below says so.

| Tier | Typical project | Default documentation set |
| --- | --- | --- |
| 0 — single page | Dotfiles, a script, a tiny tool, one audience, no version consumers | `README.md`, plus `LICENSE` when published. A changelog only if someone consumes versions. |
| 1 — small | One-purpose library, CLI, or configuration, released, two audiences (users and contributors) | Tier 0, `CHANGELOG.md`, and up to three topic pages in `docs/` that the README links directly. No docs index yet. |
| 2 — standard | Several modules, a public API or wide configuration surface, outside contributors, regular releases | Tier 1, `docs/README.md` as the index, `ARCHITECTURE.md`, task guides, a reference page, ADRs, `CONTRIBUTING.md`. |
| 3 — large | Several supported versions, a docs site, operators or on-call, compliance, many audiences | Tier 2, separated tutorials and explanations, generated reference, runbooks, migration guides, glossary. |

Promotion signals — move up one tier when one of these holds for more than a release or two, never pre-emptively:

- The README needs more than a screen or two of setup, concepts, or options.
- The README links three or four topic pages and the list is still growing.
- Readers arrive with different jobs: learning, operating, extending, deciding.
- The surface is public enough that a wrong page costs users, not just maintainers.
- Outside contributors need a process page; releases need a changelog readers act on.
- Decisions keep being re-litigated because their rationale lives only in chat or commit messages.

Demotion is a normal move: fold pages back into the README or a sibling page, delete the empty index, and keep only what still answers a question. When a tier changes, restructure in a single pass and keep old paths working with a short pointer page if they were published.

## Record the project's set

Tier defaults are a starting point, and the project's own set wins. Record it as a short contract in the project's agent instructions — `AGENTS.md`, or `CLAUDE.md` where that is the convention — when the project has them; otherwise record it directly in the README's Documentation section. `docs/README.md` is the user-facing map from Tier 2 up, not the contract's home. State the contract in exactly one place:

```markdown
## Documentation

Tier: 1 — README, CHANGELOG, `docs/setup.md`, `docs/configuration.md`.
Additions: `docs/adr/` (the command surface is hard to change).
Omitted: separate reference (the README table is complete), CONTRIBUTING (no outside PRs).
```

The contract states the tier, the artifacts actually present, and every departure from the tier default with its reason. It is what lets the next contributor — human or agent — add a page without renegotiating the whole tree, and it is updated in the same change that adds or removes an artifact. An artifact the contract omits is not required merely because a higher tier has it.

The two locations are not symmetric. With `AGENTS.md` or `CLAUDE.md`, that file holds the contract and the README's Documentation section is a link list pointing at it. Without them, the README's Documentation section holds the contract directly above the page links; there is no second copy to point at. `AGENTS.md` and `CLAUDE.md` change how later agents behave: before editing either, show the exact diff and get the user's confirmation. If the user declines, record the contract in the README instead. This confirmation applies in every workflow that would touch the file, not only bootstrap. Outside that declined fallback, never keep two copies: when a contract already exists elsewhere, move it to the chosen location in the same edit and leave a link, not a copy. If the copies disagree, stop and ask which one is current instead of merging them.

## Artifact catalogue

Choose the artifact by the question it answers, then follow its row. This is a menu, not a checklist: the tier, the contract, and the project's existing structure decide which rows apply. "Location" is the default; an existing project's location wins over it.

| Artifact | Answers | Location | Add it when | Update it when |
| --- | --- | --- | --- | --- |
| `README.md` | What is this, should I use it, how do I start? | Root | Always | Requirements, install, quickstart, features, documented commands, or paths change |
| `LICENSE` | What may I do with it? | Root | The code is distributed | The license changes |
| `CHANGELOG.md` | What changed between versions? | Root (preferred) or `docs/`; keep where it already is | Someone consumes releases | Every user-visible change, under `Unreleased` |
| `docs/README.md` | Which docs exist, and which do I need? | `docs/` | `docs/` reaches about four pages, or two or more audiences need different entry points (Tier 2) | A page is added, moved, or removed |
| `ARCHITECTURE.md` | How is it built, and why? | `docs/` | Contributors must understand structure; more than one module or process | Layout, startup or request flow, data model, dependencies, or integration points change |
| ADRs | Why is it like this? | `docs/adr/NNNN-title.md` | A decision is costly to reverse or would surprise a newcomer | A decision is made; a reversal adds a superseding ADR, and only the old ADR's Status and links change |
| How-to guides | How do I do this task? | `docs/how-to/` | A task needs more than a quickstart line | A command, workflow, or prerequisite changes |
| Reference | What exactly are the flags, keys, and endpoints? | `docs/reference/` | The surface outgrows the README; generate it when the source allows | The surface changes |
| Tutorials | Teach me by doing | `docs/tutorials/` | Users need a guided first success | The flow changes |
| Explanation | Help me understand the concepts and trade-offs | `docs/explanation/` | Concepts recur across pages, or architecture carries too much prose | The concept or design changes |
| `CONTRIBUTING.md` | How do I contribute? | Root | Outside contributions are accepted | Dev setup, checks, or review rules change |
| `SECURITY.md` | How do I report a vulnerability? | Root | The project is public | The policy or contact changes |
| Troubleshooting | Why did this fail? | `docs/troubleshooting.md` | The same failure is reported more than once | A recurring failure or fix is found |
| Runbooks | What do I do during an incident? | `docs/runbooks/` | Someone is on call for a deployed service | A procedure or alert changes |
| Migration guides | How do I cross a breaking change? | `docs/migrations/` | A release breaks users | A breaking release ships |
| `AGENTS.md` | How should coding agents work here? | Root | Agents contribute to the repository | Conventions, commands, or boundaries change |

## Page outlines and templates

For the outline and quality bar of a page type, open [references/doc-types.md](references/doc-types.md) at the section for that type; its contents list each type, and only the matching section is needed. Start the docs index from [assets/docs-index.md](assets/docs-index.md) and an ADR from [assets/adr.md](assets/adr.md); both are scaffolds to fill, not text to ship. Before delivering a page copied from a template, search for `PLACEHOLDER` and any other uppercase placeholder token the template introduced (`CONTRACT_LINK`, `PAGE_LINK`, `PAGE_TITLE`, `NNNN`, `DECISION_TITLE`, `DECIDERS`, and the like), remove the template's HTML guidance comments, and confirm every relative link resolves.

## Location and naming rules

- Files the ecosystem expects at the root stay at the root: `README.md`, `LICENSE`, `CHANGELOG.md`, `CONTRIBUTING.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`, `AGENTS.md`. Everything else lives under `docs/` — not next to the code it describes, and not in a second top-level directory.
- `docs/README.md` is the index; use `docs/index.md` only when the docs generator demands it, and never both.
- Keep `docs/` flat until it holds about seven files, then group by job (`how-to/`, `reference/`, `explanation/`, `adr/`). A directory holding one file is a layer that costs navigation and buys nothing; create it when the second file arrives. ADRs are the exception: `docs/adr/` exists from the first record, because the numbering is the record's identity.
- Name a page after its topic in lowercase kebab-case (`authentication.md`, not `auth-notes-final.md`); never use `misc`, `notes`, `temp`, `new`, or a date as a filename. ADRs use `NNNN-kebab-title.md`, numbering up from `0001`.
- No page without an inbound link: the README links the index or the topic pages, and the index lists every current, canonical page. Archived pages and redirect stubs are linked from the page that replaced them or from `docs/archive/README.md`, not from the main index; a file no page links to is an orphan and is either linked or deleted.

## Adjusting for size

The tier table is the macro adjustment; these are the micro ones, and they matter more on small projects:

- A one-file project needs no `docs/` directory. Put the whole manual in the README and split only when a section crowds out the quickstart.
- A small project can have a `docs/` directory without an index — the README's short Documentation list is the index, and one hop beats two.
- Do not create an artifact ahead of its content. An architecture page before the structure settles, an ADR template before the first real decision, or a `tutorials/` folder before the tutorial exists is scaffolding debt.
- At Tier 0–1, merge freely: one page can carry setup, configuration, and troubleshooting as long as headings keep the jobs separable; split when the page passes roughly 300 lines or two audiences start editing it for different reasons.
- Fold before you add. A new page is justified only when an existing page cannot hold the content without mixing jobs.

## Workflows

### Bootstrap documentation

1. Inspect the repository: tree, README, manifests, CI, release tags, issue and PR patterns. Note the audiences, release cadence, surface size, contributor model, and whether a docs site already exists.
2. Pick the tier from those signals, choose the artifacts, and show the user the proposed set plus the contract line before writing files. When the contract goes into `AGENTS.md` or `CLAUDE.md`, show that exact diff too and wait for confirmation. Keep the proposal to a table or a short list.
3. Write top-down: README first, then the changelog if releases are consumed, then the docs index when the chosen set has one, then architecture and task pages. Fill each page from the code and configuration, not from aspiration.
4. Wire it: add the Documentation section to the README, link every current, canonical page from exactly one index (archive and redirect pages go through their replacement or the archive index), and check that every link resolves. Then record the contract in `AGENTS.md` when the project has it, otherwise in the README, after any required confirmation.
5. Create nothing the contract omits, and leave no placeholder directories or `[TODO]` bodies.

### Add or update a page

1. Name the reader's question and pick the owning artifact from the catalogue.
2. If no artifact fits, prefer folding the content into the nearest page over inventing a new artifact; if a new artifact is right, add it to the contract, showing the exact diff and getting confirmation first when the contract lives in `AGENTS.md` or `CLAUDE.md`.
3. Write the page with a title and a one-sentence purpose, then the content in the matching section of [references/doc-types.md](references/doc-types.md).
4. Update the contract, the index, and every inbound link in the same edit, and remove the duplicated text this page replaces.
5. Run the link check the project uses; for a repository with no checker, open the changed relative links once.

### Audit and reorganize

1. Inventory every documentation file with its path, job, audience, size, and last change date; list the inbound links per file.
2. Classify each finding: missing (a real question has no owner), stale (contradicts the code), duplicate (the same fact twice), orphan (no inbound link), mixed (two jobs in one page), misnamed, or too deep (a layer for one file).
3. Report a prioritized table before editing: P1 is wrong or broken content, P2 is a missing answer to a real question, P3 is structure and naming. Let the user choose the scope.
4. Apply the chosen scope by moving and merging where the structure is the problem, and by a grounded local rewrite where the content is wrong: split mixed pages by job, merge duplicates into the owner and link, delete or archive what is no longer true, and rewrite only the stale or incorrect section the code contradicts. Keep a rewrite local to the finding; never rewrite unrelated pages.
5. Re-check links, update the contract if the set or tier changed, and report what was left for later.

### Keep docs in sync with a change

Apply this table only to artifacts the contract keeps or that already exist. A missing artifact is not created by a change: update the nearest existing owner instead, and add a new artifact only after a promotion signal has held and the user agrees (see Choose a tier). The table names the usual owner; the contract decides whether that owner exists.

| Change | Documentation that follows |
| --- | --- |
| New or changed user-visible behavior | `CHANGELOG.md` under `Unreleased` when the project keeps one; the README or reference if the described surface moved |
| New or changed command, flag, key, API, or default | The one reference page that owns it when the project keeps one, plus the how-to if the workflow changed |
| Layout, startup flow, data model, dependencies, integration points | `ARCHITECTURE.md` when the project keeps one, else the existing contributor page or README, as a targeted edit to the affected section |
| Consequential or surprising decision | A new ADR when the project keeps ADRs, else a section in the architecture page or README; link it from the architecture page when the structure changed |
| Requirements, install steps, platform support | `README.md`, and `CONTRIBUTING.md` when the project keeps one and contributor setup changed |
| Deprecation, removal, breaking change | A changelog entry under `Deprecated` or `Removed` when the project keeps a changelog, a migration guide when the project keeps one and users must act, and the affected page deleted or archived once no supported version needs it |
| Internal refactor, tests, formatting, CI configuration | None — do not manufacture a documentation change |

Docs land in the same commit as the code they describe. When the repository's commit workflow owns that pass (a `commit` skill, a PR checklist, a release script), this skill decides **what** changes and **where** — target artifacts, paths, and the companion contract, index, and inbound-link updates — and returns an edit plan; it does not write, stage, or commit in that mode. The commit workflow decides **when** the edits land, which atomic commit they belong to, and stages and commits them. Execute each edit once; never write the same entry twice.

### Plan docs for a commit (delegated mode)

1. Read the project contract and the commit's full diff and message.
2. Apply the sync rules above, including the rule that a missing artifact is not created.
3. Return an edit plan listing every target file, the operation (create, update, move, delete), the reason, and the companion updates: contract, docs index, inbound links, and link check. Mark any edit to `AGENTS.md` or `CLAUDE.md` as requiring confirmation; the commit workflow must not apply it without one.
4. Do not write, stage, or commit; the commit workflow executes the plan once and reports the result.

### Promote or demote a tier

- Promote in one pass: create the new layer, move pages by job, keep the contract where it lives (the approved `AGENTS.md`/`CLAUDE.md`, otherwise the README), move the map into the index, and leave a one-line pointer at any path that was published.
- Demote in one pass: fold pages back, keep the contract where it lives (the approved `AGENTS.md`/`CLAUDE.md`, otherwise the README), delete empty directories and the index if it no longer routes anything, keep ADRs and changelog history, and update the contract.
- A tier change that edits `AGENTS.md` or `CLAUDE.md` follows the contract rule: show the exact diff, get the user's confirmation, and use the README if the user declines.
- Never leave the repository half-promoted — an index that lists missing pages and a contract that describes a different set are worse than either tier.

## Writing rules

- Open every page with a title and one sentence stating what the page is for and who it is for.
- Put the answer first. A how-to starts with the steps, an explanation starts with the idea, and a reference starts with the table. No warm-up paragraphs.
- Use the project's own commands, paths, and examples. Code fences carry a language; commands are copy-pasteable and safe to run.
- Prefer relative links for files in the repository and keep them working after moves; absolute URLs are for external resources and published sites.
- Write in the present tense, use the second person for procedures, and avoid time-sensitive words such as "currently", "soon", or "new" — anchor a version instead ("as of v2.0").
- Tables and lists beat paragraphs for facts a reader will scan. Do not duplicate a table to "summarize" it.
- Images are for interfaces and diagrams, not for text or code. Every image gets alt text and a caption when the reason is not obvious.
- Never put secrets, tokens, or real personal data in examples; use `<placeholder>` values.
- Keep one H1 per page and do not skip heading levels; the docs index uses the same title style as the pages it links.

## Maintenance

- Review documentation in the release pass: promote `Unreleased`, check the affected reference and guides, and fix anything the release invalidated.
- Staleness is a defect. When a page and the code disagree, the change that exposes the disagreement fixes or deletes the page; do not leave a contradiction "for the docs pass".
- An accepted ADR's Context, Decision, and Consequences are immutable; a reversal is a new ADR that supersedes the old one, and only the old ADR's Status and supersession links change. Both stay linked.
- Generated reference (API docs, CLI help) is rebuilt when the surface changes and never hand-edited; when generation cannot be made deterministic, document the source instead of committing output.
- Deprecated guidance moves to `docs/archive/` with a banner naming what replaced it, linked from the replacing page or `docs/archive/README.md`, and is deleted once no supported version needs it. Changelog history is never archived away.
- When the project has CI, add a link check (and optionally a Markdown lint) to it; when it does not, the audit's link check is the only check, so run it before reporting the work done.
- Ownership is optional and scales with the team: from Tier 2 up the docs index may name a reviewer per area; a solo project needs no owner column.

## References

- [Diátaxis](https://diataxis.fr/) — the tutorial, how-to, reference, and explanation split used above.
- [Standard README](https://github.com/RichardLitt/standard-readme/blob/main/spec.md) — section order and content for `README.md`.
- [Architecture Decision Records](https://adr.github.io/) — ADR format and lifecycle.
- [Keep a Changelog 1.1.0](https://keepachangelog.com/en/1.1.0/) — changelog structure and headings.
- [Google developer documentation style guide](https://developers.google.com/style) — prose and formatting rules that page-level style should borrow.
- [Write the Docs](https://www.writethedocs.org/guide/) — docs-as-code and review practices.
- [Anthropic `doc-coauthoring`](https://github.com/anthropics/skills/blob/main/skills/doc-coauthoring/SKILL.md) — the collaborative drafting workflow worth using for a single large page.
- [agent-review `documentation`](https://github.com/khoralabs/agent-review/blob/HEAD/skills/agent-review/documentation/SKILL.md) — per-artifact sub-skills for README, ADR, Diátaxis, and changelog.

## Do NOT

- Create a `docs/` tree, a directory, or a placeholder page for a project that does not need one — Tier 0 stays a single README.
- Add an index, an ADR folder, or a reference page to a small project just because the catalogue lists it.
- Require every tier to carry every artifact; the contract decides, and omissions are recorded, not hidden.
- Put the tier contract in the README when the project has `AGENTS.md` or `CLAUDE.md` and the user has approved editing that agent file — the contract belongs in the agent instructions, and the README and docs index stay link lists. Without those files, or when the user declines the agent-instruction edit, the README's Documentation section is the contract.
- Edit `AGENTS.md` or `CLAUDE.md` without showing the exact diff and getting the user's confirmation.
- Create a new artifact type during a sync or commit pass — update the nearest existing owner, and add artifacts only through a tier decision.
- Duplicate install steps, commands, defaults, or tables across pages — link to the owner.
- Leave an orphan page, a dead relative link, a page that contradicts the code, or an archived page whose only inbound link is the main index.
- Rewrite the Context, Decision, or Consequences of an accepted ADR, delete one, rewrite changelog history, or document unrelated work — an ADR's Status and supersession links are the only parts that change.
- Write, stage, or commit in the delegated commit mode — return the edit plan and let the commit workflow execute it.
- Write an aspirational page for behavior that is not implemented.
- Add a docs site, a static-site generator, or a lint stack the project did not ask for.
- Write the docs after the commit as a postscript when the repository's convention is docs-in-commit.
- Reorganize an entire tree inside a task that asked for one page; propose the rest as a follow-up.
- Ship a page that still contains `PLACEHOLDER` or another uppercase placeholder token from its template, or a template's guidance text.
