# Superpowers Execution Profile

This profile is for teams that want to pair this repository with Superpowers using a clean split:

- Superpowers owns approval, planning, decomposition, debugging method, verification, and review.
- These Codex subagents own scoped implementation work.

## Selection Rules

Included by default:

- `workspace-write` agents that directly implement code, tooling, integration, or runtime behavior
- domain specialists that are still execution-focused rather than review-focused

Excluded by default:

- orchestration and delegation agents
- review, audit, and verification agents
- research and documentation-verification agents
- product, business, and planning agents
- read-only design roles that overlap with Superpowers approval flow

Targeted exception:

- `minimal-global` intentionally includes `quant-analyst` and `data-scientist` because stock-quant work often needs domain analysis and statistical validation tightly coupled to implementation, even when Superpowers still owns final approval

## Profiles

### `minimal-global`

Recommended global default when you want low noise plus a balanced stock-quant workflow.

- `fullstack-developer`
- `ui-fixer`
- `python-pro`
- `typescript-pro`
- `docker-expert`
- `ai-engineer`
- `data-engineer`
- `data-scientist`
- `build-engineer`
- `mcp-developer`
- `refactoring-specialist`
- `tooling-engineer`
- `quant-analyst`

Why this set:

- it keeps the global pool compact for normal coding work
- it preserves one strong quant-research agent (`quant-analyst`)
- it adds data-pipeline and statistical-analysis support for stock workflows
- it avoids dragging product, review, orchestration, and generic business roles back into global scope

### `starter`

A compact execution-only set for general product and platform work:

- `backend-developer`
- `frontend-developer`
- `fullstack-developer`
- `ui-fixer`
- `python-pro`
- `typescript-pro`
- `deployment-engineer`
- `devops-engineer`
- `docker-expert`
- `ai-engineer`
- `build-engineer`
- `cli-developer`
- `dependency-manager`
- `mcp-developer`
- `refactoring-specialist`
- `tooling-engineer`

### `full-execution`

A larger execution-layer set that keeps implementation specialists while still excluding most overlap with Superpowers:

- core implementation agents from `01-core-development`
- all `workspace-write` language specialists from `02-language-specialists`
- implementation-oriented infra agents from `03-infrastructure`
- implementation-oriented AI and data agents from `05-data-ai`
- implementation-oriented developer-experience agents from `06-developer-experience`
- implementation-oriented domain agents from `07-specialized-domains`
- `wordpress-master` from `08-business-product`

### `all-subagents`

Installs every `.toml` agent shipped in `categories/`.

Use this when you want maximum choice and are comfortable with a larger global or project agent pool.

## Intentionally Excluded

These groups are better owned by Superpowers in this pairing model:

- `categories/09-meta-orchestration`
- `categories/10-research-analysis`
- `categories/04-quality-security`

These individual agents are also left out by default because they pull back toward approval, review, or doc synthesis.

`minimal-global` is the explicit exception for `quant-analyst` and `data-scientist`:

- `categories/01-core-development/api-designer.toml`
- `categories/01-core-development/code-mapper.toml`
- `categories/01-core-development/graphql-architect.toml`
- `categories/01-core-development/microservices-architect.toml`
- `categories/01-core-development/ui-designer.toml`
- `categories/03-infrastructure/cloud-architect.toml`
- `categories/03-infrastructure/devops-incident-responder.toml`
- `categories/03-infrastructure/incident-responder.toml`
- `categories/03-infrastructure/platform-engineer.toml`
- `categories/03-infrastructure/security-engineer.toml`
- `categories/03-infrastructure/sre-engineer.toml`
- `categories/04-quality-security/browser-debugger.toml`
- `categories/04-quality-security/test-automator.toml`
- `categories/05-data-ai/data-analyst.toml`
- `categories/05-data-ai/llm-architect.toml`
- `categories/05-data-ai/prompt-engineer.toml`
- `categories/06-developer-experience/documentation-engineer.toml`
- `categories/06-developer-experience/dx-optimizer.toml`
- `categories/06-developer-experience/git-workflow-manager.toml`
- `categories/07-specialized-domains/api-documenter.toml`
- `categories/07-specialized-domains/risk-manager.toml`
- `categories/07-specialized-domains/seo-specialist.toml`
- most of `categories/08-business-product`

## Install

Run the bundled installer from the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\profiles\superpowers-execution\install.ps1 -Profile starter
```

Install the recommended compact global profile and prune previously managed extras:

```powershell
powershell -ExecutionPolicy Bypass -File .\profiles\superpowers-execution\install.ps1 -Profile minimal-global -Destination $HOME\.codex\agents -PruneManaged
```

Install into a custom target directory:

```powershell
powershell -ExecutionPolicy Bypass -File .\profiles\superpowers-execution\install.ps1 -Profile full-execution -Destination .\.codex\agents
```

Install every bundled subagent:

```powershell
powershell -ExecutionPolicy Bypass -File .\profiles\superpowers-execution\install.ps1 -Profile all-subagents -Destination .\.codex\agents -PruneManaged
```

Preview a profile without copying files:

```powershell
powershell -ExecutionPolicy Bypass -File .\profiles\superpowers-execution\install.ps1 -Profile starter -ListOnly
```

## Notes

- Use `minimal-global` for your global install if you want a quiet everyday pool.
- Start with `starter` for project-scoped use unless you actively want quant support or many stack-specific agents available.
- `full-execution` is intentionally broad; use it when you want the execution layer to cover many languages and domains without adding orchestration or review roles.
- `all-subagents` keeps the repository fully available when you want maximum optionality instead of curation.
- If your project has a narrow stack, it is still better to trim this profile further than to install everything.
- `-PruneManaged` removes only agent filenames managed by these profiles that are not part of the selected profile. It is the safest way to switch between profile sizes without wiping unrelated files.
- When using `bootstrap/bootstrap.ps1`, `global` scope is the verified Codex-native discovery path. `project` scope is useful for portable repo staging, but you should validate harness-specific discovery behavior in your environment.
