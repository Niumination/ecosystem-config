---
name: ecosystem-ssot-centralization
description: "Use when designing one source of truth and periodic sync."
version: 1.0.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [ecosystem, ssot, centralization, sync, distribution]
---

# Ecosystem SSOT Centralization

Goal: one authoritative place for the ecosystem's **definitions** — devices, services, domains, routing, manifests, schemas, skills/tool/plugin inventory, cron/A2A definitions, policy, and decision log — while every device remains **self-contained** for runtime state, credentials, active profiles, and user data. Changes flow from the SSOT to devices by explicit, verified pull/apply; devices do not edit shared definitions by hand.

## When to Use
- The owner asks for "one source of truth", periodic sync, the same config everywhere, skills/tools/plugins from one source, or "Biome" as a layer.
- The owner asks for a fresh start/config reset of a device's ecosystem config, or to upgrade a device to a full biome/SSOT config.
- Moving a host into an SSOT repo, or expanding coverage from a pilot device to more devices.
- Deciding what belongs in the SSOT and what must stay local.

## Core Principles
1. **Definitions vs state vs secrets.** The SSOT carries definitions, manifests, schemas, policy, routing, cron/A2A definitions, and decisions. It does not carry `state.db`, logs, caches, active Hermes profiles, user data, or credentials. Secrets stay in the device vault/Keychain; credentials are referenced per node, never copied into the SSOT.
2. **Logical ownership.** Work follows its owner, not a hostname or VM. `zb-vela/niudrive` remains `zb-vela/niudrive` when the VM is retired and the service moves to a new host. Use logical IDs; do not recreate the project from scratch because a machine changed.
3. **Node self-contained.** Runtime, state, credentials, and local profile/config stay on the node. The SSOT supplies definitions and packages. Do not manually clone skills/tools/plugins: pull by logical ID/version with a manifest and checksum, validate compatibility, install, then health-check.
4. **Biome is a layer, not a product.** Map it to existing assets (core, registry, notes, backup, habitat, circulation, immune, surface). A new repo is a last resort; duplicate repos and new repos during a freeze are rejected.
5. **One writer, one schedule.** One writer per shared resource. One owner per cron/A2A schedule. Define cron/A2A in the SSOT, but `hermes cron` owns the actual schedule/runtime; do not create a duplicate scheduler. Runtime state is not synced.
6. **Read-only pilot first.** Inventory, schema, manifest, and dry-run before any apply. Apply non-destructive changes only after validation. Disruptive or irreversible changes (DNS, tunnel, deletion, cleanup, service stop, data-plane migration) require explicit owner approval/gas. Pilot one device/node, verify, then expand.
7. **Verification is a ladder.** Manifest/SHA + schema + pull count + health + data counts/key rows + storage/upload + reboot where relevant. Label each rung separately. `UNCHECKED` means not verified, never OK.
8. **Sender exit is not delivery.** A transfer tool's success message is not a remote receipt. Verify destination path and SHA-256 on the receiver; if the receiver has nothing, use a second channel and record the verified path.
9. **Per-device Hermes is a matrix, not a global setting.** Profiles, cron jobs, A2A peers, enabled platforms, model provider, and delegation limits differ by device by design. Record the matrix token-free; do not normalize counts or infer one device's config for another.
10. **Remote access is a prerequisite, not an assumption.** Check the transport first (`tailscale status`, SSH account policy, host alias), then prove the device (`hostname`, repo `HEAD`/worktree status, relevant timers/units). A report from another agent is not access.

