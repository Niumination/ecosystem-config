---
name: self-hosted-service-upgrades
description: "Update self-hosted services; keep local edits."
version: 0.1.0
author: Hermes Agent
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [docker-compose, git-pull, self-hosted, deployment]
---

# Self-Hosted Service Upgrades

Procedure for pulling upstream changes into a self-hosted service whose working tree carries local customizations and whose config holds live secrets. Built from repeated pull+rebuild cycles on a Docker Compose service; keep it generic to any such service.

## When to Use

- User asks to pull, rebuild, redeploy, or register a config change on a service cloned from Git
- The working tree has tracked-file edits that upstream may also touch
- There is an untracked `.env` or credential file that must survive the operation
- User asks to register a new device/key by editing that config

## Procedure (order matters)

1. **Snapshot**: `git rev-parse --short HEAD`, `git fetch origin`, `git status --short`, `git rev-parse --short origin/main`. Report the before→after HEAD.
2. **Back up untracked config/secrets** into scratch before any checkout (`cp .../.env <scratch>/...bak`). Never print values, never commit them. This is the irreversible step most likely to lose data.
3. **Read the upstream diff before discarding anything**: `git diff --stat HEAD..origin/main`, then inspect each file that overlaps your local edits. If upstream already contains your fix (same code, same intent), discarding local edits is safe. Say so explicitly in the report.
4. **Save local customizations as patches**: `git diff -- <tracked files> > <scratch>/x.patch`. Classify mode-only diffs (`old mode/new mode` chmod) as discardable.
5. **Reset only named files**: `git checkout -- <the overlapping tracked files>`. Never `git checkout .` — it can sweep config you did not audit.
6. **Pull**: `git pull origin main`, confirm fast-forward to the expected HEAD.
7. **Reapply customizations** (ports, health aliases, domain strings) with a fuzzy patch tool; upstream file context drifts when many lines change. Verify the exact lines afterward.
8. **Build + recreate**: `sg docker -c 'cd <dir> && docker compose build <svc> && docker compose up -d --force-recreate <svc>'`. For a plain code change `up -d` suffices; use `--force-recreate` when env or config changed and you must prove it took effect.
9. **Verify with three independent checks**: cheap public probe (no body) → health endpoint → service selftest. Report the exact probe line the user requested FIRST, then selftest count, then any caveat. Keep secrets out of the report.

## Pitfalls (rule + why)

- **`grep -q KEY .env || echo KEY=...` never fires once KEY exists** — rewrite the line in place instead of appending a duplicate that loses to the first match.
- **`re.sub(r'^KEY=.*$', val, s)` adds nothing when KEY is absent** — it only replaces an existing line. Check with `re.search` first and append `KEY=val` explicitly, otherwise the adapter silently starts with empty config.
- **Read the real env key name before copying a credential** — a script searching `TOKEN=` finds nothing in a file whose key is `OMB_WEBHOOK_BEARER=`; match the exact key or the copied secret is empty.
- **An env var beats the app's config default** — after changing `default` in `config/agents.json`, also update any `DEFAULT_AGENT` in `.env` and recreate the container, or the old agent stays active.
- **Env changes need a container RECREATE, not a restart** — `docker compose up -d` may print `Recreate`; use `--force-recreate` when you must prove it, because a running container keeps its original environment.
- **Container name is `<compose-dir>-<service>-1`, not the repo name** — read it from `docker ps` before writing any `docker logs <name>` command; a guessed name fails.
- **`newgrp docker` may not propagate into the active tool session** — use `sg docker -c '...'` for every Docker command until group membership is confirmed.
- **422 from a POST with no body means the route is ALIVE**, 404 means an old build without the route, 500 means the handler threw — do not report 422 as failure when the user's own criterion says otherwise.
- **Read the auth handler before assigning token semantics** — an endpoint may verify the raw device secret while a sibling endpoint issues session tokens; substituting one for the other yields 401 `unauthorized` that looks like a device bug.
- **A traceback naming an upstream dependency is not automatically the bug the user reported** — confirm the actual failing layer before changing config; the user's described fix may already be present from an earlier commit.
- **Cloudflare challenges `python-urllib` with 403 while curl/browser UA passes** — use curl or a browser User-Agent for public probes so a WAF challenge is not misread as an app error.
- **Match the user's requested report format** — when they ask for `probe:___` plus a selftest result, lead with that exact line; extra narrative goes after it.
- **Never generate replacement credentials for a mismatched device/key** — reuse the secret the user says is already deployed; inventing a new one breaks the other side and forces a re-pair.
- **`127.0.0.1` in a container's env is the container itself, not the host** — an adapter URL like `http://127.0.0.1:4096` cannot reach a host process; reach host services via `host.docker.internal` or the bridge gateway IP, and the host service must bind `0.0.0.0` (a loopback-only host listener refuses connections from the bridge).
- **Isolate a failing multi-stage request pipeline with a no-op stage** — if an audio/agent endpoint 500s in a downstream adapter while you are debugging an upstream stage, pass an `agent=echo`-style bypass; a 200 with a real artifact proves the earlier stages are healthy and localizes the fault.
- **Verify output quality, not just the status code** — a degraded fallback (tone WAV, placeholder) returns 200 too; check artifact size/duration (`ls -la`, `ffprobe`) against the expected real output before declaring a backend alive, and check logs for the absence of fallback warnings.
- **A pip `No matching distribution found for X~=Y` during build is usually a missing native wheel for the base image's Python ABI** — query PyPI for that version's wheels and pin the Dockerfile base to a compatible Python; see `references/compose-build-and-pipeline-debugging.md`.

## References

- `references/compose-build-and-pipeline-debugging.md` — base-image/Python-ABI wheel failures, root-owned bind-mount sources, container networking, pipeline stage isolation, artifact-quality verification.
