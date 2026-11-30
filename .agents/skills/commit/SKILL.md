---
name: commit
description: Commit the working tree as one or more atomic commits, applying the documentation edit plan the `documentation` skill returns for each commit — changelog, architecture, README, and the pages the project's documentation contract keeps — the whole workflow runs in a single subagent, steered by the user's stated intent and commit count. Use when the user asks to commit changes, stage and commit, create a commit, update or sync docs alongside a commit, or prepare a release; release mode (/commit v{version}) promotes the changelog, bumps the version, and tags the release
---

# Commit Changes

Two modes:

- **Commit mode (the default)** — one subagent inspects the working tree, splits the changes into atomic commits, and then per commit loads the `documentation` skill for an edit plan, writes the documentation that plan names, stages the named files, and commits. The `documentation` skill decides what changes and where; this skill decides when each edit lands, which atomic commit it belongs to, and stages and commits it. Nearly every invocation stops here.
- **Release mode (opt-in)** — triggered by `/commit v{version}`, where the user supplies the version: after the work commits, promote the accumulated `Unreleased` entries to that version, bump the version file (`pyproject.toml` in a Python project), commit the release, and tag it. The release pass runs inside the same subagent.

If the message is `/commit v{version}`, the invocation yields the work commits, then `chore(release): prepare v{version}` tagged `v{version}`. A bare `/commit` (no version) is commit mode. An explicit commit, stage, or release request — "commit this", "stage and commit the shell files" — is commit mode too. A request that only asks to update documentation ("update the docs") is not a commit: use the `documentation` skill and stop before staging or committing.

## Roles

**The main agent orchestrates and never touches the repository.** It:

1. Parses the invocation for the user's **intent** and the requested **commit count** (see below).
2. Spawns **one subagent** with the working directory, the user's intent verbatim, the commit count when given, this workflow, and the instruction to load the `documentation` skill.
3. Reports the subagent's result — the commits created, their messages and file summaries — to the user.

The main agent never inspects diffs to plan commits, never edits files, never stages and never commits. Everything after the spawn happens inside the subagent.

**The subagent runs the whole workflow** (Steps 1–3, plus Step 4 for a release): inspect, plan, then per commit apply the documentation edit plan, stage, message and commit. It works autonomously — it does not stop to ask the user — and escalates back only in the cases described under Step 2.

## User Intent and Commit Count

The user decides both **before** invoking: what the commits should say and how many atomic commits to create. A `/commit` invocation may therefore carry an intent (`commit this`, `/commit only the shell files`, `/commit split the nvim changes from the docs`) and a count (`/commit as 2 commits`).

- Stated intent and count are **authoritative**: the subagent shapes the split, the file selection and the messages around them.
- When the invocation carries **neither**, the subagent decides the split and the messages on its own, from the changes themselves.
- The main agent passes the intent to the subagent verbatim; it does not interpret, extend or trim it.

## The Subagent's Workflow

### Step 1: Inspect the Working Tree

Look at everything that could be committed — the staging area, the unstaged changes and the untracked files — and read the actual changes, not a summary:

```bash
git status --porcelain
git diff --cached
git diff
```

Untracked files that belong to the change are read with the file tools. A `--stat` view may accompany the diffs for orientation, but it never replaces them: the commit plan is built from the concrete changes, line by line.

Pay attention to:
- **Scope**: which modules/packages are affected
- **Nature**: new feature, bug fix, refactor, docs, test, style, etc.
- **Impact**: breaking change, deprecation, new API, internal-only
- **Boundaries**: which changes belong together and which are independent

If there is nothing to commit — no staged, unstaged or untracked change — report that and stop.

### Step 2: Plan the Atomic Commits

Group the changes into **atomic commits**: one logical change per commit, sized so that reverting it neither breaks the tree nor takes unrelated work with it. There may be exactly one. When the user stated a count, the plan has exactly that many commits; when the user stated an intent, the split and the file selection follow it.

**Escalation — the only interruptions.** The subagent decides everything itself except in two cases. First, when the stated count or intent is irreconcilable with the actual changes — the user asked for three commits but the tree holds one small fix, or the intent describes changes the diff does not contain. Second, when the plan would write to `AGENTS.md` or `CLAUDE.md`: those files change how later agents behave, so the subagent returns the exact diff for confirmation instead of writing it. In either case it does not guess: it returns the conflict or diff to the main agent, which asks the user and spawns the subagent again with the answer. If the user declines an agent-instruction edit, record the contract in the README instead where that is the applicable fallback. Ordinary judgment calls — how to group, which type, what the body says — never escalate.

