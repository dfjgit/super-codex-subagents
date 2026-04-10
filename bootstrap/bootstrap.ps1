param(
    [ValidateSet("global", "project")]
    [string]$Scope = "global",

    [ValidateSet("minimal-global", "starter", "full-execution", "all-subagents")]
    [string]$AgentProfile = "minimal-global",

    [switch]$Apply,

    [string]$CodexHome,

    [string]$AgentsHome,

    [string]$ProjectRoot
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-AbsolutePath {
    param(
        [string]$Path,
        [string]$BasePath
    )

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return $null
    }

    if ([System.IO.Path]::IsPathRooted($Path)) {
        return [System.IO.Path]::GetFullPath($Path)
    }

    return [System.IO.Path]::GetFullPath((Join-Path $BasePath $Path))
}

function New-Junction {
    param(
        [string]$Path,
        [string]$Target
    )

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Path) | Out-Null
    New-Item -ItemType Junction -Path $Path -Target $Target | Out-Null
}

function Backup-ManagedItem {
    param(
        [string]$Path,
        [string]$BackupRoot,
        [string]$Label
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        return $null
    }

    New-Item -ItemType Directory -Force -Path $BackupRoot | Out-Null

    $item = Get-Item -LiteralPath $Path -Force
    $destination = Join-Path $BackupRoot $Label

    if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
        $metadata = [ordered]@{
            originalPath = $Path
            itemType = "reparse-point"
            target = @($item.Target)
        }
        $metadata | ConvertTo-Json | Set-Content -LiteralPath "$destination.reparse.json"
        return "$destination.reparse.json"
    }

    Copy-Item -LiteralPath $Path -Destination $destination -Recurse -Force
    return $destination
}

function Copy-DirectoryContents {
    param(
        [string]$Source,
        [string]$Destination
    )

    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    Get-ChildItem -LiteralPath $Source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination $Destination -Recurse -Force
    }
}

function Ensure-SkillsLink {
    param(
        [string]$LinkPath,
        [string]$TargetPath
    )

    $resolvedTarget = (Resolve-Path -LiteralPath $TargetPath).Path

    if (Test-Path -LiteralPath $LinkPath) {
        $existing = Get-Item -LiteralPath $LinkPath -Force
        $existingTargets = @($existing.Target)

        if (($existing.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -and $existingTargets.Count -gt 0) {
            $resolvedExistingTarget = [System.IO.Path]::GetFullPath($existingTargets[0])

            if ($resolvedExistingTarget -eq $resolvedTarget) {
                return
            }
        }

        Remove-Item -LiteralPath $LinkPath -Recurse -Force
    }

    New-Junction -Path $LinkPath -Target $resolvedTarget
}

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$profileInstaller = Join-Path $repoRoot "profiles\superpowers-execution\install.ps1"
$superpowersSource = Join-Path $repoRoot "bundle\superpowers"

if (-not (Test-Path -LiteralPath $profileInstaller)) {
    throw "Missing profile installer: $profileInstaller"
}

if (-not (Test-Path -LiteralPath $superpowersSource)) {
    throw "Missing bundled Superpowers source: $superpowersSource"
}

if ($Scope -eq "global") {
    $resolvedCodexHome = Resolve-AbsolutePath -Path $CodexHome -BasePath $repoRoot
    if (-not $resolvedCodexHome) {
        $resolvedCodexHome = Join-Path $HOME ".codex"
    }

    $resolvedAgentsHome = Resolve-AbsolutePath -Path $AgentsHome -BasePath $repoRoot
    if (-not $resolvedAgentsHome) {
        $resolvedAgentsHome = Join-Path $HOME ".agents"
    }

    $resolvedProjectRoot = $null
}
else {
    $resolvedProjectRoot = Resolve-AbsolutePath -Path $ProjectRoot -BasePath $repoRoot
    if (-not $resolvedProjectRoot) {
        $resolvedProjectRoot = $repoRoot.Path
    }

    $resolvedCodexHome = Join-Path $resolvedProjectRoot ".codex"
    $resolvedAgentsHome = Join-Path $resolvedProjectRoot ".agents"
}

$agentsDestination = Join-Path $resolvedCodexHome "agents"
$superpowersDestination = Join-Path $resolvedCodexHome "superpowers"
$skillsLinkPath = Join-Path $resolvedAgentsHome "skills\superpowers"
$backupRoot = Join-Path $resolvedCodexHome "backups\awesome-codex-subagents"
$manifestPath = Join-Path $resolvedCodexHome ".awesome-codex-bootstrap.json"

if (-not $Apply) {
    Write-Output "Preview mode: no filesystem changes were made."
    Write-Output "Scope: $Scope"
    Write-Output "Agent profile: $AgentProfile"
    Write-Output "Codex home: $resolvedCodexHome"
    Write-Output "Agents home: $resolvedAgentsHome"
    Write-Output "Bundled Superpowers source: $superpowersSource"
    exit 0
}

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$backupSessionRoot = Join-Path $backupRoot $timestamp
$backups = @()

$backups += Backup-ManagedItem -Path $superpowersDestination -BackupRoot $backupSessionRoot -Label "superpowers"
$backups += Backup-ManagedItem -Path $agentsDestination -BackupRoot $backupSessionRoot -Label "agents"
$backups += Backup-ManagedItem -Path $skillsLinkPath -BackupRoot $backupSessionRoot -Label "skills-superpowers"
$backups = $backups | Where-Object { $_ }

Copy-DirectoryContents -Source $superpowersSource -Destination $superpowersDestination
Ensure-SkillsLink -LinkPath $skillsLinkPath -TargetPath (Join-Path $superpowersDestination "skills")

& powershell -ExecutionPolicy Bypass -File $profileInstaller -Profile $AgentProfile -Destination $agentsDestination -PruneManaged | Out-Null

$manifest = [ordered]@{
    installedAt = (Get-Date).ToString("o")
    scope = $Scope
    agentProfile = $AgentProfile
    codexHome = $resolvedCodexHome
    agentsHome = $resolvedAgentsHome
    projectRoot = $resolvedProjectRoot
    superpowersSource = $superpowersSource
    backups = $backups
}

New-Item -ItemType Directory -Force -Path $resolvedCodexHome | Out-Null
$manifest | ConvertTo-Json | Set-Content -LiteralPath $manifestPath

Write-Output "Applied bootstrap."
Write-Output "Scope: $Scope"
Write-Output "Agent profile: $AgentProfile"
Write-Output "Codex home: $resolvedCodexHome"
Write-Output "Agents home: $resolvedAgentsHome"
Write-Output "Superpowers installed to: $superpowersDestination"
Write-Output "Agents installed to: $agentsDestination"
Write-Output "Skills link: $skillsLinkPath"
