# Native Windows development shell

This optional configuration is independent of the Linux installers. It targets Windows Terminal and PowerShell 7, not Windows PowerShell 5.1 or WSL. Keep your existing terminal font (JetBrainsMono NF), Acrylic and Catppuccin Mocha settings.

## Install

From a PowerShell 7 tab, in the repository checkout:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
.\scripts\setup-windows.ps1
```

Close all terminal windows and reopen PowerShell 7 to refresh PATH. The installer copies the managed profile files under ~/.config/setup_my_dev_env/powershell, backs up an existing host profile before replacing it, and leaves the old Windows PowerShell 5.1 profile untouched. Use -ConfigOnly to refresh the managed files without installing packages or downloading the theme. Put personal overrides in ~/.config/setup_my_dev_env/local.ps1. To restore the previous profile, copy the timestamped backup back to $PROFILE. Review the old profile first if you have other customizations.

## Shell shortcuts

| Key | Action |
|---|---|
| Ctrl+R | Fuzzy command history (PSFzf) |
| Ctrl+T | Insert a selected file path, including hidden files |
| Ctrl+F | Insert a selected file path, excluding hidden files |
| Alt+C | Fuzzy directory navigation |
| Ctrl+/ | Toggle file preview inside fzf |
| Ctrl+Left / Ctrl+Right | Move by word |
| Up / Down | History search by prefix |
| Tab | Menu completion |
| Ctrl+backslash | Toggle history predictions |

File and directory searches respect fd's ignore rules and exclude .git and node_modules. Escape cancels the picker. Use z and zi for ranked and interactive zoxide directory jumps. gcofzf selects a local/origin branch; killfzf asks for confirmation before stopping a process.

Aliases include gs, gaa, gcm, gp, gl, gadog, dcud, dcd, dps, ni, nrd, nb, ll, la, croot, ff and more. The interactive aliases gc, gp, gl and ni intentionally replace PowerShell's built-in shorthand; use the full native cmdlet names instead. Native cd, ls and cat remain intact.

## Windows Terminal panes

Back up settings.json before editing it. In Windows Terminal Settings > Open JSON file, merge the entries of the two arrays from config/windows-terminal/keybindings.json into your existing actions and keybindings arrays; replace any conflicting key entries, do not replace the whole settings file. The snippet uses the modern Windows Terminal actions/keybindings schema. If you prefer the UI, use Settings > Actions. Some keys may be intercepted by Windows or other applications.

- Alt+Shift+V / Alt+Shift+S: split vertically / horizontally.
- Alt+H/J/K/L: move focus left/down/up/right.
- Alt+Shift+Z: zoom pane.
- Ctrl+Shift+W: close pane.
- Shift+Left/Right: switch tabs (overrides text-selection shortcuts).
- Default Alt+Shift+Arrow: resize pane.
- Ctrl+Shift+T: new tab.

To preserve selection with Shift+Left/Right, omit those two custom bindings. The snippet unbinds fuzzy shortcuts at the terminal layer so PowerShell receives them. Windows Terminal is not a tmux session manager: no equivalent persistent tmux sessions or Ctrl+Space prefix is included.

## Smoke checks

Open a fresh PowerShell 7 tab, run $PSVersionTable.PSVersion, fzf --version, fd --version, zoxide --version, Get-Module PSReadLine, PSFzf, Terminal-Icons, and Get-PSReadLineKeyHandler -Bound. Try the pickers in a repository (including a path containing spaces), cancel with Escape, and test z/zi after visiting a few directories. Test the optional pane shortcuts separately.

The initial configuration has not been run on a Windows machine by the author of this change; review and smoke-test it before merging.
