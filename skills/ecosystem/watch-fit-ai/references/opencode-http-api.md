# OpenCode HTTP API — integration notes

Measured on OpenCode v2.2.3 (`opencode serve --service`) as an observation stand-in;
verify per node because builds differ. Always probe with `docs/cek-opencode.sh`.

## Probe results (v2.2.3)

| Probe | Result | Meaning |
|---|---|---|
| `POST /session` | `405 Method Not Allowed` | path exists, method/prefix wrong |
| `GET /api/session` | `401` + `www-authenticate: Basic realm="Secure Area"` | API lives under `/api/`, scheme is HTTP Basic |
| `GET /session` (no auth) | `200 text/html` | root serves the web UI, not the API — do not read 200 here as success |
| `/api/session/create`, `/api/sessions`, `/api/v1/session` | `401` | generic catch-all for `/api/*`; presence of a route must be proven by its METHOD result, not by status alone |
| `Authorization: Bearer <pw>`, `AuthorizationBearer: ...`, `x-api-key: ...` | `401` | only HTTP Basic answered; no Bearer/token header variant was accepted |

Env names seen in the binary: `OPENCODE_API_KEY`, `OPENCODE_SERVER_PASSWORD`,
`OPENCODE_CONFIG_DIR`. `OPENCODE_SERVER_PASSWORD` alone did not unlock Basic in this
build — treat credential setup as unproven until the probe says so.

## Adapter implications

The in-repo adapter assumed:
- `POST /session` → must be re-probed for the current build's create endpoint;
- SSE stream from `POST /session/{id}/message`;
- basic auth `opencode:<password>` (scheme correct, credentials unverified).

Do not "fix" the adapter by changing only the port. The failure order observed was:
bind/hostname → route prefix → method → credentials. Fix them in that order.

## Container-to-host reachability

`--hostname 127.0.0.1` binds to loopback on the HOST. Inside a compose bridge network
`127.0.0.1` resolves to the container itself, so the URL can never work.

Options, in increasing invasiveness:
- **A** rebind agent to `--hostname 0.0.0.0` and target `http://172.17.0.1:<port>`
  (auth still applies; port reachable from any container on the default bridge).
- **B** `network_mode: host` for the gateway service plus `http://127.0.0.1:<port>`
  (simplest, but the service loses its own network namespace — check Caddy/Tunnel wiring).
- **C** keep the agent host-bound and expose it to containers through
  `host.docker.internal` / an explicit internal bind + systemd unit.

Probe from inside the container before choosing; the right answer depends on how the
reverse proxy (Caddy/Tunnel) is wired.

## Diagnostic script

`docs/cek-opencode.sh` (shipped in the repo): process list, root/api probes, Basic auth
against `OPENCODE_SERVER_PASSWORD` read from `.env` (value never printed), docker0 IP,
container-side reachability for three candidate URLs, and a create-session attempt.
Run it on the node that hosts OpenCode and paste raw output back.
