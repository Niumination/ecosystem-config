---
name: hermes-ecosystem-migration
description: "Use when migrating a Hermes ecosystem into a main ecosystem."
version: 1.0.0
author: Afrizal Munthe, Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [migration, ecosystem, hermes, vps]
---

# Hermes Ecosystem Migration (source → main evolving ecosystem)

Proven 9 Des 2026 migrating zb-vela (VPS) into Niumination (Mac, SSOT repo `ecosystem-config`). Generic for any VPS/host.

## When to Use
- Migrating a running Hermes+services host into a larger ecosystem (or vice versa) before decommission.
- User asks to "migrasikan/extend ekosistem X ke Y lengkap".

## Core Principles
1. **Zero-credentials in public repos** — metadata/index only; secrets via encrypted vault (GPG) or Taildrop, never git/chat/report.
2. **Target conventions win** — read target's AGENTS.md / DECISIONS.md (append-only, Status·Keputusan·Alasan·Verifikasi) / registry docs FIRST. Adding a project to a frozen ecosystem needs explicit owner override (one-time) in DECISIONS.
3. **Migrate = snapshot + restore playbook**, not raw runtime copy. Target must be able to take over from artifacts alone.
4. Every status claim needs a dated verification + probe method.
5. Carry same versions — never upgrade mid-migration.

## Procedure
1. **Fan out 2 sub-agents (parallel)**: (a) read-only inventory of source host — systemd units (user+system), docker, tunnel/DNS map, Hermes composition (config/plugins/skills/cron/profiles), app state (bots/routines/DB), git repos + remotes, credential file paths (names only!), disk/health; (b) deep analysis of target repo — conventions, gates (pre-commit, secret-scan), skill-bank promotion flow, where migrated content must land, hard bans.

   **Source transcript check:** if the source history is an export from another agent, inspect the live store read-only before treating the export as complete; an export can be stale/truncated and can have empty assistant text. For OpenCode, see `references/opencode-session-export.md`; for Hermes use its documented store. Reconstruct only existing turns/tool results and mark gaps UNCHECKED.
2. **Write MIGRATION-PLAN.md**: packages table (P1 docs, P2 service map, P3 app state, P4 Hermes composition, P5 router DB, P6 credentials=SECRET, P7 helpers, P8 full backup), phased execution with per-phase verification.
3. **Phase 0 safety**: run full backup NOW (don't wait for scheduled), free disk ≥5 GB, note known-down services.
4. **Snapshot**: tar package excluding node_modules/logs, GPG-encrypt, transfer (Taildrop if SSH closed; for large files use `rsync --append --partial` so a timeout resumes instead of restarting), verify sha256 and archive integrity at target.
5. **Documentation phase (target repo)**: new DECISIONS entry (freeze override), revise infrastructure-topology/project-catalog/deployment-status registries, update status docs + BACKLOG header + dated report in docs/reports/.
6. **Restore phase (target host)**: app state with stop→write→start; before restoring any DB, compare source/target counts/schema, back up the target, and merge only missing rows by a natural key — a source DB can be older or smaller than a working local one; router DB + provider base_url + context pin adjustments for new host; Hermes config merge diffing first (a foreign config is not a superset — keep the working target config when model/provider sections differ and merge additively); promote skills via their script with `--dry-run`, backing up and restoring any bank skill it reports as "update diserap", never manual copy; key import/trust per `device-migration-disaster-recovery` §0a; cron jobs tagged [SILENT]; systemd→launchd adaptation; re-apply local patches (compose ports, env hosts).

**Router DB merge (9router):** back up `~/.9router/config.yaml` and `db/data.sqlite` with a timestamp; never `cp`/`.restore` over the live DB. Open both read-only, inspect schema/table names, `ATTACH` the source read-only, copy missing providers/models by a natural key (provider/model id/name), verify counts before/after, write to the target, restart the router, and probe `/api/version`, `/v1/models`, and one real completion. A source DB can be older/smaller than the target; merge missing rows only.
7. **Networking**: tunnel ingress updates are REPLACE-style (send full list + 404 catch-all); create fresh DNS records, never borrow a live hostname; keep Bot Fight Mode OFF.
8. **Verify**: pre-commit gates pass, eco-guard/up-eco style checks, all endpoints 200/401 per design, vault restore-tested (backup isn't valid until restored).
9. **Go-live report** in docs/reports/ before decommission; keep source alive until final scheduled backup runs.

## Profile vs gateway

- A restored profile is config data; activation is separate. `hermes gateway list` shows the default and profiles; a profile can be `served by the default multiplexer` with 0 adapters — dormant, not broken. Check `HERMES_PROFILE=<name> hermes gateway status/list` and platform connect logs; `hermes config check` exit 0 does not prove a platform is live.
- Gateway restart is multiplexer/global by default; a live session can refuse restart. `restart --yes` interrupts live work. Back up the profile config and note the backup; stop/start deliberately. Keep the source profile/gateway up and the destination dormant while the source bot token is live; activate the destination only after the source is down and verified.
- A profile with 0 adapters is not by itself a token conflict; a profile with an adapter connected is. Check the adapter/connect line before changing tokens.

## Gotchas Learned (zb-vela case)
- Disk near-full breaks snapshots — clean first.
- OAuth refresh tokens can be invalidated (invalid_grant) — re-auth is a manual user step, don't script it.
- Kaggle sessions not persistent — Run All manual, key rotation after.
- Wildcard cert covers 1 DNS level only.
- Hostname resolution inside Docker (host resolv.conf copied in) breaks VNC — entrypoint must self-heal /etc/hosts.
- Pushing a source skill to target bank: use their promotion script + regenerate manifest (pre-commit enforces).
- A consolidated tarball is not a running app: mark it ARCHIVED/CONSOLIDATED until the service is installed and health-checked; a complete backup is not a start.
- Taildrop commands are directional: `tailscale file cp <local> <host>:` pushes (colon required); `tailscale file get <target-directory>` moves the inbox into that directory; `send` is not a subcommand. Verify with destination listing/hash on the destination; a queued or zero-byte file is not delivered.

## Verification

- `git status` clean on target repo, hooks pass.
- All probes/health checks 200/401.
- Restore dry-run executed at target host.

## Support files
- `references/opencode-session-export.md` — inspect live OpenCode/Hermes session stores vs exports; exports can be stale/truncated and can omit assistant/tool text.