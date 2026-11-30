# Run from PowerShell 7, not Windows PowerShell 5.1.
# By default, keep the previous profile as a timestamped backup.
[CmdletBinding()]
param([switch]$ConfigOnly)
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSVersion.Major -lt 7 -or -not $IsWindows) {
    throw 'Run this script from PowerShell 7 (pwsh) on Windows.'
}
$repo = Split-Path -Parent $PSScriptRoot
if (-not $ConfigOnly) {
    foreach ($package in @('junegunn.fzf','sharkdp.fd','sharkdp.bat','eza-community.eza','BurntSushi.ripgrep.MSVC','ajeetdsouza.zoxide','JanDeDobbeleer.OhMyPosh','Fastfetch-cli.Fastfetch')) {
        winget install --id $package -e --source winget --accept-package-agreements --accept-source-agreements --no-upgrade
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Check winget result for $package (exit $LASTEXITCODE)."
        }
    }
    foreach ($module in @('PSFzf','Terminal-Icons','PSReadLine')) {
        Install-Module -Name $module -Scope CurrentUser -Force
    }
}
$theme = Join-Path $HOME '.config/oh-my-posh/catppuccin_mocha.omp.json'
if (-not (Test-Path -LiteralPath $theme) -and -not $ConfigOnly) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $theme) -Force | Out-Null
    Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/catppuccin_mocha.omp.json' -OutFile $theme
}
$destination = Join-Path $HOME '.config/setup_my_dev_env/powershell'
New-Item -ItemType Directory -Path $destination -Force | Out-Null
Copy-Item -Path (Join-Path $repo 'config/powershell/*.ps1') -Destination $destination -Force
New-Item -ItemType Directory -Path (Split-Path -Parent $PROFILE) -Force | Out-Null
$loader = '. (Join-Path $HOME ''.config/setup_my_dev_env/powershell/profile.ps1'')'
if (Test-Path -LiteralPath $PROFILE) {
    if ((Get-Content -LiteralPath $PROFILE -Raw).Trim() -ne $loader) {
        $backup = "$PROFILE.backup-$(Get-Date -Format 'yyyyMMdd-HHmmssfff')"
        Copy-Item -LiteralPath $PROFILE -Destination $backup
        Write-Host "Previous profile backed up to $backup"
    }
}
Set-Content -LiteralPath $PROFILE -Value $loader -Encoding utf8
Write-Host 'Close all terminal windows and reopen PowerShell 7 to refresh PATH.'
Write-Host 'Windows Terminal keybindings are optional; see config/windows-terminal/keybindings.json.'
