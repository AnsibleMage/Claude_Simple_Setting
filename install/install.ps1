# Claude Code Simple Setting - Installer (Windows / PowerShell)
# Copies the bundled .claude assets into the user's home directory.
#
# Usage (run from the repo root in PowerShell):
#   .\install\install.ps1                 # interactive
#   .\install\install.ps1 -Force          # overwrite without asking (backs up first)
#   .\install\install.ps1 -Merge          # keep existing, only add missing
#   .\install\install.ps1 -DryRun         # preview only

[CmdletBinding()]
param(
    [switch]$Force,
    [switch]$Merge,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$PkgRoot   = Resolve-Path (Join-Path $ScriptDir "..")
$Src       = Join-Path $PkgRoot ".claude"
$Dest      = Join-Path $HOME ".claude"

Write-Host "Source : $Src"
Write-Host "Target : $Dest"
$mode = if ($Force) { "force" } elseif ($Merge) { "merge" } else { "ask" }
Write-Host "Mode   : $mode  (DryRun=$DryRun)"
Write-Host ""

if (-not (Test-Path $Src)) {
    Write-Error "Source .claude not found at $Src"
    exit 1
}

if ((Test-Path $Dest) -and ($mode -eq "ask")) {
    $ans = Read-Host "$Dest already exists. Backup & overwrite? [y/N/m=merge]"
    switch ($ans.ToLower()) {
        "y" { $mode = "force" }
        "m" { $mode = "merge" }
        default { Write-Host "Aborted."; exit 0 }
    }
}

function Invoke-Action {
    param([scriptblock]$Action, [string]$Description)
    if ($DryRun) {
        Write-Host "DRY: $Description"
    } else {
        & $Action
    }
}

# Backup existing on force
if ((Test-Path $Dest) -and ($mode -eq "force")) {
    $stamp  = Get-Date -Format "yyyyMMdd_HHmmss"
    $backup = "$Dest.backup_$stamp"
    Write-Host "Backing up $Dest -> $backup"
    Invoke-Action { Move-Item -Path $Dest -Destination $backup -Force } "Move-Item $Dest -> $backup"
}

Invoke-Action { New-Item -ItemType Directory -Path $Dest -Force | Out-Null } "mkdir $Dest"

function Copy-Item-Smart {
    param([string]$Item)
    $sPath = Join-Path $Src  $Item
    $dPath = Join-Path $Dest $Item
    if (-not (Test-Path $sPath)) { Write-Host "skip (missing): $Item"; return }

    $isDir = (Get-Item $sPath).PSIsContainer

    if ($mode -eq "merge" -and (Test-Path $dPath)) {
        if ($isDir) {
            Get-ChildItem -Path $sPath -Recurse -File | ForEach-Object {
                $rel    = $_.FullName.Substring($sPath.Length).TrimStart('\','/')
                $target = Join-Path $dPath $rel
                if (-not (Test-Path $target)) {
                    $targetDir = Split-Path $target -Parent
                    Invoke-Action {
                        New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
                        Copy-Item -Path $_.FullName -Destination $target -Force
                    } "copy $($_.FullName) -> $target"
                }
            }
        } else {
            Write-Host "keep existing: $Item"
        }
    } else {
        if ($isDir) {
            Invoke-Action {
                New-Item -ItemType Directory -Path $dPath -Force | Out-Null
                Copy-Item -Path (Join-Path $sPath '*') -Destination $dPath -Recurse -Force
            } "copy dir $sPath -> $dPath"
        } else {
            Invoke-Action { Copy-Item -Path $sPath -Destination $dPath -Force } "copy file $sPath -> $dPath"
        }
    }
    Write-Host "  ok: $Item"
}

$files = @(
    "CLAUDE.md", "CLAUDE_kr.md", "Claude_Code_Component_Catalog.md",
    "settings.json", "settings.local.json", "statusline.sh"
)
foreach ($f in $files) { Copy-Item-Smart $f }

$dirs = @("agents", "skills", "rules", "templates")
foreach ($d in $dirs) { Copy-Item-Smart $d }

Write-Host ""
Write-Host "Install complete."
Write-Host "Next: open Claude Code and run /doctor to verify."
Write-Host "Tip:  jq is recommended for the status line. Install with:"
Write-Host "      Windows -> scoop install jq   (or)   winget install jqlang.jq"
