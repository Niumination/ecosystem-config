# Free model lanes (keyless + free-tier) for 9Router / Hermes / OMB

All lanes below are OpenAI-compatible Chat Completions. Treat every roster as
volatile: probe `GET <base>/models`, then one real `/chat/completions` call,
before wiring anything as a default model. A model listed in a catalog or a
9Router UI menu is NOT evidence it still answers.

## Verified keyless lanes (no account, no key)

| Lane | Base URL | Auth | Notes |
|---|---|---|---|
| Kilo AI Gateway | `https://api.kilo.ai/api/gateway` | none for ids ending `:free` | 200 req/h/IP on the anonymous pool; catalog is large, the `:free` slice is small; several free ids do tool calls |
| OVHcloud AI Endpoints | `https://oai.endpoints.kepler.ai.cloud.ovh.net/v1` | none | Only models priced `0` answer keyless; also hosts whisper (ASR) |
| LLM7.io | `https://api.llm7.io/v1` | placeholder `Bearer unused` | Anonymous tier is a small turbo subset (~10 req/min); a free token from the dashboard lifts limits |
| OpenCode Zen | `https://opencode.ai/zen/v1` | none | Free ids are the ones named `*-free`; commonly returns `429 FreeUsageLimitError` when the calling IP already spent its window |

Lane families to re-check rather than assume: OpenRouter `:free` ids (need a free
account key), Groq / Cerebras / Gemini free tiers (need a free signup), NVIDIA NIM
trial, HuggingFace router. `https://freellmapi.link/` and
`mvalentsev.github.io/awesome-free-ai-coding` track which lanes are currently live.

Community reference implementation of the same idea: `Ebony-Vinyl/dsh-our-free-model`
(a DeepSeek-Harness plugin). Its free lanes are the OpenCode keyless gateway plus the
Kilo free pool — the plugin itself is desktop-only and is NOT needed here; borrow the
endpoints, not the plugin.

## Add a keyless lane to 9Router as a custom provider

9Router wants an API key field for every provider; give it a dummy (`unused`,
`not-needed`, `kilo-free`). The upstream ignores it — EXCEPT Kilo and OVHcloud,
which return 401/403 if any `Authorization` header is sent. For those lanes set
the 9Router apiKey to an empty string and verify the router omits the header;
LLM7 works with `Bearer unused`.

Supported write path: the admin REST API needs a browser session (JWT) the agent
does not have, so the working method is direct DB edit then service restart
(STOP → write → START, mirror of the OMB routine rule): insert a
`providerConnections` row (shape: `provider` = `openai-compatible-chat-<slug>`,
`data` JSON = `{apiKey, providerSpecificData: {prefix, apiType: 'chat', baseUrl,
nodeName, connectionProxyEnabled: false}}`), plus one `kv` row per model in scope
`customModels` (key `<prefix>|<model-id>|llm`, value JSON with providerAlias/id/
type/name). Always back up `data.sqlite` into `~/.9router/db/backups/` first.
Kilo's chat path has NO `/v1` segment (`https://api.kilo.ai/api/gateway`), unlike
OVH and LLM7 which end in `/v1` — set baseUrl accordingly or every call 404s.
A fallback combo lives in the `combos` table; check an existing row or the app
bundle for the exact `models` JSON shape before inserting a new one.
After restart, prune menu entries whose upstream is gone — a dead `:free` id only
produces 404s and makes the picker untrustworthy. Verify each new id THROUGH
9Router (some answer upstream but are rejected by the routing table), and probe
with a tool-calls check if the consumer needs tools.

## Probe pattern that survives real responses

9Router can prefix the JSON body with whitespace/newlines, so `requests`' strict
`r.json()` raises `Extra data ...`. Parse from the first `{` with a raw decoder:

```python
import json, requests
t = requests.post(url, headers=h, json=payload, timeout=120).text
i = t.find('{')
obj, _ = json.JSONDecoder().raw_decode(t[i:]) if i >= 0 else ({}, None)
```

Check `choices[0].message.content` is non-empty AND, if the consumer needs it,
`choices[0].message.tool_calls` is present. Free reasoning models often burn the
whole `max_tokens` on reasoning and return empty content.

## Ordering rule

Route every new lane through 9Router instead of adding it directly to Hermes or OMB:
one API key, one place to add/remove lanes, combos and fallback chains, and usage
metering in `usageHistory`. A direct-to-Hermes provider is only justified for a lane
9Router cannot express (e.g. a local notebook endpoint with a pinned context window).

## Privacy

Every free pool states that prompts may be logged upstream. Never route credentials,
secrets, or the user's private documents through a free lane.

## Standing user decisions

- The Mac runs its OWN 9Router with its own config — never bind the VPS 9Router to
  Tailscale or change its `-H 127.0.0.1` unit to give the Mac access (user decision).
- After adding lanes, document them in `~/zb/free-model-access-research.md`; this is
  zb-vela ecosystem config, never the Kaggle repo.
