---
name: vps-service-exposure
description: Use when exposing a VPS service via Tailscale or Cloudflare.
---

# Exposing VPS services (Tailscale / Cloudflare Tunnel)

## Decision: which mechanism
- **Tailscale serve** — tailnet-only, most private; needs Tailscale app active on the client device.
- **Tailscale funnel** — public internet via Tailscale; no domain needed, but public.
- **Cloudflare Tunnel** — public internet under the user's own Cloudflare domain; required when a third party (e.g. app registries) demands a user-owned domain with valid HTTPS.

## Tailscale procedure
1. Install: `curl -fsSL https://tailscale.com/install.sh | sh` (needs sudo; ask approval — VPS convention is sudo-free otherwise).
2. `sudo tailscale up` → give the user the login URL; the hostname may differ from the VPS's old name — read it back with `sudo tailscale status`, never assume.
3. Tailnet-only: `sudo tailscale serve --bg <port>`. Public: `sudo tailscale funnel --bg <port>`. Verify from outside with curl before reporting success.
4. Tailscale funnel: one hostname = one funnel target. Re-running funnel with another port silently re-points the URL — tell the user what moved and how to switch back. **Cloudflare Tunnels are multi-hostname instead:** one cloudflared connector serves many Public Hostname rules (e.g. `app.domain → :3100` and `9router.domain → :20128`) — adding a service = one new ingress rule (dashboard or configurations API, see token-mode pitfall below), no new connector needed.

## Cloudflare Tunnel procedure (remote-managed, preferred)
1. Install: `curl -fsSL .../cloudflared-linux-amd64.deb -o /tmp/c.deb && sudo dpkg -i /tmp/c.deb`.
2. Have the user create the tunnel in **one.dash.cloudflare.com → Networks → Tunnels** and send the connector token (starts `eyJ...`). Then: `sudo cloudflared service install <eyJ-token>` — installs as enabled systemd service, survives reboot. For user-scoped tunnels (no sudo), write a `~/.config/systemd/user/<name>-tunnel.service` unit with `ExecStart=/usr/bin/cloudflared --no-autoupdate tunnel run --token <eyJ-token>`, then `systemctl --user daemon-reload && systemctl --user enable --now <name>-tunnel` — check `Linger=yes` so it survives logout.
3. Add the Public Hostname. If a Cloudflare API token with DNS:Edit is available, create/update it via API instead of the dashboard:
```http
POST /zones/<zone_id>/dns_records
{"type":"CNAME","name":"<subdomain>.<domain>","content":"<tunnel-id>.cfargotunnel.com","proxied":true}
```
Read the token from the existing secret store; never print it. Confirm with `GET .../dns_records?name=<fqdn>` and check `success`, `type`, `content`, `proxied`.
3b. Otherwise guide the user to add it in the same dashboard (subdomain, domain, Type HTTP, URL `127.0.0.1:<port>`).
4. Verify end-to-end: for a proxied CNAME, public resolvers return Cloudflare A/AAAA, not CNAME — an empty `dig +short CNAME` is normal. Resolve the hostname (A/AAAA), curl from the VPS/external path, confirm the served content/title is the expected app, and confirm `systemctl is-enabled cloudflared`. If `dig`/`host` resolve but `curl`/Python `getaddrinfo` still fails, treat it as a local resolver issue, not a missing record; prove with `dig @1.1.1.1` and `curl --resolve ...:443:<ip>`, then fix/flush the local resolver before claiming the URL works from the owner's machine.
5. Token validation before installing anything: run `cloudflared tunnel run --token <value>` briefly and confirm `Registered tunnel connection` plus the tunnelID matches the dashboard — a dry-run beats installing a service on an untested token.

