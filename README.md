# dotfiles

Personal development-environment configuration as code: a [Neovim](https://neovim.io/) configuration, the VS Code user settings, a pandoc user data directory, a Windows PowerShell 7 profile and the skill definitions for the agent CLIs, plus cross-platform setup scripts that link them into place, so everything is edited in one repository and tracked in Git.

## Requirements

- **Neovim 0.12 or newer** — the configuration is built on [vellum.nvim](https://github.com/vellum-nvim/vellum.nvim), which uses `vim.pack`, relies on `vim.lsp.config` auto-discovery and uses the `main` branch of nvim-treesitter; the setup scripts warn when the version is older.
- **vellum.nvim** — the configuration is a thin consumer of Vellum. `init.lua` uses a local checkout when one exists at the path in `VELLUM_SOURCE` or at `~/Projects/vellum.nvim`, and otherwise installs it with `vim.pack` on the first start, following the `0.1` release range. The [installation guide](docs/installation.md#vellum-source) covers both sources.
- **Git** — `vim.pack` clones plugins into `stdpath("data")` on first start.
- **Build tools** — recommended: a C compiler and `cmake` (telescope-fzf-native), `cargo` (blink.cmp's fuzzy matcher), `node` and `npm` (most Mason packages), the `tree-sitter` CLI (parser compilation; on Windows that means MSVC's `cl.exe` in `PATH`), `python3`, and `gzip` or `7z` (Mason packages). `rg` and `fd` keep telescope's grep and file pickers fast; `tokei` enables `:VellumTokei`, `dsh-tui` backs the `<leader>sd` session, and `lazygit` backs `<leader>gg`. `:checkhealth vellum` reports what is missing, and `:checkhealth config` checks the personal IME tooling.
- Optional: a Nerd Font (`JetBrainsMono Nerd Font Mono` is the configured GUI font), [Neovide](https://neovide.dev), and `pwsh` — on Windows Neovim uses it as `shell`.
- Optional: **VS Code** with the [vscode-neovim](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim) extension — the same configuration detects it and trims itself down, see [VS Code (vscode-neovim)](#vs-code-vscode-neovim).
- Optional: **PowerShell 7** on Windows — `scripts/setup.ps1` links the profile in `.config/powershell/` into the per-user configuration directory that `pwsh` reads.
- Optional: an agent CLI that reads skills from `~/.agents/skills` or `~/.claude/skills` — the setup scripts link `.agents/skills` into both.
- Optional: **Obsidian** — the notes integration loads only when its vault directory exists (`$OBSIDIAN_VAULT`, defaulting to `~/Projects/MyLib`), so the `<leader>o*` mappings stay inactive without it.
- Optional: `pandoc` and `uv` — the code runner's Markdown recipe builds a PDF through the `md2pdf` defaults and its Python recipe runs the file with `uv run`.

## Installation

Run `scripts/setup.sh` on macOS/Linux or `scripts/setup.ps1` on Windows; both link the tracked configuration into the platform's locations, check the environment first and are safe to re-run. The Neovim configuration uses `vellum.nvim`, which `init.lua` takes from a local checkout or installs with `vim.pack` on the first start. The [installation guide](docs/installation.md) covers the Vellum sources, the link matrix, the setup-script flags, the zsh startup files and the uninstall steps.

## Key mappings

The [key-mapping reference](docs/keymaps.md) lists the Vellum-owned mappings and this repository's personal additions for editing, buffers, LSP, git, notes, terminals and Neovide.

## VS Code (vscode-neovim)

Install the [vscode-neovim](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim) extension and leave its options untouched — with `vscode-neovim.neovimClean`, `vscode-neovim.NVIM_APPNAME` and `vscode-neovim.neovimInitVimPaths.*` at their defaults it reads this same configuration, and Neovim detects the editor through `vim.g.vscode`.

In that environment the configuration trims itself down, because VS Code already provides the corresponding features:

- Vellum's plugin loader only loads the sections marked `vscode = true` — currently `grug-far`, `hop`, `surround` and `autopairs` — so the personal Obsidian, LuaSnip and code-runner sections stay off; set the flag on another Vellum section to use it inside VS Code too;
- the LSP and completion stack (`mason`, `none-ls`, `blink.cmp`, `lspsaga`, `nvim-lspconfig`) stays off, and no Neovim LSP client is started;
- no rendering plugin fights the VS Code UI (`lualine`, `indent-blankline`, `nvim-tree`, `gitsigns` and friends are all off);
- the clipboard goes through the VS Code API, and the login-shell environment import is skipped.

Vellum's `core/vscode` module rebinds the keys those disabled plugins would have owned to the equivalent VS Code commands, so the muscle memory carries over: formatting, rename, code actions, definition/hover/references, the diagnostics panel, quick open, find in files, the theme picker, the sidebar and terminal toggles, the SCM view, git-hunk navigation and staging, and folding all stay on the keys you already know.

## Documentation

- [docs/README.md](docs/README.md) — the documentation map: installation, key mappings, architecture and release history.
- [AGENTS.md](AGENTS.md) — instructions for AI coding agents; its Documentation section is the documentation contract.

## Acknowledgements

- The Neovim configuration builds on [vellum.nvim](https://github.com/vellum-nvim/vellum.nvim), whose editor core and plugin loader are adapted from [IceNvim](https://github.com/Shaobin-Jiang/IceNvim).

## License

[MIT](LICENSE) © ChenXu Huang
