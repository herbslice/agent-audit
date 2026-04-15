# Self-Hosted Provider Audit Notes

Use this reference when auditing local or self-hosted inference providers that sit alongside cloud providers in an OpenClaw deployment.

## Goal

Determine whether a self-hosted provider is:
- available
- correctly configured
- appropriate for its assigned tasks
- a useful fallback or cost-saving tier

## Common provider shapes

Examples include:
- MLX server
- Ollama
- vLLM
- SGLang
- LiteLLM backed by local models
- any OpenAI-compatible endpoint served on local network, tailnet, or private infrastructure

## What to check

### Availability
- Is the endpoint reachable?
- Does it respond consistently?
- Does it survive reboot or need manual restart?
- Is there a service manager keeping it alive?

### Configuration
- Is the provider defined cleanly in `openclaw.json`?
- Are the model IDs correct?
- Is the API mode correct for the server type?
- Are context window and max token settings realistic?

### Role fit
Self-hosted providers are usually best for:
- triage
- summarization
- classification
- extraction
- formatting
- draft generation
- batch or high-volume work

They are often less ideal for:
- high-stakes legal reasoning
- highly adversarial analysis
- final filing-quality writing
- tasks where peak reasoning quality matters more than cost

### Operational concerns
- memory pressure
- GPU/Metal/CUDA stability
- prompt prefill latency on long contexts
- service restart behavior
- idle timeout mismatches
- concurrency limits

## Audit questions

- Is a self-hosted provider being underused when it could save significant cost?
- Is it being overused for work that really needs a stronger cloud model?
- Is it configured as a fallback tier where appropriate?
- Is the server stable enough to be trusted in production?
- Are context and reply limits tuned conservatively enough to avoid crashes?

## Recommendation pattern

A common resilient pattern is:
1. primary cloud workhorse or flagship model
2. secondary cloud fallback
3. self-hosted fallback or batch-processing tier

But do not recommend this automatically. Only recommend it if the local provider is actually stable and appropriate for the workload.
