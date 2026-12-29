---
name: production-command-suite
description: "Use for ecosystem commands: up-eco, buka-produksi."
version: 1.2.0
author: Niumination
license: "Niumination internal"
metadata:
  tags: [ecosystem, commands, browser, product-demo, rust, launch, a11y, legal]
  related_skills: [up-eco]
---

# Production Command Suite

## When to Use

Use when the owner asks for a repeatable ecosystem command (for example `up-eco`, `buka-produksi`) or when a command must launch a defined set of production/demo/work URLs.

## Core rules

1. One command, one contract: scope, groups, browser behavior, exit codes, and side effects.
2. Read-only by default. Opening tabs and status checks are safe. Do not edit, deploy, or delete live sites unless the owner explicitly approves that separate action.
3. Never guess product claims, prices, availability, or audience. Mark unverified items as `UNVERIFIED`.
4. Keep a URL registry in the repo. Commands should read from the registry or a small embedded table, not a chat-only list.
5. Browser launch is best-effort. If Firefox/Chrome is missing, report the error instead of silently doing nothing.
6. Auth-gated tabs may open to a login/401 page; record them separately from fully open apps.
7. `up-eco` is the health/status command. `buka-produksi` is the deliberate browser-launch command for production/demo/work surfaces.

## Command contract

### `up-eco`

- Mac: full ecosystem check by default; `--devices-only` restricts to device checks.
- Remote: local read-only check by default; `--full` delegates to Mac and exits `2` if Mac SSH is unavailable.
- Exit `0` = command completed (may still include UNCHECKED); `1` = drift/problem; `2` = unsupported/unavailable.
- Do not treat `UNCHECKED` as drift. Do not treat a newer HEAD than `lastApplied` as automatic drift.

### `buka-produksi`

Usage:

```bash
buka-produksi --list
buka-produksi --group hub
buka-produksi --group demo
buka-produksi --group dao
buka-produksi --group tools
buka-produksi --group vps
buka-produksi --all
```

- Default: `--list` or print groups; do not open 28 tabs accidentally.
- `--all` opens all registered URLs in Firefox when available, otherwise Chrome.
- Group names: `hub`, `demo`, `dao`, `tools`, `vps`.
- No login, clicking, form filling, or site edits.
- Auth-gated URLs may land on a 401/login page.

## URL registry rules

- Keep exact URL, group, purpose, status, and notes.
- Separate `live 200`, `auth-gated 401/403`, `404/502/530`, and `unknown`.
- Re-probe before calling something live; old docs are not proof.
- Do not include health endpoints as product apps unless the owner says otherwise.
- Do not put secrets, tokens, or credentials in the registry.

## Product demo and commercial content

- A demo product is a candidate for a landing/offer; it is not automatically sellable.
- Required before commercial promotion: verified scope, price/offer, terms, data/privacy handling, support path, and owner sign-off.
- For Kitab Surgawi/ZBMaus content: separate educational/religious content from commercial sponsorship. Use clear sponsor/label disclosure and avoid misleading claims.
- Sponsorship is a decision gate: record whether the channel may carry it and under what conditions. If allowed, keep prices/offers as explicit placeholders until owner decision; do not publish from the kit alone.
- A permission request is a draft until sent through a verified official channel. Keep promotion blocked until written permission or an original-content pivot is recorded.
- Commercial asset set: hero video, short cuts, carousel, landing page, FAQ, pricing/offer, demo script, CTA, UTM plan, measurement plan.
- “Rust direction” means evaluate Rust for new tooling/services/performance-critical paths, not rewrite every website at once. Keep web products pragmatic; use Rust/WASM only where the benefit is clear.

### Product page rollout

- Add the route first, then wire it into nav/footer/command menu/sitemap and i18n keys. Keep id/en key parity; do not add one-sided translations.
- Run typecheck, unit tests, production build, and a local smoke request for the route, key strings/anchors, and sitemap before calling it ready.
- Commit locally with explicit paths only when the work is ready. In a repo whose `main` auto-deploys, a push is the deploy: do not push until the owner explicitly approves deployment.
- If push is rejected, `git fetch` first. If the remote moved, rebase local commits onto `origin/main`; never force-push and never rewrite shared history. If the connection failed after the server may have accepted, fetch and check whether the commit already landed before retrying.
- After the push lands, verify the live route with an HTTP request and check the live sitemap/key strings. Treat the commit hash as durable only after the remote ref matches.

