---
description: Plan, wait for approval, build step by step
agent: plan
model: openai/gpt-6.2-sol#high
---
Task: $ARGUMENTS

Use the explore subagent to map the relevant code. Write PLAN.md with small
steps and stop for my approval. After I approve, build one step at a time,
running tests after each, then run /ship.