### Step 3: Commit Each Part — Docs, Staging, Message, Commit

Work through the planned commits in plan order. For each one: **apply the documentation edit plan, `git add` the named files one by one, write the message, `git commit` — then loop to the next.** The docs are written immediately before their own commit, so they land in the commit they describe and never leak into an earlier one.

#### Write the docs this commit requires

**Documentation dependency.** Load the `documentation` skill and use it to produce the edit plan for this commit's diff and the project contract. If the skill is unavailable, fall back to the built-in rules below — README, changelog, architecture only — and do not create ADRs, how-tos, references, tutorials, or other complex artifacts; report the degraded mode in the result.

`README.md`, the changelog, and the architecture page are **not** touched on every commit. First resolve the project's documentation set from its contract — the Documentation section of `AGENTS.md` (or `CLAUDE.md`) when that section exists, otherwise the README's Documentation section; `docs/README.md` is the map, not the contract. The `documentation` skill defines that format and the artifacts it can name. The paths named below are the defaults for a project without a contract, and the contract's paths win: an artifact type the project does not keep is skipped, not created for this commit.

Resolve conflicts in this order: an explicit path in the contract; the project's documented convention; the single existing file; the type default. Follow a contract link once when the section points elsewhere. If `AGENTS.md` and `CLAUDE.md` disagree, multiple contracts or candidate files compete, or the contract names a path that does not exist, do not guess: skip that documentation write and flag it in the report.

Decide from this commit's diff (from Step 1) whether the change is user-visible or structural: when it is neither, change none of them and go straight to staging. The table below is the built-in fallback and a cross-check; the documentation edit plan is authoritative when the two differ.

| Change in the commit | CHANGELOG | ARCHITECTURE | README |
|---|---|---|---|
| New feature, new CLI flag, new public API | entry under `Added` | if it adds a module, subsystem, or entry point | if the documented surface changed |
| Fix, behavior change, deprecation, removal | entry under `Fixed` / `Changed` / `Deprecated` / `Removed` | no | if the documented surface changed |
| Installation, supported Python, dependencies, quickstart, examples | entry under `Changed` | no | keep it accurate |
| Repository layout, startup/entry flow, plugin or module set, setup scripts | entry under `Changed` when user-visible | targeted edit to the section that went stale | if the documented surface changed |
| Internal refactor with identical behavior | no | no | no |
| Type annotations, formatting, lint, CI, tooling config | no | no | no |
| Tests only | no | no | no |
| Docs only | no — a changelog entry about documentation is noise | only for the structure being documented | only if the README itself is wrong |

A deprecation is filed under `Deprecated`, not `Changed` or `Removed`, unless the same release also removes the feature.

**CHANGELOG** — the path the project's contract names for it; with no contract, the root `CHANGELOG.md`, else `docs/CHANGELOG.md`. A project that keeps none skips it. If it exists, append to the entries already under the top `Unreleased` heading, under the `Added` / `Changed` / `Deprecated` / `Removed` / `Fixed` / `Security` heading that fits, in the file's existing style. **Released sections are append-only: their entries are never deleted, rewritten, or moved.** Under `Unreleased`, do not delete or move an existing entry either; when the diff reworks a change that is still only an `Unreleased` addition, extend that same entry instead of filing a second one, and never duplicate an entry already listed. An existing entry that looks unsupported by the diff stays in place and is flagged in the report; removal is the user's call, never this skill's. The only exception is the release pass (Step 4), which may reconcile conflicting entries inside the `Unreleased` block it promotes; released sections and unrelated entries are never touched. An entry describes the state a reader will get, not the order the work happened in: a change reworked before its release extends its existing entry instead of gaining a `Changed` one for a state no release ever had.

**README** — the project's entry page, normally `README.md`. Update it only when the change makes a documented statement inaccurate: the described commands/flags, install steps, feature list, project structure, or example paths. A new internal module or a refactor is not a README change.

