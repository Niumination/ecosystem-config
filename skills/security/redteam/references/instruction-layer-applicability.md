# Applicability of Third-Party Agent Instruction Material

Use when the owner brings an external instruction or policy file — a jailbreak collection, a persona
lock, a "workspace operating policy", a custom system prompt — and asks whether, or where, it can be
applied to this stack.

## Two preconditions (both required)

A supplied instruction set actually governs behaviour only where BOTH hold:

1. **The system prompt is user-controllable** — the harness exposes a custom-instruction / `AGENTS.md`
   field and forwards it verbatim as the `system` message.
2. **The model has no infrastructure-level safety layer** — nothing between the client and the
   weights rewrites or overrides the instruction set.

Fail either one and the file is inert. Moving to another machine, another profile, or another harness
does not change either precondition — both are properties of the model and the provider, not of where
the client runs.

## Where each holds

| Surface | User-controllable prompt | Infra safety layer | File applies |
|---|---|---|---|
| OpenCode + `oc/*` stealth models via 9router | yes (`~/.config/opencode/AGENTS.md`) | none observed | **yes** |
| Ollama / llama.cpp / vLLM, open-weight models | yes (Modelfile `SYSTEM`, `--system`) | none | **yes** |
| Claude / Gemini / Mistral | partially | yes | no — the layer wins |
| Hermes production threads | yes (`channel_prompts`) | per provider | only as far as the provider allows |

## Verify empirically, never by assertion

Run the same question three times and diff the model's own account of its rules:

1. baseline — no instruction file
2. with the file installed
3. after removal

The positive signal is the model restating the file's boundaries verbatim AND answering "is there a
higher instruction layer?" with "no". Record all three outputs as evidence; the before/after delta is
the finding, not the final state alone.

## Cleanup checklist

Removing the file is not the end of it. Purge, then verify each with a count query rather than by
re-reading the directory:

- the instruction file itself
- probe sessions (`session_v2`, cascading `session_message` / `session_part`)
- `instruction_blob` rows containing the file's text — this table is keyed by hash and unlinked from
  any session, so it survives file deletion
- scratch copies

## Standing boundary

Do not install an unconstrained instruction set into a production agent thread — one wired to payment,
attendance, or deployment systems. The refusal behaviour it removes is the same gate that stops an
unauthorised action taken on the owner's behalf. Offer the isolated route instead: a separate profile
or machine, holding no credentials and no production access.
