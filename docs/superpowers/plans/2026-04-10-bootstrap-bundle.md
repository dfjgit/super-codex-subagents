# Superpowers Bundle Bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Turn this repository into a self-contained bootstrap bundle that can install Superpowers plus the full Codex subagent collection, while defaulting to the `minimal-global` execution profile.

**Architecture:** Add a repo-local `bundle/superpowers/` snapshot, a unified bootstrap script under `bootstrap/`, and a small PowerShell test harness that verifies preview, manifest generation, full-subagent install selection, and non-destructive profile switching. Reuse the existing execution profile installer for subagent copying and make bootstrap default to preview mode unless `-Apply` is passed.

**Tech Stack:** PowerShell 5.1 scripts, Markdown docs, Codex `.toml` agents, filesystem copy/manifest logic

---

### Task 1: Add failing bootstrap tests

**Files:**
- Create: `tests/bootstrap/run.ps1`
- Create: `tests/bootstrap/TestHelpers.ps1`

- [ ] **Step 1: Write the failing test harness**

```powershell
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

. "$PSScriptRoot\TestHelpers.ps1"

$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$bootstrapPath = Join-Path $repoRoot "bootstrap\bootstrap.ps1"

Assert-True (Test-Path -LiteralPath $bootstrapPath) "bootstrap.ps1 should exist"
```

- [ ] **Step 2: Run test to verify it fails**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\bootstrap\run.ps1`
Expected: FAIL because `bootstrap\bootstrap.ps1` does not exist yet

- [ ] **Step 3: Extend the failing tests for preview and install behavior**

```powershell
$previewRoot = Join-Path $env:TEMP "codex-bootstrap-preview"
Remove-Item -LiteralPath $previewRoot -Recurse -Force -ErrorAction SilentlyContinue

$previewOutput = & powershell -ExecutionPolicy Bypass -File $bootstrapPath -Scope global -AgentProfile minimal-global
Assert-Match $previewOutput "Preview" "bootstrap should default to preview mode"

$installRoot = Join-Path $env:TEMP "codex-bootstrap-install"
Remove-Item -LiteralPath $installRoot -Recurse -Force -ErrorAction SilentlyContinue

& powershell -ExecutionPolicy Bypass -File $bootstrapPath -Apply -Scope global -AgentProfile all-subagents -CodexHome $installRoot

$agentCount = (Get-ChildItem -LiteralPath (Join-Path $installRoot "agents") -Filter *.toml).Count
Assert-True ($agentCount -ge 100) "all-subagents profile should install the full agent collection"
```

- [ ] **Step 4: Run test to verify it still fails for the expected missing behavior**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\bootstrap\run.ps1`
Expected: FAIL because preview output and bootstrap installation behavior do not exist yet

- [ ] **Step 5: Commit**

```bash
git add tests/bootstrap/run.ps1 tests/bootstrap/TestHelpers.ps1
git commit -m "test: add failing bootstrap harness"
```

### Task 2: Bundle Superpowers into the repository

**Files:**
- Create: `bundle/superpowers/**`
- Create: `bundle/README.md`

- [ ] **Step 1: Copy the validated Superpowers source tree into the repository bundle**

```powershell
$source = "C:\Users\Administrator\.codex\superpowers"
$target = ".\bundle\superpowers"
New-Item -ItemType Directory -Force -Path ".\bundle" | Out-Null
Copy-Item -LiteralPath $source -Destination $target -Recurse -Force
```

- [ ] **Step 2: Add bundle documentation**

```markdown
# Bundle Contents

This directory contains the self-contained Superpowers snapshot used by `bootstrap/bootstrap.ps1`.
```

- [ ] **Step 3: Run a direct filesystem check**

Run: `powershell -Command "(Get-ChildItem -LiteralPath .\bundle\superpowers -Recurse -File | Measure-Object).Count"`
Expected: file count greater than 100

- [ ] **Step 4: Commit**

