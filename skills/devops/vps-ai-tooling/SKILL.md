---
name: vps-ai-tooling
description: Use when installing 9Router or OpenCode CLI on the VPS.
---

# AI dev tooling on the VPS (9Router, OpenCode)

## Conventions (standing)
- Bind every tool to `127.0.0.1` only — expose to the user via the Cloudflare Tunnel / Tailscale procedures in `vps-service-exposure`, never a public bind.
- Node tools install via `sudo npm install -g` (sudo already approved for installs); confirm the version prints before reporting success.

## 9Router
1. Install: `sudo npm install -g 9router`.
2. Run: `9router -H 127.0.0.1 -p 20128 --no-browser --skip-update` (background terminal session).
3. Verify: `curl http://127.0.0.1:20128/v1/models` returns a model catalog; `/` redirects to `/login`.
4. Data dir `~/.9router/`; dashboard is a Next.js app whose login is first-run setup in a browser — expose the port to the user (Tunnel/Tailscale) so they can create the admin account and add provider API keys themselves.
5. For persistence after it is proven useful, create a systemd unit with the same run flags.

## OpenCode CLI (v2 line)
1. Install: `curl -fsSL https://opencode.ai/v2/install | bash` — do NOT use the v1 npm package `opencode-ai`; the v2 line installs to `~/.opencode/bin/opencode`.
2. Add `~/.opencode/bin` to PATH in `~/.bashrc` (the installer's PATH line may not persist) and verify `opencode --version`.
3. To route OpenCode through 9Router: point its OpenAI-compatible base URL at `http://127.0.0.1:20128/v1` once 9Router has provider keys configured in its dashboard.
4. **Pin `limit.context` per model for any custom/9Router model — otherwise OpenCode compacts far too early.** A custom model behind 9Router does NOT advertise its context window via `/v1/models`, so OpenCode falls back to a small default and summarizes long sessions prematurely (opposite of Hermes, whose `*qwen*` wildcard over-reported 262144 and compacted too late). Changing the API key does not fix this. Add the model under `providers.<name>.models` in `opencode.json(c)` with `{"limit":{"context":65536,"output":8192}}` matching the backend's real window; restart the OpenCode session for it to apply. `compaction.buffer` defaults to 15% (min ~16k), so compaction starts around 85% of the pinned window — expected, do not shrink the buffer to compensate.

## Connecting 9Router to Hermes as a model provider
1. Read the active key from 9Router's own DB read-only (`sqlite3 "file:$HOME/.9router/db/data.sqlite?mode=ro" "SELECT key FROM apiKeys WHERE isActive=1 LIMIT 1"`) — never print it; append it to `~/.hermes/.env` as `NINEROUTER_API_KEY=<key>`.
2. Add a named provider under the existing `providers:` dict in `~/.hermes/config.yaml` (merge with YAML — `providers:` always exists): `ninerouter: {name: 9Router, base_url: 'http://127.0.0.1:20128/v1', api_mode: chat_completions, key_env: NINEROUTER_API_KEY, default_model: <model-id>}`.
3. Verify twice: raw `curl /v1/chat/completions` with the Bearer key, then `hermes -z "one word" -m <model> --provider custom:ninerouter`. Probe 2+ models — individual upstream providers inside 9Router can hang; a single-model pass does not prove the integration.
4. Use `custom:<name>` as the provider prefix (also `/model custom:<name>:<model>` in chat); the pre-existing `custom` (bare) provider keeps its own base_url and must not be edited when adding named ones.
5. List available model ids first via `/v1/models` with the Bearer key — 9Router exposes them as `<provider>/<model>` paths, not bare names.
6. A "model switched" notification is NOT proof of which model actually receives traffic. Verify with the 9Router DB read-only: `SELECT model, count(*) FROM usageHistory GROUP BY model ORDER BY count(*) DESC LIMIT 10`. If every request still lands on the default model, the switch did not take effect on that host — diagnose the client, not the upstream. Absence of the target model in usageHistory means requests never reached 9Router at all.

## Free model lanes (keyless + free tier)

When the ask is "find free models we can use here or in zb-group", do not add
direct providers to Hermes or OMB first: add the lane to 9Router, then point the
consumers at the existing `custom:ninerouter` provider. Verified keyless base URLs,
how to register them (dummy key required), the whitespace-tolerant probe snippet,
and the privacy rule live in `references/free-model-lanes.md`.

**Free-chain combo (5 Des 2026)**: 9Router combo `free-chain` (kind: fallback) with models `["kilo/kilo-auto/free", "llm7/codestral-latest"]`. Point OMB bots and Hermes to model `free-chain` via 9Router — auto-fallback if first model is rate-limited, dead, or errors. No consumer restart needed; 9Router handles fallback at request level.

Discovery order: read what 9Router already knows before searching the web —
`~/.9router/db/data.sqlite` holds `providerConnections` (configured lanes),
`apiKeys`, `kv` scope `customModels` (individually registered model ids), and
`usageHistory` (what actually served traffic). A lane already present but idle
beats a lane you have to build.

## Diagnosing a slow / "queued" model behind 9Router
- **Fast health + slow or empty completion = inference backend overloaded, NOT config/tunnel/auth/key.** Probe in two stages: `curl -w '%{time_total}' /health`, then one `/v1/chat/completions` with small `max_tokens` and a generous timeout (~150s). Health under a second but completion over ~80s with `content: ''` means the gateway and key are fine and the upstream engine is the bottleneck — do not change config, pin, or key on this evidence.
- HTTP 200 with empty `content` from a reasoning model usually means `max_tokens` is too small (reasoning consumed the budget) — raise it before diagnosing an engine hang.
- Curl to the upstream host directly from the VPS may be blocked by the CDN WAF; verify via the 9Router `/api/providers/<id>/test` endpoint or from the client host instead of treating that as an upstream failure.

## Updating 9Router in place
1. `sudo npm install -g --prefix /usr/local 9router@latest` (the /usr/local install is root-owned; plain npm -g silently installs elsewhere), then check `9router --version`.
2. `systemctl --user restart 9router` — the model catalog (`~/.9router/model-catalog.json`) auto-refreshes on service start; verify by size/mtime change. The `/api/models/catalog-sync` endpoint returns Unauthorized unless authenticated with `~/.9router/auth/cli-secret` — do not burn time on it; restart is the supported path.
3. Consumers read the catalog live: Hermes provider `custom:ninerouter` and OMB's openaiCompat engine both fetch `/v1/models` per request, so no consumer restart is required — but verify `curl -H "Bearer $NINEROUTER_API_KEY" 127.0.0.1:20128/v1/models` still lists every `default_model` referenced in `~/.hermes/config.yaml` and OMB bot `modelSelection.model` values before calling it done; an upgrade can drop model ids.
4. Close the loop with one real `/v1/chat/completions` probe — reasoning models may return only `reasoning_content` with `max_tokens` too small, which looks like a failure; raise max_tokens before diagnosing.

## Ecosystem standing decisions (do not re-litigate)

- **apt upgrade + reboot: DEFERRED indefinitely by user decision** — the server has never been rebooted and the user fears crash risk. Do not run OS upgrades, do not propose them again; unattended-upgrades handles emergency patches without reboot.
- **9Router is the single LLM gateway** (127.0.0.1:20128) for both Hermes (`custom:ninerouter` provider) and OMB (`openaiCompat` engine). After a 9Router upgrade, verify BOTH consumers still resolve their default models; the catalog auto-refreshes on service restart.
- Patching a crash symptom without dry-running the underlying step against the real workload is not a fix — verify the patched path with a real dry run before calling it done (applies to backup scripts, service restarts, model integrations).

## Pitfalls
- Two "opencode" packages exist (v1 npm `opencode-ai` vs the v2 installer at opencode.ai/v2). Match the version output to what the user asked for before reporting done.
- Dashboard-only setup steps (admin password, provider API keys) cannot be done by the agent via curl — expose the loopback port and hand the user the URL instead of guessing credentials.
- **Model reasoning-only via 9Router**: some 9Router models (e.g. `agnes/agnes-2.5-flash`) return `reasoning_content` but empty `content`. OMB and other consumers that expect `content` will get `null` replies. When integrating a new model, probe with a direct `/v1/chat/completions` call and check that `choices[0].message.content` is non-empty before wiring it as default.
- **9Router can prefix its JSON with whitespace**: a strict `r.json()` fails with `Extra data ...` even though the call succeeded. Parse from the first `{` with `json.JSONDecoder().raw_decode` — do not read that as a malformed upstream.
- **A listed free id is not a live free id**: free rosters churn and ids die with `404 "free period has ended"` / `404 "model is no longer available"` / `401 invalid key`. Probe every id you intend to wire, and delete dead ones from the 9Router menu.
- **`429 FreeUsageLimitError` from a free lane is IP-scoped, not account-scoped**: the VPS egress can be already spent while the same lane works from another host. Do not conclude the lane is dead, and do not chase it with key changes — retry later or probe from another egress.
- **Free-model work is ecosystem config, not Kaggle work**: free lanes belong in the zb-vela config (`~/.9router`, Hermes provider config, `~/zb/*.md` docs). Do not push them into the Kaggle notebooks repo unless the user asks for it.
- **Vercel deployment user account**: `VERCEL_WHO_AM_I` returns the connected account email/id. Use that account in the Vercel dashboard when publishing or verifying the deployment; project ownership and visibility depend on that account/team context.
- **OMB MCP "MCP request failed"**: OMB mounts built-in MCP servers (agents, composio, browser, etc.) via `agents-proxy.js` spawned with an internal comms token. If the token is invalid/expired, the proxy responds with JSON-RPC `error` field → `McpRequestRefused` → turn aborts. Standalone `agents-proxy.js` test: `initialize` OK + `tools/list` OK + `tools/call` returns `isError: true` (not JSON-RPC error) is the healthy baseline. If `tools/call` returns a JSON-RPC `error`, the comms token or harness endpoint is the problem.

## OpenMausBot (OMB) — deploy alongside existing Node

OMB is a Node.js agent platform (npm `openmausbot`). It runs its own server (default 8799) + webhook receiver (8800) and can use 9Router as its model engine.

### Post-deploy audit findings (zb-vela, 2026-10-28)

**Version update (0.1.127 → 0.1.130, 2026-10-29)**: OMB upgraded via `npm install -g openmausbot@0.1.130`. Procedure: backup config/bots.json → stop service → npm install → restart → verify health + browser engine + config intact. Result: memory reduced (225M vs 265M), zod/croner no longer bundled dependencies (removed in 0.1.130 — symlink workaround no longer needed), config schema unchanged. Rollback: reinstall 0.1.127 + restore backup dir.

**wreq-js optional dependency (OpenCode free tier)**: OMB supports `oc/*` models (OpenCode free tier) which require `wreq-js` for HTTP requests with browser TLS fingerprinting. If missing, error: `[502]: wreq-js unavailable (Cannot read properties of undefined (reading 'resolve'))`. Fix: `npm install -g wreq-js` (installs to global node_modules; OMB resolves from there). Note: `oc/*` models are slow and less reliable than 9Router (`agnes/*`) models; recommend 9Router as primary engine.

**Browser engine mismatch (resolved 2026-10-28)**: OMB pins `agent-browser` 0.37.0. Root cause: OMB resolves binary in order: (1) `OMB_AGENT_BROWSER_PATH` env, (2) `OMB_RESOURCES_PATH` bundled, (3) **pinned path** `~/.openmausbot-ombnew/tools/agent-browser/0.37.0/agent-browser` (managed mode), (4) PATH fallback. If pinned path missing, falls back to PATH → finds old 0.27.0 → version mismatch warning. Fix: install pinned version (`npm install -g agent-browser@0.37.0` with Node v24 npm), then symlink binary directly to pinned path: `ln -sf ~/.local/.../bin/agent-browser-linux-x64 ~/.openmausbot-ombnew/tools/agent-browser/0.37.0/agent-browser`. Result: OMB reports `browser engine: agent-browser 0.37.0 at .../tools/agent-browser/0.37.0/agent-browser` (no warning). Also update `/usr/local/bin/agent-browser` symlink for completeness. Note: `features.browser=false` still disables browser tools; binary fix prepares for future enable.

**Memory**: OMB peak memory ~973M on a 7.4 GiB VPS. Monitor and set `MemoryMax=1G` in the systemd unit if multi-bot.

**features.browser**: Must be set to `false` in `config.json` on headless VPS. OMB mounts a built-in `browser` MCP server (via `harness-mcp-proxy.js`) that fails `tools/list` with JSON-RPC error → aborts the entire turn → "MCP request failed". Setting `features.browser=false` prevents the mount entirely (the official, update-safe method — do not patch bundle code).

**MCP servers = {}**: OMB default config has no custom MCP servers. Agents tools come from engine capability (native), not MCP round-trip. Do not add redundant custom MCP servers (e.g. agents-proxy.js) — they conflict with built-in integration.

**Persistence**: OMB is not daemonized. Create a systemd user unit (`ombnew.service`) with `ExecStart=bash start.sh`, `Restart=on-failure`, and enable linger (`loginctl enable-linger`) for auto-start on boot.

**Pairing code**: Single-use, expires in ~4-5 min. Generate with `openmausbot pair`. Each device needs its own code. After install/upgrade or install/upgrade, re-pair if proxy-detection rejects access via tunnel with `forbidden: this request came through a proxy`.

## Static site deployment to Vercel via Composio

When Vercel is connected in Composio, deploy built static artifacts without the MCP bridge:

1. Build the static artifact locally (`vite build` or equivalent). Confirm `dist/` contains `index.html` plus asset files.
2. Assemble a file-based deployment payload with keys `name`, optional `target`, and `files[]` where each entry is `{file, data}`.
3. For large payloads, write JSON to a temp file and call:
   `composio execute VERCEL_CREATE_NEW_DEPLOYMENT --data @/tmp/payload.json --skip-connection-check`
4. Verify with `VERCEL_GET_PROJECTS` or `curl -I <production-url>` after Vercel finishes initializing. Do not assume success from `HTTP 302`; confirm HTTP `200` from the app itself, not a platform redirect.
5. The connected Vercel account shown by `VERCEL_WHO_AM_I` determines project ownership/visibility; use that account in the Vercel dashboard when publishing or verifying.

## Composio CLI as reliable fallback

`mcp__composio____composio_execute` can reject calls with `MCP server 'composio' rejected the last 3 calls` after transient errors. When that happens, do not repeat the same MCP call. Use the local CLI instead: `composio execute <TOOL_SLUG> --data @<file> --skip-connection-check`. File-based `--data @file` avoids shell argument-length limits for large payloads.

Verified tools: `VERCEL_WHO_AM_I`, `VERCEL_GET_PROJECTS`, `VERCEL_CREATE_NEW_DEPLOYMENT`. Auth is taken from the connected account shown by `VERCEL_WHO_AM_I`; pass `--account <alias>` only when multiple accounts are connected.

## Cloudflare quick tunnel for local services

Use `cloudflared tunnel --url http://127.0.0.1:<PORT>` for ephemeral public access when a named tunnel/token is not configured. Verify with `curl -I https://<quick-tunnel-host>`; expect `HTTP/2 200` on the mounted app, not an SSO redirect from another app. Quick tunnel URLs change on restart; persist with a named tunnel when stable access is required.

1. **Node version**: OMB may require a newer Node than the system default. Install the required version as a tarball alongside (not replacing) the existing one: extract to `~/.local/node-vXX.XX.X-linux-x64`, prepend to PATH. Do not upgrade the global Node — it breaks 9Router/Hermes.
2. **Install**: `npm install -g openmausbot` with the new Node's npm.
3. **Data dir**: set `OMB_DATA_DIR` (e.g. `~/.openmausbot-ombnew`). OMB creates config, bots, runtime DBs there.
4. **DuckDB**: set `OMB_DUCKDB_DIR` to the global node_modules path where `@duckdb/node-api` is installed. Without this, OMB's data engine fails to load.
5. **Dependencies**: OMB may need `zod` and `croner` which aren't bundled. Symlink from Hermes's node_modules (`~/.hermes/hermes-agent/node_modules/zod`) or install via npm (`npm install croner` in a temp dir, then symlink). Verify `require()` resolves.
6. **9Router integration**: create `opencode.json` (or equivalent) with 9Router baseURL (`http://127.0.0.1:20128/v1`) and all model IDs from `/v1/models`. Set engine to `openai-compatible`. Use `NINEROUTER_API_KEY` from `~/.hermes/.env`.
7. **Bot config**: set default bot's model to a non-reasoning model (see pitfall above). Bot ID is in `bots.json` / `default-bot.json`.
8. **Start**: `openmausbot serve --port 8799 --no-pair` (foreground, not daemonized). Use `start.sh` wrapper that exports PATH, NINEROUTER_API_KEY, OMB_DATA_DIR, OMB_DUCKDB_DIR.
9. **Expose**: Tailscale serve (tailnet-only) or Cloudflare Tunnel (public). OMB is not daemonized — dies when terminal session ends; needs systemd unit for persistence.
10. **Open-source edition**: without `OMB_LICENSE_KEY`, composio managed mode is unavailable. Built-in agents integration still works via agents-proxy.js.
