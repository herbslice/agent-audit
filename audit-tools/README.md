# OpenClaw Agent Fleet Audit Tools

A portable audit package for diagnosing performance and configuration issues across any OpenClaw agent fleet.

## Quick Start

### 1. Collect data
Run the collection script on the machine running OpenClaw:
```bash
bash collect.sh > audit-data.txt
```

### 2. Analyze
Give `audit-data.txt` and `ANALYZE.md` to any AI agent (ChatGPT, Claude, your own OpenClaw agent, etc.) with the prompt:

> "Here is the analysis prompt and the collected data from an OpenClaw fleet. Please produce the audit report."

The agent will produce a structured report with findings and prioritized recommendations.

### 3. Act
Follow the recommendations in priority order: 🔴 Critical → 🟡 Important → 🟢 Nice to Have.

## Files

| File | Purpose |
|------|---------|
| `README.md` | You're reading it |
| `collect.sh` | Data collection script — runs on the target machine |
| `ANALYZE.md` | Analysis prompt — give this + collected data to any AI |

## Requirements

- **collect.sh:** bash, python3, a working OpenClaw installation
- **Analysis:** Any LLM (Claude, GPT, local model, or an OpenClaw agent)

## What It Checks

- Token usage per agent (input, output, cache, models used)
- Session log sizes and largest sessions
- Model configuration and fallback chains
- Memory search, hooks, compaction, heartbeat settings
- MEMORY.md health (missing, bloated, stale)
- AGENTS.md size (context cost per session)
- Personality file completeness and quality (SOUL.md, IDENTITY.md, USER.md)
- Workspace disk usage and large files
- SOUL.md content review (honesty, conscience, purpose)

## Works On

- macOS (Apple Silicon and Intel)
- Linux (any distro)
- Any OpenClaw version with the standard directory layout
