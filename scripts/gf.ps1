param(
  [ValidateSet("SAFE","AUTO")]
  [string]$Mode = "SAFE"
)

$ErrorActionPreference = "Stop"

function Fail($m){ throw $m }

$RepoPath = Split-Path -Parent $PSScriptRoot
Set-Location $RepoPath

if (-not (Test-Path ".git")) { Fail "Not a git repo: $RepoPath" }

$branch = (git branch --show-current).Trim()
if ([string]::IsNullOrWhiteSpace($branch)) { Fail "Detached HEAD or no branch." }

# Detect dirty working tree
$dirty = (git status --porcelain)
if ($dirty) {
  if ($Mode -eq "AUTO") {
    git stash push -u -m "gf:auto-stash" | Out-Host
  } else {
    Fail "Working tree dirty. Commit/stash changes or run: pwsh -File scripts/gf.ps1 -Mode AUTO"
  }
}

# Ensure upstream exists
git rev-parse --abbrev-ref --symbolic-full-name "@{u}" *> $null
if ($LASTEXITCODE -ne 0) {
  git push -u origin $branch | Out-Host
} else {
  git pull --rebase | Out-Host
}

if ($Mode -eq "AUTO") {
  # If we stashed, attempt to pop. If no stash, this is harmless.
  try { git stash pop | Out-Host } catch { Write-Warning "Stash pop had conflicts. Resolve manually." }
}

git status -sb | Out-Host
Write-Host "OK: synced ($branch) mode=$Mode" -ForegroundColor Green