## Procedure
0. **Check the bank and current layout.** Use `skills_list` / `skill_view` for an existing centralization or migration skill. Identify the SSOT target, device set, owners, freeze/retirement constraints, and whether an existing config repo already owns the layout. Do not create a parallel source of truth.
1. **Read-only inventory.** For each device/node: hostname/IP/tailnet, OS/runtime, Hermes profiles and config locations, repos/remotes/branches, services/listeners/tunnels, cron/A2A jobs, skills/tools/plugins, backup timers, disk/health, secret locations (names only), and data-plane (DB/storage) notes. Capture hashes/timestamps. Mark unknowns `UNCHECKED`. For Hermes on each device, also collect profile names, `hermes cron list`, enabled platforms, A2A peer URLs/ports, listening ports, and model/delegation keys — without secret values.
2. **Write the SSOT manifest/desired state.** One manifest per device with logical identity, agent/runtime, config paths, skills/tools/plugins versions, cron/A2A definitions, and compatibility notes. Validate against the node schema. Compare to inventory; every missing/unknown field must be explicit, not guessed.
3. **Design the sync contract.** Pull by ID/version + manifest SHA; validate; dry-run; apply only non-destructive changes; record the source commit/tag; health-check; record result. Define drift interval (for example 15–30 minutes), full sync cadence, skills cadence, and credential rotation separately. Keep the apply script non-destructive and reversible; disruptive changes are separate, approval-gated steps.
4. **Pilot read-only or one non-critical node.** Run schema/manifest checks and a dry-run; compare counts; do not touch production DNS/cleanup/deletion. If the pilot touches services, use a canary node and keep the old path/tunnel alive until the new path is verified.
5. **Expand device by device.** Each expansion: manifest → validate → pull → install → verify → record commit/SHA. Do not batch all devices when a failure would be indistinguishable; the pilot and first expansion are the evidence.
6. **Verify the handoff/package.** For any file sent to a device: verify it exists at the expected destination and SHA-256 matches. If Taildrop/SFTP/`scp` reports success but the receiver has nothing, switch to SSH/rsync and re-verify. Record the actual destination path, not the sender's assumption.
7. **Run read-only drift reports after a pull/expand.** Pull with `ff-only`, confirm the worktree is clean, run the ecosystem validator, then compare the device inventory against desired state field by field. Write the report with expected/actual/evidence per finding and explicit open gaps. Do not edit live services or approve cleanup/deletion from a report. If a device owner supplies a cross-check, label it as owner-supplied evidence; use your own probe when independent confirmation matters. Probe clone `HEAD`/worktree status and live timers/cron; a report that says "done" is not verification.
8. **Document the decision.** Append a decision entry: scope, SSOT layout, owner mapping, change classes, rollback, open risks, and what remains `UNCHECKED`. Do not mark the ecosystem centralized until the pilot and at least the first expansion are verified.
9. **Validate manifests and index coverage.** A node manifest must pass its schema before use; a service file is not managed until it is indexed in the ecosystem index and the validator sees it. Update docs innermost-to-outermost (service file → index → device/node → registry → decisions → reports) and rerun the validator after every index change, or it will validate the old indexed set.

10. **Interview before upgrading a final role/topology decision.** When the owner asks to upgrade a final decision, state the decision's scope (role, topology, data/DB ownership, failover, constraints) and ask one compact batch of questions with mutually exclusive choices. Cover what changes; production topology; data/DB owner and single-point/failover; standby/manual vs automatic and always-on constraints; zero-downtime scope; and backup/data safety separately. If the answer overlaps (more than one option) or is conditional, ask one disambiguation with concrete examples or mutually exclusive options; do not merge it into policy. Record the decision, accepted risks, and open items; mark it final only when the owner has confirmed the remaining open items.
11. **Fresh-start configuration reset (config only).** Treat "fresh start" as convergence of definitions/manifests, not a wipe. Scope: indexed device/agent/service/domain/backup entries and their definitions. Out of scope: data, state, active profiles, caches, secrets, and the only copy. Order: inventory (repo HEAD/status, live units/timers/cron/Hermes profiles, listeners/docker/cloudflared) → backup/evidence of config, not data → `git fetch` + `git pull --ff-only` → schema/validator/dry-run → diff desired vs actual → apply only non-destructive changes → health → record commit/date → drift report. Reconcile counts from live output: total cron vs enabled; unit-file disabled vs unit active; probe listeners/A2A separately. A green pull is not migration; a manifest is not runtime truth. If a device is unreachable or a count disagrees, stop that device and mark `UNCHECKED`.

## Publish and reconcile concurrent writes

1. Before pushing, stage only explicit paths; read `git diff --cached --name-only` and confirm they are yours.
2. If `git push` is rejected because the remote moved, `git fetch origin`, inspect `origin/main`, then `git pull --rebase origin main`. Never force-push to a shared branch.
3. Resolve rebase conflicts by stopping and reporting; do not rewrite shared history. If a conflict is only in a generated aggregate, regenerate it and stage only your paths.
4. After rebase or amend, the commit hash changes. Do not publish a commit hash in a handoff, report, or manifest until the commit is pushed and verified. Record the final `git rev-parse HEAD` and compare it with `git ls-remote origin refs/heads/main`.
5. If a pushed report or handoff already contains a commit hash, correct it with a follow-up commit. Do not rewrite pushed history or force-push.
6. When a device pulls, update `lastAppliedCommit` to the commit that last changed that node manifest. If the pull is docs-only and does not change the manifest, do not relabel the manifest as changed; record the manifest baseline and note the docs pull separately.

