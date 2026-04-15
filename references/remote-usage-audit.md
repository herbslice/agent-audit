# Remote Usage Audit

Use this mode when auditing OpenClaw token usage, model assignment, provider configuration, fallback resilience, and cost efficiency on a target host. It can be run locally on that host or optionally over SSH.

## Purpose

Answer questions like:
- Which agent is consuming the most tokens?
- Which models are driving cost?
- Are model tiers appropriate for the actual workload?
- Are fallback providers configured?
- Should a self-hosted provider be added or re-assigned?

## Workflow

### 1. Choose execution mode

#### Local on target host

```bash
bash audit-tools/collect-usage.sh
```

#### Over SSH

```bash
source .env 2>/dev/null || true
ssh -i "${AUDIT_SSH_KEY:-~/.ssh/your_audit_key}" ${AUDIT_SSH_USER:+${AUDIT_SSH_USER}@}${AUDIT_SSH_HOST:-<host>} 'echo ok'
ssh -i "${AUDIT_SSH_KEY:-~/.ssh/your_audit_key}" ${AUDIT_SSH_USER:+${AUDIT_SSH_USER}@}${AUDIT_SSH_HOST:-<host>} 'bash -s' < audit-tools/collect-usage.sh
```

If necessary, fall back to manual collection:
- `~/.openclaw/openclaw.json`
- `~/.openclaw/agents/*/sessions/*.jsonl`
- `openclaw --version`
- recent session sizes and model usage patterns

### 3. Analyze usage

Look for:
- total usage by agent
- total usage by model
- largest recent sessions
- cache-read behavior if available
- mismatch between model tier and task complexity

### 4. Review provider configuration

Check:
- default model configuration
- per-agent overrides
- fallback chains
- configured providers
- whether a self-hosted provider exists and is healthy

See also:
- `model-tiers.md`
- `self-hosted-providers.md`

### 5. Recommend changes

Prioritize by impact:
1. wrong-model assignments
2. missing fallback chains
3. missing or misused self-hosted providers
4. avoidable context/caching waste

### 6. Apply only with approval

If config changes are needed:
- back up the remote `openclaw.json`
- prepare exact replacement snippets
- apply only after user approval

## Reporting format

Keep the report decision-oriented.

Include:
- biggest usage source
- biggest cost driver
- current provider/fallback situation
- recommended model changes
- recommended provider/fallback changes
- any stability concerns with self-hosted inference
