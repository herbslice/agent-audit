# agent-audit

Portable audit tools and guidance for reviewing OpenClaw agents, workspaces, and fleet configuration.

## What this is

This repo has two parts:

1. `audit-tools/` — portable scripts and prompts for collecting and analyzing OpenClaw fleet data
2. `agent-audit-guide.md` — a deeper guide for manual or agent-led audits of configuration, memory, personality files, and token efficiency

## Quick start

### Fast fleet audit

```bash
bash audit-tools/collect.sh > audit-data.txt
```

Then give these two files to your preferred LLM:
- `audit-tools/ANALYZE.md`
- `audit-data.txt`

Ask it to produce the audit report.

### Deeper manual audit

Read and follow:
- `agent-audit-guide.md`

Use this when you want a more opinionated, detailed review of a specific agent or workspace.

## Repo structure

- `README.md` — project overview and usage
- `agent-audit-guide.md` — manual audit framework
- `audit-tools/collect.sh` — data collector
- `audit-tools/ANALYZE.md` — analysis prompt
- `audit-tools/README.md` — audit-tools usage notes
- `examples/` — sample inputs and outputs

## What it checks

- token usage by agent
- model assignments and fallbacks
- memory search and hook configuration
- workspace and memory health
- SOUL.md and personality-file completeness
- context overhead and file bloat
- large workspaces and oversized files

## Platform support

- macOS
- Linux

## What this is not

- not a one-command remediation tool
- not a full OpenClaw plugin
- not a replacement for human judgment

## Recommended workflow

1. run `collect.sh`
2. feed the output and `ANALYZE.md` to an LLM
3. review the report
4. use `agent-audit-guide.md` for deeper follow-up and remediation

## Notes

This repo is intentionally lightweight.
A good README and a simple runnable entrypoint are enough for this version.
If installation or integration friction becomes a real problem later, that can justify a packaged CLI or plugin.

## License

MIT
