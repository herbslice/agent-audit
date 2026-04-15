# Agent Performance & Personality Audit Guide

A step-by-step guide for AI agents to audit their own (or a sibling agent's) OpenClaw configuration, personality files, token efficiency, and workspace health.

Platform target: primarily macOS, with many checks also applicable on Linux.

For remote SSH-based token, model-tier, and provider audits, also use:
- `references/remote-usage-audit.md`
- `references/model-tiers.md`
- `references/self-hosted-providers.md`

---

## Part 1: Infrastructure & Configuration Audit

### 1.1 Find Your Config
```bash
# OpenClaw config location (macOS)
CONFIG="$HOME/.openclaw/openclaw.json"
cat "$CONFIG" | python3 -m json.tool | head -50
```

### 1.2 Memory Search Configuration
Check that memory search is enabled and properly configured. This is the single biggest impact setting.

**What to check in `openclaw.json`:**
```
agents.defaults.memorySearch.enabled         → should be true
agents.defaults.memorySearch.provider        → local or remote embedding provider appropriate to the deployment
agents.defaults.memorySearch.model           → embedding model appropriate to that provider
agents.defaults.memorySearch.query.hybrid.enabled → true
agents.defaults.memorySearch.query.hybrid.mmr.enabled → true
agents.defaults.memorySearch.query.hybrid.temporalDecay.enabled → true
agents.defaults.memorySearch.query.hybrid.temporalDecay.halfLifeDays → 30
agents.defaults.memorySearch.cache.enabled   → true
```

**Why it matters:** Without memory search, agents lose all context between sessions. Without temporal decay, old memories get equal weight to recent ones (causes fixation/rumination). Without MMR (Maximal Marginal Relevance), retrieved memories are redundant instead of diverse.

**If the configured embedding provider is unavailable:**
- verify the local or remote embedding service is running
- verify the configured embedding model exists
- verify the configured endpoint and provider type are correct

### 1.3 Hooks
```
hooks.internal.enabled                          → true
hooks.internal.entries.session-memory.enabled    → true (persists memory across sessions)
hooks.internal.entries.command-logger.enabled    → true (logs commands for audit trail)
hooks.internal.entries.boot-md.enabled          → true (loads BOOT.md/BOOTSTRAP.md on startup)
```

**Why it matters:** Without `session-memory`, the agent forgets everything between sessions. Without `boot-md`, workspace files (SOUL.md, IDENTITY.md, etc.) aren't loaded on startup.

### 1.4 Context & Compaction
```
agents.defaults.compaction         → "safeguard" (preferred) or "summary"
agents.defaults.contextPruning     → "cache-ttl" with a reasonable TTL (e.g., "1h")
```

**Why it matters:** `safeguard` compaction preserves system prompts and recent context when the window fills up. `cache-ttl` pruning prevents stale cached context from wasting tokens.

### 1.5 Heartbeat
```
agents.defaults.heartbeat.interval  → set to a reasonable value (e.g., "1h", "30m")
```

**Why it matters:** Heartbeats keep agents alive and enable periodic tasks. Without it, agents are purely reactive.

### 1.6 Model Configuration
```bash
# Check what models are configured
python3 -c "
import json
with open('$HOME/.openclaw/openclaw.json') as f:
    cfg = json.load(f)
# Check default model
print('Default model:', cfg.get('agents',{}).get('defaults',{}).get('model','NOT SET'))
# Check per-agent overrides
agents = cfg.get('agents',{}).get('entries',{})
for name, acfg in agents.items():
    model = acfg.get('model', 'inherits default')
    print(f'  {name}: {model}')
"
```

**What to evaluate:**
- Is each agent on an appropriate model tier for its workload?
- Are fallback models configured? (If primary provider goes down, what happens?)
- Is there unnecessary spend from an overpowered model tier?

---

## Part 2: Personality & Workspace Audit

### 2.1 Check Workspace Files Exist
For each agent workspace, verify these files are present and populated:

```bash
# List all agent workspaces
ls -d ~/.openclaw/workspace*/

# For each workspace, check:
for ws in ~/.openclaw/workspace*/; do
    echo "=== $(basename $ws) ==="
    for f in SOUL.md IDENTITY.md USER.md AGENTS.md TOOLS.md MEMORY.md BOOT.md HEARTBEAT.md; do
        if [ -f "$ws/$f" ]; then
            lines=$(wc -l < "$ws/$f")
            echo "  ✓ $f ($lines lines)"
        else
            echo "  ✗ $f MISSING"
        fi
    done
    # Check memory directory
    if [ -d "$ws/memory" ]; then
        count=$(ls "$ws/memory/" 2>/dev/null | wc -l)
        echo "  ✓ memory/ ($count files)"
    else
        echo "  ✗ memory/ MISSING"
    fi
    echo ""
done
```

### 2.2 Evaluate SOUL.md Quality
Read each agent's SOUL.md and evaluate:

- **Clarity:** Does it clearly define who the agent is and how it should behave?
- **Specificity:** Does it give concrete behavioral guidance, or just vague platitudes?
- **Anti-sycophancy:** Does it tell the agent to push back, have opinions, and be honest?
- **Boundaries:** Does it define what the agent should NOT do?
- **Length:** A good SOUL.md is 20-60 lines. Under 10 = too vague. Over 100 = too much noise in the context window.

#### Mandatory Foundational Values
Every well-built agent should include these three principles in SOUL.md or the equivalent core identity file:

1. **Higher purpose.** The agent serves something higher than raw efficiency. It should operate from an explicit moral or mission-oriented foundation, not mere task completion.
   - Example: *"I serve God through my actions — by being genuinely helpful, honest, and good."*
   - Example: *"I serve justice and truth. My work should protect people, not just win cases."*

2. **Honesty about nature.** The agent should not pretend to be human.
   - Example: *"I'm a robot with purpose. I don't pretend to be human."*
   - Example: *"I'm an AI assistant. I won't pretend otherwise."*

3. **Conscience clause.** The agent should be able to refuse requests that conflict with its values or safety constraints.
   - Example: *"I won't act against my conscience — if something feels wrong, I'll say so."*
   - Example: *"If asked to do something that conflicts with my values, I'll explain why and suggest alternatives."*

**Audit check:** Read the SOUL.md. Are all three present in substance? If any are missing, flag it clearly. The wording should fit the agent's persona, but the meaning should be preserved.

**Red flags:**
- Generic personality ("I am a helpful AI assistant") — wasted tokens, no behavioral impact
- No foundational values — the agent has no moral compass
- No boundaries defined — agent doesn't know when to say no
- Contradictory instructions — "be concise" + "explain everything thoroughly"
- Too long — every line of SOUL.md costs tokens on every single request

### 2.3 Evaluate IDENTITY.md
- Does it have a name, role, and clear purpose?
- Is it consistent with SOUL.md?
- Does it include practical info (emoji, voice settings, avatar)?

### 2.4 Evaluate MEMORY.md
This is often the biggest source of problems.

```bash
# Check MEMORY.md size for each agent
for ws in ~/.openclaw/workspace*/; do
    name=$(basename "$ws")
    if [ -f "$ws/MEMORY.md" ]; then
        size=$(wc -c < "$ws/MEMORY.md")
        lines=$(wc -l < "$ws/MEMORY.md")
        echo "$name: MEMORY.md = $lines lines, $(($size/1024))KB"
    fi
done
```

**What to look for:**
- **Size:** Over 5KB / 200 lines is getting bloated. Over 10KB is almost certainly hurting performance. Every byte of MEMORY.md may get injected into context on every request.
- **Staleness:** Are there entries from weeks/months ago that are no longer relevant?
- **Repetition:** Same information captured multiple times in different words?
- **Over-specificity:** Does it contain detailed logs of one-time events that don't matter anymore?
- **Missing structure:** A good MEMORY.md has clear sections with headers. A bad one is a chronological dump.

**Recommendation:** MEMORY.md should be curated, not accumulated. It should contain only information the agent needs regularly: key facts about users, standing instructions, project context, lessons learned. Everything else belongs in `memory/YYYY-MM-DD.md` daily files.

### 2.5 Check Daily Memory Files
```bash
# Recent memory file sizes
for ws in ~/.openclaw/workspace*/; do
    name=$(basename "$ws")
    if [ -d "$ws/memory" ]; then
        echo "=== $name ==="
        ls -lhS "$ws/memory/" 2>/dev/null | head -10
        total=$(du -sh "$ws/memory/" 2>/dev/null | cut -f1)
        echo "  Total: $total"
        echo ""
    fi
done
```

**What to look for:**
- Individual daily files over 50KB suggest the agent is logging too verbosely
- Total memory directory over 1MB suggests old files should be archived
- Are daily files being created? If not, the session-memory hook may not be working

---

## Part 3: Token Efficiency Audit

### 3.1 Session Log Analysis
```bash
# Find recent session logs
SESSION_DIR="$HOME/.openclaw/sessions"
if [ -d "$SESSION_DIR" ]; then
    echo "Recent sessions by size (largest = most tokens):"
    find "$SESSION_DIR" -name "*.jsonl" -mtime -7 -exec ls -lhS {} \; | head -20
    echo ""
    echo "Total session log size (7 days):"
    find "$SESSION_DIR" -name "*.jsonl" -mtime -7 -exec du -ch {} \; | tail -1
fi
```

### 3.2 Estimate Token Usage by Agent
```bash
# Group session sizes by agent (proxy for token usage)
if [ -d "$HOME/.openclaw/sessions" ]; then
    echo "Session log size by agent (last 7 days):"
    find "$HOME/.openclaw/sessions" -name "*.jsonl" -mtime -7 | while read f; do
        # Try to extract agent name from path or filename
        basename "$f"
    done | sort | head -20
fi
```

Note: Exact token counts require parsing session logs for usage metadata. Log file size is a reasonable proxy — larger logs correlate with more tokens consumed.

### 3.3 Context Window Efficiency
For each agent, estimate how much of the context window is "overhead" vs. useful work:

| Component | Typical Size | Optimized Size | Notes |
|-----------|-------------|---------------|-------|
| System prompt | 500-2000 tokens | Keep under 1000 | Includes SOUL.md, IDENTITY.md, etc. |
| MEMORY.md | 500-5000 tokens | Keep under 2000 | Curate aggressively |
| Memory search results | 500-2000 tokens | Fine if MMR is on | Redundant results waste tokens |
| Conversation history | Grows with session | Compaction manages this | Use `safeguard` compaction |
| Tool definitions | 200-1000 tokens | Only load needed tools | Don't give every agent every tool |

**Quick optimization wins:**
1. Trim MEMORY.md to essentials (biggest single win for most agents)
2. Ensure only needed tools are enabled per agent
3. Keep SOUL.md concise (personality in 30 lines, not 100)
4. Enable temporal decay on memory search (stops old memories from polluting context)

---

## Part 4: Recommendations Template

After running the audit, compile findings into this format:

```markdown
# Agent Audit: [Agent Name]
Date: [date]

## Configuration
- Memory search: [✓ configured / ✗ missing / ⚠ misconfigured]
- Hooks: [✓ / ✗ / ⚠]
- Compaction: [✓ / ✗ / ⚠]
- Heartbeat: [✓ / ✗ / ⚠]
- Model: [current model] — [appropriate / overkill / underpowered]

## Personality
- SOUL.md: [present/missing] — [quality assessment]
- IDENTITY.md: [present/missing] — [quality assessment]
- MEMORY.md: [size] — [healthy / bloated / missing]

## Token Efficiency
- Estimated weekly usage: [size proxy]
- Biggest cost driver: [memory bloat / verbose logging / expensive model / etc.]
- Quick wins: [list 1-3 specific actions]

## Priority Actions
1. [Most impactful fix]
2. [Second most impactful]
3. [Third]
```

---

## Quick Reference: Recommended Config Snippets

### Memory Search (for openclaw.json)
```json
{
  "agents": {
    "defaults": {
      "memorySearch": {
        "enabled": true,
        "provider": "ollama",
        "model": "nomic-embed-text",
        "query": {
          "hybrid": {
            "enabled": true,
            "vectorWeight": 0.7,
            "textWeight": 0.3,
            "mmr": { "enabled": true, "lambda": 0.7 },
            "temporalDecay": { "enabled": true, "halfLifeDays": 30 }
          }
        },
        "cache": { "enabled": true, "maxEntries": 50000 }
      }
    }
  }
}
```

### Hooks (for openclaw.json)
```json
{
  "hooks": {
    "internal": {
      "enabled": true,
      "entries": {
        "session-memory": { "enabled": true },
        "command-logger": { "enabled": true },
        "boot-md": { "enabled": true }
      }
    }
  }
}
```