## Pitfalls
- **Two sources of truth drift silently.** If devices can edit shared definitions by hand, the SSOT becomes a suggestion. Enforce one writer and make manual edits a pull/review event.
- **A manual clone is a duplicate.** Cloning a skill/tool/plugin repo on every node bypasses versioning, checksums, and upgrade tracking. Pull by logical ID/version; treat the repo as one source, not a per-device copy.
- **State in the SSOT is a smell.** Session DB, logs, caches, and active profiles are node-local; syncing them creates merge conflicts and stale state. Sync definitions, not history.
- **Secrets in the SSOT defeat the design.** A public or shared SSOT with plaintext credentials is the original problem, not the solution. Keep secrets per device/vault; use references and rotation.
- **Profile counts are not defects.** Three or four profiles on one node and one on another is a legitimate configuration difference. Do not normalize profiles away; define the schema/template and let each device choose.
- **Cron/A2A duplication is a hidden double execution.** A definition in the SSOT plus a scheduler on the node can run twice. One owner per schedule; the runtime scheduler is authoritative for firing.
- **A new repo for a layer duplicates the ecosystem.** If the layer already exists as Core/Registry/Notes/Backup/…, extend the existing asset. New repos add freeze/risk and split the SSOT.
- **A mobile/Mac node is not 24/7.** A laptop can pass health checks and even a mitigation soak; it cannot prove power/network resilience or a 24/7 production target. Keep an always-on VPS/final target and label the Mac as mitigation-only.
- **A green pull is not a migrated data plane.** Verify data counts/key rows, remote storage, upload, and reboot separately. A healthy app with stale storage is still a failure.
- **A second writer to the SSOT is an ownership decision, not a style choice.** When a host starts making docs-only commits to shared definitions, name the file/class owner, keep commits small and reviewable, and require read-only probe evidence for any status or inventory change. Never let two nodes edit the same file; if they do, reconcile from the commits, not from local edits.
- **A second agent's “owner approved” is not the owner's decision record.** If the owner has not written or explicitly confirmed the decision in the decision log, treat role/ownership changes as `UNCONFIRMED` and do not let another agent's summary convert them into policy.
- **A file can exist locally and still be untracked.** `ls` proves presence; only `git ls-files` proves tracking. A broad `.gitignore` pattern can silently hide an entire directory, and a shallow clone cannot prove a file never existed. Before reporting a missing file, run `git check-ignore -v <path>` and `git ls-files <path>`; if ignored, inspect the ignore rule before concluding the artifact is absent.
- **Cleanup/deletion/wave-2 are separate gates.** They need their own proof and explicit gas; do not let a successful sync or soak approve them.
- **A fresh start is not a data reset.** It means one canonical definition/runtime per function, not deleting state. Data/state stays unless the owner explicitly marks it unused; never delete the only copy; no OS reinstall or service stop inside a config-only reset.
- **Config counts must come from live output, not the last report.** Reconcile total cron vs enabled and unit-file disabled vs unit active; a completed one-off is not an active schedule and a disabled unit file does not prove a stopped service. Record the evidence command and timestamp.
- **A green pull is not an applied config.** Verify the clone HEAD/clean status and then the live unit/timer/cron/health; update `lastAppliedCommit` only after the pull is real. If the pull is docs-only and does not change the manifest, record the manifest baseline separately.
- **A read-only audit is a snapshot.** Re-probe the specific facts before applying anything; do not mix an old report with new live state.
- **Do not report `UNCHECKED` as OK.** Missing inventory or a failed probe is a finding, not a pass. Label it and name what would settle it.
- **A service file is not managed until it is indexed.** A validator can pass over the old indexed set while new service files sit outside it. Add the index entry and rerun the validator before calling the expansion complete.
- **Do not edit a historical decision to fit a later conclusion.** Add an append-only correction that states the final role/ownership and what the old phrase no longer means; update the current registry/history row, not the old entry.
- **A duplicate-unit cleanup is a live change even when it looks cosmetic.** Identify the canonical unit, disable the duplicate, keep the canonical active, verify metrics and public routes, and record the rollback. Do not stop both units or rely on one hanging SSH command as proof.
- **A role conflict between two devices is an owner decision, not a reconciliation between two agents.** If two summaries disagree about which device is production vs hub, leave it `UNCONFIRMED` and ask the owner; do not merge the wording from one summary into the other.
- **An overlapping multi-select answer is not a decision.** If the owner chooses two options that conflict, ask one disambiguation with mutually exclusive choices; do not merge them into a policy that implements both.
- **A role is not a topology.** A final role (production, hub, standby, workstation) must be paired with topology (active-active, active-passive, per-service), data/DB ownership, failover, and downtime policy; otherwise the role cannot be implemented.
- **Stateful/DB active-active is a separate decision.** Active-active for stateless services does not imply shared/replicated stateful data. Record the DB owner, single-point risk, backup/restore, and whether downtime is accepted.
- **Zero-downtime and data safety are separate gates.** A public zero-downtime claim does not cover DNS, data, backups, or PII; ask both separately and record which risks are accepted.
- **A mobile standby is a runbook, not resilience.** A laptop can be manual standby only when a trigger, owner, and runbook exist; it cannot prove 24/7 availability or automatic failover.
- **A vague answer needs examples.** "Depends on ideal conditions" is not a decision; ask for two or three concrete services or an explicit open item.
- **A report that says "done" is not proof.** Verify the clone `HEAD`/clean status and the live timers/cron/units independently; label owner-supplied evidence separately from your own probe.
- **A stale `lastAppliedCommit` is a lie about sync.** Set it to the device's actual clone `HEAD` at last verified pull. If the device has not pulled, leave it stale or mark it unapplied; never record the newest commit as applied.
- **Raw resident-data dumps must not enter a public SSOT.** Keep local data mode `700`, use GPG/offline/encrypted backup if it must leave the host, and record the data classification and transport path.
- **A2A peer or cron changes need live verification before they become SSOT truth.** Confirm the peer responds and the schedule fires once; one owner per schedule; `hermes send` is delivery, not orchestration.
- **Remote access is not a given.** Check `tailscale status` and the SSH account policy first; if the tailnet denies your normal user, use the account it permits (for example `agentuser@host`) and prove the device with `hostname`, repo `HEAD`/status, and the relevant unit/timer/cron probe. Do not assume host aliases resolve just because the device exists.
- **A NodeManifest is evidence, not a placeholder.** Create one only from live/device evidence with a probe; if the address is unknown or status is `unverified`, record `UNCHECKED` and hand off with the blocker. Never invent resources, profiles, `lastVerified`, or an address to make a table look complete.
- **A handoff is a work order, not a summary.** Put access status at the top, then done vs remaining, owner, acceptance criteria, gas/one-change boundaries, and a do-not list. If remote execution is blocked, say so before the task list.
- **A fast-forward pull is not proof every dependent pulled.** Verify each device clone `HEAD`/worktree status and update `lastAppliedCommit` to the actual applied commit; if a new commit is not pulled, leave it unapplied or stale rather than recording the newest commit as applied.

## Verification
- Manifest validates against schema; required fields present; no unknown substitutions.
- Pull count equals expected; SHA-256 matches manifest; install/health checks pass.
- New service/device entries are indexed; validator summary includes the new count and no unindexed files are claimed managed.
- Drift check: desired vs actual definitions; no unmanaged device edits.
- Pilot and first expansion results recorded, including what failed and what remains unverified.
- Handoff: destination path + SHA-256 verified on receiver; sender exit code is not used as evidence.
- Decision entry updated with scope, owners, change classes, rollback, and open risks.
- Remote access recorded: transport status, permitted SSH account, hostname, clone `HEAD`/worktree status, and the relevant live probes.
- Z3/NodeManifest work tied to a probe; unknown address or `unverified` status is `UNCHECKED`, with the missing access named as the blocker.

## References
- `references/ecosystem-ssot-decision-table.md` — full decision table for artifact/state/secrets/sync/owner, plus change classes and rollback.
- `references/ecosystem-drift-report.md` — read-only drift report workflow, report shape, and gates after a pull/expand.
