param()

$ErrorActionPreference = "Stop"
$RepoPath = Split-Path -Parent $PSScriptRoot
Set-Location $RepoPath

if (-not (Test-Path ".git")) { throw "Not a git repo: $RepoPath" }

# Ensure we are on main (control plane standard)
$branch = (git branch --show-current).Trim()
if ([string]::IsNullOrWhiteSpace($branch)) { throw "Detached HEAD or no branch." }

# Pull only if tracking exists; otherwise set it.
$upstream = (git rev-parse --abbrev-ref --symbolic-full-name "@{u}" 2>$null)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($upstream)) {
  git push -u origin $branch
} else {
  git pull --rebase
}

git status -sb
Write-Host "OK: synced ($branch)" -ForegroundColor Green
