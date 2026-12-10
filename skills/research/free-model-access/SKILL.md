---
name: free-model-access
description: Use when finding or wiring free AI model APIs for agents.
---

# Free Model API Access

## Hard rules
- **Probe before claiming**: chat-test the lane from the actual egress (VPS IP) with a 1-line completion before recommending it — catalogs list models that answer 429/404 from a shared-egress IP (OpenCode Zen does this). GET /models alone is not proof.
- **Never send credentials/secrets through free lanes** — every keyless free pool states upstream may log prompts to improve services.
- Rosters change or vanish without notice: always re-GET `/models` and treat `:free`/`isFree` entries fresh each time you wire a lane.
- Anonymous IP limits (Kilo 200 req/h) are per egress IP; a 429 on one host may be fine from another.

## Procedure: wiring a free lane into Hermes / a zb-group worker
1. GET `<base>/models`, filter free tier.
2. Probe tool calling (a dummy `get_weather` tool) — needed for agent use; several free models chat fine but never emit tool_calls (e.g. ernie-flash).
3. Configure as custom provider: base_url + **dummy api_key** (clients require a non-empty key even for keyless lanes).
4. Build fallback chain by rotation, not one lane: on 429 switch model/lane, don't retry the same pool.

## Verified lanes
See `references/free-model-access.md` for the probe-verified table (Kilo, OVH, LLM7, OpenCode Zen, signup tiers) and the recommended fallback chain.

## Source-repo context
The `dsh-our-free-model` plugin (DeepSeek Harness desktop) routes its free lane through the OpenCode keyless gateway + Kilo free pool — the plugin itself is desktop-only; for server-side (Hermes/zb-group) use the gateways directly via base URL.
