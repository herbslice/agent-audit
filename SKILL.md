---
name: agent-audit
description: Audit OpenClaw agents, workspaces, and host-level usage. Use when reviewing agent configuration, memory search, hooks, compaction, heartbeat, personality files, MEMORY.md health, token efficiency, model assignments, provider configuration, fallback chains, or self-hosted inference usage. Supports multiple modes: (1) local workspace or single-agent audit, (2) same-host fleet audit, and (3) usage audit performed locally on the target host or optionally over SSH.
---

# Agent Audit

Choose the audit mode first, then use the matching workflow.

## Modes

### 1. Workspace / single-agent audit
Use this when the goal is to evaluate one agent or local workspace for:
- configuration quality
- memory search setup
- hooks, compaction, and heartbeat
- SOUL.md / IDENTITY.md / USER.md quality
- MEMORY.md size and quality
- context overhead and token efficiency

Primary file:
- `agent-audit-guide.md`

Primary collector:
- `audit-tools/collect.sh`

### 2. Same-host fleet audit
Use this when the goal is to compare multiple agents on the same OpenClaw host.

Focus on:
- token usage by agent
- file bloat across workspaces
- model mismatches
- memory health differences
- which agents need trimming or retiering first

Primary files:
- `agent-audit-guide.md`
- `audit-tools/ANALYZE.md`

Primary collector:
- `audit-tools/collect.sh`

### 3. Usage / cost audit
Use this when the goal is to inspect OpenClaw usage and cost drivers on the target host, either locally or optionally over SSH, for:
- token usage
- model assignment
- provider configuration
- fallback resilience
- self-hosted provider fit
- cost optimization opportunities

Primary files:
- `references/remote-usage-audit.md`
- `references/model-tiers.md`
- `references/self-hosted-providers.md`
- `.env.example` for optional SSH environment variables

Primary collector:
- `audit-tools/collect-usage.sh`

## Core rules

- Keep the audit practical and decision-oriented.
- Prefer the smallest set of findings that explains the biggest problems.
- Distinguish local workspace health from remote provider/cost configuration.
- Do not recommend model downgrades blindly; match the tier to the work.
- Do not recommend self-hosted inference unless it is stable and appropriate.
- Only apply config changes after explicit approval.

## Typical workflow

1. Choose the mode.
2. Collect data with the matching script or manual checks.
3. Read the matching reference files.
4. Identify the highest-impact problems.
5. Produce a concise report with ranked recommendations.
6. If requested, prepare exact config or file changes.

## Reporting priorities

Prefer to answer:
1. what is wrong
2. why it matters
3. what to change first
4. what savings or quality improvement to expect

## Reference map

- `agent-audit-guide.md` — broad local/workspace audit guide
- `audit-tools/ANALYZE.md` — prompt contract for collected audit data
- `references/remote-usage-audit.md` — remote host audit workflow
- `references/model-tiers.md` — model cost and capability tiers
- `references/self-hosted-providers.md` — generic guidance for local/private inference tiers
- `references/known-hosts.md` — generic SSH host template
