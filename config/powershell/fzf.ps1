# Match the Fish/Zsh fuzzy navigation workflow.
if (-not (Get-Command fzf.exe -ErrorAction SilentlyContinue)) { return }
$env:FZF_DEFAULT_OPTS = '--height=70% --layout=reverse --border=rounded --margin=1 --padding=1 --info=inline-right --prompt="  " --pointer="▶" --marker="✓" --color=fg:#cdd6f4,bg:-1,hl:#a6e3a1,fg+:#ffffff,bg+:#313244,hl+:#a6e3a1,info:#89b4fa,prompt:#a6e3a1,pointer:#f5c2e7,marker:#f9e2af,spinner:#89dceb,header:#89b4fa'
if (Get-Command fd.exe -ErrorAction SilentlyContinue) {
    $env:FZF_DEFAULT_COMMAND = 'fd.exe --type f --hidden --exclude .git --exclude node_modules'
}
if (Get-Module -ListAvailable PSFzf) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordReverseHistory 'Ctrl+r'
}

function Select-DevFile {
    param([switch]$Hidden)
    if (-not (Get-Command fd.exe -ErrorAction SilentlyContinue)) {
        Write-Warning 'Install fd (sharkdp.fd) to enable this picker.'
        return
    }
    $fdArgs = @('--type','f','--exclude','.git','--exclude','node_modules')
    if ($Hidden) { $fdArgs += '--hidden' }
    $fzfArgs = @('--prompt','File > ','--header','Enter: select | Esc: cancel')
    if (Get-Command bat.exe -ErrorAction SilentlyContinue) {
        $fzfArgs += @('--preview','bat.exe --color=always --style=numbers --line-range=:300 -- {}',
            '--preview-window','right:55%:wrap','--bind','ctrl-/:toggle-preview')
    }
    $chosen = fd.exe @fdArgs | fzf.exe @fzfArgs
    if ($LASTEXITCODE -eq 0 -and $chosen) { $chosen }
}

function Insert-DevFile {
    param([switch]$Hidden)
    $chosen = Select-DevFile -Hidden:$Hidden
    if ($chosen) {
        $quoted = "'" + $chosen.Replace("'", "''") + "'"
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert($quoted)
    }
}
function Select-DevDirectory {
    if (-not (Get-Command fd.exe -ErrorAction SilentlyContinue)) { return }
    $chosen = fd.exe --type d --hidden --exclude .git --exclude node_modules |
        fzf.exe --prompt 'Directory > ' --header 'Enter: navigate | Esc: cancel'
    if ($LASTEXITCODE -eq 0 -and $chosen) { Set-Location -LiteralPath $chosen }
}
Set-PSReadLineKeyHandler -Chord Ctrl+t -ScriptBlock { Insert-DevFile -Hidden }
Set-PSReadLineKeyHandler -Chord Ctrl+f -ScriptBlock { Insert-DevFile }
Set-PSReadLineKeyHandler -Chord Alt+c -ScriptBlock {
    Select-DevDirectory
    [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
}

function gcofzf {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Warning 'Not inside a Git repository.'; return }
    $branch = git for-each-ref '--format=%(refname:short)' refs/heads/ refs/remotes/origin/ |
        ForEach-Object { $_ -replace '^origin/', '' } |
        Where-Object { $_ -ne 'HEAD' } | Sort-Object -Unique |
        fzf.exe --prompt ' Branch > ' --header 'Enter: switch | Esc: cancel'
    if ($LASTEXITCODE -eq 0 -and $branch) { git switch -- $branch }
}
function killfzf {
    $selected = Get-Process | ForEach-Object { '{0} {1}' -f $_.Id, $_.ProcessName } |
        fzf.exe --prompt 'Stop process > '
    if ($LASTEXITCODE -eq 0 -and $selected -match '^(\d+)\s') {
        Stop-Process -Id ([int]$Matches[1]) -Confirm
    }
}
