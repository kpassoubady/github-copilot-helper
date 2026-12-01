<#
.SYNOPSIS
    Install GitHub Copilot customizations to a target project or globally.

.DESCRIPTION
    Copies Copilot instructions, prompts, rules, agents, skills, hooks, and templates to the
    locations Copilot discovers: a project's .github directory, or the user-level
    ~/.copilot directory (override with the COPILOT_HOME environment variable).

.PARAMETER TargetPath
    Path to the target project directory. Not required if using -Global.

.PARAMETER Global
    Install globally to ~/.copilot (user-level, applies to all projects).
    Prompt files have no user-level location and are skipped.

.PARAMETER AgentsMd
    Also install the base instructions as AGENTS.md (project mode only).

.PARAMETER Modules
    Comma-separated list of modules to install. Default: all available.
    Options: instructions, prompts, rules, templates, agents, skills, hooks

.PARAMETER Force
    Overwrite existing files. Default: skip existing.

.PARAMETER DryRun
    Preview what would be installed without copying.

.EXAMPLE
    .\install.ps1 -Global

.EXAMPLE
    .\install.ps1 -TargetPath "C:\projects\myapp"

.EXAMPLE
    .\install.ps1 -TargetPath "C:\projects\myapp" -Force

.EXAMPLE
    .\install.ps1 -TargetPath "C:\projects\myapp" -Modules "instructions,prompts"

.EXAMPLE
    .\install.ps1 -Global -DryRun
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $false, Position = 0)]
    [string]$TargetPath = "",

    [Parameter(Mandatory = $false)]
    [switch]$Global,

    [Parameter(Mandatory = $false)]
    [string]$Modules = "",

    [Parameter(Mandatory = $false)]
    [switch]$Force,

    [Parameter(Mandatory = $false)]
    [switch]$AgentsMd,

    [Parameter(Mandatory = $false)]
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AllModules = @("instructions", "prompts", "rules", "templates", "agents", "skills", "hooks")

# Global install location
$GlobalDir = if ($env:COPILOT_HOME) { $env:COPILOT_HOME } else { Join-Path $HOME ".copilot" }

# Stats
$Script:Copied = 0
$Script:Skipped = 0
$Script:Overwritten = 0

function Write-Status {
    param([string]$Status, [string]$Message, [string]$Color = "White")
    Write-Host "  [$Status] " -ForegroundColor $Color -NoNewline
    Write-Host $Message
}

# Copy a file, rewriting repo-relative hook paths to absolute ones for global installs
# (project installs keep `.github/hooks/...`, which resolves from the repository root).
function Copy-HelperFile {
    param([string]$Source, [string]$Destination)

    $DestDir = Split-Path -Parent $Destination
    if (-not (Test-Path $DestDir)) {
        New-Item -ItemType Directory -Path $DestDir -Force | Out-Null
    }

    $IsRewritable = $Source.EndsWith(".json") -or ($Source -match "[\\/]agents[\\/].*\.md$")
    if ($GlobalInstall -and $IsRewritable) {
        $HooksDir = (Join-Path $DestRoot "hooks") -replace "\\", "/"
        $Text = [System.IO.File]::ReadAllText($Source).Replace(".github/hooks/", "$HooksDir/")
        [System.IO.File]::WriteAllText($Destination, $Text, (New-Object System.Text.UTF8Encoding $false))
    } else {
        Copy-Item -Path $Source -Destination $Destination -Force
    }
}

function Install-File {
    param([string]$Source, [string]$Destination)

    # Skip hidden files
    $BaseName = Split-Path -Leaf $Source
    if ($BaseName.StartsWith(".")) { return }

    if (Test-Path $Destination) {
        if ($Force) {
            if (-not $DryRun) { Copy-HelperFile -Source $Source -Destination $Destination }
            Write-Status "overwrite" $Destination "Yellow"
            $Script:Overwritten++
        } else {
            Write-Status "skip" "$Destination (exists)" "Cyan"
            $Script:Skipped++
        }
    } else {
        if (-not $DryRun) { Copy-HelperFile -Source $Source -Destination $Destination }
        Write-Status "copy" $Destination "Green"
        $Script:Copied++
    }
}

# Determine target path
if ($Global) {
    $TargetPath = $GlobalDir
    if (-not (Test-Path $TargetPath -PathType Container)) {
        if (-not $DryRun) {
            New-Item -ItemType Directory -Path $TargetPath -Force | Out-Null
        }
    }
    $GlobalInstall = $true
    $DestRoot = $TargetPath
} elseif ([string]::IsNullOrWhiteSpace($TargetPath)) {
    Write-Host "Error: Target project path is required (or use -Global for global install)." -ForegroundColor Red
    exit 1
} elseif (-not (Test-Path $TargetPath -PathType Container)) {
    Write-Host "Error: Target path does not exist: $TargetPath" -ForegroundColor Red
    exit 1
} else {
    $TargetPath = (Resolve-Path $TargetPath).Path
    $GlobalInstall = $false
    $DestRoot = Join-Path $TargetPath ".github"
}

