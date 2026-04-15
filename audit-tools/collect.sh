#!/usr/bin/env bash
# =============================================================================
# OpenClaw Agent Fleet Audit — Data Collection Script
# =============================================================================
# Run this on any machine running OpenClaw to collect performance data.
# Output is a single text file that can be handed to an AI for analysis.
#
# Usage:
#   bash collect.sh                     # Output to stdout
#   bash collect.sh > audit-data.txt    # Save to file
#   bash collect.sh | pbcopy            # Copy to clipboard (macOS)
#
# Works on: macOS, Linux
# Requires: python3, bash
# =============================================================================

set -euo pipefail

OPENCLAW_DIR="${OPENCLAW_DIR:-$HOME/.openclaw}"
CONFIG="$OPENCLAW_DIR/openclaw.json"

# --- Helpers ---
section() { echo ""; echo "======================================"; echo "=== $1"; echo "======================================"; echo ""; }
subsection() { echo ""; echo "--- $1 ---"; }

# --- Verify OpenClaw exists ---
if [ ! -d "$OPENCLAW_DIR" ]; then
    echo "ERROR: OpenClaw directory not found at $OPENCLAW_DIR"
    echo "Set OPENCLAW_DIR if your install is in a non-standard location."
    exit 1
fi

# =============================================================================
section "SYSTEM INFO"
# =============================================================================
echo "Hostname: $(hostname)"
echo "OS: $(uname -srm)"
echo "Date: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
echo "Uptime: $(uptime)"
echo ""
echo "RAM:"
free -h 2>/dev/null || vm_stat 2>/dev/null || echo "(could not determine)"
echo ""
echo "Disk:"
df -h / 2>/dev/null | tail -1
echo ""
echo "OpenClaw dir size:"
du -sh "$OPENCLAW_DIR" 2>/dev/null

# =============================================================================
section "1. TOKEN USAGE BY AGENT"
# =============================================================================
python3 << 'PYEOF'
import json, os, collections

base = os.path.expanduser(os.environ.get("OPENCLAW_DIR", "~/.openclaw")) + "/agents"
if not os.path.isdir(base):
    print("No agents directory found at", base)
    exit(0)

agent_usage = {}
for agent in sorted(os.listdir(base)):
    sess_dir = os.path.join(base, agent, "sessions")
    if not os.path.isdir(sess_dir):
        continue
    total_input = 0
    total_output = 0
    total_cache_read = 0
    total_cache_write = 0
    session_count = 0
    models_used = collections.Counter()
    for fname in os.listdir(sess_dir):
        if not fname.endswith(".jsonl"):
            continue
        session_count += 1
        fpath = os.path.join(sess_dir, fname)
        try:
            with open(fpath) as f:
                for line in f:
                    try:
                        d = json.loads(line.strip())
                        msg = d.get("message", {})
                        usage = msg.get("usage", {})
                        if usage:
                            total_input += usage.get("input", 0)
                            total_output += usage.get("output", 0)
                            total_cache_read += usage.get("cacheRead", 0)
                            total_cache_write += usage.get("cacheWrite", 0)
                        model = msg.get("model", "")
                        if model and msg.get("role") == "assistant":
                            models_used[model] += 1
                    except:
                        pass
        except:
            pass
    if session_count > 0:
        agent_usage[agent] = {
            "sessions": session_count,
            "input_tokens": total_input,
            "output_tokens": total_output,
            "cache_read": total_cache_read,
            "cache_write": total_cache_write,
            "total_tokens": total_input + total_output,
            "models": dict(models_used.most_common(5))
        }

grand_input = 0
grand_output = 0
for agent in sorted(agent_usage.keys(), key=lambda x: agent_usage[x]["total_tokens"], reverse=True):
    u = agent_usage[agent]
    grand_input += u["input_tokens"]
    grand_output += u["output_tokens"]
    print(f"{agent}:")
    print(f"  Sessions: {u['sessions']}")
    print(f"  Input tokens:  {u['input_tokens']:>12,}")
    print(f"  Output tokens: {u['output_tokens']:>12,}")
    print(f"  Cache read:    {u['cache_read']:>12,}")
    print(f"  Cache write:   {u['cache_write']:>12,}")
    print(f"  Total tokens:  {u['total_tokens']:>12,}")
    print(f"  Models: {u['models']}")
    print()

print(f"GRAND TOTAL: {grand_input + grand_output:,} tokens ({grand_input:,} in, {grand_output:,} out)")
PYEOF