**ARCHITECTURE** — the path the project's contract names for it; with no contract, a file at `docs/ARCHITECTURE.md`, else the root `ARCHITECTURE.md`. A project that keeps none skips it. Update only the sections the commit made stale — repository layout, startup or entry flow, the plugin/module set, the setup scripts, or how a subsystem is wired — as a targeted edit, never a rewrite. It records structure and design decisions, so a behavior fix that leaves the structure alone needs no edit.

When the change also invalidates or requires another artifact in the project's documentation set — a how-to, a reference page, an ADR, a migration guide — update or add the page that owns the affected fact in the same commit. Adding or moving a page includes its companions in that commit: the contract, the docs index when the project keeps one, every inbound link, and the link check. A new page without them is an orphan with a stale contract.

For ADRs, an accepted record's Context, Decision, and Consequences are immutable. A decision reversal adds a new superseding ADR; the old record only gets its Status and supersession link updated. Never rewrite an accepted ADR to match new code.

After applying the plan, run the link check the project uses; when it has none, open the changed relative links. Fix a broken link before staging; never commit a page whose links do not resolve.

When in doubt between an entry and no entry, the entry is the safer choice — but never invent a user-facing change that the diff does not contain.

#### Stage by name

Stage exactly this commit's files — the changes from the working tree plus the doc edits in the documentation edit plan — naming every individual path:

```bash
git add path/to/file another/file
git diff --cached --name-only
```

`git add .`, `git add -A` and `git add -u` are forbidden, and directories are not staged: `git add a/directory/` would pick up unrelated changes and untracked files. A file the plan did not assign to this commit is not staged "just in case". Compare the staged file list with the plan one path at a time; `--stat` alone is not enough. When one file carries unrelated pre-existing edits or belongs to more than one planned commit, stage only the intended hunks with `git add -p` or `git apply --cached`; when the hunks cannot be separated reliably, leave the file out of the commit and report it rather than bringing the whole file in.

#### Write the message

