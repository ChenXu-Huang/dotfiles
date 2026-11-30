# Document Types

Outlines and quality bars for the page types the `documentation` skill routes to. Read the section for the type being written; when a page fits two sections, it is either two pages or the wrong type. These outlines are a floor, not a form to fill — a short page can drop a section that adds nothing, as long as it still answers its question completely.

## Contents

- [README](#readme)
- [Documentation index](#documentation-index)
- [Architecture](#architecture)
- [Architecture decision record](#architecture-decision-record)
- [How-to guide](#how-to-guide)
- [Reference](#reference)
- [Tutorial](#tutorial)
- [Explanation](#explanation)
- [Changelog](#changelog)
- [Troubleshooting](#troubleshooting)
- [Runbook](#runbook)
- [Migration guide](#migration-guide)

## README

The entry point. Answers "what is this, should I use it, how do I start" in that order, and hands the reader off to deeper pages instead of growing into them.

Outline:

1. Title and a one-sentence description of what the project is and who it is for.
2. The problem it solves, in two or three sentences.
3. Requirements: runtimes, tools, platforms, and versions actually tested.
4. Installation, one copy-pasteable block per supported platform.
5. Quickstart: the smallest complete example that produces a visible result.
6. Usage or configuration: the core table or command list; link the reference for the full surface.
7. Documentation: links to the index or the topic pages.
8. Contributing, license, and acknowledgements, kept short.

Quality bar:

- The first screen answers what it is, why it matters, and how to start.
- Every command is copy-pasteable and was run as written; platform differences are shown, not described vaguely.
- The full option surface lives in the reference page, not here; the README carries the common path and a link.
- A project layout tree appears only when contributors need it; Tier 0 and 1 projects usually do not.
- Badges reflect a real, current status; no decorative badges.

## Documentation index

`docs/README.md`. A router, not a second README: it says what documentation exists and which page answers which question. The documentation contract itself lives in `AGENTS.md` (or the README when the project has no agent instructions).

Outline:

1. Title and one sentence naming the documentation's scope and audience.
2. A pointer to where the documentation contract lives.
3. Map: a table of each current, canonical page, the question it answers, and its audience.
4. Conventions or ownership, only when the project has them.

Quality bar:

- Every current page under `docs/` appears exactly once; archive and redirect pages are reached from their replacement or `docs/archive/README.md`, not listed here.
- Every link on the page resolves.
- The map's "answers" column is phrased as a reader's question, not a restatement of the title.
- The contract it points to matches reality; a page that exists but is not listed, or a listed page that does not exist, is a defect.
- No content beyond routing and scope — a paragraph of explanation belongs on the page it explains.

## Architecture

`docs/ARCHITECTURE.md`. Explains how the system is built and why, for someone who will change it rather than use it.

Outline:

1. Purpose and scope: what the page covers and what it leaves to other pages.
2. System context: the pieces, their boundaries, and what is outside them; a diagram when it earns its space.
3. Repository or module layout, naming the real paths.
4. Startup, request, or build flow, in the order it happens.
5. Data model and storage, including what is derived and what is authoritative.
6. Extension points: where a contributor adds a plugin, command, or adapter.
7. Dependencies and constraints that shaped the design.
8. Decisions: a short list linking the ADRs that explain the non-obvious parts.
9. Invariants and known rough edges.

Quality bar:

- Every path, module, and command named exists in the code.
- The page explains why a structure is the way it is; the "how" without the "why" belongs in code comments or the reference.
- Updates are targeted edits to the section that changed, not a rewrite.
- No tutorial steps, no changelog, no exhaustive file listing.

## Architecture decision record

`docs/adr/NNNN-kebab-title.md`. One decision, its context, and its consequences. Start from [assets/adr.md](../assets/adr.md).

Outline:

1. Number and short title.
2. Status, date, and deciders.
3. Context: the forces, constraints, and what happens if nothing changes.
4. Decision: what will be done, in the present tense.
5. Consequences: positive, negative, and follow-up work.
6. Alternatives considered and why they lost.
7. References: issues, PRs, discussions, prior ADRs.

Quality bar:

- Exactly one decision per record; a record that decides three things is three records.
- The context is enough for a newcomer to judge the decision without reading the discussion.
- Negative consequences are stated; an ADR with no cost is usually hiding one.
- An accepted ADR's Context, Decision, and Consequences are immutable: a reversal is a new ADR, and the old one only changes its Status and supersession link.

## How-to guide

`docs/how-to/<task>.md`. A recipe for a reader who already knows what they want to do.

Outline:

1. Title in the form "How to <task>".
2. When to use it and what must already be true (accounts, install, access).
3. Numbered steps, one action per step, commands in fenced blocks.
4. How to verify it worked, with the expected output.
5. Common failures and fixes, or a link to troubleshooting.
6. Related pages: concepts, reference, next task.

Quality bar:

- One task per page; a page that also teaches the concept is a tutorial or an explanation.
- The steps are complete: a reader who follows them in order reaches the result without guessing.
- No alternatives mid-flow; the recommended path comes first, variants at the end.
- The verification step is concrete — a command, a file, or a visible state, not "you should see it working".

## Reference

`docs/reference/<surface>.md`. Exact facts about a surface: flags, keys, fields, endpoints, limits.

Outline:

1. Scope: which surface and version the page covers.
2. The table: name, type, default, required or optional, and notes.
3. Constraints and interactions that a table cell cannot hold.
4. One minimal example per unusual case.
5. Related guides and explanations.

Quality bar:

- Complete for the declared surface; when it is partial, the scope says so.
- Defaults and types match the code, and a test or generation step keeps them matching.
- The same order as the source or the user interface, so a reader can scan it against what they see.
- No tutorial prose, no "getting started" — link the how-to.

## Tutorial

`docs/tutorials/<path>.md`. Teaches by building something, for a reader who is new to the project.

Outline:

1. What the reader will build and what they will know afterward.
2. Prerequisites and a clean starting state.
3. Steps with checkpoints after each meaningful stage.
4. The finished result, and how to confirm it matches.
5. Where to go next: how-to guides and reference.

Quality bar:

- One path, tested from a clean environment, with no optional branches inside the flow.
- Every checkpoint shows what success looks like.
- The reader is never asked to understand internals the tutorial has not introduced.
- The result is small enough to finish in one sitting; a second project is a second tutorial.

## Explanation

`docs/explanation/<concept>.md`. Builds understanding of an idea, a design, or a trade-off; it does not tell the reader what to type.

Outline:

1. The question or idea the page addresses.
2. Background and the mental model the project uses.
3. How it works, at the level the reader needs.
4. Trade-offs, alternatives, and why the project chose this one.
5. Related guides, reference, and ADRs.

Quality bar:

- No step-by-step instructions; link the how-to instead.
- The page answers "why", and says what would break under the alternative.
- Diagrams replace paragraphs where relationships are the point.
- The explanation matches the current design; history belongs in the ADR.

## Changelog

`CHANGELOG.md`. A reader-facing history of what changed between versions, following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

Outline:

1. `Unreleased` at the top, with `Added`, `Changed`, `Deprecated`, `Removed`, `Fixed`, and `Security` headings as needed.
2. One section per released version, newest first, with an ISO date.
3. A link reference per version when the repository publishes compare links.

Quality bar:

- Entries describe the effect on a user, not the commit or the internal refactor.
- Every user-visible change is listed once; a change reworked before release extends its existing entry instead of adding a second one.
- Breaking changes are explicit about what breaks and what to do.
- Released sections are append-only history; only the release pass may promote `Unreleased`.

## Troubleshooting

`docs/troubleshooting.md`. Answers "why did this fail" for failures that recur.

Outline:

1. Symptom: the exact error text, quoted, plus when it appears.
2. Cause: the condition that produces it.
3. Fix: the smallest change that resolves it.
4. Prevention, when the fix is easy to avoid next time.
5. Related pages.

Quality bar:

- Error text is verbatim so it is searchable, with the variable parts marked.
- One cause per entry; two causes are two entries under the same symptom.
- The fix is tested on the version the page claims to cover.
- Entries are ordered by how often they are hit, not alphabetically.

## Runbook

`docs/runbooks/<service>.md`. A procedure someone can execute under pressure, during an incident.

Outline:

1. Service, alert, severity, and the symptom that triggers the runbook.
2. Impact: what users see and what is at risk.
3. Diagnosis: commands and dashboards, in the order to check them.
4. Mitigation and rollback, with the exact commands.
5. Escalation: who, when, and how.
6. Verification that the incident is resolved.
7. Post-incident: what to record and what to fix.

Quality bar:

- Executable by someone who did not write it, under stress, without guessing.
- Commands are exact and safe; destructive steps are marked and reversible.
- Links point at the current dashboards and contact routes.
- Reviewed after every incident that used it.

## Migration guide

`docs/migrations/<version>.md`. Carries a reader across a breaking change.

Outline:

1. Who must act, and the versions the guide covers.
2. What changed and why, in user terms.
3. Steps, with before and after code or configuration side by side.
4. Verification that the migration worked.
5. Rollback, when rollback is possible.
6. A mapping of removed or renamed items to their replacements.

Quality bar:

- Every removed or renamed item has a replacement or an explicit "no replacement".
- The steps were run against a real project on the old version.
- Edge cases (custom configuration, extensions, data migration) are covered or explicitly out of scope.
- Links the changelog entry and the release that introduced the break.
