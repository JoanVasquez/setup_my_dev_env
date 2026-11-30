# Native Windows interactive profile (PowerShell 7+).
if ($PSVersionTable.PSVersion.Major -lt 7 -or -not $IsWindows) { return }
if (-not [Environment]::UserInteractive -or [Console]::IsInputRedirected) { return }

if (Get-Module -ListAvailable Terminal-Icons) { Import-Module Terminal-Icons }
Import-Module PSReadLine
Set-PSReadLineOption -EditMode Windows -BellStyle None -HistoryNoDuplicates
Set-PSReadLineOption -PredictionSource History -PredictionViewStyle ListView
Set-PSReadLineOption -Colors @{
    Command = '#89b4fa'; Parameter = '#cba6f7'; String = '#a6e3a1'
    Operator = '#89dceb'; Variable = '#f9e2af'; Number = '#fab387'
    Comment = '#9399b2'; Error = '#f38ba8'; InlinePrediction = '#6c7086'
    Default = '#cdd6f4'
}
Set-PSReadLineKeyHandler -Chord Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Chord UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord Ctrl+LeftArrow -Function BackwardWord
Set-PSReadLineKeyHandler -Chord Ctrl+RightArrow -Function ForwardWord
Set-PSReadLineKeyHandler -Chord 'Ctrl+\' -ScriptBlock {
    if ((Get-PSReadLineOption).PredictionSource -eq 'None') {
        Set-PSReadLineOption -PredictionSource History
    } else { Set-PSReadLineOption -PredictionSource None }
}

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    $theme = Join-Path $HOME '.config/oh-my-posh/catppuccin_mocha.omp.json'
    if (Test-Path -LiteralPath $theme) {
        oh-my-posh init pwsh --config $theme | Invoke-Expression
    }
}
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    zoxide init powershell | Out-String | Invoke-Expression
}
. (Join-Path $PSScriptRoot 'aliases.ps1')
. (Join-Path $PSScriptRoot 'fzf.ps1')
$localConfig = Join-Path $HOME '.config/setup_my_dev_env/local.ps1'
if (Test-Path -LiteralPath $localConfig) { . $localConfig }
