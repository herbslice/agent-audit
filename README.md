# agent-audit

Portable audit tools and guidance for reviewing OpenClaw agents, workspaces, remote hosts, and fleet configuration.

## What this is

This repo has three primary audit modes:

1. **Workspace / agent audit** — review a single agent or workspace for configuration, memory, personality files, context efficiency, and workspace health
2. **Same-host fleet audit** — compare multiple agents on the same OpenClaw host
3. **Usage audit** — review token usage, model assignments, provider configuration, fallback resilience, and cost efficiency, either locally on the target host or over SSH

Supporting materials live in `audit-tools/` and `references/`.

## Quick start

### Workspace / agent audit

```bash
bash audit-tools/collect.sh > audit-data.txt
```

Then give these two files to your preferred LLM:
- `audit-tools/ANALYZE.md`
- `audit-data.txt`

Ask it to produce the audit report.

For a deeper manual review, read:
- `agent-audit-guide.md`

### Usage audit

If you are auditing your own machine, run:

```bash
bash audit-tools/collect-usage.sh
```

If you are auditing a remote machine over SSH, run:

```bash
source .env 2>/dev/null || true
ssh -i "${AUDIT_SSH_KEY:-~/.ssh/your_audit_key}" ${AUDIT_SSH_USER:+${AUDIT_SSH_USER}@}${AUDIT_SSH_HOST:-<host>} 'bash -s' < audit-tools/collect-usage.sh
```

Then use:
- `references/remote-usage-audit.md`
- `references/model-tiers.md`
- `references/self-hosted-providers.md`

Use this mode when the question is about token spend, model tiers, fallback configuration, provider setup, or cost optimization.

## Repo structure

- `README.md` — project overview and usage
- `agent-audit-guide.md` — manual workspace/agent audit framework
- `audit-tools/collect.sh` — local or same-host collector
- `audit-tools/collect-usage.sh` — remote usage/config collector
- `audit-tools/ANALYZE.md` — analysis prompt for collected audit data
- `audit-tools/README.md` — audit-tools usage notes
- `references/` — supporting references for usage, model/provider review, and self-hosted inference
- `.env.example` — optional environment variables for remote SSH audits
- `examples/` — sample inputs and outputs

## What it checks

- token usage by agent
- model assignments and fallbacks
- provider configuration and resilience
- memory search and hook configuration
- workspace and memory health
- SOUL.md and personality-file completeness
- context overhead and file bloat
- large workspaces and oversized files
- self-hosted provider fit and stability considerations

## Platform support

- macOS
- Linux

## What this is not

- not a one-command remediation tool
- not a full OpenClaw plugin
- not a replacement for human judgment

## Recommended workflow

1. choose the audit mode
2. collect the relevant data
3. feed collected data and supporting references to an LLM if needed
4. review the report
5. use `agent-audit-guide.md` or the remote-usage references for deeper remediation

## Notes

This repo is intentionally lightweight.
A good README and a simple runnable entrypoint are enough for this version.
If installation or integration friction becomes a real problem later, that can justify a packaged CLI or plugin.

## License

MIT
