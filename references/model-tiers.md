# Model Tier Guidance

Use this reference to reason about model assignment without tying the audit to specific vendors or model names.

## Goal

Match model cost and capability to the actual job.

The point of a usage audit is not to enforce one preferred stack. It is to identify when the current tier is too expensive, too weak, or badly matched to the work.

## Tier Framework

### Tier 1: Flagship reasoning
Use sparingly.

Good for:
- complex multi-step reasoning
- high-stakes legal or financial analysis
- adversarial review
- final-quality writing where mistakes are expensive

Audit questions:
- Is this workload truly flagship-grade?
- Is the agent active enough to justify the cost?
- Is a cheaper workhorse model good enough for most of the same work?

### Tier 2: Workhorse
Default for most serious day-to-day agent work.

Good for:
- general coordination
- code generation
- structured output
- research synthesis
- most non-final drafting

Audit questions:
- Should this be the default tier for the agent?
- Is the agent incorrectly on a flagship tier when workhorse would suffice?
- Is the agent overloaded with tasks that should be split between tiers?

### Tier 3: Cheap / high-throughput
Best for volume, routing, and routine work.

Good for:
- classification
- triage
- extraction
- lightweight summaries
- repetitive formatting
- simple transformations

Audit questions:
- Could this agent move more of its workload into a cheaper tier?
- Is a higher tier being wasted on simple processing?
- Is output quality still acceptable at this tier?

### Tier 4: Self-hosted / local
Useful when marginal API cost matters more than peak reasoning quality.

Good for:
- batch processing
- summarization
- extraction
- formatting
- draft generation
- fallback resilience

Audit questions:
- Is the self-hosted provider stable enough to rely on?
- Is it being used for tasks it can actually handle well?
- Is it configured as a fallback or bulk-processing tier where appropriate?

## Assignment Heuristics

### Put a workload higher when:
- the consequences of error are high
- reasoning is multi-step and fragile
- the output is user-visible and must be strong
- the task benefits more from judgment than from throughput

### Put a workload lower when:
- the task is repetitive
- the output can be reviewed cheaply
- the work is mostly extraction, classification, or formatting
- cost and throughput matter more than polish

## Common Audit Findings

### Over-tiered
The agent is using an expensive tier for work that is mostly routine.

Typical signs:
- high spend, low complexity outputs
- lots of classification or formatting on premium models
- sparse activity but premium default assignment

### Under-tiered
The agent is on too weak a model for the task.

Typical signs:
- weak reasoning quality
- repeated retries or rework
- poor final drafting
- user frustration with output quality

### Mixed-workload mismatch
One agent is doing both premium and cheap work, but only has one tier.

Typical fix:
- split the workflow
- or assign a default workhorse tier and escalate selectively

## Recommendation Pattern

When writing recommendations, prefer this order:
1. correct obvious over-tiering
2. fix missing fallback resilience
3. move cheap/repetitive work to lower-cost or self-hosted tiers
4. preserve premium tiers only where they clearly earn their cost

## What to avoid

- hardcoding one vendor as the permanent best choice
- assuming a specific provider policy will remain stable
- recommending self-hosted inference without checking stability
- treating all agents as if they should use the same tier
