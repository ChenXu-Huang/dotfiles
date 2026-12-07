# Key mappings

This page lists the key mappings the configuration defines for editing, navigation, LSP, git, notes, terminals and the Neovide GUI, for daily users of the Neovim configuration.

`<leader>` is `Space` and `<localleader>` is `,`. Vellum.nvim owns the editor core, the built-in terminal and the plugin set, so most of the mappings below come from it; this repository adds the `<leader>sd` session, the Obsidian notes mappings and the code-runner mappings in `lua/config/keymaps.lua` and the personal plugin sections under `lua/plugins/`. The Neovide mappings are added when the GUI is detected. All mappings carry `desc` descriptions that show up in keymap listings such as `:map`.

The table covers the common, user-facing mappings; `:help vellum` documents Vellum's commands and options, and `:map` lists the live set.

## Vellum mappings

| Mapping | Action |
| --- | --- |
| `<leader>uf` | Toggle the file tree (VS Code: the sidebar) |
| `<leader>uw` | Toggle line wrap |
| `<C-k><C-t>` | Colorscheme picker (live preview; the choice is remembered across sessions) |
| `<leader>st` | Toggle the terminal (float) |
| `<leader>sv` / `<leader>sh` | Vertical / horizontal terminal |
| `<leader>bh` / `<leader>bl` | Previous / next buffer |
| `<leader>bi` | Buffer picker (telescope `buffers`; `<CR>` selects, `<M-s>`/`<M-v>` open in a split, `<M-d>` deletes) |
| `<leader>bd` / `<leader>bo` | Delete this buffer / the other buffers |
| `<leader>tf` / `<leader>t<C-f>` | Find files / live grep (telescope) |
| `<leader>lf` | Format the buffer (ruff for Python, StyLua for Lua, tex-fmt for TeX) |
| `<leader>lr` | Rename symbol |
| `<leader>lc` | Code action |
| `<leader>ld` / `<leader>lD` | Go to definition / peek definition |
| `<leader>li` | Go to implementation |
| `<leader>lh` | Hover documentation |
| `<leader>lR` | Find references |
| `<leader>ln` / `<leader>lp` | Next / previous diagnostic |
| `<leader>le` / `<leader>lE` | Next / previous error |
| `<leader>lP` / `<leader>lt` | Line diagnostics / trouble panel |
| `<leader>gn` / `<leader>gp` | Next / previous git hunk |
| `<leader>gP` / `<leader>gs` | Preview / stage git hunk |
| `<leader>gu` / `<leader>gr` | Undo stage / reset hunk |
| `<leader>gb` / `<leader>gl` | Git blame / blame line |
| `<leader>gB` | Stage the buffer |
| `<leader>gt` | Neogit |
| `<leader>gg` | Lazygit in a floating terminal |
| `<leader>hp` | Hop to word |
| `<leader>ug` | Project-wide find and replace (grug-far) |
| `<leader>ul` / `<leader>uu` | Plugin list / undotree |
| `<leader>uc` / `<leader>ut` | View configuration / todo list |
| `<leader>qn` / `<leader>qp` / `<leader>qo` / `<leader>qc` | Quickfix next / prev / open / close |
| `<C-z>` | Undo, in normal, visual and insert mode |
| `jj` | Leave insert mode (better-escape.nvim in Neovim; `vscode-neovim.escape` through `vscode-neovim.compositeKeys` in VS Code) |
| `<F11>` / `<C-=>` / `<C-->` | Neovide: fullscreen, zoom in, zoom out |

## Personal additions

| Mapping | Action |
| --- | --- |
| `<leader>sd` | Toggle a `dsh-tui --resume` session in a vertical split (falls back to plain `dsh-tui`; not defined in VS Code) |
| `<leader>on` / `<leader>od` | New note / today's note (obsidian.nvim, only while the vault exists) |
| `<leader>os` / `<leader>ob` / `<leader>ot` | Switch note / backlinks / tags |
| `<leader>rr` / `<leader>rf` | Run code / run a file (code_runner.nvim) |
| `<leader>rp` / `<leader>rc` | Run the project / close the runner |

Inside the file tree `g?` lists its own mappings; Vellum remaps a few of them — `<CR>` opens media and office files with the system, `V`/`H` open vertical/horizontal splits, `.` toggles hidden files and `<F5>` reloads — and git integration is turned off. A terminal opens in insert mode, `<Esc>` or `<M-s>` leaves terminal mode, `<M-S>` toggles it, and a count picks another terminal: `2<leader>st` toggles terminal 2. `<leader>gg` runs `lazygit` in a 90%-size float rooted at the repository. `:VellumTerm` does the same from the command line — `:VellumTerm 3 direction=vertical size=50`, `:VellumTerm dsh`.

The terminal these keys drive is described in [architecture](architecture.md#terminal); inside VS Code the profile maps the LSP, git, terminal, file and theme actions to the equivalent VS Code commands, while the personal `<leader>sd`, Obsidian and code-runner mappings stay on the Neovim route. The [README](../README.md#vs-code-vscode-neovim) covers the profile split.
