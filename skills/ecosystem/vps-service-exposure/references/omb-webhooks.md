# OpenMausBot (OMB) webhook integration via tunnel

## Discovery (do this before asking the user anything)
- Webhook ingress runs on its own port (default `OMB_WEBHOOK_PORT`, seen as 8800) beside the main OMB server (8799). Confirm with `ss -tlnp | grep 8800`.
- List webhooks and the currently advertised ingress base URL without auth from the VPS: `curl -s http://127.0.0.1:8799/api/webhooks` → returns `webhooks[]` (with `endpointId`, `botId`, `secretHash`, `deliveryCount`) and `ingress.baseUrl`.
- Webhook data lives in `webhooks.json` under `OMB_DATA_DIR` (e.g. `~/.openmausbot-ombnew/`). The plaintext secret is never stored — only `secretHash` + `sealedSecret`.

## Route shape
- Endpoint URL: `POST <ingress-base>/hooks/<endpointId>` where `endpointId` starts with `wh_`. The webhook `id` (a UUID) in webhooks.json is NOT the route — using it returns 404 `Unknown webhook endpoint`.
- Auth: `Authorization: Bearer <secret>` (or `x-openmaus-secret` header, or the secret appended as a path segment `/hooks/<endpointId>/<secret>`). No/invalid secret → 401. A 401 from outside proves the tunnel + route are reachable — treat it as a success signal for the network path.
- `GET /health` on the ingress port returns readiness JSON.

## Giving the endpoint a public URL
1. Add a Cloudflare Public Hostname (same tunnel connector as existing hostnames): subdomain of choice, Type **HTTP**, URL `127.0.0.1:<webhook-port>`.
2. Verify from outside: unauthenticated POST should return 401 (route reachable, still gated).
3. Make OMB advertise the public URL by setting `OMB_WEBHOOK_PUBLIC_URL=https://<host>` in the OMB start environment (the `start.sh` behind the systemd unit); otherwise `GET /api/webhooks` keeps reporting `http://127.0.0.1:<port>` and credential URLs handed to third parties are unusable. Restart the unit after changing.

## Secret handling for third-party callers (e.g. a Vercel app calling the relay)
- Rotate to obtain the plaintext: `POST /api/webhooks/<webhook-uuid>/rotate` on the main server — safe when `deliveryCount` is 0 (nothing has ever used the old secret). The response includes the credential URL.
- The caller sets `OMB_RELAY_URL=https://<host>/hooks/<endpointId>` and `OMB_WEBHOOK_BEARER=<secret>`; OMB-side prompt/persona for the webhook is configured in webhooks.json (`prompt`, `botId`, `enabled`).

## End-to-end verification order
loopback POST → 401 without secret; loopback POST with secret → 202 accepted; external POST → 401 without secret; then the third-party app's live path.

## Async caveat: webhook deliveries never carry a reply
- `manager.receive` always returns `202 {accepted, runId}` — the bot runs the task and posts the answer into a **new thread** per delivery; nothing synchronous comes back on the HTTP response. A caller that expects `{reply}` (e.g. a live-site chat) needs a bridge: forward to the ingress, get `runId`, poll `runtime.db` table `assignments` by `requester_run_id` for `status='completed'` + `assignee_thread_id`, then read the reply from `messages.db` (`role='bot' AND kind='text'`, newest by `at`). Bot runs typically complete in ~5-15s; poll every 1.5-2s and budget ~50s. Reading both SQLite files read-only from the VPS is fine; the OMB UI API is not usable for this remotely (its proxy guard 403s requests arriving through a tunnel).
- A working bridge example lives on the VPS at `~/zb/omb-new/relay-bridge.mjs` (systemd `--user omb-relay-bridge.service`, port 8801), sitting between the public hostname and the webhook ingress.