Format: [Conventional Commits](https://www.conventionalcommits.org/) — `type(scope): description`

**Types:**

| Type | Usage |
|------|-------|
| `feat` | New feature |
| `fix` | Bug fix |
| `docs` | Documentation only |
| `style` | Formatting, whitespace, semicolons (no code change) |
| `refactor` | Code change that neither fixes a bug nor adds a feature |
| `perf` | Performance improvement |
| `test` | Adding or updating tests |
| `chore` | Maintenance tasks, dependency updates, tool config |
| `ci` | CI/CD pipeline changes |
| `build` | Build system or external dependencies |

**Scope:** optional module/area name derived from the files modified. Pick the most specific relevant scope. Omit for repo-wide changes.

**Subject line rules:**
- Use imperative mood ("add feature" not "added feature" or "adds feature")
- Lowercase first word after scope
- No period at the end
- Max 72 characters for the full `type(scope): description`

Include a body paragraph when:
- The change has non-obvious reasoning ("why" not "what")
- Multiple interacting parts need context
- It fixes a subtle bug worth explaining
- It introduces a deprecation or migration note

**Body format — HARD RULE (ONE LINE ONLY):** Every paragraph — including EVERY bullet point in an enumeration — must stay on ONE single line. Never wrap a paragraph or bullet across multiple lines, no matter how long it is. There is NO length exception. If a bullet is too long to fit on one line, shorten its wording instead of wrapping it. Separate paragraphs with an empty line.

Correct — each bullet stays on ONE line, even when long:

```
type(scope): description

- Bullet point one that keeps going even when the sentence is quite long and detailed
- Bullet point two that also keeps going on the same single line no matter the length
```

WRONG — never wrap a paragraph or bullet across multiple lines:

```
type(scope): description

- Bullet point one that is wrapped onto
  a second continuation line, which is wrong
- Bullet point two that is also
  wrapped across multiple lines
```

For breaking changes, append `!` after the type and add `BREAKING CHANGE:` footer:

```
feat(api)!: redesign error response format

BREAKING CHANGE: Error responses now use `{error: {code, message}}` instead of flat `{code, message}`.
```

#### Commit

```bash
git commit -F - <<'EOF'
type(scope): description

Body text here.
EOF
```

The quoted heredoc survives quotes and apostrophes in the text. Co-authored-by trailer is added automatically by the tool; do not include it in the message.

### Optional Step 4: Release Mode — `/commit v{version}`

**Trigger:** the user writes `/commit v{version}` (for example `/commit v0.3.0`), optionally with extra instructions. Accept the version with or without the `v` prefix and tag with `v` either way; when what follows the command is not a plausible version (`v2`, `v1.2.3.4`, free text), the subagent returns to the main agent, which asks the user to state the exact version. The version in the command is authoritative — it is the version to prepare, not a suggestion to re-derive.

Steps 1–3 still run first and land as their own normal commits; Step 4 then adds the release commit and the version tag on top, all inside the same subagent. If Steps 1–3 find nothing to commit, say so and go straight to the release commit. Keep release mode opt-in: without the version-carrying command, stop at Step 3 and never bump a version, tag, or push on your own. The same rules apply to the release commit: staging names the files.

Release mode works from **commit history since the last tag**, not just from the current working tree: it additionally checks whether the documentation matches what the history actually changed.

1. **Find the last tag and the range.**

   ```bash
   git describe --tags --abbrev=0
   git log --oneline <tag>..HEAD
   ```

   With no tags yet, use the first commit and read the whole history: `git rev-list --max-parents=0 HEAD`.

2. **Inspect each commit's diff and message** — `git show <commit>` (or `git diff <commit>^..<commit>`) for the concrete change, with `--stat` only as navigation. Look for new features, API changes, removed functionality, configuration and dependency changes, and anything user-visible that has no documentation entry yet. A file statistic cannot establish what a README, ADR, or migration guide should say.

3. **Confirm the requested version fits the range.** The user picks the version; the subagent's job is a sanity check, not a re-derivation.

   | Commits since the last tag | Usual bump |
   |---|---|
   | any `feat!:` or `BREAKING CHANGE` | major (1.x.x → 2.0.0) |
   | any `feat:` | minor (x.1.0 → x.2.0) |
   | only `fix`/`chore`/`docs`/`test`/`style`/`refactor`/`perf` | patch (x.1.0 → x.1.1) |

   Before 1.0.0 the convention shifts one level down: a breaking change bumps minor (0.3.x → 0.4.0) and everything else bumps patch.

   If the requested version contradicts the range (a patch bump over new features, a major bump with no breaking change), the subagent flags the mismatch and returns to the main agent, which asks the user before proceeding — do not silently "correct" it. If it matches, continue without discussion.

4. **Promote the changelog.** A project that keeps no changelog skips this step entirely, continues with steps 5–8, and does not create one for the release. Every `Unreleased` entry counts, including any added moments earlier in Step 3 of this same invocation — a fresh entry from this run is part of the release, not something to drop. Rename the top `Unreleased` heading to the version and today's date in the file's existing version-heading format (for example `## [{version}] - YYYY-MM-DD`), start a fresh empty `## [Unreleased]` above it, and append the link reference at the bottom in the order the file already uses:

   ```markdown
   [{version}]: https://<host>/<owner>/<repo>/compare/v<prev>...v{version}
   ```

   Groups (`Added`/`Changed`/`Deprecated`/`Removed`/`Fixed`/`Security`) keep the entries they already have — move them, never rewrite or drop them — except when entries in this `Unreleased` block conflict. The release pass may reconcile such a conflict into the state the release actually ships (for example, an earlier entry superseded by a later one), rewriting or removing only the conflicting entries inside this block; older released sections and unrelated entries stay untouched. Add entries for user-visible changes the history shows but `Unreleased` does not — and only those. If the project keeps a changelog and its `Unreleased` section is missing or empty, there is nothing to release: say so instead of inventing a version. A project without a changelog does not stop here.

5. **Bump the version** to `{version}` in the project's version file — `project.version` in `pyproject.toml` for a Python project, the `version` field in `package.json`, `Cargo.toml`, and so on — and update the project description there if the project scope changed. When the project uses uv, refresh the lockfile (`uv lock`) so `uv.lock` carries the new version too.

6. **Documentation sync**: load the `documentation` skill for an edit plan, then update the README, the architecture page, and any guide, reference, or migration guide the range made stale — commands, flags, configuration tables, project-structure trees, feature lists, architecture sections. The documentation set resolved in Step 3 decides which of them exist. Do not edit `AGENTS.md` or `CLAUDE.md` by default: when the documentation set or contract actually changed, the exact-diff escalation in Step 2 applies, and if the user declines or the run is unattended, leave the file and flag it. ADRs follow the rule above: a reversal adds a superseding record, and accepted text is never rewritten. Prefer targeted edits over rewriting whole files, and never remove documentation unrelated to these commits.

7. **Stage the release edits, then commit the release** — `git add` the files this step touched, by name: the changelog, the README and architecture page if edited, any other documentation page this step corrected, and the version file with its lockfile (`pyproject.toml` and `uv.lock` in a Python/uv project) — only the ones actually edited. Commit with `chore(release): prepare v{version}` so the changelog promotion, version bump, and doc sync all land in it.

8. **Tag the release** — right after the release commit lands, tag it, matching the tag style the repository already uses: `git for-each-ref refs/tags --format '%(objecttype)'` prints `tag` for annotated tags and `commit` for lightweight ones. Use an annotated tag when that is what the history shows, or when there are no prior tags to match:

   ```bash
   git tag -a "v{version}" -m "v{version}"   # annotated
   git tag "v{version}"                      # lightweight
   ```

   The changelog compare links point at `v{version}`, so they stay dead until the tag exists — tagging is part of the release, not an optional extra. Pushing the tag (`git push origin "v{version}"` — note that `--follow-tags` only pushes annotated tags, not lightweight ones), pushing the branch, or creating a GitHub release still needs an explicit request.

## The Subagent's Report

The subagent ends with the result the main agent relays to the user:

```
## Commits Created

- e462076 feat: point the vim shortcut at a plugin-free nvim (4 files, +13/-3)
- 68823d9 docs: sync readme and architecture with the current configuration (2 files, +83/-46)

**Left in the working tree:** nothing / <paths and why>
**Flagged:** <existing changelog entries that look unsupported, contracts that conflict, degraded documentation mode, intent the diff did not cover, etc.>
```

## Do NOT

- Run any part of the workflow in the main agent — it only parses the intent, spawns the subagent and relays the report; it never edits, stages or commits
- Escalate ordinary judgment calls to the user — the subagent decides the split, the types and the messages itself; only an irreconcilable conflict between the stated intent/count and the actual changes, or an `AGENTS.md`/`CLAUDE.md` write that needs confirmation, goes back
- Run `git add .`, `git add -A` or `git add -u`, or stage a directory — every `git add` names individual files, and a directory would sweep in unrelated or sensitive changes
- Stage a file that carries unrelated pre-existing edits or belongs to another commit without partial staging — leave it out and report it when the hunks cannot be separated
- Delete or move existing changelog entries, rewrite a released section, or rewrite an `Unreleased` entry instead of extending the same unpublished change — released history is append-only; flag a suspicious entry and leave it in place
- Write the changelog, the architecture page, or another documentation artifact while making a change — they are written in Step 3, immediately before the commit they describe
- Edit the changelog, the architecture page, the README, or another documentation file when the commit requires no documentation change, and never create one just to fill it in
- Write to a default documentation path when the project's contract names a different one — resolve the set first, then write only the artifacts it keeps
- Edit `AGENTS.md` or `CLAUDE.md` without the exact diff and the user's confirmation
- Rewrite the Context, Decision, or Consequences of an accepted ADR — only its Status and supersession link may change; a reversal is a new ADR
- Create a how-to, reference, ADR, tutorial, or migration guide when the `documentation` skill is unavailable and only the built-in fallback applies
- Treat `--stat` as evidence for a documentation change — read the full diff and message
- Enter commit mode for a request that only asks to update documentation
- Write the same documentation entry in both passes — the commit workflow executes one edit plan, once
- Open a new version section in the changelog, or duplicate an entry already under `Unreleased`
- Enter release mode, bump a version, or tag unless the user asked for it — pushing the tag or the branch, or creating a GitHub release, always needs its own explicit request
- Swap out the version the user typed in `/commit v{version}` for one you derived yourself — flag a mismatch and escalate instead
- Remove or rewrite existing documentation not related to the new commits
- Wrap any commit-message paragraph or bullet point across multiple lines (HARD RULE — one line each, no length exception)
- Force-push or amend without explicit instruction
- Use `--no-verify` unless explicitly asked
- Commit sensitive files (`.env`, credentials, keys)
