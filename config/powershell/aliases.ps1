# Interactive shortcuts from config/zsh/aliases.zsh.
# Remove conflicting built-in aliases only in this interactive session.
foreach ($name in @('gc','gp','gl','ni','gd','gs','gb','ga','g','c','ll','la','l','home','ff')) {
    if (Test-Path "Alias:$name") { Remove-Item "Alias:$name" -Force }
}
function c { Clear-Host }
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }
function home { Set-Location $HOME }
function croot {
    $root = git rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -eq 0 -and $root) { Set-Location -LiteralPath $root }
}
function l {
    if (Get-Command eza.exe -ErrorAction SilentlyContinue) { eza.exe --icons=auto @args }
    else { Get-ChildItem @args }
}
function ll {
    if (Get-Command eza.exe -ErrorAction SilentlyContinue) { eza.exe -lh --icons=auto --git @args }
    else { Get-ChildItem @args }
}
function la {
    if (Get-Command eza.exe -ErrorAction SilentlyContinue) { eza.exe -lah --icons=auto --git @args }
    else { Get-ChildItem -Force @args }
}
function g { git @args }
function gs { git status @args }
function ga { git add @args }
function gaa { git add . @args }
function gc { git commit @args }
function gcm { git commit -m @args }
function gp { git push @args }
function gl { git pull @args }
function gd { git diff @args }
function gb { git branch @args }
function gco { git checkout @args }
function gsw { git switch @args }
function glog { git log @args }
function gadog { git log --all --decorate --oneline --graph @args }
function d { docker @args }
function dc { docker compose @args }
function dps { docker ps @args }
function dpa { docker ps -a @args }
function di { docker images @args }
function dpl { docker pull @args }
function dvls { docker volume ls @args }
function dcr { docker compose run @args }
function dcb { docker compose build @args }
function dcub { docker compose up --build @args }
function dcu { docker compose up @args }
function dcud { docker compose up -d @args }
function dcuro { docker compose up --remove-orphans @args }
function dcudro { docker compose up -d --remove-orphans @args }
function dcd { docker compose down @args }
function dcdro { docker compose down --remove-orphans @args }
function dcdv { docker compose down -v @args }
function dcuw { docker compose up --watch @args }
function ni { npm install @args }
function nt { npm test @args }
function nrd { npm run dev @args }
function nb { npm run build @args }
function n { nvim @args }
function ff { fastfetch @args }
function cprofile { notepad $PROFILE }
