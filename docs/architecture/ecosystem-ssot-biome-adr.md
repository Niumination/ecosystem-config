# ADR-0001 — Ecosystem SSOT + Biome-lite

- **Status:** Proposed — owner approved direction 2026-12-12; implementation staged, not executed.
- **Date:** 2026-12-12
- **Decider:** Afrizal Munthe
- **Related:** `D-2026-1212-01`, `D-2026-1212-02`, `D-2026-1212-03`, `D-2026-1210-01`, `D-1013-05`, `docs/reports/ECOSYSTEM-CENTRALIZATION-RESEARCH-2026-12-10.md`

## 1. Context

zb-vela is not one flat service. It hosts several ecosystems/agents: zbmaus/OMB, DSH, OpenCode, and multiple Hermes profiles. The Mac currently has one active Hermes profile, but that is a local profile count, not a governance rule. niudrive and zb-humanoid are temporarily on the Mac for mitigation testing; final 24/7 belongs to a new VPS with new ecosystem governance. zb-vela itself is being retired, but logical work must survive that.

The earlier Biome/Biosphere study proposed three new control repos. That was rejected because they duplicated existing assets and risked violating freeze `D-1013-05`. The useful part is the layered topology and node/agent model; the rejected part is duplicate repos and static routing.

## 2. Decision

Adopt **SSOT definisi + noda mandiri + distribusi paket** (“Biome-lite”):

1. **`ecosystem-config` is the SSOT for definitions**: device/agent manifests, project config, routing, skill/tool/plugin index, schemas, cron definitions, sync/verify scripts, decisions, and ownership metadata.
2. **Code, data, state, and secrets remain local/project-owned.** Project repos stay their own repos; `ecosystem-config` indexes them, does not become a monolith. `niumination-restore` remains backup/restore; `docs/` remains notes/ADR.
3. **Every node has a manifest.** A node may host several agents/runtimes. Hermes profiles remain local instances; central schema/templates and profile policy can be shared. Machine Hermes config may join the Mac or not; it is an optional overlay.
4. **Ownership is logical, not physical.** Use IDs such as `zb-vela/niudrive`, not a VPS IP. When zb-vela is replaced by a new VPS, the same logical owner/task/service is promoted; configuration, runbooks, decision history, and credential references are reused. The owner does not rebuild from zero.
5. **Distribution is pull-by-ID/version, not manual clone.** Git may be the transport, but devices should not clone manually. A skill/tool/plugin/config bundle carries an ID, version, checksum, compatibility notes, and provenance. Apply is idempotent: validate → dry-run → apply → health → record version/commit.
6. **Work is coordinated, not duplicated.** `BACKLOG.md`/thread 13902 remains the task lifecycle. One writer per resource; multiple agents may contribute through contracts. “Same result” means convergent, verified behavior, not simultaneous duplicate execution.
7. **A2A is optional.** Use A2A only when its real task/auth path is verified. Fallback is SSH/CLI or manual dispatch. Do not route critical work through an unverified peer.
8. **No new repos/cron/projects under freeze without explicit override.** Map to existing assets first. No deletion, wave-2, or cleanup without proof and separate gas.

## 3. Governance

### 3.1 Authority matrix

| Resource | SSOT | Writers | Consumers | Rule |
|---|---|---|---|---|
| Project/device config | `ecosystem-config` | owner/approved changes | devices via pull | declarative; generated files marked |
| Project code | project repos | repo owner/team | builders/tests | ecosystem-config indexes, does not duplicate |
| Skills/tools/plugins | skill bank/package index | promoter/owner | devices via pull | version + checksum + compatibility |
| Hermes profiles | local instances | local operator | Hermes on that node | central schema/template; no forced parity |
| Credentials | vault/Keychain per device | human/secret manager | app/agent at runtime | never in repo/chat/docs; refs only |
| State/logs/cache | local runtime | runtime | local | never synced |
| Tasks | `BACKLOG.md`/thread | one task owner | all agents | lifecycle + blocker/cleanup/verification |
| Backups | `niumination-restore`/vault | backup owner | restore drill | valid only after restore test |

### 3.2 Change classes

- **Read-only/drift:** report only; no apply.
- **Non-destructive config:** schema/validate → dry-run → apply → health; may be automatic with canary/rollback.
- **Disruptive/delete/migration/DNS:** explicit owner gas, backup, rollback plan, verification, separate approval.
- **New repo/cron/project:** freeze/override; cron needs `[SILENT]` exit path.
- **Secrets:** never committed; rotation and access review; pre-commit/CI secret scan.

