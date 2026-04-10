# Superpowers Dispatch Guide

This guide assumes:

- Superpowers is the approval, planning, verification, and review layer
- the global execution pool is `minimal-global`
- subagents are dispatched only for bounded implementation or domain-analysis tasks

If you switch to `all-subagents`, treat this guide as the default baseline routing rather than an exhaustive map of every available role.

## Core Rule

Default to the narrowest execution agent that can finish the task without pulling product, review, or orchestration responsibilities down from Superpowers.

If the task sounds like approval, scoping, decomposition, prioritization, risk sign-off, debugging method selection, or final review, keep it in Superpowers.

## Default Routing

- `fullstack-developer`
  - Use for ordinary feature work, full-path bug fixes, and small end-to-end changes that touch UI plus server behavior.
- `ui-fixer`
  - Use for already-reproduced UI defects where the goal is the smallest safe patch.
- `python-pro`
  - Use for Python strategy code, backtests, research scripts, data-processing jobs, notebook-adjacent logic moved into real modules, and automation around quant workflows.
- `typescript-pro`
  - Use for TypeScript and JavaScript application work when the task is code-heavy but not broad enough to need `fullstack-developer`.
- `docker-expert`
  - Use for Dockerfiles, image size/runtime behavior, local container debugging, and containerized research/runtime environments.
- `ai-engineer`
  - Use for model-backed signals, agent flows, structured-output pipelines, retrieval/tool orchestration, or evaluation hooks around AI features.
- `data-engineer`
  - Use for market-data ingestion, ETL, factor pipelines, warehouse tables, schema contracts, replay safety, and backfill logic.
- `data-scientist`
  - Use for statistical validation, feature analysis, experiment interpretation, regime comparisons, leakage checks, and deciding whether a measured signal is believable.
- `build-engineer`
  - Use for broken builds, dependency graph issues, compiler/bundler failures, and CI stabilization.
- `mcp-developer`
  - Use for MCP servers, tool schemas, capability wiring, and protocol-aware integrations.
- `refactoring-specialist`
  - Use for behavior-preserving structural cleanup where the task is explicitly about code shape, seams, or maintainability.
- `tooling-engineer`
  - Use for internal scripts, CLI helpers, automation glue, and developer workflow utilities.
- `quant-analyst`
  - Use for stock-strategy logic review, backtest design, execution assumptions, slippage/liquidity realism, sensitivity analysis, and risk-adjusted interpretation of results.

## Stock Quant Routing

- Strategy idea, factor logic, backtest validity, overfitting risk:
  - dispatch `quant-analyst`
- Statistical confidence, sample quality, feature usefulness, regime split interpretation:
  - dispatch `data-scientist`
- Market-data pipelines, factor computation jobs, dataset refresh, replay/backfill correctness:
  - dispatch `data-engineer`
- Python implementation of strategy engines, backtests, connectors, or execution scripts:
  - dispatch `python-pro`
- End-to-end quant feature touching app plus services:
  - dispatch `fullstack-developer`
- AI-assisted research or model-backed alpha/signal workflow:
  - dispatch `ai-engineer`

## Keep In Superpowers

Do not dispatch these responsibilities to the execution pool by default:

- choosing the overall plan
- deciding which agents to split work across
- final code review or acceptance
- policy, compliance, or product sign-off
- broad risk sign-off for whether a strategy should ship
- generic research tasks with no immediate implementation boundary

## Useful Pairings

- `quant-analyst` + `python-pro`
  - when strategy reasoning and Python implementation need to move together without mixing them into one vague prompt
- `data-engineer` + `data-scientist`
  - when both pipeline correctness and statistical interpretation matter
- `fullstack-developer` + `ui-fixer`
  - when a broad feature includes one already-isolated UI regression
- `ai-engineer` + `data-engineer`
  - when model behavior depends on ingestion, feature freshness, or retrieval inputs

## Escalation Hints

- If a task starts as implementation but turns into scoping or sign-off, bounce it back to Superpowers.
- If one execution agent starts producing review language instead of concrete work, narrow the prompt and re-dispatch.
- If multiple agents are needed, Superpowers should own the split; execution agents should stay bounded.
