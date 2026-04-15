#!/usr/bin/env bash
# collect-usage.sh — Run on a remote OpenClaw host to collect usage data
# Usage: ssh -i KEY user@host 'bash -s' < collect-usage.sh
#
# Outputs structured text sections. Does NOT modify anything — read-only.

set -euo pipefail

OC="${HOME}/.openclaw"

echo "=== SYSTEM ==="
echo "hostname: $(hostname)"
echo "os: $(uname -s) $(uname -r)"
echo "arch: $(uname -m)"
echo "user: $(whoami)"
echo "collected: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo ""

echo "=== OPENCLAW VERSION ==="
openclaw --version 2>/dev/null || echo "openclaw not in PATH"
echo ""

echo "=== CONFIG (keys redacted) ==="
if [ -f "$OC/openclaw.json" ]; then
  sed -E 's/("(apiKey|token|botToken|appToken|secret|password|ANTHROPIC_API_KEY|OPENAI_API_KEY)"[[:space:]]*:[[:space:]]*)"[^"]+"/\1"[REDACTED]"/g' "$OC/openclaw.json"
else
  echo "no config file found"
fi
echo ""

echo "=== AGENTS ==="
for agent_dir in "$OC"/agents/*/; do
  [ -d "$agent_dir" ] || continue
  agent_id=$(basename "$agent_dir")
  session_count=$(find "$agent_dir/sessions" -name '*.jsonl' 2>/dev/null | wc -l)
  recent_sessions=$(find "$agent_dir/sessions" -name '*.jsonl' -mtime -7 2>/dev/null | wc -l)
  echo "agent=$agent_id sessions_total=$session_count sessions_7d=$recent_sessions"
done
echo ""

echo "=== MODEL USAGE (7 days) ==="
find "$OC"/agents/*/sessions -name '*.jsonl' -mtime -7 2>/dev/null | while read -r f; do
  agent_id=$(echo "$f" | sed -n 's|.*/agents/\([^/]*\)/.*|\1|p')
  grep -o '"model":"[^"]*"' "$f" 2>/dev/null | sed "s/^/agent=$agent_id /"
done | sort | uniq -c | sort -rn
echo ""

echo "=== TOKEN COUNTS (7 days) ==="
find "$OC"/agents/*/sessions -name '*.jsonl' -mtime -7 2>/dev/null | while read -r f; do
  agent_id=$(echo "$f" | sed -n 's|.*/agents/\([^/]*\)/.*|\1|p')
  # Sum up tokens per assistant turn
  grep '"role":"assistant"' "$f" 2>/dev/null | while IFS= read -r line; do
    model=$(echo "$line" | grep -oP '"model":"\K[^"]+' | head -1)
    input=$(echo "$line" | grep -oP '"inputTokens":\K[0-9]+' | head -1)
    output=$(echo "$line" | grep -oP '"outputTokens":\K[0-9]+' | head -1)
    cache_read=$(echo "$line" | grep -oP '"cacheReadInputTokens":\K[0-9]+' | head -1)
    cache_create=$(echo "$line" | grep -oP '"cacheCreationInputTokens":\K[0-9]+' | head -1)
    if [ -n "$model" ] && [ -n "$input" ]; then
      echo "agent=$agent_id model=$model input=${input:-0} output=${output:-0} cache_read=${cache_read:-0} cache_create=${cache_create:-0}"
    fi
  done
done
echo ""

echo "=== SESSION SIZES (7 days, top 20) ==="
find "$OC"/agents/*/sessions -name '*.jsonl' -mtime -7 2>/dev/null -exec du -k {} \; | sort -rn | head -20
echo ""

echo "=== AUTH PROFILES ==="
if [ -f "$OC/openclaw.json" ]; then
  grep -oP '"(anthropic|openai|google|openrouter|local-mlx|litellm)[^"]*"' "$OC/openclaw.json" 2>/dev/null | sort -u || echo "none found in config"
fi
echo ""

echo "=== DONE ==="
