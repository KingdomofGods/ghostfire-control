param()

$ErrorActionPreference = "Stop"
$RepoPath = Split-Path -Parent $PSScriptRoot
Set-Location $RepoPath

if (-not (Test-Path ".git")) { throw "Not a git repo: $RepoPath" }

git pull --rebase
git status -sb
Write-Host "OK: synced" -ForegroundColor Green