## Editing tunnel routes without the dashboard (Composio)
- When the user's Cloudflare connection in Composio has tunnel scope, ingress routes can be changed programmatically: `composio execute CLOUDFLARE_LIST_TUNNELS --data '{"account_id":"<id>"}'` → `CLOUDFLARE_GET_TUNNEL_CONFIGURATION` → `CLOUDFLARE_UPDATE_TUNNEL_CONFIGURATION`. **The update is replace-style: always send the full ingress list (all existing hostname rules + final `http_status:404` catch-all) or you silently delete working routes.** Propagates within seconds; verify with an external curl.
- DNS records are a separate scope and the DEDICATED tools may lack it (`CLOUDFLARE_LIST_ZONES`/`CREATE_DNS_RECORD` → 403/9109). Before falling back to repointing, try `composio proxy 'https://api.cloudflare.com/client/v4/zones/<zone-id>/dns_records' --toolkit cloudflare -X POST -d '{"type":"CNAME","name":"<sub>.<domain>","content":"<tunnel-id>.cfargotunnel.com","proxied":true}'` — the proxy signs the call with the connected account and often succeeds where the scoped tool token fails. Get the zone id via `composio proxy 'https://api.cloudflare.com/client/v4/zones' --toolkit cloudflare`.
- If DNS creation truly fails, repointing the ingress of an existing proxied hostname whose origin is currently dead is a stopgap — but confirm with the user first and treat it as last resort: a hostname borrowed from another project breaks that project the moment the user brings it back online, and looks like a domain misconfiguration to them. Prefer a new hostname whenever DNS can be created.
- `composio proxy <url> --toolkit cloudflare` signs arbitrary Cloudflare API calls with the connected account — use it for endpoints Composio has no tool for (e.g. `zones/<id>/bot_management`), and it may reach resources the dedicated tools' scoped token cannot.

## Web apps behind the tunnel that need extra wiring
- **App-level host fences**: web apps that validate the host they were started with (e.g. DSH's 'browser-trust fence' 403s `/api` for any other authority) must be restarted with the public hostname allow-listed (DSH: `--trusted-host <domain>` in the systemd ExecStart). Symptom: the page loads but its API/stream calls 403 → UI stuck 'reconnecting'. Patch the unit, `daemon-reload`, restart — and remember a restart of DSH rotates its login token URL; re-read it from the service journal.
- **Auth-gated apps expose their login in the service journal**: DSH prints its one-time `?token=...` URL to the journal (`journalctl -u <unit> | grep 'dsh web:'` — may need the agentuser journal hint workaround); the URL 303s and sets a long-lived session cookie. Surface it to the user as the access link, never the bare hostname.
- **VNC/noVNC needs two passwords kept apart**: the noVNC token gate (proxy-level, controls who reaches the page) is separate from the VNC server password (x11vnc `-rfbauth ~/.vnc/passwd`, prompted by the VNC client). Resetting one does not reset the other. To set the VNC password the user supplied: `x11vnc -storepasswd '<pw>' ~/.vnc/passwd`, then RESTART the x11vnc unit — the file is read at process start, so writing it alone changes nothing. Delete the user's plaintext password file from disk once it is absorbed. Verify with a real RFB handshake (or `vncdotool -s 127.0.0.1::5900 -p <pw> capture /tmp/x.png`), never with a hand-rolled DES challenge implementation — a subtly wrong cipher bit-reversal reports a false 'auth failed' and sends you chasing a working password.
- **WebSocket proxies must be token-gated at the proxy, not the page**: a plain Node http server that authorizes on both `request` and `upgrade` events and pipes the raw socket to upstream (no WS library needed) passes Cloudflare Tunnel fine — verify externally with a curl handshake (`Upgrade/Sec-WebSocket-Key` headers, expect `101`) and with HTTP/1.1, not HTTP/2 (curl's h2 default can't upgrade).

## Cloudflare Bot Fight Mode vs server-to-server callers
- Bot Fight Mode / managed challenge returns **403 with an HTML 'Just a moment...' page** (not JSON) to non-browser fetches — this breaks Vercel functions, CI, or any datacenter caller hitting the hostname, and manifests downstream as a generic 'network error' because callers choke parsing HTML. Test by having the caller fetch the URL and inspect the status + body shape.
- Fix when acceptable: `composio proxy 'https://api.cloudflare.com/client/v4/zones/<zone-id>/bot_management' --toolkit cloudflare -X PUT -d '{"fight_mode": false, "enable_js": false}'`. Free plan has no per-route skip rule for Bot Fight Mode (the sbfm ruleset phase is not exposed), so it is all-or-nothing — tell the user what was disabled and why.