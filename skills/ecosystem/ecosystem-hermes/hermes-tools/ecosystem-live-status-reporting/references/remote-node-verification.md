# Verifying Remote Nodes (VPS / headless hosts)

Use when the ask is "catat dan periksa semua server/VPS" or a status report must cover hosts other than
the probe machine. The rule that makes this skill different from a local probe: **judge the node by its
served hostname, never by its raw IP.**

## Order

1. **Mesh VPN first.** `tailscale status` (or the equivalent). If it is stopped, every `100.64/10` peer
   and any service bound to the tailnet address is unreachable *by construction* — say so and stop
   probing those peers; the remedy is starting the mesh, not editing peer config.
2. **DNS + HTTP probe per public hostname**, in one loop. `dig +short` for the address, then
   `curl -s -o /dev/null -w "%{http_code}" -L --max-time 15 https://<host>/`.
3. **Interpret the code** (table below). A `401`/`403`/`404` on a root path is usually a *healthy* gate.
4. **SSH read-only inventory** on any node reachable by key (recipe below).
5. **Read the tunnel config** to turn the domain list into a domain → origin-port map.
6. **Record** into `docs/registry/infrastructure-topology.md` (nodes, access, services, findings,
   evidence) and push. Numbers without a capture timestamp are not reportable.

## Probe loop

```bash
for d in <host1> <host2>; do
  printf "%-32s " "$d"
  ip=$(dig +short "$d" | head -1)
  code=$(curl -s -o /dev/null -w "%{http_code}" -L --max-time 15 "https://$d/" 2>/dev/null)
  echo "dns=${ip:-NONE} http=${code}"
done
```

## Status-code reading

| Observation | Meaning |
|---|---|
| `200` | live |
| `401` / `403` | live, auth-gated — expected for an API/UI behind a token; probe the `/health` style endpoint for a second signal |
| `404` on `/` | live; the service simply has no root route — try a known sub-path or `/health` |
| `502` / `503` | origin not serving: app down, paused by the platform, or a stale tunnel route still pointing at a dead origin. Check the live process/listener and the running cloudflared ingress before declaring the app down. |
| `301`/`308` | live, HTTPS upgrade — follow with `-L` |
| `302` to a SSO/login URL | live behind a deployment-protection gate; the public site is on the custom domain |
| `000` with `dig` resolving | **local resolver failure**, not a dead host — re-test with `--resolve <host>:443:<ip>` |
| `000` with `dig` empty | domain genuinely unregistered — check the zone, names are frequently written with the wrong TLD |

## Read-only SSH inventory

One call, no writes, safe to run against a production node:

```bash
ssh -o BatchMode=yes -o ConnectTimeout=10 <alias> '
  hostname; uptime | tr -s " "
  echo "== docker =="; (docker ps --format "{{.Names}}\t{{.Status}}" 2>/dev/null || echo "no docker")
  echo "== systemd =="; systemctl list-units --type=service --state=running --no-pager --no-legend | awk "{print \$1}" | head -15
  echo "== listen =="; ss -tlnp 2>/dev/null | awk "{print \$4}" | head -12
  echo "== tunnel =="; cat /etc/cloudflared/config.yml 2>/dev/null || echo "no cloudflared config"'
```

Read the hostname rather than trusting the alias — providers rename instances, and an alias in
`~/.ssh/config` can point at a different machine than the one you think.

## Tunnel config is the domain → origin map

`cloudflared` ingress is the authoritative list of what a node actually serves:

```yaml
ingress:
  - hostname: oc.example.net
    service: http://localhost:49374
  - hostname: dsh.example.net
    service: http://localhost:8000
  - service: http_status:404
```

Cross-check each `service` port against the listening sockets from the inventory — a tunnel entry whose
origin port is closed is the node's real fault, and it explains a `502` without any guessing. But
tunnel **disk** config is not always the **live** ingress: a cloudflared process can be running an older
config after the file was cleaned. Check the process start time, `journalctl -u cloudflared` for
`Updated to new configuration`, and the behavior after the last reload/restart. Editing the YAML alone
does not change the running process; a reload/restart does, and it can interrupt every route on that
tunnel. Verify all hostnames and have a rollback before applying.

## Pitfalls

- **Do not report "IP mati" as "node mati".** A tunnel-fronted origin is often firewalled to the tunnel;
  its public IP answering nothing is expected. Report the hostname status as the node status and list the
  IP as a separate item needing re-verification.
- **Compare two hostnames that look related before calling them aliases.** Fetch both and diff the body —
  `maus.` and `zbmaus.` style names can be two entirely different instances with different page titles.
- **A probe cron's FAILED status is not a node status.** Read the run artifact's error class; provider
  credential errors are local.
- **Tailnet addresses are only reachable while the mesh is up**, and an A2A/peer service bound to the
  tailnet address stops listening entirely when it is down — `lsof` will show nothing, which looks like a
  crashed service but is a network-state change.
