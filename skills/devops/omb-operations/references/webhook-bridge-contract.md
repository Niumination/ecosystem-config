# OMB Webhook / Relay Bridge Contract

Use when wiring any external caller (chatbot, voice gateway, watch) to OMB. Read this before writing an adapter — do not guess field names from a generic HTTP helper.

## Two layers

- OMB ingress `:8800/hooks/<endpointId>` is **async**: returns 202 + `runId`, and the bot reply lands in a new thread.
- `~/zb/omb-new/relay-bridge.mjs` on :8801 makes it **synchronous**: poll `runtime.db` assignments by `requester_run_id` → `assignee_thread_id`, then read the newest `messages.db` row where `role='bot'` and `kind='text'`.

## Verified call contract

```
POST http://<host>:8801/hooks/<endpointId>
content-type: application/json
authorization: Bearer <OMB_WEBHOOK_BEARER>
body: {"message":"<user text>","state":"idle"}
```

- The body key is **`message`**, not `text` or `prompt`; `state` defaults to `idle`.
- `200` → `{"reply":"<answer text>","runId":"...","threadId":"..."}` — the answer field is **`reply`**, not `answer`.
- `202` → `{"runId":...}` means timeout waiting for the bot; never report that as a successful answer.
- `4xx` → `{"error":"..."}`.
- Bearer comes from `~/zb/omb-new/relay-bridge.env` (`OMB_WEBHOOK_BEARER`); never print it.

## Create/manage webhooks through the API (no GUI required)

- `GET /api/webhooks` → `{webhooks:[{id,endpointId,name,prompt,botId,runOn,enabled,...}], attempts, ingress}` — discover existing `wh_...` IDs here, not by grepping binaries.
- `POST /api/webhooks` with `{name,prompt,botId,runOn:"maus",enabled:true}` → OMB generates the `endpointId`.
- `PATCH /api/webhooks/<id>` `{enabled, verificationPending:false}`; `POST /api/webhooks/<id>/test` `{event:"openmaus.test",message:"..."}`; `GET /api/webhooks/<id>/address` for the credential.
- Resolve `botId` by name from `bots.json`; treat UUIDs as live state, not constants.
- One bot → one webhook per surface: never reuse a production webhook for a new integration, or replies get routed to the wrong surface.

## Reachability from a container

`relay-bridge.mjs` binds `127.0.0.1` by default; a container cannot reach it via the bridge IP or `host.docker.internal` (connection refused / unresolved name). **Do not move the primary listener** — the production cloudflared `ombrelay` route connects to `127.0.0.1:8801`, so rebinding it silently kills the live humanoid chat. Add a SECOND listener instead: keep `BRIDGE_HOST=127.0.0.1` and add `BRIDGE_EXTRA_HOST=<docker bridge gateway IP>` to `~/zb/omb-new/relay-bridge.env`, serve `GET /health` locally in the extra listener, then forward other requests to the same handler. Verify both listeners with `ss -ltnp | grep 8801` AND `curl https://ombrelay.abstract.biz.id/health` after restart.

Never bind `0.0.0.0` on this host when the firewall is inactive (`ufw status` → inactive): the bridge is bearer-protected only and would be exposed publicly. Bind the explicit loopback + bridge IPs.

## End-to-end verification

Call the bridge with a real message, require a non-empty `reply`, and time it — a synchronous OMB round trip is typically ~8–15 s. Do not treat an HTTP 200 from an upstream proxy alone as proof; inspect the answer text.
