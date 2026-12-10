---
name: self-hosted-oauth
description: "Use when setting up self-hosted OAuth on the VPS."
version: 0.1.0
author: Hermes ZB
license: MIT
platforms: [linux]
metadata:
  hermes:
    tags: [oauth, credentials, vps, google, youtube, scheduled-jobs]
    related_skills: [zb-vela-ecosystem, omb-operations]
---

# Self-Hosted OAuth on the VPS

## When to use
- Replacing an integration provider's OAuth tool (e.g. a Composio connector) with credentials you own on the VPS.
- A scheduled job or bot must call a third-party API but must never see the client secret or long-lived token.
- Creating a new OAuth consent/client for a Google (or similar) API, including migrating scheduled jobs off a provider.

## Procedure (order matters)
1. **Pick the redirect URI host BEFORE creating the client.** It must be an HTTPS host you control AND fit the wildcard certificate you have: Cloudflare Universal SSL wildcards cover only ONE level (`*.example.com` matches `yt.example.com`, not `yt.maus.example.com`). A host that fails the TLS handshake burns a whole auth cycle — confirm `curl https://<host>/health` returns 200 before wiring the URI into the console.
2. **Create a Web-application OAuth client with the redirect URI EXACTLY matching** (no trailing slash). Put the consent app **IN PRODUCTION** from the start: while it is in Testing, refresh tokens expire after ~7 days and the automation silently dies a week later. If verification is needed to publish, start that early.
3. **Establish scope sufficiency against the real endpoint you will call, not by assumption.** Example: for YouTube comment management, scope `youtube` alone returns 403 `insufficientPermissions` on comment endpoints; `youtube.force-ssl` is also required. Request all needed scopes at consent time — adding a scope later forces a re-auth.
4. **Run a tiny loopback-bound callback service** (systemd unit) that owns the client secret in a mode-600 env file and stores the token in a mode-600 file. Expose only `/health`, `/auth`, `/oauth2callback`. Reach it through the existing tunnel; never open ports 80/443 for it.
5. **Delete the credential source file** the user handed you after installing its values into the env file. Never echo client id / secret / token into chat, argv, logs, or repo.
6. **Delegate to scheduled callers with a sudoers wrapper**: grant NOPASSWD only for specific helper scripts (token-fetch + API callers), each mode 750, owned by a service account. A routine fetches a short-lived access token via `sudo -n <helper>` and calls the API; it never reads the env file or the secret. Run `visudo -c` after editing.
7. **Write purpose-built helpers** (manage/reply/moderate/upload/...), each taking IDs + content and none taking a token, rather than one generic script. For large media use **resumable upload** (init session → chunk → confirm); single-shot multipart uploads through a proxy/integration are the classic source of corrupt files.
8. **Migrate the routines' prompts off the old integration tool, then verify FROM THE REAL JOB WORKSPACE**: trigger one routine and grep the sudo journal for the exact helper command it issued. A manual `sudo -n <helper>` success does NOT prove the bot uses the new path.
9. **Document helper commands and quota costs in the bot workspace memory** so the next agent does not re-derive them. Reads/comments are cheap; uploads and `search.list` are expensive — cache IDs and avoid search in tight loops.

## On-demand scheduled verification
The user may want a health check that is manually triggerable but NOT a routine. On this Hermes build a **PAUSED cronjob cannot be run with `action=run`**.

- **Make it script-only, not LLM-driven**: set `no_agent=true` with a `script` that emits the report on stdout. Agent-backed cron jobs fail outright when their assigned model is retired or stops being free — the OAuth check never runs even though the infrastructure is healthy. A shell script has no such dependency. Keep it strictly read-only: no writes, no publishing, no secret printing.
- **Use a rare RECURRING schedule, not `repeat: 1`**: a one-shot job transitions to `state=completed` after its first `action=run` and can no longer be re-run or re-activated via `update_job` ("Cannot activate terminal cron job ... use cron resume"). A recurring-but-practically-never schedule such as `0 0 1 1 *` (annual) keeps the job `scheduled` and manually triggerable indefinitely. Delete and recreate a completed job rather than trying to revive it.
- Trigger explicitly with `cronjob_manage(action="run", job_id=...)`; the async result returns as a delegation-complete message with `last_status: ok`.

## Pitfalls
- Do not assume the integration provider's client id maps to your new domain — Google enforces the redirect URI registered in the client; regenerate the client if the host changed.
- Do not skip the scope check because reads worked: write/comment endpoints commonly need a second, broader scope.
- Do not edit routine prompts via PATCH while the scheduler is live — see `omb-operations` for the safe stop/write/start order; the API returns 200 but keeps the old prompt.

## References
- `references/google-youtube.md` — concrete scopes, quota costs, and CF-wildcard redirect constraint for Google/YouTube OAuth.