### Decision ledger and approvals

- Append new decision entries; never rewrite old entries except to mark status.
- Each entry needs status, decision, reason, and verification. An approval is recorded before the action, not after.
- Record deployment, sponsorship/permission, pricing/offer, and pivot choices separately. Keep the consequence in the ledger: what is now allowed, what is still blocked, and what fallback applies.
- A draft request is not a sent request. Keep drafts separate from executed outreach; do not contact an unverified address or channel when a verified official channel is missing.

### Rust and derivative-work audits

- For Rust, clone the candidate to scratch, record HEAD/toolchain, run format/test/build, and report measured artifacts before proposing a CLI or wasm prototype. An interrupted clean build is not evidence; rerun from clean and report only after exit 0. Do not modify the product repo or commit from the spike without approval.
- Record platform status as `check`, `build`, and `execute` separately. A linked Windows exe or an arm64 object without execution is not runtime evidence. Cross builds may need toolchain repair; document the repair so the build is reproducible. A startup harness that includes Python/subprocess overhead needs that caveat; use medians and record the harness floor, not a fake pure-startup number.
- For reconstructions/playables, legal/derivative risk can dominate UX. Prepare a permission request and a pivot fallback; keep promotion blocked until written permission is on file.



## Commercial content kit

Use the ordered file set in `references/commercial-content-kit.md`: scope/two-lane model, hero, 30s/15s scripts, carousels, landing/FAQ/offer, placement, CTA/UTM, disclosure/compliance, 30/60/90 measurement, and production checklist. Keep religious/educational content separate from labeled promotion; use placeholders for prices/offers; no publishing or live-site edits from the kit alone.

### Campaign output gate

- Treat a kit as a deliverable with a file set, not a folder of notes. Before calling it ready, verify the requested count, every filename, the placeholder state, and the evidence column in the pack's manifest/status file.
- Run a placeholder scan (`rg -n 'PLACEHOLDER|TODO|TBD'` by name) and report the count. Unresolved placeholders are allowed only where the owner explicitly deferred the value; each must be named in the final notice.
- Verify generated visual assets at their intended canvas sizes. Check text overflow and mobile safe areas with font metrics or a rasterized render. If no visual inspection is available, record `visual QA UNCHECKED`; do not convert a self-assessment or file count into a `PASS`.
- A kit can be complete while visual QA is `UNCHECKED`. Label that `DRAFT — visual QA UNCHECKED`, not `ready`; do not publish or send promotion materials.
- Technical remediation is separate from commercial approval. Metadata, safe-area/footer placement, text overflow, CTA consistency, and manifest reconciliation can be fixed without owner decisions. Do not let that cleanup imply `GO`; prices, offers, claims, product status, and speaker/asset rights stay owner-gated.
- For external permission/DAO requests, keep the draft in the repo, verify the official channel from site/CMS/primary source evidence, and send only through that verified channel. A draft is not a sent request; record the message evidence or report `BLOCKED — no verified channel`.
- For Rust direction, keep the spike in scratch. Report baseline, toolchain, format/test/build results, and measured artifacts before any CLI/WASM proposal. Do not commit or modify the product repo from a spike without approval.

### Completion notice

- When the owner delegates a batch of work to subagents, verify each deliverable before integration, then send one completion notice listing workstream, final artifact path, verification command/output, and blockers. Do not announce partial or interrupted work as done; inspect the last artifact and rerun the exact verification before integrating only the verified portion.
- Preserve the original direction. If a subagent proposes a scope change or pivot, report it separately and wait for approval; do not fold it into the completed batch.

## Verification

- Run `buka-produksi --list` and compare every URL to the registry.
- Run `up-eco --devices-only` for health; do not use browser launch as a health check.
- After changes: commit when requested; run `bash -n` on scripts and verify the command on Mac. Push/deploy only with explicit approval if the target auto-deploys.
- Report opened count, browser used, group count, and any auth-gated/failed URLs.

## Boundaries

- No live-site edits, deploys, DNS/tunnel changes, or ad publishing from this skill alone.
- No secret extraction, token printing, or credential handling.
- No “all brain” claim without an explicit reference list and probe result.