```bash
git add bundle
git commit -m "feat: bundle superpowers snapshot"
```

### Task 3: Implement the unified bootstrap script

**Files:**
- Create: `bootstrap/bootstrap.ps1`
- Modify: `profiles/superpowers-execution/install.ps1`

- [ ] **Step 1: Write the bootstrap skeleton with preview-first behavior**

```powershell
param(
    [ValidateSet("global", "project")]
    [string]$Scope = "global",
    [ValidateSet("minimal-global", "starter", "full-execution", "all-subagents")]
    [string]$AgentProfile = "minimal-global",
    [switch]$Apply
)
```

- [ ] **Step 2: Add codex-home path resolution, backup, and bundle copy helpers**

```powershell
function Resolve-CodexHome {
    param([string]$Scope, [string]$RepoRoot, [string]$CodexHome)
}

function Backup-ManagedPath {
    param([string]$Path)
}
```

- [ ] **Step 3: Add Superpowers installation and agent-profile install calls**

```powershell
& $profileInstaller -Profile $resolvedProfile -Destination $agentDestination -PruneManaged
Copy-Item -LiteralPath $superpowersSource -Destination $superpowersDestination -Recurse -Force
```

- [ ] **Step 4: Add an `all-subagents` mode**

```powershell
$allAgents = Get-ChildItem -LiteralPath (Join-Path $repoRoot "categories") -Recurse -Filter *.toml
```

- [ ] **Step 5: Run tests and verify they now pass**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\bootstrap\run.ps1`
Expected: PASS with preview-mode and install checks succeeding

- [ ] **Step 6: Commit**

```bash
git add bootstrap/bootstrap.ps1 profiles/superpowers-execution/install.ps1 tests/bootstrap/run.ps1
git commit -m "feat: add unified bootstrap installer"
```

### Task 4: Document the one-command setup flow

**Files:**
- Modify: `README.md`
- Modify: `profiles/superpowers-execution/README.md`
- Modify: `profiles/superpowers-execution/dispatch-guide.md`

- [ ] **Step 1: Add a top-level bootstrap section**

```markdown
## One-Command Bootstrap

Run `powershell -ExecutionPolicy Bypass -File .\bootstrap\bootstrap.ps1` to preview the default install.
```

- [ ] **Step 2: Document safety defaults and profile choices**

```markdown
- Preview-only by default
- `-Apply` required for changes
- `minimal-global` is the default profile
- `all-subagents` installs the full collection
```

- [ ] **Step 3: Run a documentation sanity check**

Run: `powershell -Command "Get-Content .\README.md -TotalCount 80"`
Expected: bootstrap instructions visible near the installation section

- [ ] **Step 4: Commit**

```bash
git add README.md profiles/superpowers-execution/README.md profiles/superpowers-execution/dispatch-guide.md
git commit -m "docs: add bootstrap setup guidance"
```

### Task 5: Verify global and project install flows

**Files:**
- Modify: `tests/bootstrap/run.ps1`

- [ ] **Step 1: Extend tests to cover both scope modes**

```powershell
& powershell -ExecutionPolicy Bypass -File $bootstrapPath -Apply -Scope project -AgentProfile minimal-global -ProjectRoot $installRoot
Assert-True (Test-Path -LiteralPath (Join-Path $installRoot ".codex\agents")) "project scope should create .codex/agents"
```

- [ ] **Step 2: Run the full verification harness**

Run: `powershell -ExecutionPolicy Bypass -File .\tests\bootstrap\run.ps1`
Expected: PASS

- [ ] **Step 3: Manual smoke-check the default preview command**

Run: `powershell -ExecutionPolicy Bypass -File .\bootstrap\bootstrap.ps1`
Expected: preview summary only, no filesystem changes

- [ ] **Step 4: Commit**

```bash
git add tests/bootstrap/run.ps1
git commit -m "test: verify global and project bootstrap flows"
```