# Parse modules
$SelectedModules = @()
if ([string]::IsNullOrWhiteSpace($Modules)) {
    foreach ($mod in $AllModules) {
        $modPath = Join-Path $ScriptDir $mod
        if (Test-Path $modPath -PathType Container) {
            $SelectedModules += $mod
        }
    }
} else {
    $SelectedModules = $Modules -split "," | ForEach-Object { $_.Trim() }
}

# Validate modules
foreach ($mod in $SelectedModules) {
    $modPath = Join-Path $ScriptDir $mod
    if (-not (Test-Path $modPath -PathType Container)) {
        Write-Host "Warning: Module '$mod' not found. Skipping." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "GitHub Copilot Helper Installer" -ForegroundColor White
if ($GlobalInstall) {
    Write-Host "Mode: " -NoNewline
    Write-Host "Global" -ForegroundColor Green -NoNewline
    Write-Host " (user-level)"
} else {
    Write-Host "Mode: " -NoNewline
    Write-Host "Project" -ForegroundColor Cyan
}
Write-Host "Target: " -NoNewline
Write-Host $TargetPath -ForegroundColor Cyan
if ($DryRun) {
    Write-Host "(dry run - no files will be modified)" -ForegroundColor Yellow
}
Write-Host ""

foreach ($mod in $SelectedModules) {
    $modPath = Join-Path $ScriptDir $mod
    if (-not (Test-Path $modPath -PathType Container)) { continue }

    Write-Host "[$mod]" -ForegroundColor White

    switch ($mod) {
        "instructions" {
            # base.md is the repo-wide instruction file; the rest are path-specific *.instructions.md
            Get-ChildItem -Path $modPath -Filter "*.md" -File | ForEach-Object {
                if ($_.BaseName -eq "base") {
                    Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "copilot-instructions.md")
                    if ($AgentsMd -and -not $GlobalInstall) {
                        Install-File -Source $_.FullName -Destination (Join-Path $TargetPath "AGENTS.md")
                    }
                } else {
                    Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "instructions\$($_.BaseName).instructions.md")
                }
            }
        }
        "prompts" {
            if ($GlobalInstall) {
                Write-Status "skip" "Prompt files have no user-level ~/.copilot location. Use a project install." "Cyan"
            } else {
                Get-ChildItem -Path $modPath -Filter "*.md" -File | ForEach-Object {
                    Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "prompts\$($_.BaseName).prompt.md")
                }
            }
        }
        "rules" {
            Get-ChildItem -Path $modPath -Filter "*.md" -File | ForEach-Object {
                Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "instructions\rules\$($_.BaseName).instructions.md")
            }
        }
        "templates" {
            Get-ChildItem -Path $modPath -Filter "*.md" -File | ForEach-Object {
                Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "copilot-helper\templates\$($_.Name)")
            }
        }
        "agents" {
            # Flatten agents/<group>/<name>.md to agents/<name>.agent.md
            Get-ChildItem -Path $modPath -Recurse -Filter "*.md" -File | ForEach-Object {
                Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "agents\$($_.BaseName).agent.md")
            }
        }
        { $_ -in "skills", "hooks" } {
            Get-ChildItem -Path $modPath -Recurse -File | ForEach-Object {
                $relPath = $_.FullName.Substring($modPath.Length + 1)
                Install-File -Source $_.FullName -Destination (Join-Path $DestRoot "$mod\$relPath")
            }
        }
    }

    Write-Host ""
}

# Point out leftovers from older versions of this installer (never deleted automatically)
if (-not $GlobalInstall -and -not $DryRun) {
    foreach ($legacy in "agents", "skills", "hooks", "prompts", "rules", "templates") {
        if (Test-Path (Join-Path $TargetPath ".github\copilot\$legacy") -PathType Container) {
            Write-Host "Note: found legacy '.github\copilot\$legacy' from an older install. Copilot does not read it; remove it manually." -ForegroundColor Yellow
        }
    }
    $LegacySettings = Join-Path $TargetPath ".vscode\settings.json"
    if ((Test-Path $LegacySettings) -and (Select-String -Path $LegacySettings -Pattern "github.copilot.advanced" -Quiet)) {
        Write-Host "Note: .vscode\settings.json still has a legacy 'github.copilot.advanced' hooks block. Hooks now load from .github/hooks/*.json; remove the old block." -ForegroundColor Yellow
    }
}

Write-Host "Done. " -NoNewline
Write-Host "$Script:Copied copied" -ForegroundColor Green -NoNewline
Write-Host ", " -NoNewline
Write-Host "$Script:Skipped skipped" -ForegroundColor Cyan -NoNewline
Write-Host ", " -NoNewline
Write-Host "$Script:Overwritten overwritten" -ForegroundColor Yellow
