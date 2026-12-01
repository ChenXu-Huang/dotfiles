# Agent Instructions

Guidance for AI coding agents working in this repository.

## Project Overview

This is a personal dotfiles repository. Its main contents are:

- `.config/nvim/` — a thin Neovim configuration built on the local `vellum.nvim` distribution.
- `scripts/` — cross-platform setup scripts that link `.config/nvim/` into Neovim's config location.
- `docs/` — project documentation.
- `README.md` — the user-facing entry point: requirements and links into `docs/`.

**Read [docs/architecture.md](docs/architecture.md) before making structural changes.** It documents the repository layout, the Neovim startup flow, the plugin set, and the setup scripts; when any of those change, it is updated in the same pass as the changelog (see [Documentation](#documentation)).

## Language

- Always use English in AGENTS.md, in all files under `docs/`, and in all code: comments, strings, prompts, identifiers, and documentation in source files must be written in English.

## Documentation

The documentation set is **Tier 2**; the `documentation` skill defines the tier model and update rules.

- **Tier**: 2 — `README.md`, `docs/README.md`, `docs/installation.md`, `docs/keymaps.md`, `docs/architecture.md`, `CHANGELOG.md`.
- **Additions**: none.
- **Omitted**: `CONTRIBUTING.md` (solo project, no outside contribution process); ADRs (the load-bearing decisions — the `vellum.nvim` dependency, `vim.pack`, the built-in terminal, telescope over bufferline — are explained in [docs/architecture.md](docs/architecture.md) and the changelog, so a separate record would duplicate them); tutorials and a separate explanation page (the README, the installation page and the architecture page cover the first-run path and the concepts); a separate command and flag reference (the installation and architecture pages own the commands they document); troubleshooting (no recurring failure is documented, and the installation page covers the setup conflicts a reader can hit).

The pages have one owner each:

- Installation and the setup scripts live in [docs/installation.md](docs/installation.md); the README links that page instead of repeating the commands.
- The key-mapping reference lives in [docs/keymaps.md](docs/keymaps.md); other pages link it instead of copying rows.
- Architecture and design decisions live in [docs/architecture.md](docs/architecture.md).
- Notable, user-facing changes must be recorded in [CHANGELOG.md](CHANGELOG.md) under `## [Unreleased]`, following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
- [docs/README.md](docs/README.md) lists the current, canonical pages only; adding, moving or removing a page updates that map and every inbound link in the same change.

The documentation pages are written when the commit is prepared, not after a change is made. The `commit` skill owns that pass: it splits the working tree into atomic commits and, immediately before each one, writes the documentation edits that commit's diff requires — the pages the change made stale, their index entries and their inbound links — so the documentation lands in the commit it describes. While doing the work itself, leave the documentation alone — do not append a changelog entry or an architecture note as a postscript to a change, and do not edit any page "for later". A documentation-only change updates the pages it rewrites and adds no changelog entry.

## Code Style

- Follow `.editorconfig`: LF line endings, UTF-8, final newline, 4-space indentation.
- Neovim plugins are personal sections under `.config/nvim/lua/plugins/`, registered in `lua/plugins/init.lua`; personal editor behavior goes in `.config/nvim/lua/config/` and is wired through `require("vellum").setup()` in `init.lua`.
- Do not add comments to code: let the code explain itself. Write a comment only when the user asks for one.
- `.config/nvim/nvim-pack-lock.json` is git-ignored (`*-lock.json`); `vim.pack` regenerates it locally on plugin changes, so never stage or commit it.

## Temporary Files

- All temporary files must be generated in the `.\temp` folder; do not scatter them elsewhere in the repository.
- If the `.\temp` folder does not exist, create it before use.