# =============================================================================
section "2. SESSION LOG SIZES"
# =============================================================================
subsection "Per-agent total session log size"
for agent_dir in "$OPENCLAW_DIR"/agents/*/; do
    agent=$(basename "$agent_dir")
    sess_dir="$agent_dir/sessions"
    if [ -d "$sess_dir" ]; then
        count=$(find "$sess_dir" -name "*.jsonl" 2>/dev/null | wc -l)
        size=$(find "$sess_dir" -name "*.jsonl" -exec du -cb {} + 2>/dev/null | tail -1 | cut -f1)
        size_kb=$(( ${size:-0} / 1024 ))
        if [ "$count" -gt 0 ]; then
            echo "  $agent: $count sessions, ${size_kb} KB"
        fi
    fi
done

subsection "Top 10 largest individual sessions"
find "$OPENCLAW_DIR/agents/" -name "*.jsonl" -exec du -k {} \; 2>/dev/null | sort -rn | head -10

# =============================================================================
section "3. MODEL CONFIGURATION"
# =============================================================================
if [ -f "$CONFIG" ]; then
    python3 << 'PYEOF'
import json, os
config_path = os.path.expanduser(os.environ.get("OPENCLAW_DIR", "~/.openclaw")) + "/openclaw.json"
with open(config_path) as f:
    cfg = json.load(f)

print("DEFAULT MODEL:")
defaults = cfg.get("agents", {}).get("defaults", {})
model = defaults.get("model", "NOT SET")
print(f"  {json.dumps(model, indent=4)}")
print()

print("PER-AGENT MODELS:")
agents_list = cfg.get("agents", {}).get("list", [])
agents_entries = cfg.get("agents", {}).get("entries", {})

# Handle both list and entries format
if agents_list:
    for a in agents_list:
        aid = a.get("id", "?")
        model = a.get("model", "inherits default")
        print(f"  {aid}: {json.dumps(model)}")
elif agents_entries:
    for name in sorted(agents_entries.keys()):
        acfg = agents_entries[name]
        model = acfg.get("model", "inherits default")
        print(f"  {name}: {json.dumps(model)}")
else:
    print("  (no per-agent overrides found)")

print()
print("KEY SETTINGS:")
print(f"  memorySearch.enabled: {defaults.get('memorySearch', {}).get('enabled', 'NOT SET')}")
print(f"  memorySearch.provider: {defaults.get('memorySearch', {}).get('provider', 'NOT SET')}")
print(f"  memorySearch.temporalDecay: {defaults.get('memorySearch', {}).get('query', {}).get('hybrid', {}).get('temporalDecay', {}).get('enabled', 'NOT SET')}")
print(f"  compaction: {defaults.get('compaction', {}).get('mode', 'NOT SET')}")
print(f"  contextPruning: {defaults.get('contextPruning', {}).get('mode', 'NOT SET')}")
print(f"  heartbeat: {defaults.get('heartbeat', {}).get('every', 'NOT SET')}")
print(f"  maxConcurrent: {defaults.get('maxConcurrent', 'NOT SET')}")
print(f"  subagents.maxConcurrent: {defaults.get('subagents', {}).get('maxConcurrent', 'NOT SET')}")

hooks = cfg.get("hooks", {}).get("internal", {}).get("entries", {})
print(f"  hooks: {list(hooks.keys()) if hooks else 'NOT CONFIGURED'}")
PYEOF
else
    echo "Config file not found at $CONFIG"
fi

# =============================================================================
section "4. WORKSPACE & MEMORY HEALTH"
# =============================================================================
subsection "Personality files per workspace"
for ws in "$OPENCLAW_DIR"/workspace*/; do
    name=$(basename "$ws")
    echo "=== $name ==="
    for f in SOUL.md IDENTITY.md USER.md AGENTS.md TOOLS.md BOOT.md BOOTSTRAP.md HEARTBEAT.md MEMORY.md; do
        if [ -f "$ws/$f" ]; then
            lines=$(wc -l < "$ws/$f")
            bytes=$(wc -c < "$ws/$f")
            echo "  ✓ $f ($lines lines, $bytes bytes)"
        fi
    done
    for f in SOUL.md IDENTITY.md USER.md MEMORY.md; do
        if [ ! -f "$ws/$f" ]; then
            echo "  ✗ $f MISSING"
        fi
    done
    if [ -d "$ws/memory" ]; then
        count=$(ls "$ws/memory/" 2>/dev/null | wc -l)
        total=$(du -sh "$ws/memory/" 2>/dev/null | cut -f1)
        echo "  memory/: $count files, $total"
    fi
    echo ""
done

subsection "AGENTS.md sizes (context cost)"
for ws in "$OPENCLAW_DIR"/workspace*/; do
    name=$(basename "$ws")
    if [ -f "$ws/AGENTS.md" ]; then
        lines=$(wc -l < "$ws/AGENTS.md")
        bytes=$(wc -c < "$ws/AGENTS.md")
        echo "  $name: AGENTS.md = $lines lines, $bytes bytes"
    fi
done

subsection "MEMORY.md sizes"
for ws in "$OPENCLAW_DIR"/workspace*/; do
    name=$(basename "$ws")
    if [ -f "$ws/MEMORY.md" ]; then
        lines=$(wc -l < "$ws/MEMORY.md")
        bytes=$(wc -c < "$ws/MEMORY.md")
        echo "  $name: MEMORY.md = $lines lines, $bytes bytes"
    fi
done

subsection "Total workspace sizes"
for ws in "$OPENCLAW_DIR"/workspace*/; do
    name=$(basename "$ws")
    total=$(du -sh "$ws" 2>/dev/null | cut -f1)
    echo "  $name: $total"
done

subsection "Large files in workspaces (>50MB)"
find "$OPENCLAW_DIR"/workspace*/ -type f -size +50M -exec du -h {} \; 2>/dev/null | sort -rh | head -20

# =============================================================================
section "5. SOUL.md CONTENTS"
# =============================================================================
for ws in "$OPENCLAW_DIR"/workspace*/; do
    name=$(basename "$ws")
    if [ -f "$ws/SOUL.md" ]; then
        echo "=== $name/SOUL.md ==="
        cat "$ws/SOUL.md"
        echo ""
    fi
done

# =============================================================================
section "END OF COLLECTION"
# =============================================================================
echo "Collection complete: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
echo "Hand this file to an AI agent with the analysis prompt for a full report."
