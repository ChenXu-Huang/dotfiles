# Installation

This page explains how to install, re-run and uninstall the configuration with the setup scripts, for anyone setting up a machine from this repository. The [README](../README.md#requirements) lists the requirements.

The setup scripts link `.config/nvim` to Neovim's config location, the `.config/vscode` settings files to VS Code's user directory, `.config/pandoc` to pandoc's user data directory, the zsh startup files to `~/.zshrc` and `~/.zprofile` (macOS) and, on Windows, the PowerShell 7 profile to the directory `pwsh` reads it from, checking the environment first. They are safe to re-run. The Neovim configuration itself is a thin consumer of `vellum.nvim`: it uses a local checkout when one exists and otherwise installs Vellum with `vim.pack` on the first start, so the scripts do not create or link one.

```sh
git clone https://github.com/ChenXu-Huang/dotfiles.git
cd dotfiles
./scripts/setup.sh
```

```powershell
git clone https://github.com/ChenXu-Huang/dotfiles.git
cd dotfiles
.\scripts\setup.ps1
```

## Vellum source

`.config/nvim/init.lua` resolves `vellum.nvim` before it calls `require("vellum").setup()` and takes it from the first source that exists:

1. `VELLUM_SOURCE`, when it names a directory; a set value that is not a directory stops startup with an error that names it.
2. `~/Projects/vellum.nvim`, when it is a directory.
3. `vim.pack`, which installs [vellum.nvim](https://github.com/vellum-nvim/vellum.nvim) from GitHub on the first start, following the `0.1` release range — the same bootstrap vellum-starter uses.

A local checkout is prepended to the runtime path. Clone it once per machine to use `~/Projects/vellum.nvim`:

```sh
mkdir -p ~/Projects
git clone https://github.com/vellum-nvim/vellum.nvim.git ~/Projects/vellum.nvim
```

```powershell
New-Item -ItemType Directory -Force $HOME\Projects | Out-Null
git clone https://github.com/vellum-nvim/vellum.nvim.git $HOME\Projects\vellum.nvim
```

The checkout is not managed by `vim.pack`: update it with `git pull` in that directory and restart Neovim. `:VellumUpdate` updates Vellum only when it was installed by `vim.pack`, so it leaves a local checkout alone. To keep the checkout elsewhere, export `VELLUM_SOURCE` with its path in the environment Neovim starts from; the fallback applies only while `VELLUM_SOURCE` is unset or empty, so a stale path stops startup instead of being ignored.

Each script links the repository's sources into that platform's locations:

| Platform | Link created |
| --- | --- |
| macOS / Linux | `${XDG_CONFIG_HOME:-~/.config}/nvim`, a symbolic link |
| macOS / Linux | VS Code's `Code/User` (under `~/Library/Application Support` on macOS, `${XDG_CONFIG_HOME:-~/.config}` on Linux): `settings.json` and `keybindings.json` |
| macOS / Linux | `${XDG_DATA_HOME:-~/.local/share}/pandoc`, a symbolic link |
| macOS | `${ZDOTDIR:-~}/.zshrc` and `${ZDOTDIR:-~}/.zprofile`, symbolic links |
| macOS / Linux | `~/.agents/skills` and `~/.claude/skills`, symbolic links |
| Windows | `%LOCALAPPDATA%\nvim`, a junction (no Administrator rights) |
| Windows | `%APPDATA%\Code\User`: VS Code `settings.json` and `keybindings.json` |
| Windows | `%APPDATA%\pandoc`, a junction |
| Windows | `Documents\PowerShell`: profile and `powershell.config.json` |
| Windows | `%USERPROFILE%\.agents\skills` and `.claude\skills`, junctions |

Both scripts also:

- warn when Neovim is missing or older than 0.12;
- link `.agents/skills` into both the agent and the Claude Code skills directories, creating a missing target directory;
- leave an existing target alone: they skip when it already points at this repository, and report an error instead of touching anything else;
- on Windows, resolve `Documents\PowerShell` through `[Environment]::GetFolderPath('MyDocuments')`, so a Documents folder redirected to OneDrive works (Windows PowerShell 5.1 reads `Documents\WindowsPowerShell` and is left alone).

`-f`/`--force` (`-Force` on Windows) replaces the target instead: a foreign link is removed and a real file or directory is backed up to `<target>.bak.<timestamp>` first. `-h`/`--help` prints the usage.

The scripts print each link they create, and a re-run reports a correct link as `Skipped: <target> already points to <source>`.

The first Neovim start installs the plugin set — and Vellum itself when it comes from the `vim.pack` fallback — with `vim.pack`, which needs network access. On macOS the same script also links the two zsh startup files; [Zsh configuration](architecture.md#zsh-configuration) describes the split between the login and interactive shells and what each file does. After installing, see the [key-mapping reference](keymaps.md) for what to press.

## Uninstall

```sh
rm ~/.config/nvim ~/.agents/skills ~/.claude/skills
rm ~/.zshrc ~/.zprofile
rm "${XDG_DATA_HOME:-$HOME/.local/share}/pandoc"
# VS Code user settings, linked as files:
#   macOS: ~/Library/Application Support/Code/User/{settings.json,keybindings.json}
#   Linux: ${XDG_CONFIG_HOME:-~/.config}/Code/User/{settings.json,keybindings.json}
```

```powershell
Remove-Item "$env:LOCALAPPDATA\nvim" -Force
Remove-Item "$env:APPDATA\pandoc" -Force
Remove-Item "$env:APPDATA\Code\User\settings.json" -Force
Remove-Item "$env:APPDATA\Code\User\keybindings.json" -Force
Remove-Item "$env:USERPROFILE\.agents\skills" -Force
Remove-Item "$env:USERPROFILE\.claude\skills" -Force
$docs = [Environment]::GetFolderPath('MyDocuments')
Remove-Item "$docs\PowerShell\Microsoft.PowerShell_profile.ps1" -Force
Remove-Item "$docs\PowerShell\powershell.config.json" -Force
```

They remove the links, junctions and hard links only — the repository keeps its files, and `Documents\PowerShell` itself stays in place. Plugins and the shell-path cache live outside it, in `stdpath("data")` and `stdpath("cache")`, so remove those directories as well for a clean slate. A `vellum.nvim` checkout is a separate clone and is not removed by the scripts either; one installed by `vim.pack` lives with the plugins under `stdpath("data")`.
