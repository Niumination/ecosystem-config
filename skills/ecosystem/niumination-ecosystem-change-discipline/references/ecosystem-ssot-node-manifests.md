# Ecosystem SSOT node manifests

Use this when designing a `NodeManifest` for a device/agent, deciding what belongs in the SSOT, or scoping a read-only sync pilot. The SSOT is for definitions, not for code, data, state, or secrets.

## Authority

- `ecosystem-config` owns: device/agent manifests, project config, routing, skill/tool/plugin indexes, schemas, cron definitions, sync/verify scripts, ownership, and decisions.
- Project repos own code and their deploy/release history.
- Local runtime owns state, logs, caches, credentials, and active Hermes profiles.
- `niumination-restore`/vault owns backups and encrypted credentials; a backup is valid only after a restore test.
- One writer per resource. Multiple agents may contribute through a contract; they do not write the same registry row simultaneously.

## Manifest fields

- `metadata`: stable ID, display name, version, status (`draft`/`active`/`deprecated`), owner, updated.
- `device`: ID, hostname, platform, role, status, optional address, resources, constraints. A mobile host is a mitigation target, not a 24/7 target.
- `agents`: one entry per runtime/agent. Record `runtime`, `profiles`, `configMode` (`local`/`template`/`overlay`/`managed`), capabilities, endpoints, whether state is local, secrets refs (names only), backup/restore status, last verified.
- Hermes profiles: profile instances stay local. Central schema/templates and profile policy can be shared; do not require the same profile count on every node.
- Machine Hermes config is optional: a node may conform project config without carrying the machine config.
- Other runtimes (OpenCode/DSH/OMB) need their own contract; do not assume Hermes everywhere.
- `sync`: mode (`pull`/`push`/`manual`), SSOT repo, branch, apply policy (`readonly`/`auto-non-destructive`/`manual-approval`), drift interval, last applied commit, last verified.
- `notes`: known gaps and `UNCHECKED` items. An unknown is a valid value; a guessed one is not.

## Distribution and apply

1. Publish by ID/version with checksum and compatibility notes.
2. Consumer pulls by ID/version into a scratch/dry-run context.
3. Validate schema, manifest, secrets policy, and a read-only health/diff check.
4. Apply only the approved change class; non-destructive may be automatic, disruptive needs explicit gas.
5. Verify health/behavior and record applied version/commit, drift, and rollback.
6. Rollback to the previous known-good version; do not overwrite a good local state without a documented delta.

## Read-only pilot acceptance

- Inventory every target node/agent or mark it `UNCHECKED` with the reason.
- Draft manifests validate; duplicate IDs/missing files/stale references are fixed or reported.
- Dry-run diff is understood per node: what changes, what is disruptive, rollback, expected impact.
- No secrets, no production writes, no deletion, no DNS change.
- Risk register updated; new-VPS/unknown-host assumptions named.
- Go/no-go recommendation with explicit owner decision for the next phase.

## Pilot expansion and coverage

- Name the pilot scope before starting. A green result on Mac + zb-vela is not evidence for Lightvela, Cloudbaik, or a new VPS; every unprobed node/agent remains `UNCHECKED` with the reason.
- Partial access is a finding, not full coverage. If you can reach only public endpoints or only some units, record `PARTIAL`/`UNCHECKED` per surface and say what was not probed.
- A missing service is a gap plus an intent question. Record the absent unit/port, the public behavior, and whether it is intentionally absent; do not restart it just to complete an inventory. Any restart needs owner approval, backup/rollback, and a post-change health check.
- A past log error is not a current outage. Check the current process/listener and current health after reconnect; a `last exit` or old log error is a monitoring item until current evidence says otherwise.
- A draft manifest is not live config. Keep drafts out of the active device list until schema-valid and approved; `applyPolicy: readonly` means no apply path, not a permission to apply later.
- Record exact commands, timestamps, and exit codes. Do not report a number from memory or from a previous report; a scoped probe supports only its scope.

## Data-loss gates

- Identify the only copy before any migration: DB dumps, user files, storage accounts, configs, cron definitions, profiles, skills/tools, DNS/tunnel state, credential refs.
- Snapshot/export, checksum, row/file counts, restore test, and keep the old copy.
- Do not clean up until a verified restore exists and separate gas is given.
- A complete archive is not a restored service; a healthy local DB is not the final VPS data plane; public serving needs DNS/cutover verification.
