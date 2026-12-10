# Deploying a compose app behind an existing tunnel

Workflow for a self-hosted app shipped as `docker-compose.yml` when TLS/public access comes from an already-running Cloudflare Tunnel. Applies to voice/websocket gateways and similar loopback services.

## When to Use

Deploying a dockerized service behind an existing tunnel, especially one with a bundled reverse proxy that must stay off, a selftest, or device-token authentication.

## Order of operations

1. **Read the repo's deploy doc in full** via the contents API before acting; a plain raw-markdown fetch can be truncated mid-document. Extract the required `.env` keys, the target service name, and which services must NOT be started.
2. **Check the runtime, then the ports.** If Docker is absent, install it first (see the Docker section of SKILL.md). Use `ss -ltnp` on both the documented port and the fallback port before choosing.
3. **Bind the origin to loopback.** Edit compose to `ports: ["127.0.0.1:<host>:<container>"]`. Never publish the container on `0.0.0.0` — that bypasses the tunnel's token gate.
4. **Fill `.env` from user-supplied values only.** Parse the supplied secret file programmatically into the target keys; do not echo values, set `chmod 600`, then `shred -u` the source file.
5. **Build and start only the app service**: `docker compose build <service>` then `docker compose up -d <service>`. Do not start the bundled reverse proxy (Caddy/nginx) — the tunnel already terminates TLS and owns 80/443.
6. **Read the real container name** from `docker ps` — compose derives it from the working directory, not the repo name. Long builds: run in background with a watch pattern on the success line, then verify with `docker ps` and `docker logs`.
7. **Run the selftest**, but first check what port it binds: a script that launches its own `uvicorn` on a fixed port will collide with production if both use the same one. Keep production on the alternate port.
8. **Add the hostname to the tunnel** (skip if the ingress already exists):
   - Discover the account id via `composio proxy https://api.cloudflare.com/client/v4/accounts -t cloudflare --skip-connection-check`.
   - GET `.../accounts/<account>/cfd_tunnel/<tunnel>/configurations`; insert the new ingress **before** the `http_status:404` catch-all.
   - PUT the whole config back with `{"config":{"ingress":[...]}}` — replace-style, so include every existing hostname.
   - If DNS is missing, POST a CNAME to `.../zones/<zone>/dns_records` with content `<tunnel-id>.cfargotunnel.com`, `proxied: true`.
   - Confirm with `getent hosts <host>` and a curl to the public URL.
9. **Verify health from the VPS itself**, not just internally: `curl -s -o /dev/null -w '%{http_code}' https://<host>/health`. If the app's real route differs from the documented one, add a read-only alias in the app, rebuild, and re-verify.

## Device-token auth

Apps that mint short-lived session tokens from a long-lived device secret often keep the device registry in memory. Before handing out credentials:

- Grep for where the registry is populated. If the only `register_device(...)` call is in the test harness, the production token endpoint will always answer 401.
- Add env-based seeding (e.g. `DEVICE_TOKENS=id:secret,id2:secret2`) after the registration function is defined — placing the loop above the function definition raises `NameError` at import. Rebuild and restart.
- Verify positively and negatively: a real device secret returns a session token with a TTL; a wrong secret returns 401.
- Verify the websocket handshake with the issued token (expect the first `state` frame) before telling the user the app is ready.

## Pitfalls

- Cloudflare may challenge `python-urllib` with 403 while curl and browser UAs pass. Set `User-Agent: Mozilla/5.0` in any Python verification script.
- Token-bearing one-time URLs must not be curled for verification — that consumes them.
- Keep the device credential file outside the git working tree so it cannot be committed accidentally.
