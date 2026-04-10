param(
    [ValidateSet("starter", "minimal-global", "full-execution", "all-subagents")]
    [string]$Profile = "starter",

    [string]$Destination = ".codex/agents",

    [switch]$ListOnly,

    [switch]$PruneManaged
)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$repoRoot = Resolve-Path (Join-Path $scriptDir "..\..")
$manifestFileName = ".superpowers-execution-profile.json"

if ([System.IO.Path]::IsPathRooted($Destination)) {
    $destinationPath = $Destination
}
else {
    $destinationPath = Join-Path $repoRoot $Destination
}

$starterAgents = @(
    "categories/01-core-development/backend-developer.toml"
    "categories/01-core-development/frontend-developer.toml"
    "categories/01-core-development/fullstack-developer.toml"
    "categories/01-core-development/ui-fixer.toml"
    "categories/02-language-specialists/python-pro.toml"
    "categories/02-language-specialists/typescript-pro.toml"
    "categories/03-infrastructure/deployment-engineer.toml"
    "categories/03-infrastructure/devops-engineer.toml"
    "categories/03-infrastructure/docker-expert.toml"
    "categories/05-data-ai/ai-engineer.toml"
    "categories/06-developer-experience/build-engineer.toml"
    "categories/06-developer-experience/cli-developer.toml"
    "categories/06-developer-experience/dependency-manager.toml"
    "categories/06-developer-experience/mcp-developer.toml"
    "categories/06-developer-experience/refactoring-specialist.toml"
    "categories/06-developer-experience/tooling-engineer.toml"
)

$minimalGlobalAgents = @(
    "categories/01-core-development/fullstack-developer.toml"
    "categories/01-core-development/ui-fixer.toml"
    "categories/02-language-specialists/python-pro.toml"
    "categories/02-language-specialists/typescript-pro.toml"
    "categories/03-infrastructure/docker-expert.toml"
    "categories/05-data-ai/ai-engineer.toml"
    "categories/05-data-ai/data-engineer.toml"
    "categories/05-data-ai/data-scientist.toml"
    "categories/06-developer-experience/build-engineer.toml"
    "categories/06-developer-experience/mcp-developer.toml"
    "categories/06-developer-experience/refactoring-specialist.toml"
    "categories/06-developer-experience/tooling-engineer.toml"
    "categories/07-specialized-domains/quant-analyst.toml"
)

$fullExecutionAgents = @(
    "categories/01-core-development/backend-developer.toml"
    "categories/01-core-development/electron-pro.toml"
    "categories/01-core-development/frontend-developer.toml"
    "categories/01-core-development/fullstack-developer.toml"
    "categories/01-core-development/mobile-developer.toml"
    "categories/01-core-development/ui-fixer.toml"
    "categories/01-core-development/websocket-engineer.toml"
    "categories/02-language-specialists/angular-architect.toml"
    "categories/02-language-specialists/cpp-pro.toml"
    "categories/02-language-specialists/csharp-developer.toml"
    "categories/02-language-specialists/django-developer.toml"
    "categories/02-language-specialists/dotnet-core-expert.toml"
    "categories/02-language-specialists/dotnet-framework-4.8-expert.toml"
    "categories/02-language-specialists/elixir-expert.toml"
    "categories/02-language-specialists/erlang-expert.toml"
    "categories/02-language-specialists/flutter-expert.toml"
    "categories/02-language-specialists/golang-pro.toml"
    "categories/02-language-specialists/java-architect.toml"
    "categories/02-language-specialists/javascript-pro.toml"
    "categories/02-language-specialists/kotlin-specialist.toml"
    "categories/02-language-specialists/laravel-specialist.toml"
    "categories/02-language-specialists/nextjs-developer.toml"
    "categories/02-language-specialists/php-pro.toml"
    "categories/02-language-specialists/powershell-5.1-expert.toml"
    "categories/02-language-specialists/powershell-7-expert.toml"
    "categories/02-language-specialists/python-pro.toml"
    "categories/02-language-specialists/rails-expert.toml"
    "categories/02-language-specialists/react-specialist.toml"
    "categories/02-language-specialists/rust-engineer.toml"
    "categories/02-language-specialists/spring-boot-engineer.toml"
    "categories/02-language-specialists/swift-expert.toml"
    "categories/02-language-specialists/typescript-pro.toml"
    "categories/02-language-specialists/vue-expert.toml"
    "categories/03-infrastructure/deployment-engineer.toml"
    "categories/03-infrastructure/devops-engineer.toml"
    "categories/03-infrastructure/docker-expert.toml"
    "categories/05-data-ai/ai-engineer.toml"
    "categories/05-data-ai/data-engineer.toml"
    "categories/05-data-ai/machine-learning-engineer.toml"
    "categories/05-data-ai/ml-engineer.toml"
    "categories/05-data-ai/mlops-engineer.toml"
    "categories/05-data-ai/nlp-engineer.toml"
    "categories/06-developer-experience/build-engineer.toml"
    "categories/06-developer-experience/cli-developer.toml"
    "categories/06-developer-experience/dependency-manager.toml"
    "categories/06-developer-experience/mcp-developer.toml"
    "categories/06-developer-experience/powershell-module-architect.toml"
    "categories/06-developer-experience/powershell-ui-architect.toml"
    "categories/06-developer-experience/refactoring-specialist.toml"
    "categories/06-developer-experience/slack-expert.toml"
    "categories/06-developer-experience/tooling-engineer.toml"
    "categories/07-specialized-domains/blockchain-developer.toml"
    "categories/07-specialized-domains/embedded-systems.toml"
    "categories/07-specialized-domains/fintech-engineer.toml"
    "categories/07-specialized-domains/game-developer.toml"
    "categories/07-specialized-domains/iot-engineer.toml"
    "categories/07-specialized-domains/mobile-app-developer.toml"
    "categories/07-specialized-domains/payment-integration.toml"
    "categories/08-business-product/wordpress-master.toml"
)