## Cloudflare Tunnel fallbacks
- If local `cloudflared tunnel create` / `tunnel login` fails with missing `origincert` / `cert.pem` in a headless session, stop retrying named-tunnel creation. Do not keep writing new local tunnel configs when an existing connector is already running.
- For immediate testing, use a **quick tunnel** only if you can also surface its ephemeral URL from logs for verification. Otherwise, skip quick tunnels and move straight to the remote-managed flow.
- For a permanent URL: build the static artifacts first, then have the user create/attach the tunnel and Public Hostname in the Zero Trust dashboard, then verify from outside.
- After changing the backend service behind a quick tunnel, restart the tunnel service and fetch a fresh ephemeral URL from logs; old quick tunnel URLs often return 530/1033 until a new tunnel is established.

## Quick tunnel as service
- User-level quick tunnel service pattern: `ExecStart=/usr/bin/cloudflared --no-autoupdate tunnel --url http://127.0.0.1:<port>` in `~/.config/systemd/user/<service>.service`. Enable with `systemctl --user enable --now <service>`.
- Quick tunnel URL is ephemeral and changes on restart. Always read it from `journalctl --user -u <service> --no-pager` after startup; do not cache or reuse an old URL.
- If a user-level tunnel service enters restart loops after changing `--config`, remove the bad `--config` arg before debugging further. A wrong config path or `origincert` reference will fail every start.

## Named-tunnel local-CLI limitation
- Even with a valid `/etc/cloudflared/token` connector token (`eyJ...` base64 JSON containing `AccountTag`, `TunnelID`, `TunnelSecret`), headless local CLI management is still blocked for `tunnel route dns`, `tunnel create`, and `tunnel list` because `cloudflared` requires `cert.pem` for those operations.
- `cloudflared tunnel run --token-file /etc/cloudflared/token <tunnel-id>` can run an existing tunnel, but it does not add Public Hostname routes. Route management must happen in the Zero Trust dashboard.
- When multiple hostnames share one connector token, do not assume local config files will add or override routes. Update Public Hostnames from the dashboard, then verify the effective route from `journalctl -u cloudflared` before changing backend services.

## Three.js / Vite deployment notes
- For static Vercel deployment of Three.js apps, a working minimum is: `index.html` + bundled JS asset(s). No server-side rendering is required.
- Code-split Three.js with `manualChunks` if the bundle exceeds Vercel's warning limit. Separate `three-core`, controls, and loaders/samplers to keep the main chunk small and load heavy addons only when needed.
- Large head-model sampling should be done in a dynamic-import path so the heavy loader chunk is not part of the initial critical bundle.
- `CI=1 npm run build` avoids watch-mode behavior in non-interactive shells. Use it for deterministic builds in scripts and CI.
- After changing filenames via code splitting, redeploy using the actual files emitted by Vite. Do not continue sending the old single-bundle asset name.
- Vercel production URLs may still return HTTP 302 even when the deployment is `READY`; that can be SSO/account gating, not a deploy failure. Verify by checking Vercel deployment state via API when in doubt.
- `VERCEL_GET_PROJECTS` can return an empty list even when the account has projects and active deployments. When project lookup returns nothing, fall back to `VERCEL_GET_DEPLOYMENTS` with a known project ID from prior session context.

## Token rotation
- **Rotating a tunnel token in the dashboard invalidates the old one immediately for new connections** — an already-connected cloudflared session can keep serving for a while, which masks the breakage; the tunnel dies permanently at its next restart. After any rotation: validate the new `eyJ...` token with a brief `cloudflared tunnel run --token` dry-run (expect `Registered tunnel connection`), update the `--token` value inside the service unit, then `systemctl --user daemon-reload && systemctl --user restart <unit>`, and confirm fresh `Registered tunnel connection` lines in `journalctl --user -u <unit>`.
- The dashboard may surface several token-ish values (API keys, WARP enrollment values). Only `eyJ` base64-JSON tokens (`{a,t,s}`) work as connector tokens; test anything else before installing it, and delete the invalid value from disk afterward.

## Delivering secrets & one-time tokens to the user

