---
name: provider-model-verification
description: "Verify an AI provider/model before relying on it."
version: "1.1.0"
author: Hermes Agent
metadata:
  hermes:
    tags: [provider, model, verification, free-tier, probe]
---

# Provider / Model Verification

Determine whether a provider's *listed* model actually produces output with your credentials — before planning work on it — and whether a free tier is reachable through any path at all.

## When to use
- "periksa provider ...", "cek model X bisa dipakai?", "kenapa model Y error rate limit"
- Adding a new provider/model to Hermes or to a local router

## Workflow

1. **Treat `/v1/models` as a catalog, not proof of access.** Fetch it for names, but never conclude usability from its size — some providers answer 200 on the models endpoint with dozens of entries and still reject every chat call.
2. **Probe each intended model once** with a minimal chat completion (`max_tokens` ~8). Classify by HTTP status + body hint:
   - `200` + content → usable.
   - `200` + EMPTY content + `finish_reason: in_progress` + zero usage tokens → **minimal probe unanswered — escalate, never record dead.** A thinking/reasoning model often stays silent on a bare minimal probe yet answers with full context. Escalate in order: (1) re-probe with a system prompt + larger `max_tokens` (512+); (2) `stream: true`; (3) check the relay's own usage ledger — recent `ok` rows with nonzero `completion_tokens` mean the model is alive for someone; (4) a live agent session producing output on that model outranks the minimal probe. Record the verdict as `usable via full context, minimal probe silent` — never binary-dead from the empty probe, and never verified-working from it either.
   - `500` + "no available channel for this model" / "不存在" → **listed but NOT provisioned for your key** (common on aggregator keys: 20+ advertised, zero wired to your account).
   - `404` + "model not found" → **withdrawn**. A different fact from 500: the id is still in the catalog but the model is gone, not merely unwired to your key. Reporting both as one class loses the reason and the next action.
   - curl timeout / HTTP `000` → registered but backend unresponsive (unusable for production). **Raise the budget before recording this** — see the timeout pitfall below.
   - `401`/`403` → auth-tier or free-tier policy.
3. **Probe the capabilities you'll actually consume, not just chat** — if vetting a production partner, test the use domain (e.g. TTS intelligibility back-to-text). Working chat does not imply working TTS/ASR.
4. **For a free-tier claim, verify two independent paths** before proposing any client-side bridge:
   a. REST directly (curl the chat endpoint).
   b. The vendor's own CLI with its logged-in session (e.g. `opencode run --model opencode/<model>`).
   If the console rejects with "<app>'s free tier can only be used from within <app>", the block is **upstream session-provenance enforcement**. No proxy pool, custom header, or session-UUID trick bridges it — the console verifies request provenance, not the network path. A proxy/relay only helps an IP/routing cause, never a session-entitlement cause.
5. **Timebox to a verdict.** When the conclusion is already formed or probes stop converging (a few sequential timeouts carry the signal of a full sweep), stop and report the evidence + verdict — do not widen the test matrix to burn budget confirming a reached conclusion.
6. **Re-probe live before trusting old notes.** A header/session-forging trick written down in an earlier session may be patched or never verified; confirm it with a live call before building on it.

## Pitfalls
- **Listed-model count ≠ accessible-model count.** A provider can return 200 on `/v1/models` with dozens of models yet reject every chat call (500 no-channel / timeout). Allocate work on probed results only, never on the catalog.
- **App-only free tiers defeat every client-side bridge.** The "can only be used from within <app>" error means the console verifies request provenance; headers, proxies, and forged session UUIDs do not change it. Distinguish IP/routing (proxy fixes) from session-entitlement (nothing client-side fixes) before recommending a relay.
- **"The CLI lists the free model" ≠ "the CLI can use it."** A vendor CLI can show free models yet time out when actually run — verify with real output, not listing appearance.
- **A short probe timeout misclassifies a slow model as dead.** A reasoning-heavy model can blow past a 25 s budget and return `000`, then answer normally on a longer call — so a first-pass sweep writes "unresponsive" into a doc for a model that works, and the next session re-adds it. Re-probe any `000` with a 60–90 s budget (and once more) before recording it as dead.
- **Per-model status is a snapshot that moves in BOTH directions.** A model recorded "no available channel" can be re-provisioned weeks later and answer fine, and a working one can be withdrawn. Never carry a per-model verdict forward from an older report — re-probe that specific model. When you correct an old claim, fix the sentence in place; do not append a contradiction under it.
- **When an API flag's name does not match what it gates, read the panel's own frontend bundle.** Relay/aggregator panels expose admin toggles via a public status endpoint, but a flag can name one mechanism while gating another. Download the SPA's JS bundle (`/static/js/index.*.js`) and grep it for the admin UI's own description of the toggle — that string states what the operator actually configured, and it settles questions the flag names cannot.

## References

- `references/provider-endpoint-capability-probe.md` — probing whether a gateway endpoint can serve a model class: catalog as hint, endpoint as gate; separating capability limits from credential gates.
- `references/aggregator-relay-panel-anatomy.md` — third-party relay panels (New API / one-api forks): public status flags, quota lifecycle, check-in mechanics, and mainland-service constraints on their free tiers.