### 3.3 Safety rules

- One writer per resource; no simultaneous edits. Branch/tag; review where possible.
- Every meaningful change has: backup/snapshot, rollback, verification, owner, timestamp.
- Backup is not “valid” until restore-tested. For data: export/import, row/file counts, checksums, spot reads, service smoke.
- No deletion of the only copy. Old VPS/original remains until migration and cleanup approval.
- DNS is not repointed to a missing route. Keep old origin/tunnel until cutover is proven; have rollback DNS/tunnel ready.
- One change per session; small phases; stop and report on unexpected drift.
- Record `last_verified`, applied version/commit, health, and known gaps (`UNCHECKED`, not “assumed OK”).

### 3.4 RPO/RTO

Set explicit targets with the owner. Provisional rule: config should converge to the last known good commit; data follows the proven backup/restore cadence. Do not claim a data RPO/RTO without a tested restore.

## 4. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Monorepo bloat: binaries, PII, secrets in Git | deny-list; no binaries/PII; package by ID; encrypted artifacts; scan/CI; repo review |
| Duplicate sources / multiple writers | authority matrix; one writer; generated files marked; branch/tag; no direct device edits |
| Bad auto-apply | schema, dry-run, canary, health, automatic rollback; only non-destructive auto |
| Mac offline/mobile | GitHub central + new VPS/Lightvela as always-on consumer; last-known-good; no Mac-only hub; offline queue/reconcile; never overwrite good local state silently |
| Hermes profile mismatch | profile schema/templates; local instances; conformance level; no forced parity; document profile count |
| Agent heterogeneity (Hermes/OpenCode/DSH/OMB) | agent contracts/capabilities; routing by measured health; do not assume Hermes everywhere (Cloudbaik has no Hermes) |
| Task/ownership loss during VPS retirement | logical IDs, owner/target, migration manifest, backlog thread; carry decisions/runbooks; verify before decommission |
| Data loss | inventory, snapshot/backup, restore test, checksums/counts, export/import, migration order, old copy retained, rollback |
| Credential/secret leakage | vault/Keychain per device; refs only; gitleaks/pre-commit; no secrets in chat/docs; rotation/least privilege |
| Cron duplication | one job owner per schedule/job ID; import/export definitions; audit; no cron without `[SILENT]` |
| A2A/auth failure | real task/auth test; fallback SSH/CLI; no critical routing on unverified peer |
| DNS/tunnel mistake | TTL/rollback, old origin retained, no repoint to missing route, smoke test before/after |
| Supply chain (skills/tools/plugins) | provenance/allowlist, version/checksum, compatibility, scan; no arbitrary downloads; signature where available |
| Schema/version drift | versioned schemas, CI validation, compatibility matrix, deprecation policy |
| Documentation drift | owner, `last_verified`, ADR index, link/report checks; “UNCHECKED” explicit |
| Complexity/human error | one change/session, small phases, review, runbook, stop/report on unexpected |
| Disk/quota exhaustion | measure before/after; quota/alerts; prune only known safe/cache; never delete unique work |
| Access/identity risk | least privilege, Tailscale/SSH, no shared secrets, audit, rotation |
| Multiple Hermes gateways | one gateway per state/cron; state not synced; avoid duplicate jobs; explicit topology decision |
| Unknown new VPS | inventory/hard rules/preflight before migration; pilot and go/no-go; do not assume hardware/network |
| Cleanup too early | cleanup only after migration + verification + backup restore test + separate gas; old original retained |

## 5. Consequences

Positive: one place for definitions and distribution; logical work survives host retirement; skills/tools can move without manual clone; profiles can differ; rollback/audit clearer.

Negative/constraints: needs manifests, CI/validation, discipline on one-writer, local secrets/state, and an owner for the SSOT. Not a magic sync; it is a governed convergence system.

## 6. Pilot

Read-only pilot first: inventory, manifest drafts, schema validation, dry-run diff in scratch, risk register, go/no-go. No apply, no deletion, no DNS change. See `docs/architecture/ecosystem-ssot-pilot-readonly.md`.

## 7. Open decisions

1. Target new VPS identity/hardware/network (owner).
2. Transport: git/installer vs internal package registry; start with pull-by-ID + checksum.
3. Gateway topology: one Hermes gateway vs multiple; state/job ownership.
4. Profile policy: central templates + local instances (proposed).
5. Secret custody: vault/Keychain per device (proposed).
6. Cleanup timing for zb-vela: after new VPS verification + restore test + separate gas.