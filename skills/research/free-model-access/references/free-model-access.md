# Free Model API lanes — probe-verified (2026-12-01)

All OpenAI-compatible. Verified by direct HTTP chat probes from the VPS egress.

## Keyless lanes (no API key at all)
| Lane | Base URL | Free models | Limit | Notes |
|---|---|---|---|---|
| **Kilo AI Gateway** (primary) | `https://api.kilo.ai/api/gateway` | `kilo-auto/free` (auto-router, 256k), `nvidia/nemotron-3-ultra-550b-a55b:free` (1M ctx, reasoning), `nemotron-3.5-lightning:free` (1M), `recursive/flint-v1.0:free`, `stealth/glyph-cluster`, `reflection/beam-free` | 200 req/h/IP | Tool calling VERIFIED working on most; catalog: GET `/models` (462 total, 12 free, filter `isFree`). ernie-flash: chat OK, no tool calls. |
| **OVHcloud AI Endpoints** | `https://oai.endpoints.kepler.ai.cloud.ovh.net/v1` | `gpt-oss-120b`, `gpt-oss-20b`, `Olala-v1.0-mini-7A1B`, Qwen3Guard-*, `whisper-large-v3(-turbo)` (ASR) | undocumented | Fully keyless; fastest to answer from VPS. Paid-thin lane also live (Qwen3.6-27B, DeepSeek-V4.1-Flash). |
| **LLM7.io** | `https://api.llm7.io/v1` | Anonymous: `codestral-latest` (send `Authorization: Bearer unused`); with free token (dash.llm7.io): `gpt-oss:20b` + turbo set | anon 10 req/min; token: 60/min, 250/h, ~100k tok/24h | Big catalog but most models are paid (402/401 without funds). |
| **OpenCode Zen** | `https://opencode.ai/zen/v1` | `deepseek-v4.1-flash-free`, `flint-40b-free`, `big-pickle`, `nemotron-3.5-super-vl-free`, `mimo-v2.6-flash-free`, `iceman-free`, `beam-free`, `hy4-flash-free`, `jev-1.13-free`, `seaglass-alpha-free` | metered per session; saturating → 429 `FreeUsageLimitError` | Shared VPS egress often already limited (429 without any request history) — works from other IPs (Mac/phone). This is the free lane behind dsh-our-free-model. |

## Signup-required free tiers (no card; endpoints confirmed live, keys not tested)
- Groq `api.groq.com/openai/v1` (fastest) · Cerebras `api.cerebras.ai/v1` (1M tok/day) · Gemini `generativelanguage.googleapis.com` · Mistral `api.mistral.ai/v1` · NVIDIA NIM `integrate.api.nvidia.com/v1` · HF Router `router.huggingface.co/v1` · OpenRouter `openrouter.ai/api/v1` (`:free` models, 50 req/day anonymous-tier key).

## Recommended fallback chain (Hermes / zb-group)
1. PRIMARY: Kilo `kilo-auto/free` — tool calling + 256k ctx.
2. Fallback 1: OVH `gpt-oss-120b`. Fallback 2: LLM7 `codestral-latest` (Bearer unused).
3. On 429: rotate model/lane; don't hammer one pool.
4. For heavy workloads, one-time signup to Groq + Cerebras + Gemini gives strong always-on lanes.

## Routing keyless lanes through 9Router (verified 2026-12-01)
- 9Router's openai-compatible-chat executor ALWAYS sets `Authorization: Bearer <apiKey>` (combined auth descriptor in chunk `7373.js`); an empty or dummy `apiKey` therefore breaks keyless lanes that reject any Bearer token (Kilo 401 `INVALID_TOKEN`, OVH 403).
- Fix: run a tiny local header-scrub proxy (strip `authorization`/`x-api-key`, forward to upstream) as a systemd user unit, and point the connection `providerSpecificData.baseUrl` (and `providerNodes.transport.baseUrl`) at it. Kilo/OVH then return 200.
- LLM7 wants `Bearer unused` → use the BUILTIN `llm7` provider id with `apiKey:"unused"`; a custom openai-compatible node named llm7 gives "No active credentials".
- Combo models are invoked by bare name (`{"model":"free-chain"}`), NOT `combo:<name>`; they are resolved only when the name has no "/".
- Keep dead 429 lanes out of combos: a `fallback` combo pays the full timeout of each dead entry before advancing.
