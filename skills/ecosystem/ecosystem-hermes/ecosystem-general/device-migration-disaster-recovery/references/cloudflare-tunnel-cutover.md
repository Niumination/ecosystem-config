# Cloudflare Tunnel Public Cutover

Use when moving a self-host app from an old tunnel/origin to a new one, or when a migration includes a DNS/CNAME cutover. Data restore and public serving are separate changes; cutover gets its own verification and rollback.

## Preconditions

- Old tunnel/origin still running and its DNS target recorded.
- New app health check on localhost, including auth/login and WebSocket/noVNC if used.
- Tunnel credentials/token stored mode 600; never in chat, logs, plists, or a repo.
- Bot Fight Mode OFF for tunnel hostnames if it blocks cloudflared; it is not a substitute for app auth.
- noVNC needs HTTP/1.1; verify Upgrade/Connection headers and the websocket path.
- A wildcard certificate covers only one DNS level; do not assume it covers subdomains of subdomains.
- Full ingress table with each app and a catch-all 404; no stale catch-all swallowing new hostnames.

## Inventory

```bash
dig +short CNAME <host>
dig +short <host>
curl -sSI https://<host> | sed -n '1,12p'
curl -s https://<host> | grep -o -m1 '<title>[^<]*'
cloudflared tunnel list
launchctl print gui/$(id -u)/<label> 2>/dev/null | grep -E 'state|pid'
lsof -iTCP:<port> -sTCP:LISTEN -P -n
```

Record the old CNAME/target, tunnel UUID or origin, TLS state, and what each hostname actually serves. A 200 on a hostname is evidence only for that hostname at that time.

## Build the new path first with temporary hostnames

Create the new tunnel and write a replace-style ingress table with only temporary hostnames that are not the production CNAME. Include every app plus a final catch-all 404. Start the tunnel, then verify each temp hostname against the real app, including auth/login and WebSocket/noVNC headers if relevant.

Do not include production CNAME hostnames until the app passes. A config that mixes temporary and production hostnames before the app is ready makes rollback ambiguous.

## Cutover one hostname at a time

1. Patch the production CNAME to the new tunnel, one hostname per round. Keep the old tunnel alive and the old DNS target available for rollback.
2. Probe immediately: HTTP status, title/body, the route users need, auth flow, and WebSocket/noVNC if applicable. A single successful page is not proof for every route.
3. Roll back by restoring the old CNAME/target; the old tunnel must still be running. If it was stopped, restart it before rolling back.
4. Record the final state per hostname: old path stopped/kept, new path healthy, rollback command, and the exact time of the cutover.

If DNS appears stale, query independent resolvers (`dig @1.1.1.1`, `dig @8.8.8.8`) before calling a name dead. A negative cache can make one resolver or the local machine disagree; flushing is an owner-approved sudo step, not an automatic fix.

## Decision table

| App state | May the production hostname map to it? |
|---|---|
| ARCHIVED/CONSOLIDATED (data safe, app not installed) | No. Keep the old origin or remove the hostname. |
| RESTORED (files in place, not health-checked) | No. Health-check localhost first. |
| STARTED (local health 200) | Only temporary hostnames. |
| STARTED and publicly verified | Yes, one hostname at a time, with rollback ready. |

## Pitfalls

- Changing every hostname at once multiplies the rollback surface. Use one hostname per round and keep the old tunnel.
- A tunnel job running does not mean the app behind it is up. Verify the app port and the public hostname separately.
- `bootout` may leave a parent/tray child holding the port. Check `lsof` and `pgrep` before reloading; kill the old instance first.
- `load -w` and `bootstrap` have different permission/context behavior. `bootstrap` may be refused inside a supervised gateway; `load -w` may be the practical path, but still verify job state and port.
- A stale temporary hostname or CNAME left after testing can confuse the next cutover. Clean it up or document why it is intentionally kept.
- Cloudflare errors: 502/504 often mean the app/port/timeout is wrong; 530 often means DNS/cert/ingress; 404 often means ingress/catch-all/temp routing. Do not call the origin dead from a public probe alone.
- Keep tunnel credentials/token out of plists and chat; mode 600 is the minimum, and a backup copy is still a secret.
- Delete the old tunnel/record only after the restore drill and owner approval; rollback is the reason the old path stays.

## Verification

- Old path state and rollback command recorded before the change.
- New temp hostname answers through the real app, not just the tunnel.
- Production hostname answers after cutover, with route/auth/WebSocket checks where relevant.
- Tunnel job and app health both report live.
- Exact cutover time and per-hostname state are written down.
