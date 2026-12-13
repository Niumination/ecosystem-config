# Ecosystem SSOT — Sync Contract

- **Status:** Proposed — design contract only. No implementation, no apply, and no changes to active `config/`, DNS, tunnels, services, launchd/cron jobs, or secrets.
- **Date:** 2026-12-13
- **Decider:** Afrizal Munthe (owner). Per-change approvals are recorded separately; this document grants no approval.
- **Related:** `docs/architecture/ecosystem-ssot-biome-adr.md` (ADR-0001), `docs/architecture/ecosystem-ssot-pilot-readonly.md`, `D-2026-1212-01`, `D-2026-1212-02`, `D-2026-1212-03`, `D-2026-1210-01`, `D-1013-05`, `config/README.md`, `config/schema/ecosystem-node.schema.json`, `docs/schemas/ecosystem-node.example.yaml`, `docs/registry/deployment-status.md`, `docs/reports/ECOSYSTEM-CENTRALIZATION-RESEARCH-2026-12-10.md`.

## 1. Purpose and invariants

This contract defines how definitions move from the SSOT (`Niumination/ecosystem-config`) to nodes: by logical ID and version, validated, dry-run, applied only when non-destructive (or explicitly approved when disruptive), health-checked, and recorded. It is a convergence contract, not a mirror: local state and secrets stay local, and drift is reported before it is changed.

Pilot scope: Mac `zhalls-macbook-pro` + zb-vela, read-only; no apply. Mac is mitigation/staging, not a 24/7 target (`D-2026-1212-03`).

### 1.1 Invariants

| # | Invariant |
|---|---|
| I1 | One writer per resource; no simultaneous edits; devices pull only. |
| I2 | Nothing is applied before schema validation and dry-run; nothing is verified before direct health plus functional evidence. |
| I3 | Definitions are declarative and versioned; state is local runtime truth; secrets live only in vault/Keychain per device. |
| I4 | Non-destructive is the default; disruptive changes require scoped owner approval, backup, rollback, and a verification plan. |
| I5 | The ledger is append-only; rollback is a new record, never an edit. |
| I6 | `unknown` / `UNCHECKED` is never reported as OK. |
| I7 | No new repo, cron job, or project under freeze `D-1013-05` without an explicit owner override. |

## 2. Scope and non-goals

### 2.1 In scope
- Definition bundles: node/agent manifests, schemas, routing, skill/tool/plugin index, cron definitions, ownership metadata, health probe definitions.
- Distribution: pull by ID/version, pinning by commit/tag, SHA-256 verification, schema and semantic validation, dry-run, non-destructive apply, health checks, records, drift checks, rollback, verification ladder, failure handling, handoff verification.
- Governance: one writer, logical IDs, change classes, approval gates, freeze constraints, pilot/first-expansion gate.
- Specification artifacts: state fields and pseudocode/checklists (design only).

