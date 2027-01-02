# Architecture

This document describes the structure and design of this dotfiles repository for anyone changing it.

## Overview

This repository manages personal development-environment configuration as code. The current scope is a [Neovim](https://neovim.io/) configuration, the VS Code user settings, a pandoc user data directory, a Windows PowerShell 7 profile and the macOS zsh startup files, plus cross-platform setup scripts that link them into place. The Neovim configuration is a thin consumer of [vellum.nvim](https://github.com/vellum-nvim/vellum.nvim), which owns the editor core, the default plugin set and the LSP wiring and is loaded from a local checkout or installed with `vim.pack`; this repository keeps the personal options, plugin sections and snippets. This page describes how those pieces are built and why; the installation procedure is in [installation.md](installation.md), the key map in [keymaps.md](keymaps.md), and the release history in [CHANGELOG.md](../CHANGELOG.md).

## Repository Layout

```text
├── .config/                  Config home, mirrored from this repository
│   ├── powershell/           PowerShell 7 profile, linked into Documents\PowerShell
│   ├── zsh/                  zsh startup files (linked into $HOME on macOS)
│   │   ├── .zprofile           Homebrew environment, read by login shells
│   │   └── .zshrc              oh-my-zsh, nvm, rustup, aliases and functions
│   ├── vscode/               VS Code user settings (linked into Code/User)
│   ├── pandoc/               pandoc user data directory (linked over the data dir)
│   └── nvim/                 Neovim configuration (linked to the Neovim config path)
│       ├── init.lua          Entry point: resolves or installs vellum.nvim and calls setup()
│       ├── nvim-pack-lock.json  Plugin lockfile written by vim.pack (git-ignored)
│       └── lua/
│           ├── config/       Personal configuration modules and the health check
│           │   ├── extra.lua       Extras list and the pandoc LSP globals override
│           │   ├── health.lua      `:checkhealth config` (personal IME check)
│           │   ├── hooks.lua       `before_core` and `after_setup` hook wiring
│           │   ├── ime.lua         Automatic IME switching
│           │   ├── keymaps.lua     Neovim-only personal mappings (`<leader>sd`)
│           │   └── neovide.lua     Neovide GUI options
│           ├── plugins/      Personal plugin sections and overrides
│           │   ├── init.lua        Aggregates the sections and overrides below
│           │   ├── blink.lua       blink-cmp override (LuaSnip snippet preset)
│           │   ├── code_runner.lua code-runner section
│           │   ├── luasnip.lua     LuaSnip section and snippet loaders
│           │   └── obsidian.lua    Obsidian vault detection, trigger and options
│           └── snippets/       LuaSnip snippet modules, loaded by the from_lua loader
├── .agents/                  Skill definitions for the agent CLIs
│   └── skills/               One directory per skill, linked into ~/.agents and ~/.claude
├── scripts/              Setup scripts
│   ├── setup.ps1         Windows: links .config/nvim, the pwsh profile and the skills
│   └── setup.sh          macOS/Linux: links .config/nvim, the skills and the zsh files
├── docs/                 Project documentation
│   ├── README.md         Documentation map
│   ├── installation.md   Installation, setup-script flags and uninstall
│   ├── keymaps.md        Key-mapping reference
│   └── architecture.md   This file
├── README.md             Entry point: overview, requirements, documentation map
├── CHANGELOG.md          Release history (Keep a Changelog format)
├── .editorconfig         Editor style: LF, UTF-8, 4-space indentation
├── .gitattributes        Enforces LF checkout so POSIX scripts work everywhere
├── .gitignore            Ignores *-lock.json, temp/ and OS metadata files
└── AGENTS.md             Instructions for AI coding agents
```

## Neovim Configuration

### Startup Flow

1. `init.lua` prepends its own directory (the configuration root) to the runtime path, then resolves `vellum.nvim`: `VELLUM_SOURCE` when it names a directory, otherwise `~/Projects/vellum.nvim` when that directory exists. A path that resolves is prepended to the runtime path, and a `VELLUM_SOURCE` that is set but is not a directory stops startup with an error that names it. When neither source exists, `init.lua` installs Vellum with `vim.pack.add()` from its GitHub repository on the `0.3` release range — the same bootstrap as vellum-starter — so a fresh machine needs no clone.
2. When `vim.g.vscode` is set, `init.lua` loads only the personal LuaSnip section and calls `require("vellum.vscode").setup()`; otherwise it loads `lua/config/extra.lua`, the `lua/plugins/init.lua` aggregator and `lua/config/hooks.lua` and calls `require("vellum").setup()` with `preset = "balanced"`, `startup_dir = "~/Projects"`, the extras, the personal `keymaps`, `groups`, plugin `sections` and `plugin_overrides`, and the `lsp` override.
3. The Neovim route merges the extras and options, builds the plugin table (default sections, extras, personal sections and overrides), runs the `before_core` hook (`config.neovide`), loads the full core — login-shell environment, editor and UI options, `:Vellum*` commands, terminal and the small editor behaviors — then applies the personal keymaps and filetype callbacks and hands the merged plugin table to the `vim.pack` loader.
4. The VS Code route selects the `vscode` preset, loads only common options, the read-only observability commands, FileType defaults and keymaps, installs the extension clipboard and notifications, merges the LuaSnip section, and registers the same `vim.pack` loader without the lifecycle commands; it does not load LSP, extras, parsers, the standalone UI, shell environment, clipboard option, auto-chdir or theme.
5. On the Neovim route the `after_setup` hook (`config.ime`) installs the automatic IME switching for the session.

Because Vellum owns the editor core, a personal editor behavior goes into `lua/config/` and is wired through `keymaps`, `hooks` or `lsp` in `init.lua`; a new plugin becomes a section in `lua/plugins/` registered in `lua/plugins/init.lua`. Changes to the core, the default plugin set or the LSP wiring belong in the `vellum.nvim` repository.

### Plugin Management

Plugins are installed and updated by `vim.pack` (Neovim 0.13+): sources land in `stdpath("data")/site/pack/core/opt`, and the lockfile is `nvim-pack-lock.json` next to `init.lua` and is git-ignored, so every machine pins its own plugin revisions. The loader, its lazy triggers and the default plugin table are `vellum.nvim`'s; this repository only contributes the personal sections and overrides.

The Neovim profile registers these commands; the VS Code profile registers only the observability subset (`:VellumInfo`, `:VellumConfig`, `:VellumLsp`, `:VellumExtras`, `:VellumAbout` and `:VellumHealth`), so the lifecycle commands below are not available there.

| Command | Action |
| --- | --- |
| `:VellumProfile` | List every plugin with its state (`loaded`, `not loaded`, `failed`) |
| `:VellumUpdate [target]` | Update Vellum when installed by `vim.pack`, then the managed plugins; `all`, `plugins`, `mason`, `parsers` and `sync` select the scope |
| `:VellumClean` | Preview the installed plugins that are no longer part of the configuration, then remove them with `:VellumClean!` |
| `:VellumConfig` | Show the merged config, LSP table and plugin sections |
| `:VellumCheck` | Load every registered plugin and report failures |

A section is keyed by a logical name and starts with the GitHub repository; `:help vellum` documents the supported fields (`version`, `main`, `opts`, `config`, `dependencies`, `init`, `build`, `lazy`, `event`, `ft`, `cmd`, `keys` and `priority`). Personal sections live under `lua/plugins/` and are registered in `lua/plugins/init.lua`; a section with the same name as a Vellum default keeps the default fields and deep-merges `opts`.

`plugin_overrides` runs after that merge for changes the section fields cannot express: `plugins/blink.lua` switches the `blink-cmp` snippet preset to `luasnip` while keeping the rest of its options. The loader installs lazy key and command proxies while `vim.pack.add()` registers the specs, creates the event and filetype triggers immediately afterwards, keeps `desc` on lazy keymaps, and provides the `VeryLazy` and `Vellum*` user events the sections use.

`:VellumUpdate` leaves this dotfiles repository alone: a local `vellum.nvim` checkout is not managed by `vim.pack`, so update it with `git pull` and restart Neovim; a Vellum installed by the `vim.pack` fallback is updated together with the managed plugins.

### Shell Environment

Neovide opened from Finder/Dock (or any launcher that does not read `.zshrc`) inherits the launchd `PATH`, so nvm's `node`/`npm`, Homebrew tools and variables such as `NVM_DIR` are missing — Mason then fails with `Could not find executable "npm" in PATH`. Vellum's `core/shell.lua` covers this with `sync_env()`, which imports the login environment once per session: it runs `$SHELL -lic 'command env'`, puts the login `PATH` entries in front of the current ones and fills in other variables only where they are unset. The resolved `PATH` is cached in `stdpath("cache")/shell-path` (nothing else, so no secrets land on disk) and counts as valid only while the cache file is newer than the shell startup files (`~/.zshenv`, `~/.zprofile`, `~/.zshrc`) and nvm's default-version alias; anything else is treated as a cache miss. A valid cached `PATH` is applied instantly and refreshed in the background; on a miss the fetch blocks startup only when the `PATH` looks like the launchd default, and otherwise runs in the background as well. A `PATH` that already contains the login entries is left alone, while missing variables are filled in either way, and `sync_env()` returns `synced`, `cached`, `async`, `failed` or `skipped`. A missing shell, a timeout or empty output leaves the environment untouched; Windows is skipped; the fetch child gets a neutral `PATH`, so previously imported entries cannot feed back into the cache. Vellum's Neovim route calls `sync_env()` during core startup; the VS Code profile does not load the shell module, so the extension-provided environment is used as is.

### LSP Server Configs

- Language support is selected through Vellum's built-in extras in `lua/config/extra.lua`: `lang.lua` enables `lua-language-server` with StyLua, `lang.python` enables `pyright` with `ruff` and `ruff_format`, and `lang.tex` enables `texlab` with `tex_fmt`. The extras also contribute the `lua`, `python`, `latex` and `bibtex` parsers, which Vellum appends to the `balanced` parser list.
- Per-server settings live in Vellum's language extras (`lua/vellum/extras/lang/*.lua`), keyed by the lspconfig server name; their `formatter`, `setup` and `managed_by_plugin` fields are what the rest of Vellum's LSP wiring reads. The personal `lsp` override in `lua/config/extra.lua` deep-merges into the `lua-language-server` registration carried by `lang.lua` only to declare the pandoc filter globals (`pandoc`, `FORMAT`, `PANDOC_*`) for diagnostics, so the default `vim` global and the other settings stay in place.
- Vellum's Mason wiring installs every enabled server together with its formatter packages on first start, merges blink.cmp's LSP capabilities into each server's `vim.lsp.config()` call and enables the matching servers per filetype. Its none-ls sources come from each entry's `formatter` field, so `<leader>lf` formats through them. `:VellumLsp` lists the enabled servers with their formatter and installation state, and `:checkhealth vellum` reports the LSP configuration.
- No other server is enabled; Vellum's other entries (clangd, gopls, the HTML/CSS/JSON and TypeScript servers and more) stay off until an extra or an explicit `lsp` override turns them on.

### Plugin Set

Vellum ships the default plugin set: editing (autopairs, better-escape, surround, indent-blankline, nvim-tree, telescope, hop, todo-comments, grug-far), LSP (mason, mason-lspconfig, nvim-lspconfig, none-ls, blink.cmp, lspsaga, trouble, fidget), language plugins (flutter-tools, rustaceanvim and typst-preview, each gated on its LSP entry), git (gitsigns, neogit), UI (lualine, dashboard, which-key, scrollview, colorful-winsep, transparent, colorizer, render-markdown) and syntax/folding (nvim-treesitter, nvim-ufo). Vellum's README is the canonical list. Eight colorscheme families come with it, and `<C-k><C-t>` previews and switches them.

This repository adds three sections on top — `obsidian`, `luasnip` and `code-runner` — and overrides one Vellum section: `blink-cmp` gets the `luasnip` snippet preset. The dashboard layout and its center entries stay Vellum-owned.

bufferline is not part of Vellum's set because it stopped receiving releases in January 2025; telescope covers the same job and is actively maintained. `<leader>bi` opens the `buffers` picker (selection, preview and `<M-d>` deletion), `<leader>bh`/ `<leader>bl` cycle buffers, `<leader>bd` deletes the current buffer and `<leader>bo` closes the others.

The terminal is not a plugin: Vellum's `core/terminal.lua` builds it on Neovim's built-in terminal (see [Terminal](#terminal)), which is also why `toggleterm.nvim` is not in the set.

### Snippets

Snippets are LuaSnip's, and blink.cmp expands them through its `luasnip` preset (`plugins/blink.lua` overrides Vellum's `default` preset). The personal `plugins/luasnip.lua` section's `config` runs two loaders: `from_lua` loads the native modules under `lua/snippets/` — `utils.lua` holds the shared helpers (math-mode detection, the greek/prefix/arrow tables, the matrix builder and the delimiter toggles), `math.lua` the math autosnippets, and `tex.lua`/ `markdown.lua` the filetype-specific ones that both extend `math.lua` — while `from_vscode` loads the JSON snippets in `snippets/` and friendly-snippets as soon as LuaSnip is configured, on both routes. `enable_autosnippets` and the jsregexp engine (`make install_jsregexp` on install) back the regex-triggered autosnippets, and `plaintex` extends the `tex` snippets.

### Obsidian

The personal `plugins/obsidian.lua` adds the notes integration as a section. `vault_path()` resolves the vault from `OBSIDIAN_VAULT` and falls back to `~/Projects/MyLib`; `plugins/init.lua` adds the `obsidian` section only while that directory exists, and it loads from the custom event, the `Obsidian` command or its keymaps. `register_trigger()` installs a `BufReadPre`/`BufNewFile` autocommand for `*.md`/`*.markdown` files that fires the custom `User VellumObsidian` event only when the file sits under a directory containing `.obsidian`, then removes itself once `obsidian.nvim` has loaded. `opts()` reads the vault's own `.obsidian/app.json`, `templates.json` and `daily-notes.json` — link style (`wiki` unless `useMarkdownLinks` is set), link format and link auto-update, template folder, daily-note folder, template and date format — falling back to defaults when a file is missing or malformed; note ids come from the title with filename-invalid characters stripped (or a timestamp), frontmatter is disabled, attachments live in `assets/`, and the plugin's own UI is disabled so Vellum's render-markdown does not compete with it.

### Terminal

Vellum's `core/terminal.lua` implements the toggleable terminal on Neovim's built-in terminal (`jobstart(..., { term = true })`) instead of a plugin. Every terminal id owns a buffer, a window and its per-direction size; `toggle(id, direction)` opens a float (rounded border), a vertical split (35% of the columns by default) or a horizontal split (15 lines), and closing a terminal only hides its window, so the running job survives. Closing records the window size and whether the buffer was in normal mode, and the next open restores both.

`opts.cmd` may also be a list of command strings forming a fallback chain: when a command exits non-zero within a fallback window (10 s by default, overridable per terminal with `opts.fallback_window_ms`) and chain entries remain, the terminal restarts the next command in place — same window, fresh buffer — with a notification. `opts.cwd` is passed to `jobstart`, and `opts.width`/`opts.height` override the default float size. This repository's `<leader>sd` mapping in `lua/config/keymaps.lua` uses that chain for `dsh-tui`: `dsh-tui --resume` falls back to plain `dsh-tui`, the terminal keeps `<Esc>` for the TUI (elsewhere `<Esc>` is the global "leave terminal mode" mapping) and is disposed only on a clean exit, with a warning for a non-zero one. Vellum also owns the `<leader>st`/`sv`/`sh` toggles (a count picks the terminal id), the terminal-mode keys, `<leader>gg` for `lazygit` and the `:VellumTerm` command — `:VellumTerm 3 direction=vertical size=50`, `:VellumTerm dsh`.

### Treesitter

Syntax highlighting comes from Vellum's `treesitter` section: the `main` branch of nvim-treesitter, the parsers in Vellum's active list and rainbow-delimiters. The `balanced` preset supplies 20 common parsers and the `lang.tex` extra appends `bibtex`; the `lang.lua` and `lang.python` extras name parsers that the list already has. The `latex` parser is registered for the `tex` and `plaintex` filetypes, and a `FileType` autocommand attaches `vim.treesitter.start()` and the treesitter `indentexpr` to every buffer in one of those languages. The shell filetypes (sh, bash, zsh, ps1) are left out and keep their builtin syntax, files beyond the size limit get neither, and dart gets the highlighting without the `indentexpr`. rainbow-delimiters colors the bracket pairs (with strategy and query overrides for vim and lua), and the `query` parser is registered for scheme files as well.

### vscode-neovim

The same configuration runs unchanged inside the vscode-neovim extension, which starts Neovim with its own prelude that sets `vim.g.vscode = 1` before the user `init.lua` is read. The extension passes no `-u`, no `--clean` and no `NVIM_APPNAME`, so it reads the very same `stdpath("config")`; the only requirement is to leave `vscode-neovim.neovimClean`, `vscode-neovim.NVIM_APPNAME` and `vscode-neovim.neovimInitVimPaths.*` at their defaults. Neovim 0.13 or newer is required here as well, since Vellum is built on `vim.pack`.

The configuration branches once under `vim.g.vscode` rather than deriving every behavior from the environment:

- `init.lua` calls `require("vellum.vscode").setup()` with the personal LuaSnip section. The profile enables the `vscode` preset (`grug-far`, `hop`, `surround` and `autopairs`), supplies the VS Code keymaps, routes the clipboard through `vim.g.vscode_clipboard`, installs the extension notification function, and loads only a minimal core: common options, the read-only observability commands (`:VellumInfo`, `:VellumConfig`, `:VellumLsp`, `:VellumExtras`, `:VellumAbout`, `:VellumHealth`), FileType defaults and keymaps. It does not register the terminal, misc or lifecycle commands (`:VellumTerm`, `:VellumUpdate`, `:VellumProfile`, `:VellumCheck`, `:VellumClean`, `:VellumBuild` and `:LspInfo`), and it does not load LSP, extras, parsers, the standalone UI, shell environment, clipboard option, auto-chdir or theme.
- The personal Obsidian, code-runner and `<leader>sd` terminal sections stay on the Neovim route. LuaSnip is shared by both routes and loads its VS Code-format snippets immediately.
- `jj` is handled by `vscode-neovim.compositeKeys` in `.config/vscode/settings.json`, which maps it to `vscode-neovim.escape`; better-escape is not loaded in VS Code.
- The personal `lsp` override, language extras and `lua/config/keymaps.lua` are not read on the VS Code route.

The only VS Code-specific branch is in `init.lua`; the rest of the files stay shared.

## Setup Scripts

The user-facing installation procedure — the commands, the platform link matrix, the setup-script flags and the uninstall steps — is in [installation.md](installation.md); this section describes how the scripts implement it.

The setup scripts make the in-repo configuration visible where the tools read it — Neovim's config path, the VS Code user settings directory, pandoc's user data directory, PowerShell's per-user configuration directory (on Windows), the skill directories of the agent CLIs and, on macOS, the zsh startup files — so everything is edited in one place and tracked in Git:

- **Windows (PowerShell)** — `scripts/setup.ps1` walks one table of source/target pairs through a shared `New-ConfigLink` helper: *junctions* from `%LOCALAPPDATA%\nvim` to the repo's `.config/nvim/` folder and from `%APPDATA%\pandoc` to `.config/pandoc/`, *symbolic links* for the VS Code `settings.json` and `keybindings.json` in `%APPDATA%\Code\User`, and *hard links* for the PowerShell 7 profile (`Microsoft.PowerShell_profile.ps1` and `powershell.config.json`) in `Documents\PowerShell`. The VS Code files are not hard-linked: a `git` checkout or an editor that replaces the file leaves the hard-linked copy pointing at the old file, while a symbolic link keeps resolving to the tracked file, at the cost of Developer Mode. Junctions and hard links need no Administrator privileges, and where a hard link is impossible (the repository sits on another volume) the profile falls back to a symbolic link. The PowerShell directory is resolved with `[Environment]::GetFolderPath('MyDocuments')`, so a Documents folder redirected to OneDrive works as well; Windows PowerShell 5.1 reads `Documents\WindowsPowerShell` instead and is deliberately left alone. The skills are junctions into `%USERPROFILE%\.agents\skills` and `%USERPROFILE%\.claude\skills`; the script also warns when Neovim itself is missing or older than 0.13.
- **macOS / Linux (POSIX sh)** — `scripts/setup.sh` calls the same kind of `link_config` helper once per pair: a *symbolic link* from `${XDG_CONFIG_HOME:-~/.config}/nvim` to the repo's `.config/nvim/` folder, one per VS Code settings file (into `Code/User` under `~/Library/Application Support` on macOS, under `${XDG_CONFIG_HOME:-~/.config}` on Linux), one from `${XDG_DATA_HOME:-~/.local/share}/pandoc` to `.config/pandoc/`, one for each skills location (`~/.agents/skills`, `~/.claude/skills`), creating a missing target directory first, and — on macOS only — one for each zsh startup file (`.config/zsh/.zshrc` and `.zprofile`, linked into `${ZDOTDIR:-$HOME}`; see [Zsh Configuration](#zsh-configuration)). macOS is the primary target; it warns when Neovim itself is missing or older than 0.13. On Linux the same checks only print install hints.

Both scripts check the environment before linking and are safe to re-run: when the target already points at this repository they skip, and every pair is processed even when one of them conflicts, after which the run exits non-zero. A foreign link, a real directory or a file at the target is reported and left untouched; the Windows script additionally accepts a file whose content equals the source (that is how the hard-linked profile is recognized, since a hard link carries no reparse point), and the POSIX script compares link texts, so a link that reaches the repository only through another link counts as foreign. Passing `-f`/`--force` (`-Force` on Windows) replaces the target instead — a foreign link is removed (never its contents), a real file or directory is backed up to `<target>.bak.<timestamp>` first. Because the PowerShell profile is hard-linked, a `git` operation that replaces the file instead of rewriting it in place leaves the linked copy behind; re-run `scripts/setup.ps1 -Force` to relink it.

## Agent Skills

`.agents/skills/` holds the skill definitions for the agent CLIs, one directory per skill (`.agents/skills/<name>/SKILL.md`) as those tools expect them. Every skill is authored in this repository and linked into both locations the CLIs read, so one edit applies everywhere:

| Location | POSIX | Windows |
| --- | --- | --- |
| agent skills directory | `~/.agents/skills` | `%USERPROFILE%\.agents\skills` |
| Claude Code skills directory | `~/.claude/skills` | `%USERPROFILE%\.claude\skills` |

`scripts/setup.sh` creates symbolic links, `scripts/setup.ps1` junctions; both create the parent directory when it does not exist yet. A pre-existing `~/.claude/skills` that only points at `~/.agents/skills` is treated as foreign and needs one `--force` run to become a direct link.

`mineru`, `skill-auditor` and `skill-creator` set `disable-model-invocation: true` in their frontmatter, so the model does not invoke them on its own; they run only when explicitly requested.

### `code-style`

Per-language code style rules for Python, Lua, PowerShell, Bash, Markdown, and TeX: one self-contained file per language, with `assets/language-template.md` as the starting point for adding another. The Markdown file owns the unwrapped-prose, heading and `$...$`/`$$...$$` math-delimiter rules and routes Obsidian-vault or eisvogel documents to the `eisvogel` skill; the TeX file owns the `\(...\)`/`\[...\]` math delimiters, the differential and section titles.

### `documentation`

Sizes a repository's documentation to its complexity — four tiers from a single README to a versioned docs site — and records the resulting set as a contract in the project's agent instructions (`AGENTS.md` or `CLAUDE.md`), or in the README's Documentation section when the project has none. The skill routes each page type (README, architecture, ADR, how-to, reference, tutorial, explanation, changelog, runbook, migration guide) to an outline in `references/doc-types.md`, ships `assets/docs-index.md` and `assets/adr.md` as scaffolds, and defines when a page is added, split, folded or deleted as the tier changes. Accepted ADRs keep their body immutable and only their status and supersession links change; agent instructions are edited only after the exact diff is confirmed. In a delegated commit pass the skill returns an edit plan, and the commit workflow executes it once. This repository records its own Tier 2 set in [AGENTS.md](../AGENTS.md#documentation), and [docs/README.md](README.md) maps the pages.

### `eisvogel`

Conventions for Obsidian vault notes and Markdown compiled to PDF through `.config/pandoc/`: the `md2pdf` front-matter keys (`title`, `titlepage`, `toc`, `toc-depth`, `toc-title`, `abstract`, `resource_root`), table delimiter widths as relative column widths, A4 image widths for `![[path|width]]` embeds, resource-root resolution, and the Obsidian link and block-ID conversion `convert.lua` implements.

### `mineru`

Local document parsing for the agent CLIs: MinerU 4.x turns PDFs, images and Office documents into Markdown or JSON with reconstructed reading order, tables and formulas as LaTeX. The skill selects a parsing tier for the available hardware, writes temporary conversions to the workspace's designated temporary folder, validates formula and table output before trusting it, and keeps documents local unless the user explicitly permits a remote run. Its `scripts/mineru_pipeline.py` (standard library only) checks the CLIs, runs `mineru-kit parse` and refuses to overwrite an existing output unless `--force` is passed, and validates the Markdown for empty output and missing images while reporting heading, math, table and image counts as text or JSON.

### `paper-reading`

Writes a deep-dive companion reading note for a research paper in an Obsidian vault: it reconstructs the question, argument, derivations, worked examples, operational consequences, assumptions, boundaries and errata rather than summarizing the paper section by section. It grounds itself in a source-language transcription (produced with `pdf-to-md`), follows `references/note-template.md` and `references/verification.md` for the note structure and reproducible checks, and separates the paper's claims from the note-taker's inferences.

### `pdf-to-md`

Converts a local PDF, scanned document or supplementary material into a durable source-language Markdown transcription note in an Obsidian vault. It follows the vault's metadata and placement conventions, loads the `mineru` skill for parsing and the `code-style` and `eisvogel` skills for Markdown, records authors and their printed emails from the source, follows `references/transcription-template.md`, verifies formulas, tables, figures and page coverage against the source, and hands analysis off to `paper-reading` without mixing commentary into the transcription.

### `skill-auditor`

Read-only review of an agent skill or skill package: it inventories the source, checks the frontmatter, trigger scope and progressive disclosure, tests the rules against the body's own tables and workflow transitions, audits bundled scripts and external resources for credentials, destructive operations and unpinned downloads, and maps the ownership handoffs to the skills a skill references. Findings carry `path:line` evidence and a P1–P3 priority, and the skill stops at the report instead of editing the audited source.

### `skill-creator`

The packaged guide for authoring an agent skill: it covers the `SKILL.md` anatomy, the context budget and progressive disclosure, and the choice between scripts, references and assets, then walks through the initialize-edit-validate-package loop. `scripts/init_skill.py` scaffolds a skill directory, `scripts/quick_validate.py` checks the frontmatter, and `scripts/package_skill.py` validates a skill and writes the `.skill` archive; `references/workflows.md` and `references/output-patterns.md` hold the reusable patterns, and the Apache-2.0 license text travels with the package.

## PowerShell Profile

`.config/powershell/` holds the Windows PowerShell 7 configuration, which `scripts/setup.ps1` links into `Documents\PowerShell`:

- `Microsoft.PowerShell_profile.ps1` switches the console to UTF-8, hooks `scoop-search`, loads posh-git, oh-my-posh (the built-in `stelbent.minimal` theme) and Terminal-Icons, configures PSReadLine (Emacs mode, predictions from history and plugins in list view) and PSFzf (`Ctrl+f`, `Ctrl+r`), adds the `vim`, `g`, `grep` and `which` shortcuts, and puts the `x64` bin directory of the newest installed Windows SDK on `PATH` — the version folders are sorted as versions, not as strings.
- `powershell.config.json` sets `Microsoft.PowerShell:ExecutionPolicy` to `RemoteSigned`. PowerShell only reads this key from the user-scope configuration directory (or from `$PSHOME` for all users), so linking the file next to the profile is what makes it apply; inside the repository alone it would have no effect.

## Zsh Configuration

`.config/zsh/` holds the macOS zsh startup files. zsh reads `.zshenv`, `.zprofile`, `.zshrc` and `.zlogin` from `${ZDOTDIR:-$HOME}` and never looks in `.config/`, so `scripts/setup.sh` links both files where zsh expects them:

| Source | Target |
| --- | --- |
| `.config/zsh/.zshrc` | `${ZDOTDIR:-$HOME}/.zshrc` |
| `.config/zsh/.zprofile` | `${ZDOTDIR:-$HOME}/.zprofile` |

An existing real file at the target is reported and left alone without `--force`, which backs it up to `<target>.bak.<timestamp>` first; afterwards every append to `~/.zshrc` writes into the repository.

The split follows when zsh sources each file:

- `.zprofile` is read by *login* shells only, which is where Homebrew's `brew shellenv` belongs: it exports `HOMEBREW_PREFIX`, fixes `MANPATH` and `INFOPATH`, adds Homebrew's `site-functions` to `fpath`, and puts `/opt/homebrew/bin` and `/opt/homebrew/sbin` in front of the rest of `PATH`.
- `.zshrc` is read by every *interactive* shell. It starts oh-my-zsh (`ZSH_THEME="robbyrussell"`, `plugins=(git)`), sets `LANG`/`LC_ALL` and `EDITOR`/`BUNDLER_EDITOR`, loads nvm and its bash-completion file (which detects zsh and routes through `bashcompinit`), prepends the rustup and `~/.cargo/bin` directories to `PATH`, and defines the `vim` and `buu` aliases plus the `y` yazi wrapper that changes directory when yazi quits.
- A non-login interactive shell (a nested `zsh -i`, some IDE terminals) never reads `.zprofile`, so `.zshrc` does not depend on it: `_brew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"` feeds the nvm and rustup lines, and `unset _brew_prefix` follows the last line that uses it, so the helper does not stay in the session. The lower-case name marks it as a shell-local variable rather than an environment variable. Every load is guarded by `[ -s … ]`, so an empty prefix would otherwise skip nvm and rustup without a word. The literal `/opt/homebrew` fallback is deliberate: the repository targets one Apple-silicon machine, so no probe for Intel or Linuxbrew prefixes is included.

Vellum's `core/shell.lua` fetches the environment with `$SHELL -lic`, so a Neovim started from Finder/Dock sees what an interactive login shell produces, nvm's `node` included.

## VS Code Configuration

`.config/vscode/` holds the VS Code user settings (`settings.json` and `keybindings.json`, JSONC). VS Code settings have no per-platform syntax, so the shared file stays platform-neutral: the PDF preview is the built-in tab viewer on every platform, and anything machine-specific resolves through the platform's own mechanisms — pandoc's user data directory, the TeX tree, `PATH` — instead of paths written into the settings. The settings map `jj` to `vscode-neovim.escape` through `vscode-neovim.compositeKeys`, so insert mode leaves with the same key as in Neovim. The setup scripts link both files into the user directory (`%APPDATA%\Code\User` on Windows, `~/Library/Application Support/Code/User` on macOS, `${XDG_CONFIG_HOME:-~/.config}/Code/User` on Linux).

## Pandoc Configuration

`.config/pandoc/` is managed as pandoc's user data directory: the setup scripts link it over `%APPDATA%\pandoc` (a junction on Windows) or `${XDG_DATA_HOME:-~/.local/share}/pandoc` (a symbolic link on macOS and Linux). `defaults/md2pdf.yaml` packages the markdown-to-PDF options (xelatex, the eisvogel template from `templates/`, the `convert.lua` filter through `${.}`), so the code runner's Markdown recipe only adds the `-o output/<name>.pdf` destination; the `chinese_fonts.sty` it loads comes from the TeX tree (registered as a custom MiKTeX root on Windows), not from the data directory. `convert.lua` resolves Obsidian-style `![[image|width]]` embeds against a per-document resource base: a front-matter `resource_root` option wins — an absolute path is used as-is, a relative one is joined to the project root (the nearest ancestor containing `.git`, or the document's own directory when none exists) — and otherwise the base is `assets/` under that project root; leading slashes and one optional leading `assets/` segment are stripped from the embed path. The filter also renders Obsidian links: a trailing `^tag` is removed and becomes the `block-tag` anchor, `[[#^tag|label]]` and `[[#Heading|label]]` become internal links (a heading link renders as its label when no heading matches), and other `[[note|label]]` links render as plain text. The `eisvogel` skill documents these conventions.

## Conventions

- **Editor style** (`.editorconfig`): LF line endings, UTF-8, final newline, 4-space indentation. `.gitattributes` enforces LF on checkout so `scripts/setup.sh` also works from a Windows clone.
- **Lockfile**: `.config/nvim/nvim-pack-lock.json` pins the plugin revisions per machine; it is git-ignored (`*-lock.json`), so reproducing an exact plugin set on another machine means copying the file over by hand. `:VellumUpdate` moves it forward.
- **Vellum checkout**: `.config/nvim` uses a `vellum.nvim` checkout at `~/Projects/vellum.nvim` or the path in `VELLUM_SOURCE` when one exists and otherwise installs Vellum with `vim.pack`; a checkout is a separate Git repository, updated with `git pull` and never staged into this one.
- **Temporary files** belong in `temp/` at the repository root (git-ignored).
- **History** is recorded in [CHANGELOG.md](../CHANGELOG.md) following [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