When the user supplies a secret as an uploaded file or asks you to hand one back, never generate it yourself — the value is theirs to choose.

- Never print a secret, credential, or token-bearing URL into chat or a log. Write it to a file with `chmod 600` and hand it over as a `MEDIA:/absolute/path` attachment; state that the value is hidden on purpose.
- Parse a supplied secret document straight into the target `.env` and `shred -u` the source file afterward. If the document contains only the generation command and not the generated value, ask the user for the value — never generate a secret they said they would choose.
- One-time login tokens (`?token=...`, app "web:" journal lines) are consumed on first use and rotate on service restart. To mint a fresh one: `shred -u` the old file → `sudo systemctl restart <unit>` → read the newest journal line (`sudo journalctl -u <unit> --no-pager | grep <marker> | tail -1`) → write the new URL to a fresh 600 file. Confirm the service is healthy via an unauthenticated endpoint instead.
- **URL-token services (DSH-style): a bare 401 is the expected unauthenticated response, not a login failure.** Verify the route and ingress separately with an unauthenticated request (401/404/403 is acceptable evidence of reachability), and only test the functional URL with a fresh token obtained from the issuing system. Never treat the token URL as a login flow or curl it just to "check" — it may be one-time and consumed.
- Do NOT curl/open a freshly minted token to "verify" it — that consumes the one-time token before the user can use it.
- After the user confirms use, `shred -u` the delivered file.

## Installing Docker on the VPS (headless, sudo)

When a compose-based service needs Docker and it is absent:
- Install with `DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true sudo -n apt-get install -y -qq -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" docker.io docker-compose-v2` — the force-conf flags stop debconf dialogs deadlocking a no-TTY shell.
- If apt reports "dpkg was interrupted", run `sudo dpkg --configure -a` before retrying — a half-configured dpkg blocks every later apt install.
- `sudo usermod -aG docker <user>` then exercise it immediately with `sg docker -c '<docker command>'` — group membership does not apply to an already-running shell, otherwise `docker ps` denies access to `docker.sock` until re-login.
- `sudo systemctl enable --now docker containerd`; confirm with `docker version` and `docker compose version`.
- Publish container ports on loopback (`ports: ["127.0.0.1:<host>:<container>"]`) for tunnel-served services — a bare `8080:8080` exposes the origin on the public interface and bypasses the tunnel's token gate.

