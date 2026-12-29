---
name: ecosystem-routing
description: Use when routing work to the correct Mac workspace.
version: 1.0.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [ecosystem, routing, mac]
    related_skills: []
---

# Ecosystem Routing

## When to Use

- Choosing between `~/Desktop/Niumination` and `~/Desktop/zv-rea-uncen`.
- A task mentions a project but its current ecosystem is unclear.
- Work must converge after a project move or handoff.

## Always-on

- The legitimate ecosystems on this Mac are `~/Desktop/Niumination` and `~/Desktop/zv-rea-uncen`. Treat any other directory as staging/material, not an ecosystem, unless the user explicitly corrects the boundary.
- Both Hermes and OpenCode may work in either ecosystem. Current default focus is Niumination for Hermes and zv-rea-uncen for OpenCode, but focus is not an ownership lock; route by task, not by agent.
- Before starting, identify the ecosystem and project. If the destination is ambiguous or would change data/remotes/retention, inspect the workspace and ask when a choice is irreversible; do not create a third ecosystem or duplicate work.
- Work converges to the two ecosystems. Temporary folders outside them are allowed as transfer/staging material, but finished deliverables belong in the ecosystem that owns the project.
- If a project has moved ecosystems, verify the new path is clean, its remote/HEAD matches, and the old path/backup is explicit before deleting or consolidating; report the move rather than assuming it.
- A move is a code/artifact move, not a deployment. After a project lands, verify the target service actually runs — process/listener/health — and that the public origin points there; a clean git tree, matching remote HEAD, or a public 200 alone does not prove the service moved. If the old origin still answers, report split-brain and do not call the cutover done.

## Procedure

1. Identify the requested project/artifact and its owner/current ecosystem.
2. Check the two allowed roots for the project; if absent, ask whether it is new, moved, or misnamed.
3. Confirm the target is writable and its git/remote state is acceptable before moving files or committing.
4. After any move, verify: target path exists, git status clean/no unpushed (or explicitly allowed), remote HEAD matches, and old path/backup is documented.
5. Report the destination and evidence; do not leave duplicate active copies unless the user asks for a transition window.
