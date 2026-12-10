---
name: staged-bundle-deployment
description: Use when applying an authored release bundle to the VPS.
---

# Staged Bundle Deployment

Apply externally-authored review bundles to a VPS project with verification at every step, then report results to the owner. The owner does not touch the VPS; the agent is the hands and must report evidence, not assertions.

## Procedure

1. **Verify before applying.** `sha256sum` the bundle against the stated checksum, unzip to a temp dir, and re-hash every file against `manifest.json`. All must match — report any mismatch and stop.
2. **Read BUNDLE-README.md and the patch.** Understand the scope, safety boundaries (what the release must NOT touch), and required test expectations before applying. Never apply unseen code.
3. **Apply.** `git apply --check` first; if it fails because of a prior local deviation commit, restore the affected file to the upstream baseline (`git checkout <base> -- <file>`), re-check, apply, and note the reconciliation in the commit message.
4. **Run both test suites** (project + dashboard) after every apply. A failing test is a stop-and-report condition, not something to fix silently.
5. **Run gated scripts dry-run first**, then `--apply` with their required confirmation flag, one profile/one resource per invocation, verifying state after each before considering the next.
6. **Record local deviations as separate commits** (e.g. container-unsupported systemd directives) so upstream bundle history stays clean and the deviation is reportable.
7. **Report per bundle:** checksum/commit verification, test counts, exact command outputs (trimmed to evidence), any refusals verbatim, and what remains for owner approval. Never claim success beyond what a command printed.

## Standing gates (every instance)

- Never touch secrets: `.env`, `auth.json`, tokens, API keys, raw provider config — not into the repo, not into chat, not into logs.
- Never run provisioning/routing/migration commands the bundle marks as not-authorized, even if technically possible. Stop-and-report instead.
- Dry-run refusal = stop and report the refusal verbatim. Do not bypass a fail-closed gate without owner decision; if the gate is provably over-strict (e.g. refuses a section whose every member is already disabled), patch minimally, record as a local-deviation commit, and report the patch to the owner for upstream adoption.
- Backup anything overwritten (e.g. rename existing file to `<name>.pre-<release>.original`) before a deliberate replace the owner approved.
- Do not restart services, change timezone, edit the gateway, or alter firewall unless a release explicitly authorizes it.

## Pitfalls

- Before running a gated script, check what environment variables it pins (`HERMES_HOME`, `HERMES_PROFILE`) — a sandboxed test harness sets these differently from the shell, which is why bundle tests can fail on the VPS while the script itself works.
- Bundles can use senders' language (Indonesian/Malay mix); report in the user's language but keep commands and outputs verbatim.
- When a fail-closed check depends on live external state (existing SOUL files, plugin toolset sections), inspect read-only FIRST and give the owner a decision menu (keep existing / backup-then-replace / investigate deeper) instead of choosing unilaterally.
- Working under an externally-planned project (owner relays instructions from a remote planner): instructions may arrive weeks later in a fresh chat. Cross-check against current repo state before re-executing any stage — the repo and its scripts are the source of truth, not the instruction text.
- When the author ships a full upstream repo ZIP instead of individual bundles, do not rebase — see `references/upstream-repo-sync.md` for the check-if-deviations-were-absorbed-then-adopt procedure, including Telegram Bot API live-verification facts (bots never receive their own messages; topic creation needs owner-granted `can_manage_topics`).