## Pitfalls
- **Deploying a compose app behind an existing tunnel: see `references/compose-service-deploy.md`** — loopback port mapping, starting only the app service, adding ingress + DNS via API, and auth registries seeded only in tests.
- **Cloudflare challenges scripts using the default Python User-Agent** (`urllib` gets 403 while curl or `User-Agent: Mozilla/5.0` gets 200). Verify tunnel-served endpoints with curl or a browser UA before treating a 403 as a broken origin or auth bug.
- **Do not trust the deploy doc's health path.** Read the app's actual route definitions and verify the exact path before reporting health success; if the required path differs, add a read-only alias and rebuild rather than claiming the documented path works.
- **Before issuing device tokens, grep where the auth registry is populated.** A registry seeded only in the test harness leaves every production token endpoint at 401 — add env-based registration and rebuild.
- **A selftest that starts its own server binds its own port** — confirm that port is free and distinct from the production bind before running it.
- **OMB (OpenMausBot) webhook endpoints: see `references/omb-webhooks.md`** — route is `/hooks/wh_<id>` (not the UUID), secret only obtainable via rotate, deliveries are async (`202 {runId}`, reply lands in a new thread — synchronous callers need a bridge), tunnel routes editable via Composio, Bot Fight Mode breaks server-to-server fetches. The reference also covers app-level host fences (DSH `--trusted-host`), token-gating WebSocket proxies (noVNC), and where auth tokens surface in service journals.
- **Deploying a Node+MySQL self-hosted app natively (no Docker): see `references/node-app-vps-deploy.md`** — MariaDB over Docker on small disks, Prisma migrate, systemd user units, and the ESM-only-dependency pitfall.
- **A tunnel-served API called from another cloud (Vercel/CI) can be silently blocked by Cloudflare Bot Fight Mode**: the caller sees a thrown fetch or a generic 'network error'. Never conclude 'the relay is down' from a generic caller-side error — add a temporary debug route in the caller app that performs the same fetch and returns `{status, ms, body.slice(0,120)}`, then read the actual status/body shape. Remove the probe and redeploy afterwards.
- **Repointing an existing hostname's ingress is a last resort, not a shortcut**: a hostname borrowed from another live project breaks that project the moment its origin comes back, and reads to the user as a domain misconfiguration. Create a NEW hostname + DNS CNAME first (via `composio proxy`, see the reference); repoint only when DNS truly cannot be created, and confirm with the user before doing it.
- **Behind cloudflared, the origin socket address is always loopback** — loopback-based allow-listing lets the whole internet through a Public Hostname. Gate powerful endpoints with a token (e.g. `ZB_*_AGENT_TOKEN` env in the service unit) and, when IP-filtering, read `CF-Connecting-IP` instead of the socket address.
- **Config changes to a remote-managed tunnel propagate within seconds** — after the user saves a Public Hostname change, re-check `journalctl -u cloudflared` for the effective `originService=` (`http://` vs `https://`) before concluding whether their edit applied.
- **Two different tokens exist.** A Cloudflare API token (`cfk_...`) does NOT work with `cloudflared service install` — only the tunnel connector token (`eyJ...` base64 JSON). If a `cfk_` token arrives, delete the file from disk and tell the user to revoke it in the dashboard, then request the `eyJ...` one.
- **`sudo cloudflared tunnel login` often fails to fetch cert.pem** (download lands in the user's browser instead). Skip cert-based login entirely; the remote-managed token flow avoids it.
- **Cloudflare edge certs cover only ONE level of subdomain** — `a.b.domain.tld` under zone `domain.tld` gets `sslv3 alert handshake failure` (Universal SSL wildcard = `*.domain.tld`); tunnel and origin are fine. Pick a level-1 hostname (e.g. `yt.domain.tld`, not `yt.maus.domain.tld`) — the same constraint applies to OAuth redirect URIs.
- **Check whether the connector is token-mode BEFORE editing local tunnel config files** — `ps aux | grep cloudflared` showing `--token-file` means remote-managed: edits to `/etc/cloudflared/config.yml` are silently ignored. Edit ingress via the configurations API instead.
- **Tunnel 502 with 'first record does not look like a TLS handshake'** = Public Hostname Type set to HTTPS while the origin is plain HTTP. Fix: Type → HTTP in the dashboard. The user may not find the Type dropdown — it lives in one.dash.cloudflare.com (Zero Trust, Free plan is enough), not the main dash.cloudflare.com.
- **Accessing `*.ts.net` from a phone may need the Tailscale app active (exit node on)**; DNS resolution fails otherwise. Funnel via a Cloudflare domain has no such requirement.
- Old hostnames persist in configs (serve status, docs). Always re-read `tailscale status` and the tunnel status before giving the user a URL.
- **Named tunnel creation is not reliably headless.** When blocked by auth/cert requirements, fall back to remote-managed tunnel creation in the dashboard instead of looping on local CLI auth.
- **Composio MCP bridge can desync.** If tool calls return `executeTool is not defined`, do not keep retrying the same MCP call; switch to `composio execute <slug> --data @file --skip-connection-check` directly. Large payloads must use `--data @file`; inline JSON may exceed the CLI argument limit.
- **Composio Vercel projects list can desync.** `VERCEL_GET_PROJECTS` may return empty while `VERCEL_GET_DEPLOYMENTS` with a known project ID still works. Use the known project ID from session context when the list is empty.
- **Vercel static deployment via Composio expects actual emitted files.** When using code splitting, upload every file from `dist/`, including renamed chunk filenames; otherwise the live deployment will still serve the old bundle.
- **Vercel READY state may still return HTTP 302.** That is usually SSO/account gating, not a deploy failure. Verify deployment state via Composio API and treat 302 as expected when the project has authentication enabled.
- **Quick tunnel URLs are ephemeral and can break after backend changes.** After changing the service behind a quick tunnel, restart the tunnel service and fetch the fresh URL from logs; do not reuse an old quick tunnel URL blindly.
- **Quick tunnel hostnames can become unresolvable even after restart.** If a quick tunnel returns Cloudflare 530/1033, fetch a new ephemeral URL rather than retrying the same hostname; the old hostname often remains invalid even after a new tunnel connects.
- **Verify websocket endpoints over HTTP/1.1**: `curl -i --http1.1 -H 'Upgrade: websocket' -H 'Connection: Upgrade' -H 'Sec-WebSocket-Key: <base64>' -H 'Sec-WebSocket-Version: 13' <url>/websockify` — expect `101 Switching Protocols`. Over default HTTP/2 curl cannot perform the Upgrade handshake and may show 404/400 even though the tunnel and origin handle websockets fine (noVNC/websockify behind Cloudflare Tunnel works).
- **When using systemd, validate the service file before switching ExecStart.** A wrong `--config` path or missing `origincert` can put the tunnel unit into permanent restart loops; test the command once, then update the unit.
- **When deploying post-processing or shader changes, verify both visual output and deployed JS payload.** A local rebuild can succeed while the live deployment still serves the previous bundle if the upload payload is built from stale `dist/` files or incorrect asset names.
- **Token-mode tunnels ignore local `/etc/cloudflared/config.yml`** — ingress is remote config. Read it via `composio proxy 'https://api.cloudflare.com/client/v4/accounts/<account_id>/cfd_tunnel/<tunnel_id>/configurations' --toolkit cloudflare`, update via `-X PUT --data @file` with `{"config":{"ingress":[...],"warp-routing":{"enabled":false}}}`, always including ALL existing hostnames plus the `http_status:404` catch-all (replace-style edit).
- **When a hostname 404s immediately after a tunnel/ingress cutover, check the DNS CNAME target before editing ingress.** A healthy connector and a local origin returning 401 can still sit behind a CNAME pointing at the OLD tunnel, whose config lacks the new rule and falls through to its catch-all 404. Resolve `dig +short CNAME host` against the intended tunnel ID; only then compare ingress rules and journal logs. Changing ingress while DNS still points elsewhere produces a false origin/route diagnosis.
- **A 404 from the Cloudflare API is not evidence a route is missing.** A tunnel-only token returns 404 on `/configurations` and `/dns_records` even when routes exist; check token scope/dashboard before concluding a cutover failed. Use `dig` plus host journal logs to separate DNS/route/token scope from an origin problem.
- **Copy the tunnel ID from the connector token, never from memory** — decode the token's JWT payload (`"t":"<tunnel_id>"`) and use it verbatim in CNAME targets; a mistyped ID yields Cloudflare 530 on the hostname while local services stay healthy, which reads like an origin problem.
- **composio Cloudflare DNS + tunnel config both work via the generic proxy path** — `composio proxy https://api.cloudflare.com/client/v4/zones/<zone_id>/dns_records[?name=...]` (GET/POST/DELETE with `-X` + `--data @file` + `content-type: application/json`) and `.../accounts/<account_id>/cfd_tunnel/<tunnel_id>/configurations` (GET read, PUT replace-style full ingress). If a 10404 shows up, fall back to `composio execute CLOUDFLARE_*` slugs. A zone GET (`.../zones/<zone_id>`) also yields the `account_id` the cfd_tunnel path requires.
- **GitHub private-repo tarballs via composio come back wrapped**: `composio proxy .../tarball/main > file` writes a JSON envelope whose `binary_data.url` is a signed download URL — curl that URL for the real tarball instead of untarring the JSON.

- **Drive-based VPS backup scripts (rotation, split uploads, systemd PATH): see `references/drive-backup-rotation.md`** — keep-N retention, /tmp garbage from failed runs, ~350–400 MB split rule for composio uploads, and the service-unit PATH fix.

## YouTube OAuth callback service (self-hosted token owner)
- Runbook pattern for moving an integration off a third-party proxy (Composio) onto the VPS with the user's own Google Cloud project: dedicated system user (`useradd -r -s /usr/sbin/nologin`), `/opt/<name>` mode 700, tiny stdlib-only Python HTTP server (no pip) on a loopback port, env file mode 600 holding CLIENT_ID/SECRET/REDIRECT_URI, systemd unit with `NoNewPrivileges=true` + `PrivateTmp=true`, loopback port exposed publicly via the existing CF tunnel — no Caddy/certbot and no open ports.
- Add a sudoers NOPASSWD rule ONLY for the token-fetch script (`agentuser ALL=(ALL) NOPASSWD: /opt/<name>/get_access_token.py`) so routines can mint tokens without seeing the client secret; the script reads the env file itself so it works outside systemd.
- Token file layout: store `expiry` in the JSON (epoch + expires_in); refresh proactively when < 60 s remains; `prompt=consent` + `access_type=offline` on the auth URL to always get a fresh refresh token.
- OAuth consent screen left in **Testing** mode ⇒ refresh token expires in **7 days** (re-authorize weekly via `/auth`) until the app is published/verified — a 'suddenly revoked' token after ~a week is this, not a bug.
- See also `references/9drive-storage-gateway.md` for the same Testing-mode expiry pattern on Drive tokens.
- Full working code (stdlib app.py, token refresher, unit, sudoers wrapper) + verify/pitfall list: `references/google-oauth-callback.md`.

## 9Drive storage gateway (niudrive)
- **Deploying or maintaining the 9Drive instance on zb-vela, or wiring device backups into it: see `references/9drive-storage-gateway.md`** — native deploy specifics (OAuth seeding into DB, Testing-mode token expiry), snake_case table names for DB inspection, and the multi-device backup pitfall (socket-writing backup scripts leave DB rows on the machine that ran them; route device backups through the REST API as `9drive/<device>/...` instead). The repo's `backup/backup-device.mjs` is the canonical API-based multi-device script (env `NINEDRIVE_DEVICE` sets the folder prefix); `backup/backup-documents.mjs` is the legacy socket-writing one — do not reuse it on a second host.
- **Deploying Mac-side PRs from the VPS**: fetch FULL files via the contents API (`.../contents/<path>?ref=<sha>` → decode base64 `content` field) and verify each against the expected git-blob hash from the PR files API — the commit `patch` field is TRUNCATED for multi-hunk diffs and silently produces a broken file; the PR files API's per-file `sha` is the blob hash to match locally (`sha1('blob <len>\0'+data)`).
- **PUT the contents API needs the FULL 40-char blob sha** of the file being replaced — a 10-char prefix fails with 'does not match'. Rate-limit pattern: retry with sleep 40–60 s, up to 3×.
- **DB-affecting backend deploys get a pre-deploy dump first**: `sudo mysqldump <db> --no-tablespaces --single-transaction | gzip > /tmp/<db>-full-predeploy-$(date +%H%M).sql.gz` before `prisma migrate deploy` — additive migrations (new table only) are safe to apply on a live service followed by restart.
- **Folder colors/iconUrl are DB data, not CSS** — a brand remap never reaches them; fix via SQL UPDATE on `folders.color` plus a legacy-hex map in `normalizeFolderColor()` (see zb-vela-ui-debug skill for the full procedure).