### 2.2 Non-goals
- No execution: no apply, migration, deploy, install, restart, or config write. No changes to `config/`, DNS/tunnel, services, launchd, cron, or secrets.
- No syncing state, data, caches, logs, sessions, or databases; no backup creation and no restore/validity claims (AGENTS #7).
- No secrets, credentials, or key material in this document, manifests, or transport; refs only.
- No forced Hermes profile parity; profiles remain local instances (ADR §2.3).
- No auto-apply of disruptive changes, DNS/tunnel repointing, deletion, cleanup, wave-2, or VPS shutdown.
- No implicit "latest" for disruptive changes; no writes to unknown targets.
- No A2A routing claims; A2A stays optional and only when its auth/task path is verified.
- No claim that a Mac soak proves 24/7 readiness.
- No tooling implementation; pseudocode is specification only.

## 3. Definitions vs state vs secrets

| Class | Examples | Authoritative writer | Sync behavior | Rules |
|---|---|---|---|---|
| Definitions | manifests, schemas, routing, indexes, cron definitions, ownership/decision metadata, health definitions | SSOT owner / approved change | Pull by ID/version to declared managed paths | Declarative, diffable, versioned; generated files marked; no secrets; never silently overwrite local edits |
| Artifacts | skill/tool/plugin bundles, packaged config | promoter/owner | Pull by ID/version + SHA | Immutable per version; checksum + compatibility; no arbitrary downloads |
| State | SQLite DBs, queues, caches, sessions, upload sessions, launchd PID/state, logs | local runtime | Never pulled or applied | Reported as health/drift/telemetry only; local writer owns; no SSOT overwrite; no silent downgrade |
| Secrets | API keys, tokens, cookies, private keys | vault/Keychain per device | Never in sync payload | Refs only (`vault:<path>`); resolve at runtime; missing ref = fail closed; rotation/access review |

- **Definitions win for managed paths; state is authoritative locally; secrets are authoritative in the vault.** A definition that contradicts local state is a report/conflict, not a command to overwrite state.
- The SSOT repo `Niumination/ecosystem-config` is public today; treat definitions as readable. Redact and secret-scan; confidential material belongs in an access-controlled store, not in a public repo.
- A missing secret ref must fail the apply (or the runtime start) rather than substitute an empty/default value.

## 4. One writer per resource

| Resource | SSOT/writer | Others | Rule |
|---|---|---|---|
| Project/device definitions | SSOT owner / approved PR | devices via pull | Declarative; generated files marked |
| Project code | project repo owner | builders/tests | SSOT indexes, does not duplicate |
| Skills/tools/plugins | skill bank promoter/owner | devices via pull | version + SHA + compatibility |
| Hermes profiles | local operator | Hermes on that node | central schema/template only; no forced parity |
| Secrets | vault/Keychain per device | runtime at read time | refs only; never repo/chat/docs |
| State/logs/cache | local runtime | local | never synced |
| Sync ledger | applying process (one per device) | owner (read) | append-only; local; optional redacted report |
| Tasks | BACKLOG/thread task owner | agents | lifecycle; not a sync payload |

Rules:
- One writer per resource; no simultaneous edits. Branch/tag; review where possible.
- Devices are pull-only (`sync.mode: pull`). A device never pushes configuration to the SSOT; reports are separate artifacts, not config pushes.
- Local edits to a managed path are a conflict: apply stops; the owner decides (accept remote, keep local, or introduce a new ID/override). No silent overwrite.
- Apply touches only declared managed paths. Unmanaged local files are out of scope by design; if they affect managed behavior, record them in local state with reason/expiry.
- Generated files are marked and regenerated, not hand-edited.
- The ledger has one writer per device (the applying process), guarded by a per-node lock; no concurrent apply jobs.

## 5. Logical IDs and ownership

- Format: `<domain>/<resource>` — e.g. `zb-vela/niudrive`, `mac/hermes/default`, `skill/<name>`, `cron/<job-id>`, `schema/<name>`. Lowercase kebab-case; unique across the index.
- IDs are logical, not physical: no IPs, no hostnames as identity. When zb-vela is replaced by a new VPS, the same logical IDs, owners, config, runbooks, and decision history are promoted; the work is not rebuilt from zero (ADR §2.4).
- Rules: stable across host replacement; never reused for a different resource (retire + new ID); version per resource; schema version per artifact; duplicate IDs are validation errors; unowned resources are blocked.
- Ownership metadata: `owner`, `scope/target`, `depends_on`, `risk_class`, `rollback_ref`, `compatibility`, `last_verified`, and an owner contact/thread.
- A migration manifest maps old→new IDs and nodes; it carries the same logical IDs and does not invent new identities.

## 6. Pull by ID/version + manifest SHA

### 6.1 Artifacts and pinning
- The SSOT index (at a pinned commit) lists, per entry: `id`, `version`, manifest path, `manifest_sha256`, `bundle_sha256`, `commit`, `tag`, `schema_version`, `risk_class`, `applies_to`, and compatibility notes.
- A manifest describes one resource; a bundle is its immutable payload. The index is a lookup, not the source of truth for hashes beyond what it lists.
- Pinning: the commit SHA is authoritative; a tag is a human label and may move. If a tag resolves to a different commit than recorded, reject. Branches are for read/drift only, never for applying disruptive changes.
- The SSOT is public today, so pull needs no secret. If it becomes private, transport auth is a device credential under the secret policy — never a value in a manifest.

### 6.2 Hash rules
- `manifest_sha256` = SHA-256 over the exact manifest bytes as built/delivered. It is recorded in the index/ledger, not inside the manifest (self-reference).
- `bundle_sha256` = SHA-256 over the exact bundle bytes; the manifest carries the expected value; the index may duplicate it for lookup.
- Rebuild = new version + new hashes. In-place mutation of a published version = reject.
- Do not re-serialize or reformat before hashing; if a build reformats, it must emit a new version.
- Signatures/attestations where available: mismatch = abort; absence lowers trust but is not automatically failure — record the trust level.
- Record commit, tag, and both SHAs; a tag alone is not proof.

### 6.3 Pull order
1. Acquire per-node lock (single writer).
2. Fetch the index at the pinned commit; verify its hash if published.
3. Select requested/applicable IDs (`applies_to` + node/agent capability).
4. Per ID: fetch manifest → verify hash → fetch bundle → verify hash → schema/semantic validate → dry-run.
5. Check the ledger: same `(id, version, commit, manifest_sha256)` verified → no-op; same version with a different hash → reject; older version → explicit downgrade/rollback path, never silent.
6. Aggregate the plan; check approval; apply one resource at a time; verify; record.
7. On any failure: stop, roll back the resource if it started, record, report.

Pull only; writes only to declared managed paths; temp download → verify → atomic swap; never apply unverified content.

### 6.4 Idempotency and offline
- Idempotency key: `(node_id, resource_id, version, commit, manifest_sha256)`.
- Offline: retain last-known-good; no pull/apply while unreachable; reconcile on reconnect; never auto-downgrade last-known-good; no partial application across resources.
- Timestamps are UTC; sequence numbers, not clocks alone, order the ledger; clock skew is reported, not trusted.

## 7. Schema and semantic validation

- JSON Schema draft 2020-12 (`$id`, `apiVersion` const `niumination/ecosystem-node/v1`, `additionalProperties: false`); YAML syntax parsed before schema validation.
- Semantic checks: unique IDs; referenced files exist; owner present; `applies_to` matches node/agent capabilities; ports/endpoints do not conflict; schema version known; no secret patterns; deny-list (binaries, PII) respected; compatibility matrix satisfied.
- Run the same validator version in CI (PR) and in scratch before any device apply. Validation failure = stop, report JSON Pointer/path + keyword + expected value; no partial apply; fix in SSOT as a new version.
- Schema evolution: major for breaking changes, deprecation policy; a device rejects an unknown major rather than guessing. Do not extend NodeManifest v1 inline for new probe fields; reuse service/domain health definitions or make a schema-version decision.

## 8. Dry-run

- Read-only: scratch clone/worktree or read-only view; no writes to managed paths; no service changes.
- Output per resource: action (`no-op`/`update`/`create`/`blocked`/`needs-approval`), before/after hashes, files, services/units affected, expected impact/downtime, rollback ref, warnings, approval requirement, exit code.
- Deterministic: same inputs → same plan (excluding run metadata). Non-deterministic output = not auto-eligible.
- The plan hash is stored with the apply record, so what was reviewed is what ran.
- Dry-run informs; it does not approve. If a dry-run would write or touch an unknown target, stop.

## 9. Apply: non-destructive only

### 9.1 Change classes and policy

| Class | Examples | Default policy | Automatic? | Required gates |
|---|---|---|---|---|
| Read-only/drift | reports, diffs, inventory | report only | n/a | none |
| Non-destructive config | add manifest/metadata/health probe; add a bundle to an idle device; non-behavioral default | `auto-non-destructive` | Yes, with canary/health/rollback | normal PR/review; plan; health |
| Disruptive | DNS/tunnel change; restart critical unit; DB migration/data move; deletion; secret rotation requiring restart; port/URL/client-dependency change | `manual-approval` | No | owner gas; backup/snapshot; rollback plan; window; scope/expiry |
| New repo/cron/project | — | blocked | No | freeze override, separate |

- **Non-destructive** = additive/idempotent, no data loss, no deletion, no outage, no irreversible external effect. It may still change config; prefer additive-first (add alongside, verify, then switch) over in-place edits.
- Automatic apply only for `auto-non-destructive`, with canary/rollback and pre-agreed health triggers. If a canary or safe target is unavailable, default to manual approval.
- Apply sequence per resource: preflight (disk/quota, dependencies, backup/snapshot if required, window, approval, lock) → snapshot (cheap config snapshot even for non-destructive) → apply → direct health → functional check → record → next resource. One device at a time; one change per session.
- Target identity must match the node ID/host identity; mismatch = abort (prevents applying to the wrong host).
- Prohibitions: no deletion/cleanup; no DNS/tunnel changes; no state/DB overwrite; no secret values; no bulk apply; no blind apply; no apply while health is unknown or the ledger is unavailable; no auto-retry of disruptive applies; no overwrite of good local state.

## 10. Disruptive changes: approval gate

Required before any disruptive apply:
1. Explicit owner gas, scoped to node/resource/version/change; not inferred from prior approvals or from a dry-run.
2. Backup/snapshot with checksum and status (or a proven restore path for data).
3. Rollback plan with exact refs/commands, including data-restore steps if applicable; pre-check backward compatibility.
4. Verification plan (L3/L4/L5) and expected impact/downtime.
5. Maintenance window/scope and approver identity/timestamp; approval expiry/review.
6. Separate freeze override if a new repo/cron/project is involved.

Rules: disruptive is never bundled with non-destructive in one apply; no "apply later automatically" after expiry; if approval is missing/expired or the window passed → blocked. One change per session (AGENTS #9).

## 11. Health checks

- Direct probes: process/unit status, listener, HTTP status + expected body/JSON fields, DB connectivity/counts where safe, dependency readiness. DNS/TLS are separate checks; public vs local are distinct results.
- Health definitions live in SSOT service/domain definitions (e.g. `config/services/niudrive.yaml` carries backend/frontend URLs). Reuse them; do not extend NodeManifest v1 without a schema-version decision.
- Result: pass/fail/unknown + command + timestamp + expected vs actual. `unknown` is not pass. A public 200 is not proof a local service is alive (pilot/ADR rule).
- Triggers (pre-agreed): any critical failure, two consecutive failures, regression vs baseline, or count mismatch → rollback/escalate per plan. No silent retry loops.
- Attach health results and evidence to the ledger entry.

## 12. Records: commit/tag/SHA and ledger

### 12.1 Ledger entry fields
`record_id`, `seq`, `ts_utc`, `node_id`, `run_id`, `resource_id`, `resource_version`, `manifest_sha256`, `commit`, `tag`, `branch`, `change_class`, `action` (`dry-run`/`apply`/`verify`/`rollback`/`fail`), `before`/`after` (version/hash), `files`, `services/units`, `health` (result + probes), `approver`/`approval_ref`, `status` (`planned`/`applied`/`verified`/`failed`/`rolled-back`/`blocked`), `evidence` (paths/links), `operator`.

- Append-only; one file per run or one ledger with sequence. Rollback adds an entry; history is never edited.
- Local state, never synced. Optional redacted report to the SSOT/owner channel (no secrets/PII).
- Record failure → mark `unverified`/`record-pending` and block further auto-apply until resolved.

### 12.2 Per-device sync state fields
```
node_id
ssot: { repo, branch, pinned_commit, pinned_tag, index_sha256 }
last_drift_check, drift_result, last_pull, last_apply
last_known_good: { commit, manifest_sha256, verified_at }
resources:
  - id, version, manifest_sha256, commit, tag, status,
    applied_at, verified_at, health, evidence
pending: [{ id, reason, approval_ref, expires }]
gaps: [ "UNCHECKED: ..." ]
```
- Local, not in the SSOT; no secrets. `last_known_good` is the downgrade/rollback anchor.
- `status` values mirror the ledger: applied/verified/failed/rolled-back/blocked; `unknown` is explicit.

## 13. Drift and cadences

- Drift = applicable definitions vs local effective managed files only. State is excluded; unmanaged local files are out of scope; local edits in managed paths are conflicts.
- Default drift interval: 30 minutes (matches the pilot manifest example); range 1–1440 minutes. Stale check (> 2× interval) = unknown/alert, not OK.
- Two consecutive checks with the same unexplained diff → notify owner; a conflict or disruptive-needed diff → stop and report, no auto-remediation.

| Check | Proposed default | Trigger | Automatic action |
|---|---|---|---|
| Drift/pull check | 30 min | scheduled + on demand | report only; candidate pull for non-destructive |
| Apply non-destructive | event-driven (new version) + daily reconcile | version newer, plan valid | canary/health/rollback; manual otherwise |
| Post-apply health | T+0, T+5m, T+30m, end of soak | after apply | rollback/escalate on fail |
| Soak | per risk class (default 24h non-destructive) | after verification | owner acceptance |
| Full reconciliation | daily | scheduled | report |
| Attestation review | weekly | scheduled | owner review |
| Restore drill | per backup/DR schedule | existing backup owner | separate scope |

- Offline: last-known-good retained; reconnect reconcile; monotonic guard; no auto-downgrade.
- Backup/restore cadence is owned by the backup/DR process; this contract only records status. Mac soak is not 24/7 proof (`D-2026-1212-03`).

## 14. Rollback

- Required before any apply with service/data impact. Non-destructive config rollback = re-pull the previous version or restore a config snapshot. Data rollback = backup/restore, separate and riskier. DNS/tunnel rollback keeps the old origin/route; never repoint to a missing route.
- Rollback is itself a change: its own class/approval if disruptive, then health + record. Distinguish "rollback available" from "rollback exercised/verified"; data restore requires a restore test (AGENTS #7).
- Retain the previous version/artifact until the new one is verified, retention policy allows, and cleanup is approved. Never delete the only copy.
- If rollback is unavailable or conflicts (e.g. local edits), stop and take a manual owner decision; do not force.
- Pre-check compatibility in both directions; if rollback is not possible, do not apply.

## 15. Verification ladder

| Level | What | Pass criteria | On failure |
|---|---|---|---|
| L0 static | syntax, schema, semantics, secret/deny-list, duplicate IDs | all checks pass | fix in SSOT, new version |
| L1 dry-run/diff | plan + diff review | deterministic, every change explained, approval if needed | stop |
| L2 preflight/sandbox/canary | disk/deps, backup, canary/safe target | preflight pass, canary stable if used | stop; no production write |
| L3 post-apply health | direct probes per resource | pass with timestamps/evidence | rollback/escalate |
| L4 functional | actual task (upload 201, API 200, build/test, cron run with `[SILENT]`) | expected behavior, not just "up" | rollback/escalate |
| L5 soak | observation window | stable, no repeated failures, normal resources | hold/rollback |
| L6 independent attestation | second observer/tool or owner sign-off | evidence accepted | hold |

- "Verified" = L3 + L4 pass with timestamps, L5 stable for the window, and a complete ledger; L6 where owner/independent check is required. Exit code 0 alone is not verification.
- Mac soak is mitigation evidence, not 24/7 proof. New VPS behavior is unverified until tested.

## 16. Failure handling

| Failure | Detection | Action | Record |
|---|---|---|---|
| Transport/network | fetch error/timeout | stop; bounded retry only if read-only and transient | failed + run id |
| Auth/access | 401/403/denied | stop; no credential guessing | blocked |
| Integrity/SHA mismatch | hash check | abort; treat as corruption/tampering; no blind retry | failed + evidence |
| Schema/semantic | validator/semantic checks | stop; no partial | failed + path/keyword |
| Preflight | disk/deps/window/approval | stop before writes | blocked/failed |
| Apply mid-resource | non-zero/partial | stop; rollback started resource; do not continue | failed + rollback result |
| Health | probe fail/unknown | rollback per plan if within window; else stop/escalate | failed + health evidence |
| Ledger/record | write error | mark unverified/record-pending; block auto-apply | pending + error |
| Verification unknown | no evidence | treat as fail for auto-declaration; human review | blocked/unknown |
| Partial/offline | unreachable/partial | keep last-known-good; reconcile on reconnect | degraded |
| Secret encountered | pattern/deny-list | stop immediately; no output/logs of value | blocked + security notice |
| Duplicate owner/writer | registry/lock check | stop | blocked |
| Unknown write target | target/node mismatch | stop | blocked |
| Freeze violation | new repo/cron/project | stop; separate override decision | blocked |

- Fail closed; stop at the first failure; no partial multi-resource apply; preserve prior state.
- Bounded retries only for transient read-only failures (max 3, backoff/jitter). No retry on integrity/schema/approval/disruptive.
- Resume from the ledger, not from a full re-run. Notify the owner/ops channel with run id, node, resource, class, failure, evidence, next action — no secrets/PII. Post-incident review for any failed disruptive apply.
- Stop conditions include: unknown write target, secret encountered, duplicate owner/writer, unexplained diff, health regression, data count mismatch, new repo/cron needed without freeze override, backup/restore status unknown, ledger/rollback unavailable, missing/expired approval, unknown schema major.

## 17. Handoff delivery verification

### 17.1 Machine handoff
Delivery record: `delivery_id`, `from`, `to`, resource IDs/versions, `commit`, `tag`, `manifest_sha256`, `bundle_sha256`, optional signature, `created_at`, `expires`, expected actions, rollback ref, checksum file.
- Sender publishes; recipient verifies identity (repo/commit/tag), integrity (SHA), schema, dry-run, then applies per policy.
- Recipient acknowledges with verification levels and evidence. "Handoff complete" only when receiver evidence is received — not when a file arrives.
- Mismatch/expired/wrong target = abort; no manual substitution of unverified content.

### 17.2 Human/migration handoff
- Verify SHA-256 + size + entry/file count + archive integrity test + spot reads + ownership/permissions; retain the old copy; run a usage/restore test; obtain owner confirmation.
- Precedent: the 2026-12-10 migration pack was verified by SHA-256 and file receipt, with restore treated as a separate phase (`D-2026-1210-01`).
- Secrets are out of scope for handoff; vault/Keychain per device. A backup is not valid until restore-tested (AGENTS #7).

## 18. Pilot and first expansion gate

- Pilot scope: Mac + zb-vela, read-only; other listed nodes remain `UNCHECKED`. Pilot deliverables: inventory (complete or explicit `UNCHECKED`), manifests, schema validation, dry-run diff, risk update, go/no-go recommendation.
- This contract is a prerequisite, not a go/no-go by itself. First expansion requires owner sign-off on the pilot plus this contract.

Gate checklist:
1. Pilot deliverables accepted; every gap explicitly `UNCHECKED` or closed.
2. Manifests schema-valid; dry-run diff understood; no unexplained diffs; no secrets in payloads.
3. Rollback plan/artifacts available and compatible; health checks defined; ledger writable; state fields agreed.
4. Freeze respected; no new repo/cron/project; implementation (if any) reuses an existing asset or has an explicit override.
5. First apply: non-destructive only, manual approval, Mac staging/mitigation (not 24/7).
6. Success: L3 + L4 pass, soak stable, ledger complete, owner acceptance; no unexplained diffs.
7. Any safety-relevant `UNCHECKED`, health regression, count mismatch, or rollback gap → hold.

Expansion order (proposed): Mac non-destructive first; zb-vela read-only/archival only (service ends 2026-12-17); new VPS only after it exists and is inventoried; lightvela/cloudbaik/dsh remain `UNCHECKED` until inventoried. No cleanup combined with migration/verification.

## 19. Freeze, repos, and scheduling

- Freeze `D-1013-05`: no new repo/cron/project without closing one; explicit owner override only. Past one-off overrides are not precedent for routine additions.
- This contract creates no repo, cron job, or branch. Any implementation must reuse an existing asset or carry a separate override.
- Sync must not schedule itself. Cron scheduling is a separate change with a `[SILENT]` exit path and one job owner; no duplicate jobs (see `docs/registry/hermes-cron-routing.md`).
- No deletion/cleanup/wave-2; the old VPS/original is retained until migration + verification + restore test + separate gas.

## 20. Pseudocode and checklists

> Specification pseudocode only. Not implemented; no script, code, or apply was created.

```
sync_once(node, requested_ids, policy):
  lock(node, "sync")                         # single writer per node
  idx = fetch_index(pinned_commit)            # read-only transport
  plan = []
  for id in requested_ids:
    m = fetch_manifest(idx, id, policy.version_policy)
    require sha256(m.bytes) == m.manifest_sha256
    b = fetch_bundle(m)
    require sha256(b.bytes) == m.bundle_sha256
    validate_schema(m); validate_semantics(idx, m)
    p = dry_run(node, m)                     # no writes
    if p.requires_approval and not approved(p.scope):
        return BLOCKED
    if ledger.has_verified(node, m.id, m.version, m.commit, m.manifest_sha256):
        continue
    plan.add(p)
  if plan.is_empty:
    record(NOOP); return OK
  for p in plan:                             # one resource at a time
    if not preflight(p):
        record(FAILED, p); rollback_if_started(p); return ABORT
    before = snapshot(p)
    ok = apply(p, before)
    h = health(p)
    if not ok or h != PASS:
        record(FAILED, p, health=h)
        rollback(p, before)
        return ABORT
    record(VERIFIED, p, health=h)
  record(COMPLETED, plan_hash)
  return OK
```

```
rollback(node, r, reason):
  require r.rollback_plan and r.change_class in rollbackable
  if r.change_class == DISRUPTIVE: require approval_ref
  target = r.previous_version or r.snapshot
  apply_inverse_or_restore(node, r, target)
  h = health(r)
  append_ledger(action=ROLLBACK, before=r.after, after=target, health=h, reason=reason)
  return h
```

```
drift(node):
  local = collect_managed_effective(node)     # read-only, managed paths only
  remote = index_at(node.pinned)
  d = diff_definitions(local, remote)         # state excluded
  classify(d)                                 # none | config-only | conflict | disruptive-needed | unknown
  report(d)                                   # no auto-remediation
```

Pre-flight checklist: target/node identity matches; change class and policy known; approval if disruptive; backup/snapshot status; rollback refs; health baseline; disk/quota; freeze check; ledger writable; no secrets in inputs; dry-run plan stored.

Apply checklist: lock; one resource; preflight; snapshot; apply; direct health; functional check; record; only then the next resource. Stop on any failure; rollback if started.

Post checklist: soak window; ledger complete; report; owner acceptance; retain previous version until retention/cleanup approval.

Handoff checklist: sender publishes delivery record; recipient verifies identity/integrity/schema/dry-run; recipient acknowledges with evidence; handoff complete only with receiver evidence; mismatches abort.

## 21. Open decisions / needed inputs

1. Transport: git pull vs internal package registry (ADR open item 2).
2. SSOT repo visibility/secret-scan enforcement; redaction policy for public content.
3. Ledger storage/retention; whether any report may be pushed (devices remain pull-only).
4. Approver authority/delegation and approval expiry.
5. Canary availability on Mac staging and on the new VPS.
6. Final drift/soak defaults (owner to confirm).
7. Health probe definition location (service/domain definitions vs new health schema).
8. Local override declaration/expiry and conflict reporting UX.
9. New VPS identity/inventory before any expansion.
10. Whether zb-vela is read-only/archival only or excluded from apply entirely.

## 22. Document control

- Proposed; implementation and apply are separate changes with their own verification and one-change-per-session discipline.
- If this contract changes, update ADR-0001/DECISIONS.md with a new decision; never edit historical decisions to fit it.
- No secrets in this document; refs/key names only.