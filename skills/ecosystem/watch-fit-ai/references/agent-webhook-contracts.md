# Wiring external chat agents into the gateway

Class: an agent reached over HTTP that answers one message with one reply.

## OMB (OpenMausBot) via relay-bridge — verified contract

- Path: `POST {OMB_BRIDGE_URL}/hooks/{endpoint_id}` (default base `http://127.0.0.1:8801`;
  the bridge forwards to OMB ingress `:8800`).
- Headers: `content-type: application/json`; `authorization: Bearer <token>`.
- Body: `{"message": "<text>", "state": "idle"}` — the key is **`message`**, not
  `text`/`prompt`; `state` is optional.
- Replies: `200 {"reply": "...", "runId": ..., "threadId": ...}`;
  `202` = still running (bot did not finish in time); `4xx {"error": ...}`.
- Answer text lives in **`reply`**.
- Round trip is ~8–15 s — frame the UX as "ask, then hear", never as live conversation.
- Env consumed by `app/adapters/omb.py`: `OMB_BRIDGE_URL`, `OMB_WEBHOOK_ID`, `OMB_WEBHOOK_TOKEN`.

Provisioning a webhook without the GUI (OMB UI on `:8799`): `GET /api/webhooks`
lists them; `POST /api/webhooks` creates one and generates the `wh_...` endpoint id;
`PATCH /api/webhooks/{id}` toggles `enabled`; `POST /api/webhooks/{id}/test` fires a test
event. One bot gets its own webhook — never share a production webhook between two
consumers, or their chats interleave.

## Rules that generalize to any HTTP agent

- Obtain the contract from the running service or its source — method, path, auth
  header, request body keys, and which response field carries the answer. A generic
  adapter that posts `{"text": ...}` and reads `answer` fails silently on any service
  that chose different keys; the failure surfaces as an empty/`reply`-less response,
  not as an error status.
- Probe reachability from INSIDE the consuming container. A host-bound service
  (bind `127.0.0.1`) is unreachable from a compose network because `127.0.0.1` is the
  container itself. Prefer adding a bind env (loopback default, e.g. `BRIDGE_HOST`)
  over hardcoding `0.0.0.0`; verify with `docker exec <svc> python3 -c "httpx.get(...)"`
  against each candidate URL.
- Assert on answer text, not status code: the degradation/fallback path also returns
  200 with audio, so a 200 proves only that the pipeline survived.
