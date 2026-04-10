Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. "$PSScriptRoot\TestHelpers.ps1"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$bootstrapPath = Join-Path $repoRoot "bootstrap\bootstrap.ps1"

Assert-True (Test-Path -LiteralPath $bootstrapPath) "bootstrap.ps1 should exist"

$testRoot = Join-Path $env:TEMP "codex-bootstrap-tests"
Remove-Item -LiteralPath $testRoot -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path $testRoot | Out-Null

$previewCodexHome = Join-Path $testRoot "preview-home\.codex"
$previewAgentsHome = Join-Path $testRoot "preview-home\.agents"
$previewOutput = & powershell -ExecutionPolicy Bypass -File $bootstrapPath -Scope global -AgentProfile minimal-global -CodexHome $previewCodexHome -AgentsHome $previewAgentsHome | Out-String

Assert-Match $previewOutput "Preview mode" "bootstrap should default to preview mode"
Assert-True (-not (Test-Path -LiteralPath $previewCodexHome)) "preview mode should not create a codex home"
Assert-True (-not (Test-Path -LiteralPath $previewAgentsHome)) "preview mode should not create an agents home"

$globalRoot = Join-Path $testRoot "global-install"
$globalCodexHome = Join-Path $globalRoot ".codex"
$globalAgentsHome = Join-Path $globalRoot ".agents"
& powershell -ExecutionPolicy Bypass -File $bootstrapPath -Apply -Scope global -AgentProfile minimal-global -CodexHome $globalCodexHome -AgentsHome $globalAgentsHome | Out-Null

$minimalAgentsPath = Join-Path $globalCodexHome "agents"
$minimalAgentCount = (Get-ChildItem -LiteralPath $minimalAgentsPath -Filter *.toml).Count
Assert-Equal 13 $minimalAgentCount "minimal-global should install 13 agent files"
Assert-True (Test-Path -LiteralPath (Join-Path $globalCodexHome "superpowers\README.md")) "global apply should install the bundled superpowers tree"
Assert-True (Test-Path -LiteralPath (Join-Path $globalAgentsHome "skills\superpowers")) "global apply should create a skills junction"

$allRoot = Join-Path $testRoot "all-subagents-install"
$allCodexHome = Join-Path $allRoot ".codex"
$allAgentsHome = Join-Path $allRoot ".agents"
& powershell -ExecutionPolicy Bypass -File $bootstrapPath -Apply -Scope global -AgentProfile all-subagents -CodexHome $allCodexHome -AgentsHome $allAgentsHome | Out-Null

$allAgentsPath = Join-Path $allCodexHome "agents"
$allAgentCount = (Get-ChildItem -LiteralPath $allAgentsPath -Filter *.toml).Count
Assert-True ($allAgentCount -ge 100) "all-subagents should install the full Codex subagent collection"

$projectRoot = Join-Path $testRoot "project-install"
& powershell -ExecutionPolicy Bypass -File $bootstrapPath -Apply -Scope project -AgentProfile minimal-global -ProjectRoot $projectRoot | Out-Null

Assert-True (Test-Path -LiteralPath (Join-Path $projectRoot ".codex\agents")) "project apply should create project-scoped agents"
Assert-True (Test-Path -LiteralPath (Join-Path $projectRoot ".codex\superpowers\README.md")) "project apply should stage the bundled superpowers tree"
Assert-True (Test-Path -LiteralPath (Join-Path $projectRoot ".agents\skills\superpowers")) "project apply should create a local skills junction"

Write-Output "PASS"
