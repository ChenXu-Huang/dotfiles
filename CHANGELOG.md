# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `.config/nvim/lua/core/keymap.lua` and `.config/nvim/lua/core/terminal.lua`: `<leader>gg` opens `lazygit` in a floating terminal rooted at the repository and sized to 90% of the editor; closing `lazygit` disposes the terminal, a non-zero exit is reported and changed buffers are reloaded with `:checktime`. The terminal gained `opts.cwd` (passed to `jobstart`) and `opts.width`/`opts.height` float-size overrides for it, and it warns instead of opening when `lazygit` is missing or the buffer is outside a Git repository.
- `.agents/skills/code-style`: Markdown and TeX join the covered languages through `references/markdown.md` and `references/tex.md`. The Markdown rules require one source line per prose paragraph and list item instead of hard wrapping, require `$...$` and `$$...$$` instead of `\(...\)` and `\[...\]` for math, forbid hand-written heading numbers and `#####`/`######` headings, leave code blocks, tables and front matter unreflowed, and route Obsidian-vault or eisvogel documents to the `eisvogel` skill; the TeX rules require `\(...\)` and `\[...\]` instead of `$...$` and `$$...$$`, `\mathrm{d}` for the differential, and one source line per paragraph. The skill description and reference index list both files.
- `.agents/skills/mineru`: a new skill parses local PDFs, images and Office documents into Markdown or JSON with MinerU 4.x, reconstructing reading order, tables and formulas as LaTeX. It covers installing the base package with `uv`, choosing a parsing tier for the available hardware, writing temporary conversions to the workspace's designated temporary folder, validating formula coverage, and keeping parsing local unless the user permits a remote run. The bundled `scripts/mineru_pipeline.py` (standard library only) checks the CLIs, wraps `mineru-kit parse` without overwriting an existing output unless `--force` is passed, reports character, heading, display-math, table and image counts (or JSON with `--json`), and fails on empty output or missing referenced images. It sets `disable-model-invocation: true` in its frontmatter so the model does not invoke it on its own.
- `.config/nvim/lua/plugins/obsidian.lua`, `.config/nvim/lua/plugins/config.lua` and `.config/vscode/settings.json`: notes move to Obsidian through obsidian.nvim, which installs only while a vault directory exists (`$OBSIDIAN_VAULT`, defaulting to `~/Projects/MyLib`) and stays lazy until a Markdown file under a `.obsidian` tree is opened, the `Obsidian` command runs or one of its keymaps is pressed; its options are derived from the vault's own `app.json`, `templates.json` and `daily-notes.json` — link style and format, link auto-update, template folder, daily-note folder/template/date format — with defaults when a file is missing or malformed, note ids come from the title with filename-invalid characters stripped (or a timestamp), frontmatter is disabled and attachments go to `assets/`. `<leader>on`/`od`/`os`/`ob`/`ot` create a note, open today's note, quick-switch, show backlinks and list tags, and the Foam template setting is dropped from the VS Code settings with the switch.
- `.config/nvim/lua/plugins/config.lua`: `code_runner.nvim` runs code in a floating terminal with a rounded border — `<leader>rr` runs code, `<leader>rf` a file, `<leader>rp` the project and `<leader>rc` closes the runner. The Markdown recipe builds `output/<name>.pdf` with `pandoc --defaults=md2pdf`, and the Python recipe runs the file through `uv run`.
- `.agents/skills/documentation`: a new skill sizes a repository's documentation to its complexity — four tiers from a single README to a versioned docs site — and records the resulting set as a contract in `AGENTS.md` (or the README when the project has no agent instructions). It routes each page type to an outline in `references/doc-types.md`, ships `assets/docs-index.md` and `assets/adr.md` as scaffolds, defines when a page is added, split, folded or deleted as the tier changes, keeps accepted ADR bodies immutable with only their status and supersession links changing, and edits `AGENTS.md` or `CLAUDE.md` only after showing the exact diff and getting confirmation. In a delegated commit pass it returns an edit plan instead of writing. `docs/architecture.md` documents the skill under Agent Skills, `AGENTS.md` records this repository's Tier 2 contract with `docs/README.md` as the map, the changelog now lives at the repository root, and the installation and key-mapping content now lives in `docs/installation.md` and `docs/keymaps.md`.
- `.config/vscode/settings.json`: `vscode-neovim.compositeKeys` maps `jj` to `vscode-neovim.escape`, so insert mode leaves with `jj` inside VS Code as it does in Neovim; the existing `extensions.experimental.affinity` block moves under the Neovim settings comment.
- `.config/nvim/init.lua`: the Neovim configuration now builds on [vellum.nvim](https://github.com/vellum-nvim/vellum.nvim). `init.lua` resolves Vellum from `VELLUM_SOURCE` when it names a directory and otherwise from a `~/Projects/vellum.nvim` checkout; when neither exists it installs Vellum through `vim.pack.add()` from its GitHub repository, following the `0.3` release range like the vellum-starter bootstrap, so a fresh machine needs no clone. A checkout is prepended to the runtime path and is a separate Git repository updated with `git pull`, while a `vim.pack` install is updated by `:VellumUpdate`; setting `VELLUM_SOURCE` to a path that is not a directory stops startup with an error.
- `.config/vscode/settings.json`: the integrated terminal enables inline image rendering and GPU acceleration, and on Windows uses the ConPTY DLL that ships with VS Code (`terminal.integrated.enableImages`, `terminal.integrated.gpuAcceleration` and `terminal.integrated.windowsUseConptyDll`).
- `.agents/skills/skill-auditor`: a new read-only skill audits a `SKILL.md` or a packaged skill before it is adopted — the package inventory, the frontmatter and trigger scope, rule consistency across the body and its tables, bundled scripts and external resources for credentials, destructive operations and unpinned downloads, cross-skill ownership and fallback, and regression scenarios — and reports `path:line` findings on a P1–P3 scale. It never edits the audited source or runs bundled code to discover its behavior. It sets `disable-model-invocation: true` in its frontmatter so the model does not invoke it on its own.
- `.agents/skills/skill-creator`: a new packaged skill guides the creation and revision of an agent skill — the `SKILL.md` anatomy, the context budget and progressive disclosure, the choice between scripts, references and assets, and the initialize-edit-validate-package loop. `scripts/init_skill.py` scaffolds a skill directory, `scripts/quick_validate.py` checks the frontmatter, and `scripts/package_skill.py` validates a skill and writes the `.skill` archive; the Apache-2.0 license text ships with it. It sets `disable-model-invocation: true` in its frontmatter so the model does not invoke it on its own.
- `.config/pandoc/defaults/convert.lua` and `.agents/skills/eisvogel`: Obsidian links render in PDF output — a trailing `^tag` in a paragraph, list item or quote is removed and becomes the `block-tag` anchor, `[[#^tag|label]]` links to that anchor, `[[#Heading|label]]` becomes an internal link when a matching heading exists and otherwise renders as its label, and other `[[note|label]]` links render as plain text; the new `eisvogel` skill documents the `md2pdf` front matter, table column widths, A4 image widths, resource-root resolution and Obsidian link and block-ID conventions.

### Changed

- `.config/nvim/lua/core/basic.lua` and `.config/nvim/lua/core/utils.lua`: Neovide is detected through the shared `utils.is_neovide` flag, and its startup working directory is switched to `~/Projects`, so the GUI opens in the projects folder instead of the launcher's directory. The configured GUI options themselves are unchanged.
- `.config/nvim/lua/core/keymap.lua`: terminal mode gains `<M-s>` as a second way to leave it (`<C-\><C-n>`, mapped as `<Esc>`, still works), while the terminal toggle moves from `<M-s>` to `<M-S>`, so leaving the terminal and hiding it no longer share a key.
- `.agents/skills/commit`: the release pass may now reconcile conflicting entries inside the `Unreleased` block it promotes — rewriting or removing only the entries the release supersedes — because the strict append-only rule let a promoted version describe two contradictory states. Commit mode stays append-only, and released sections and unrelated entries are never touched.
- `.config/pandoc/defaults/convert.lua`: image embeds resolve against a resource root derived per document rather than the `PANDOC_RESOURCES_DIR` environment variable, which is removed: a front-matter `resource_root` option wins — an absolute path as-is, a relative one joined to the nearest ancestor with `.git` (or to the document's own directory when there is none) — otherwise the root is `assets/` under that project root, and leading slashes plus one optional leading `assets/` segment are stripped from the embed path so `![[assets/fig.jpg]]` and `![[fig.jpg]]` resolve alike.
- `.agents/skills/commit`: the per-commit documentation pass now loads the `documentation` skill for an edit plan, resolves the project's documentation set from its contract — `AGENTS.md` when present, otherwise the README's Documentation section — and skips the artifacts the project does not keep rather than creating a default path. It stages individual files instead of directories and stages only the planned hunks when a file carries unrelated edits; it updates the companion contract, index and inbound links with any new page; keeps released changelog sections append-only while allowing the same `Unreleased` entry to be extended; files deprecations under `Deprecated`; protects accepted ADR bodies and requires confirmation before editing `AGENTS.md` or `CLAUDE.md`; and reads full diffs rather than `--stat` in release mode. A project without a changelog skips the promotion and continues to the version bump and tag.
- `.config/nvim`: the configuration is now a thin consumer of vellum.nvim. `init.lua` resolves the Vellum checkout and calls `require("vellum").setup()` with `preset = "balanced"`, `startup_dir = "~/Projects"`, the personal extras from `lua/config/extra.lua`, the personal `keymaps`, `groups`, plugin sections and overrides, the `lsp` override and the hooks; Vellum owns the editor core, keymaps, terminal, `:Vellum*` commands, plugin loading, LSP wiring, colorschemes and profile/update/clean, while the personal pieces stay in `lua/config/` (`extra`, `keymaps`, `hooks`, `neovide`, `ime`, `health`) and `lua/plugins/` (`obsidian`, `luasnip`, `code_runner`, plus the `blink-cmp` override).
- `.config/nvim`: language support now comes from Vellum's built-in extras instead of the local `lua/lsp/` modules — `lang.lua` enables lua-language-server with StyLua, `lang.python` pyright with ruff and ruff_format, and `lang.tex` texlab with tex-fmt, whose `bibtex` parser is appended to the balanced list; the personal `lsp` override only adds the pandoc filter globals to lua-language-server.
- `.config/nvim`: personal health moved from `:checkhealth core` to `:checkhealth config`, the module `lua/config/health.lua`, which reports the optional IME tooling (`im-select.exe` on Windows and WSL, `macism` on macOS); `:checkhealth vellum` reports Vellum's metadata, plugin state, LSP servers and prerequisites.
- `.config/nvim`: VS Code now runs through Vellum's dedicated profile. `init.lua` branches once on `vim.g.vscode`: the VS Code branch calls `require("vellum.vscode").setup()` with the personal LuaSnip section, while the Neovim branch keeps the full `require("vellum").setup()` call with the balanced preset, language extras, LSP override, personal sections, keymaps and hooks. The profile owns the `vscode` preset, the VS Code key bindings, clipboard and notifications, and loads no LSP, extras, treesitter parsers, standalone UI, shell environment, clipboard option or theme; the personal Obsidian and code-runner sections and the `<leader>sd` terminal stay Neovim-only. `lua/plugins/init.lua` registers Obsidian only while its vault exists instead of relying on a section-level `enabled` function.
- `.config/nvim/lua/plugins/luasnip.lua`: VS Code-format snippets load as soon as LuaSnip is configured in both routes; the `VellumAfter blink-cmp` wait is gone because the VS Code profile does not load Blink.
- `.config/nvim`: `:VellumUpdate` no longer pulls this dotfiles repository; it updates Vellum (when installed by `vim.pack`), the managed plugins and, on request, Mason packages and treesitter parsers, while the local Vellum checkout is updated with `git pull`.
- `docs/architecture.md` and `README.md`: the VS Code profile is documented with its observability-only command set. `:VellumUpdate`, `:VellumProfile`, `:VellumCheck`, `:VellumClean`, `:VellumBuild`, `:VellumTerm`, `:VellumTokei`, `:VellumView`, `:VellumYank`, `:VellumRepeat` and `:LspInfo` are not registered in that profile; the Neovim profile still registers all of them.
- `.config/nvim/lua/plugins/obsidian.lua`: the notes section turns off obsidian.nvim's own UI (`ui = { enable = false }`), because Vellum ships render-markdown and the two renderers would otherwise compete for the same Markdown buffer.
- `scripts/setup.ps1`: the VS Code `settings.json` and `keybindings.json` are linked as symbolic links only. A hard link shares the inode with the tracked file, so a `git` checkout or an editor that replaces the file leaves the copy in `%APPDATA%\Code\User` stale; the symbolic link resolves to the repository file instead, at the cost of Developer Mode. The PowerShell 7 profile keeps the hard-link-first chain.
- `.config/nvim` and `scripts/setup.ps1`/`scripts/setup.sh`: the configuration now requires **Neovim 0.13 or newer** instead of 0.12, and both setup scripts warn below that version.

### Removed

- `.config/nvim/lua/plugins/config.lua`: `better-escape.nvim` no longer maps `jj` to `<C-\><C-n>` in terminal mode and no longer loads on `TermEnter`, so the plugin is insert-mode only again. Terminal mode is back to its original keys: `<C-\><C-n>` leaves terminal mode, `<Esc>` maps to it, and `<M-s>` toggles the terminal under the cursor.
- `.config/nvim/lua/core/`, `.config/nvim/lua/lsp/` and `.config/nvim/lua/plugins/{colorscheme,config,pack,profile,utils}.lua`: the local editor core, LSP wiring, central plugin table, `vim.pack` loader, colorscheme helpers and profile/update modules are removed because vellum.nvim provides them; the personal code they carried moved to `lua/config/` and the remaining `lua/plugins/` sections, and `lua/snippets/` is unchanged.
- `.config/nvim`: `markdown-preview.nvim` is gone with the local plugin table; Vellum renders Markdown in the buffer with `render-markdown.nvim` instead of a browser preview, so the `<A-b>` browser preview is no longer part of the configuration (Vellum keeps `<A-b>` for opening HTML files, and typst-preview adds its own `<A-b>` in typst buffers).
- `docs/keymaps.md`: the `<leader>uu` undotree row is gone with Vellum's mapping. Vellum never bundled the `undotree` plugin, so the mapping never worked in the default configuration; add an `nvim.undotree` section and a personal mapping if you want the feature.

### Fixed

- `.config/nvim/lua/core/terminal.lua`: floating terminals sat one row low, because `height` counts content rows while the rounded border adds two more rows; the row offset now accounts for the border, so the float is centered in the editor.
- `.config/nvim/lua/core/basic.lua`: three Neovide settings had no effect because their option names were misspelled (`neovide_cursur_animation_length`, `neovide_cursur_vfx_mode`, `neovide_remenber_window_size`); the spellings are corrected, so the cursor animation and its railgun effect apply again and the window size is remembered, and the scale factor is lowered from 0.85 to 0.80.
- `.config/nvim`: `:VellumUpdate`, `:VellumClean` and the post-update Mason/parser synchronization now resolve the correct `vim.pack` names. The upstream loader fix makes updates and cleanups work for sections whose name differs from the repository name (for example `mason`), and restores the sync that follows a `vim.pack` report.

## [0.5.1] - 2026-10-31

### Added

- `.config/nvim/lua/core/terminal.lua`: `opts.cmd` may now be a list of command strings forming a fallback chain — when a command exits non-zero within a fallback window (10 s by default, overridable per terminal with `opts.fallback_window_ms`) and chain entries remain, the terminal restarts the next command in place (same window, fresh buffer) with a notification; string commands and shell-default terminals behave as before. `.config/nvim/lua/core/keymap.lua` uses it for `<leader>sd`: a failed `dsh-tui --resume` start now falls back to plain `dsh-tui`.

### Fixed

- `.config/nvim/lua/plugins/config.lua`: better-escape.nvim only loaded on `InsertEnter`, so the terminal-mode `jj` mapping declared for it never fired in a terminal opened before any insert-mode entry; the section now also loads the plugin on `TermEnter`, making `jj` send `<C-\><C-n>` there.

## [0.5.0] - 2026-10-25

### Added

- `.config/vscode/`: the VS Code user settings (`settings.json` and `keybindings.json`) are tracked in the repository; the setup scripts link them into the platform's user directory — `%APPDATA%\Code\User` on Windows (hard link, with a symbolic-link fallback), `~/Library/Application Support/Code/User` on macOS and `${XDG_CONFIG_HOME:-~/.config}/Code/User` on Linux. The settings stay platform-neutral: the PDF preview is the built-in tab viewer everywhere, and the markdown recipe resolves pandoc's pieces through pandoc's own data directory.
- `.config/pandoc/`: pandoc's user data directory is tracked in the repository and linked over the platform's location (`%APPDATA%\pandoc` as a junction on Windows, `${XDG_DATA_HOME:-~/.local/share}/pandoc` on macOS/Linux). It carries the eisvogel templates and the `md2pdf` defaults file with its `convert.lua` filter, so the code-runner markdown recipe is just `pandoc <file> --defaults=md2pdf` with no workspace-relative or machine-specific paths; the filter resolves images against the `PANDOC_RESOURCES_DIR` environment variable.
- `.config/nvim/lua/core/basic.lua`: on macOS, Neovide treats the left Option key as Meta (`neovide_input_macos_option_key_is_meta = "only_left"`), so the `<M-...>` mappings — telescope's split/delete keys and the terminal toggle — work there; the right Option key still types special characters.
- `.config/nvim/lua/plugins/config.lua`: better-escape.nvim now also leaves terminal mode on `jj` (`<C-\><C-n>`), in addition to insert mode.
- `.config/nvim/lua/snippets/`: the snippet collection is rewritten as native LuaSnip modules (converted from the hsnips setup): `utils.lua` holds the shared helpers — math-mode detection (treesitter-based for tex, a delimiter scan for markdown), the greek/prefix/arrow tables and the matrix and delimiter toggles — `math.lua` the math autosnippets both filetypes share, and `tex.lua`/`markdown.lua` the filetype-specific ones. LuaSnip is added to the plugin table with the jsregexp regex engine (`make install_jsregexp`) and `enable_autosnippets`, loads these modules through the `from_lua` loader and the VS Code-format snippets (friendly-snippets plus `snippets/`) through `from_vscode`; blink.cmp switches to the `luasnip` snippet preset, so the snippet provider's `search_paths` option is gone.
- `.config/nvim/lua/lsp/lsp.lua`: texlab is enabled for LaTeX, with `tex-fmt` as its formatter — the mason installer maps names through a new alias table (`tex_fmt` → the `tex-fmt` package), because none-ls and mason spell the formatter differently. The treesitter section registers the `latex` parser for the `tex` and `plaintex` filetypes and adds `bibtex` to `ensure_installed`.

### Changed

- `.agents/skills/commit`: the whole workflow now runs in one subagent — the main agent only parses the user's intent and requested commit count, spawns the subagent and relays its report, and never inspects diffs, edits, stages or commits itself. The subagent reads the working tree (staged, unstaged and untracked changes), plans atomic commits on its own when neither intent nor count was stated — a stated intent or count is authoritative, and only an irreconcilable conflict with the actual changes escalates back — and loops per commit: it writes the changelog and architecture entries that commit requires, stages the files by name (`git add .`, `-A` and `-u` are forbidden) and commits without a confirmation gate. The changelog is now strictly append-only — an existing entry that looks unsupported by the diff is flagged in the report instead of being removed or asked about — and the subagent ends with a report of the commits created, what was left in the working tree and anything flagged. `AGENTS.md` describes the per-commit doc pass accordingly.
- `.config/zsh/.zshrc` and `.config/powershell/Microsoft.PowerShell_profile.ps1`: the `vim` shortcut now starts `nvim --noplugin`, a plugin-free Neovim for quick edits; on PowerShell it becomes a function, because `Set-Alias` cannot carry arguments.
- `.config/nvim/lua/core/miscellaneous.lua`: native Windows now uses `clipboard=unnamedplus` like the other platforms; only WSL keeps the `clip.exe` `TextYankPost` autocmd.
- `.config/nvim/lua/plugins/config.lua`: the dashboard layout centers vertically (`vertical_center = true`), and its four center entries carry Nerd Font icons instead of blank placeholders.

## [0.4.1] - 2026-10-19

### Added

- `.config/nvim/lua/plugins/config.lua`: `better-escape.nvim` leaves insert mode on `jj` without the `timeoutlen` wait a plain insert-mode mapping would cause. Its default mappings are disabled, so only insert-mode `jj` escapes; the section sets `main = "better_escape"` because the loader cannot infer that module name from the repository.

### Changed

- `.config/nvim/lua/plugins/config.lua`: nvim-tree hides its line numbers and groups empty directories.

### Fixed

- `.config/nvim/lua/core/basic.lua`: `scrolloff`/`sidescrolloff` were derived once from the startup window height, so the cursor drifted off-center after the window was resized (Neovide zoom and fullscreen both change the row count). They are now re-derived from `lines` on `VimResized`, keeping the cursor centered at every window size.
- `.config/nvim/lua/core/ft.lua`: the Python `FileType` handler ran `:compiler python`, which Neovim 0.12 no longer ships (`E666`); an error in an autocommand stops the remaining `FileType` handlers, so Python had neither treesitter highlighting nor pyright. The call and the `<F9>` `:make` mapping that never ran are removed.
- `.config/nvim/lua/core/terminal.lua`: terminal windows now set `sidescrolloff = 0` (window-local, on `TermOpen`/`BufWinEnter`), so moving the cursor right in normal mode no longer scrolls the whole view early.

## [0.4.0] - 2026-10-19

### Added

- `.config/nvim/lua/core/vscode.lua`: the configuration now detects vscode-neovim (`vim.g.vscode`) and trims itself down there, so one config serves both the standalone editor and VS Code: the LSP/completion stack (mason, mason-lspconfig, mason-tool-installer, none-ls, blink, lspsaga, nvim-lspconfig) and every rendering plugin VS Code already provides (lualine, indent-blankline, nvim-tree, gitsigns, telescope) stay disabled because the loader only loads sections marked `vscode = true`, the editor-only options are skipped, the login-shell import is not run, the clipboard goes through the VS Code API, and the `<leader>l*` and `<leader>uf` keys call the equivalent VS Code commands.
- `.config/nvim/lua/plugins/config.lua` and `.config/nvim/lua/plugins/pack.lua`: plugins, their options and their keymaps now live in one central table keyed by a logical name, and the loader turns it into `vim.pack` specs, replacing lazy.nvim. Section fields cover `enabled`, `version`, `main`, `opts`, `config`, `dependencies`, `init`, `build`, `priority` and the lazy triggers `lazy`/`event`/`ft`/`cmd`/`keys`; the `VeryLazy` custom event loads a plugin after `VimEnter`. Triggers are registered before `vim.pack.add()` runs, and lazy keymaps load and set up the plugin on first press before running the binding's action. The `blink` section registers blink.cmp's LSP capabilities through `vim.lsp.config("*")` when it is set up.
- `.config/nvim/lua/core/{utils,ft}.lua` and `.config/nvim/lua/lsp/`: platform checks plus mapping and float helpers, the `FileType`-scoped options, and the LSP wiring split into one module per concern (server settings, enablement and diagnostics, completion, formatting, and the lspsaga/trouble sections) that used to live inside the plugin table.
- `.config/nvim/lua/core/terminal.lua`: the terminal now runs on Neovim's built-in one. `Vellum.terminal` opens a float, a vertical split or a horizontal split, keeps a size per direction and the last mode across toggles, and exposes `toggle`/`toggle_current`/`dispose` plus `:VellumTerm` (`:VellumTerm 3 direction=vertical size=50`). `<leader>st`/`sv`/`sh` use `v:count1` as the terminal id, `<M-s>` toggles the terminal under the cursor, and `<leader>sd` keeps the `dsh-tui --resume` session with its `<Esc>` passthrough and exit-code handling.
- `.config/nvim/lua/plugins/profile.lua`: `:VellumProfile` lists every plugin with its state (`loaded`, `not loaded`, `disabled`) and `:VellumUpdate` wraps `vim.pack.update()`.
- `.config/nvim/lua/core/basic.lua`: Markdown and plain-text buffers now soft-wrap at word boundaries (`wrap` + `linebreak` set buffer-locally via a `FileType` autocommand); other file types keep the global `nowrap`.
- `.agents/skills/code-style`: new skill holding the per-language code style rules. `SKILL.md` is a router that states no rule of its own and dispatches to one self-contained file per language under `references/` (Python, Lua, PowerShell, Bash), so work in one language never loads another language's rules, and `assets/language-template.md` is the skeleton for adding more. Its Python file routes every environment and dependency operation through `uv` (`uv run`, `uvx`) rather than a bare `pip` or a hand-activated virtual environment, leaves dependency changes (`uv add`/`uv remove`, `uv lock`, `uv sync`, `uv python install`) to the user or to an approved escalation so every such run keeps using the shared global uv cache, and allows `UV_CACHE_DIR=./temp/uv-cache` only as a temporary, single-command escape hatch for a dependency-free `uv run` that a sandbox would otherwise fail; a command that downloads must be announced first.

### Changed

- `.config/nvim`: the configuration now requires **Neovim 0.12 or newer** (`vim.pack`, treesitter bundled with Neovim) instead of 0.11; the setup scripts check for the new version and no longer install the nvim-treesitter build dependencies (`tree-sitter` CLI, a C compiler).
- `.config/nvim/nvim-pack-lock.json` replaces `lazy-lock.json` as the plugin lockfile, and unlike it is tracked in Git so every machine installs the same revisions; `:VellumUpdate` (or `vim.pack.update()`) moves it forward.
- `.config/nvim/lua/core/keymap.lua`: the `<C-z>` undo mapping is registered for normal, insert and visual mode only, so in a terminal it reaches the running job again instead of being swallowed by a no-op mapping.
- `.agents/skills/commit`: release mode (`/commit v{version}`) now tags the release commit `v{version}` itself (lightweight, matching the existing tags) instead of leaving tagging to a manual follow-up, so the changelog compare links work as soon as the release lands; the skill also spells out that pushing such a tag needs an explicit refspec, since `--follow-tags` only carries annotated ones.
- `AGENTS.md` and `.agents/skills/commit`: documentation is now written while a commit is prepared rather than after a change — `docs/CHANGELOG.md` and `docs/ARCHITECTURE.md` are updated from the staged diff in that pass, and the later staging steps name only the files the skill wrote instead of running `git add .`, so unrelated working-tree changes stay out of the commit.
- `.agents/skills/commit`: a commit with nothing staged now stops instead of inventing work, reworking something that is still only an `Unreleased` addition extends that entry rather than filing a `Changed` one, and release mode bumps the project's own version file (refreshing `uv.lock` under uv) and picks the tag style the repository's history shows.

### Removed

- `.config/nvim`: lazy.nvim and its one-spec-per-file layout in `lua/plugins/` are gone in favour of `vim.pack` and the central plugin table, and nvim-treesitter was dropped because Neovim 0.12 bundles treesitter highlighting and parsers; the parsers already installed under `stdpath("data")/site` keep working. Since no parser is compiled during setup any more, the `tree-sitter` CLI and C compiler requirements are gone as well.
- `.config/nvim`: `bufferline.nvim` was replaced by `telescope.nvim`, whose `buffers` picker covers selecting, previewing and deleting buffers and is actively maintained, where bufferline has had no release since January 2025. `<leader>bi` opens that picker (deletion is `<M-d>` inside it), `<leader>bh`/ `<leader>bl` cycle buffers, `<leader>bd` deletes the current buffer and `<leader>bo` closes the others; `<leader>tf` and `<leader>t<C-f>` open `find_files` and `live_grep`.
- `.config/nvim/lua/plugins/config.lua`: `toggleterm.nvim` is gone — the built-in terminal in `core/terminal.lua` covers the float and split toggles, the terminal-scoped keys and the `dsh-tui` session, so the plugin and its `nvim-pack-lock.json` entry were dropped.

### Fixed

- `.config/nvim/lua/core/basic.lua`: the Windows shell option was spelled `shellpip`, which Neovim does not have — assigning it raised `Unknown option 'shellpip'` and aborted the rest of `core/init.lua`, so the later core modules never loaded and no key mappings were registered. It is now set as `shellpipe`, which also lets the lines below it run again on Windows (`shellquote`, `shellxquote`).

## [0.3.0] - 2026-10-11

### Changed

- `.config/nvim/lua/core/basic.lua`: `pwsh` is set as `shell` on Windows only (previously on every OS where it was executable), with expanded Windows shell integration flags (UTF-8 output, `-NoProfile`, `shellredir` and `shellpipe`).
- `.config/nvim/lua/core/shell.lua`: the `PATH` cache is now validated before use — a cached `PATH` is applied only while the cache file is newer than the shell startup files (`~/.zshenv`, `~/.zprofile`, `~/.zshrc`) and nvm's default-version alias, so a stale cache (edited `.zshrc`, a switched nvm default) is refetched instead of silently imported.

### Removed

- `.config/nvim/lua/core/shell.lua`: `shell.cmd()`, its `requires` probing and the write-only `status` field. `sync_env()` already makes programs resolvable before any plugin runs, so toggleterm now launches `dsh-tui` with a plain command string and nothing consumed the status.

### Added

- `<leader>uw` toggles line wrap for the current window.
- `NOTE`, `TODO`, `FIXME` and other tags inside comments are highlighted via the built-in nvim-treesitter mechanism: the `comment` parser is added to the installed parser list and injected into the comments of every language whose upstream queries ship that rule, so tags map onto the `@comment.todo`, `@comment.note`, `@comment.warning` and `@comment.error` capture groups the colorscheme already styles — no extra plugin and no custom highlight query.

### Fixed

- `.config/nvim/lua/plugins/lspsaga.lua`: the `<leader>ld` mapping called `:Lspsaga definition`, a command the plugin no longer provides, so the key errored out; it now calls `:Lspsaga goto_definition`.

## [0.2.0] - 2026-10-09

### Added

- `scripts/setup.sh` (macOS-first) and `scripts/setup.ps1` environment checks: they warn when Neovim is missing or older than 0.11 and verify the external dependencies of the main-branch nvim-treesitter (tree-sitter CLI and a C compiler). Missing dependencies are installed automatically with Homebrew on macOS and with Scoop on Windows; other cases print install hints.
- `-f`/`--force` (`-Force` on Windows) option for both setup scripts: a foreign link at the target is removed, a real file or directory is backed up to `<target>.bak.<timestamp>` before linking.
- `scripts/setup.sh` strict mode (`set -eu`), platform detection, `--help`, and colored output on interactive terminals.
- `desc` descriptions on all custom key mappings (core, bufferline, lspsaga, nvim-tree, hop, toggleterm) so they show up in keymap listings; also fixed the descriptions in `.config/nvim/lua/core/keymap.lua` being passed as an ignored fifth argument to `vim.keymap.set` instead of inside the options table.
- Window title (`vim.opt.titlestring`) showing the current working directory, and the lualine statusline now displays the working-directory basename next to the git branch.
- nvim-autopairs angle-bracket (`<`/`>`) rule for html, xml, lua, c, cpp, typescript, and rust that only expands after a word character or a closing delimiter.
- `.config/nvim/lua/plugins/none-ls.lua`: StyLua as the Lua formatter (`null-ls.builtins.formatting.stylua`), so Lua is formatted by a dedicated formatter like Python already is with ruff. The style comes from the existing `.editorconfig` (4 spaces, LF) — StyLua reads it when no `stylua.toml` exists, so none is added. `.config/nvim/lua/plugins/mason-tool-installer.lua` ensures the `stylua` binary is installed (`:MasonToolsUpdate`; the automatic check on start is throttled by `debounce_hours`).
- `.config/nvim/lua/core/shell.lua`: `sync_env()` imports the login-shell environment when the editor is started outside a terminal, where `.zshrc` never ran — that is why Neovide from Finder/Dock could not find nvm's `node`/`npm`, Homebrew tools or `NVM_DIR`, and why Mason failed with `Could not find executable "npm" in PATH`. `PATH` is merged, other variables are filled in only when unset, and the resolved `PATH` is cached in `stdpath("cache")/shell-path` so later starts apply it without paying for another shell startup; the fetch blocks startup only when the `PATH` looks like the launchd default and runs in the background otherwise, and failures and Windows leave the environment untouched. `.config/nvim/lua/core/init.lua` calls it before the other core modules load.
- `.config/nvim/lua/plugins/gitsigns.lua`: gitsigns.nvim for git hunk signs, with hunk navigation on `]h`/`[h` and `<leader>uh` mappings for preview, stage, reset, blame and diff.
- `README.md`: the user-facing entry point — requirements, installation with both setup scripts (flags, what they link, how to undo it), repository layout, the key mappings and links into `docs/`.
- `.config/powershell/`: the Windows PowerShell 7 configuration, linked into the per-user `Documents\PowerShell` directory by `scripts/setup.ps1`. `Microsoft.PowerShell_profile.ps1` switches the console to UTF-8, hooks `scoop-search`, loads posh-git, oh-my-posh (`stelbent.minimal`) and Terminal-Icons, configures PSReadLine (Emacs mode, list-view predictions from history and plugins) and PSFzf (`Ctrl+f`, `Ctrl+r`), adds `vim`, `g`, `grep` and `which` shortcuts, and puts the `x64` bin directory of the newest installed Windows SDK on `PATH`; `powershell.config.json` sets `Microsoft.PowerShell:ExecutionPolicy` to `RemoteSigned` for the current user, which only takes effect from that directory (or from `$PSHOME` for all users).
- `.agents/skills/`: the skill definitions for the agent CLIs are tracked in the repository — one directory per skill (`.agents/skills/<name>/SKILL.md`) — and linked into both locations those tools read: `~/.agents/skills` and `~/.claude/skills`, or `%USERPROFILE%\.agents\skills` and `%USERPROFILE%\.claude\skills` on Windows, so one copy serves every CLI.
- `.config/zsh/`: the macOS zsh startup files — `.zprofile` evaluates Homebrew's `brew shellenv`, `.zshrc` loads oh-my-zsh, nvm (with its completion file), rustup, the `EDITOR`/`BUNDLER_EDITOR` variables, the `vim`/`buu` aliases and the `y` yazi wrapper. `scripts/setup.sh` links both into `${ZDOTDIR:-$HOME}` on macOS; an existing real file there is reported and left alone unless `--force` backs it up first (the `link_config` helper now accepts files, not only directories). `.zshrc` resolves the Homebrew prefix as `_brew_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"` — lower case, like a shell-local helper rather than an environment variable — and unsets it after the rustup line, so it does not linger in the session, while nvm and rustup still load in a shell that never read `.zprofile` (a non-login interactive shell), where every `[ -s … ]` guard would otherwise fail silently.

### Changed

- The Neovim configuration moved from `nvim/` to `.config/nvim/`, mirroring the layout of the XDG config home; both setup scripts and the documentation now resolve the configuration from `.config/nvim`.
- Both setup scripts now skip only when the target link already points at this repository; a link pointing elsewhere is reported (and replaced with `-f`/`-Force`) instead of being silently skipped.
- nvim-tree follows the working directory (`sync_root_with_cwd`, `respect_buf_cwd`) and reveals the focused file, updating the tree root accordingly.
- nvim-tree no longer hides git-ignored entries (`filters.git_ignored = false`) and dims them through `renderer.highlight_git = "name"`, which renders the `!!` status with `NvimTreeGitFileIgnoredHL` (linked to `Comment`).
- `filters.dotfiles` stays at its default `false`, which means names starting with `.` are *not* filtered and stay visible. `.DS_Store` and `Desktop.ini` are therefore excluded explicitly, by name at any depth, through `filters.custom = { "^\.DS_Store$", "^Desktop\.ini$" }`; the `I` and `H` toggles do not affect them, only the custom-filter toggle `U` does.
- `AGENTS.md`: the code style now forbids comments unless the user asks for one; the explanatory comments that came with the StyLua support were removed to match.
- `.config/nvim/lua/core/basic.lua`: the Neovide scale factor is 0.9 instead of 0.85.
- `scripts/setup.ps1` links a table of source/target pairs through one `New-ConfigLink` helper instead of handling the single Neovim junction inline: a missing target directory is created, the link types are tried in order (a junction for the Neovim config and the skills, a hard link with a symbolic-link fallback for the PowerShell files), an existing target is still skipped, replaced with `-Force`, or backed up to `<target>.bak.<timestamp>` first, and the script exits non-zero when any link was not created; `docs/ARCHITECTURE.md` and `README.md` describe the new layout.
- `scripts/setup.sh` links every pair through one `link_config` helper instead of handling the single Neovim symlink inline, matching `scripts/setup.ps1`: it creates a missing target directory, skips a correct link, replaces a foreign link or backs up a real file or directory with `--force`, and works through the remaining pairs before exiting non-zero.

### Fixed

- `scripts/setup.sh` installed the wrong Homebrew package for the nvim-treesitter dependency: the `tree-sitter` formula ships only the `libtree-sitter` library, so the CLI was still missing afterwards. It now installs the `tree-sitter-cli` formula.
- `.config/nvim/lua/core/shell.lua`: `shell.cmd(program, { args, requires })` builds the command string for a terminal program. When the editor's own `PATH` cannot resolve it (`requires` names anything else it needs, such as `node` for a `#!/usr/bin/env node` shim), it defers to the user's login shell in interactive mode (`$SHELL -lic 'exec …'`), which loads `~/.zshrc`/`~/.profile` itself; Windows always gets the plain command, since the registry `PATH` is visible to GUI processes.
- `.config/nvim/lua/plugins/toggleterm.lua`: `<leader>td` uses that helper for `dsh-tui --resume`. toggleterm runs commands through a non-interactive shell (`&shell -c`), which never reads `~/.zshrc` — the file where nvm and friends put themselves on `PATH` — so the mapping failed with `command not found` whenever the editor had not inherited them. The terminal also sets `close_on_exit = false` — the option the spec misspelled as `close_on_edit`, which toggleterm does not have — so a failing `dsh-tui` leaves its window and error text on screen instead of vanishing instantly (a clean exit still closes the window).
- `.config/powershell/Microsoft.PowerShell_profile.ps1`: the Windows SDK `x64` bin directory was picked by sorting the version folders as strings, where `10.0.9999.0` outranks `10.0.10240.0`; the folders are now sorted as `[version]` values, so the newest installed SDK wins.

## [0.1.0] - 2026-10-03

### Added

- `nvim/lua/plugins/mason.lua`: `lua_ls` (lua-language-server) configuration that registers `vim` as a recognized global for diagnostics; `nvim/lua/plugins/mason-tool-installer.lua` now also ensures `lua-language-server` is installed (using the Mason package name because the lspconfig-name mapping is unavailable while mason-lspconfig lazy-loads).
- `docs/ARCHITECTURE.md` describing the repository layout, Neovim startup flow, plugin set, and setup scripts.
- `docs/CHANGELOG.md` as the running history of the project.
- `AGENTS.md` rewrite: project overview, conventions, and a reference to `docs/ARCHITECTURE.md`.
- `scripts/setup.sh`: POSIX sh setup for macOS and Linux that symlinks `${XDG_CONFIG_HOME:-~/.config}/nvim` to the repo's `nvim/` directory.
- `.gitattributes` enforcing LF checkout so the POSIX setup script works when the repository is cloned on Windows.
- `nvim/lua/plugins/grug-far.lua`: grug-far.nvim for project-wide search and replace, lazy-loaded on its `GrugFar` command.
- `nvim/lua/plugins/indent-blankline.lua`: indent-blankline.nvim (`ibl`) for indentation guides.
- Neovide GUI settings in `nvim/lua/core/basic.lua`: JetBrainsMono Nerd Font, 0.85 scale factor, 0.95 opacity, and 144 Hz refresh rate.
- Neovim configuration under `nvim/` with an auto-loading `lua/core/` directory (`basic.lua`, `keymap.lua`, `lazy.lua`) and per-plugin specs under `lua/plugins/` managed by lazy.nvim.
- Plugin set: blink.cmp, bufferline, hop, lspsaga, lualine, mason + mason-lspconfig + mason-tool-installer (pyright, ruff), none-ls, nvim-autopairs, nvim-surround, nvim-tree, toggleterm, tokyonight, and nvim-treesitter.
- Windows setup scripts (`scripts/setup.ps1`, `scripts/setup.bat`) linking the repo's `nvim/` folder to `%LOCALAPPDATA%\nvim`; Unix `scripts/setup` placeholder.
- Repository hygiene: `.editorconfig` (LF, UTF-8, 4-space indent), `.gitignore` (excludes `lazy-lock.json` and `temp/`), and initial `AGENTS.md`.

### Changed

- `nvim/lua/plugins/mason.lua`: per-server LSP settings (pyright, lua_ls) were extracted from the plugin spec's `init` into `nvim/lsp/<server>.lua` files, which Neovim 0.11+ auto-discovers from the runtimepath; all language-server configs now live in one directory.
- `scripts/setup.ps1` and `scripts/setup.sh` now skip when the target is already a link, and warn and exit when a real config occupies the target, leaving the backup to the user.
- `nvim/lua/core/keymap.lua`: `maplocalleader` changed from `\` to `,`.

### Removed

- `scripts/setup.bat`; the PowerShell script is the single Windows setup entry point.

### Fixed

- `nvim/lua/plugins/mason-tool-installer.lua`: pyright and ruff were never installed because the spec lazy-loaded the plugin on `VeryLazy`. mason-tool-installer triggers its initial install from a one-shot `VimEnter` autocmd registered when it is sourced, and `VeryLazy` fires after `VimEnter`, so the autocmd never fired and `ensure_installed` was silently ignored. The plugin now loads eagerly (`lazy = false`).
- `nvim/lua/plugins/toggleterm.lua`: the vertical-terminal mapping crashed on a `vim.o.coloums` typo and recreated the terminal object on every keypress (so it opened but never toggled closed); the terminal is now created lazily once and reused, the split width is floored to an integer, and the key is spelled `<C-A-Bslash>`.
- Shell configuration: replaced the broken `vim.opt.shell = shell` (undefined variable, left the shell at `cmd.exe`) with a cross-platform block that prefers `pwsh` whenever the executable is available; on Windows it also sets `shellcmdflag`, `shellquote` and `shellxquote` (Neovim does not adjust them automatically), so toggleterm and external commands run under PowerShell 7 there.

[Unreleased]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.5.1...HEAD
[0.5.1]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.5.0...v0.5.1
[0.5.0]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.4.1...v0.5.0
[0.4.1]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/ChenXu-Huang/dotfiles/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/ChenXu-Huang/dotfiles/releases/tag/v0.1.0
