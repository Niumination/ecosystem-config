# Diagnosing an unreachable A2A peer

Use when `a2a_call` fails, the agent card will not load, or a peer "looks dead".
Order matters: each step rules out a cheaper cause before you touch config.

## 1. Is the mesh up?

```bash
tailscale status
```

The A2A server binds its **tailscale IP** (`A2A_HOST`). When the mesh is down that address does
not exist, the listener never comes up, and every peer times out **with the config untouched**.
This is the most common cause and the cheapest to fix.

- Remedy: `tailscale up` (reversible with `tailscale down`).
- Then confirm the listener moved: `lsof -nP -iTCP:9900 -sTCP:LISTEN` must show `<tailscale-ip>:9900`,
  not `127.0.0.1:9900`.
- Do NOT edit `config.yaml` or the peer registry for this symptom.

## 2. Is the port really open?

`nc -z` lies on tailnet IPs.

```bash
nc -z -G 5 <tailnet-ip> 9900        # may report OPEN without a completed handshake
curl -s -m 12 -o /dev/null -w '%{http_code}\n' http://<tailnet-ip>:9900/.well-known/agent-card.json
```

Rule: a port claim is evidence only when `curl` (or the real protocol call) also succeeds.
`200` on the agent card means the peer process is alive and serving — stop looking for a dead host.

## 3. Can you reach it another way?

```bash
ssh -o BatchMode=yes -o ConnectTimeout=8 root@<tailnet-ip> 'hostname'
```

`tailscale: tailnet policy does not permit you to SSH as user "root"` is an **ACL** decision,
not a host failure and not a key problem. A2A is then the only channel into that node —
do not report the node unreachable and do not conclude "the VPS is down".

## 4. 401 on `POST` — whose token is wrong?

```bash
curl -s -X POST http://<tailnet-ip>:9900/ \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"message/send","params":{"message":{"role":"user","parts":[{"kind":"text","text":"ping"}],"messageId":"m1","kind":"message"}}}'
# {"code":-32050,"message":"unauthorized"}
```

`a2a_call` surfaces the same failure as a JSON parse error on the error body — read the raw
response instead of trusting the tool error.

**Compare every client-side copy before concluding anything:**

| Source | Path |
|---|---|
| peer registry | `a2a_agents.<peer>.token` in `~/.hermes/config.yaml` |
| vault | `~/Desktop/Niumination/vault/a2a-token.txt` |
| env | `A2A_BEARER_TOKEN` in `~/.hermes/.env` |

- **All identical** (same length, same prefix) → the client is NOT stale. The **server** rejects
  that token: rotated there, or its launchd drop-in never set it. This cannot be fixed from the
  client — the server's credential must be read/updated where it runs. Rotating the *client* token
  to "fix" a 401 guarantees a mismatch.
- **They differ** → the client copy drifted; reconcile to the server's value (vault is the
  single source of truth), restart both gateways, update `docs/registry/a2a-hermes-mac-vps.md`.

## Reporting rules

- Judge a node by its **served hostname / protocol call**, never by its raw IP. A host fronted by a
  tunnel answers nothing on its own IP while serving normally.
- Separate "unreachable from my machine" from "down". Report the first as an access finding with
  the exact command that proved it, and say explicitly that the peer's own health was not verified.