$allSubagents = Get-ChildItem -LiteralPath (Join-Path $repoRoot "categories") -Recurse -Filter *.toml |
    ForEach-Object {
        $_.FullName.Substring($repoRoot.Path.Length + 1).Replace("\", "/")
    }

$profileMap = @{
    "starter" = $starterAgents
    "minimal-global" = $minimalGlobalAgents
    "full-execution" = $fullExecutionAgents
    "all-subagents" = $allSubagents
}

switch ($Profile) {
    "starter" {
        $selectedAgents = $starterAgents
    }
    "minimal-global" {
        $selectedAgents = $minimalGlobalAgents
    }
    "full-execution" {
        $selectedAgents = $fullExecutionAgents
    }
    "all-subagents" {
        $selectedAgents = $allSubagents
    }
}

$selectedAgents = $selectedAgents | Sort-Object -Unique
$selectedAgentNames = $selectedAgents | ForEach-Object { [System.IO.Path]::GetFileName($_) } | Sort-Object -Unique
$allManagedAgentNames = $profileMap.Values | ForEach-Object { $_ } | ForEach-Object { [System.IO.Path]::GetFileName($_) } | Sort-Object -Unique

if ($ListOnly) {
    Write-Host "Profile '$Profile' contains $($selectedAgents.Count) agent files:"
    $selectedAgents | ForEach-Object { Write-Host " - $($_)" }
    exit 0
}

New-Item -ItemType Directory -Force -Path $destinationPath | Out-Null

$manifestPath = Join-Path $destinationPath $manifestFileName
$copiedAgents = @()
$removedAgents = @()

if ($PruneManaged) {
    foreach ($agentName in $allManagedAgentNames) {
        if ($selectedAgentNames -contains $agentName) {
            continue
        }

        $existingPath = Join-Path $destinationPath $agentName

        if (Test-Path -LiteralPath $existingPath) {
            Remove-Item -LiteralPath $existingPath -Force
            $removedAgents += $existingPath
        }
    }
}

foreach ($relativePath in $selectedAgents) {
    $sourcePath = Join-Path $repoRoot $relativePath

    if (-not (Test-Path -LiteralPath $sourcePath)) {
        throw "Missing agent file: $relativePath"
    }

    $targetPath = Join-Path $destinationPath ([System.IO.Path]::GetFileName($relativePath))
    Copy-Item -LiteralPath $sourcePath -Destination $targetPath -Force
    $copiedAgents += $targetPath
}

$manifest = [ordered]@{
    profile = $Profile
    installedAt = (Get-Date).ToString("o")
    agents = $selectedAgentNames
}
$manifest | ConvertTo-Json | Set-Content -LiteralPath $manifestPath

Write-Host "Installed profile '$Profile' into '$destinationPath'."
if ($PruneManaged) {
    Write-Host "Removed $($removedAgents.Count) previously managed agent files not in this profile."
}
Write-Host "Copied $($copiedAgents.Count) agent files:"
$copiedAgents | Sort-Object | ForEach-Object { Write-Host " - $($_)" }
