# Ecosystem SSOT — read-only pilot plan

- **Status:** Proposed; no production changes made.
- **Date:** 2026-12-12
- **Purpose:** prove the governance model before any apply/migration. This pilot is inventory, drafting, schema validation, and dry-run only.
- **Related:** `docs/architecture/ecosystem-ssot-biome-adr.md`, `config/schema/ecosystem-node.schema.json`, `docs/schemas/ecosystem-node.example.yaml`, `D-2026-1212-03`.

## 1. Non-goals

- No apply of config to Mac/VPS.
- No DNS/tunnel changes.
- No deletion, wave-2, cleanup, or VPS shutdown.
- No new repos/cron/projects under freeze `D-1013-05`.
- No secrets in this document or in manifests; refs/key names only.
- No claim that a service is healthy without a direct probe and timestamp.

## 2. Scope

Inventory the four known locations plus any owner-listed node:

| Node | Expected surfaces |
|---|---|
| Mac `zhalls-macbook-pro` | Hermes gateway/profile(s), OpenCode, 9router, MIRAI, Camofox, zb-mac tunnel, niudrive/zb-humanoid test services |
| zb-vela `100.77.18.39` | Hermes profiles (3–4), OMB/zbmaus, DSH, 9router, relay bridge, niudrive/zb-humanoid legacy units |
| Lightvela `100.65.20.34` | Hermes, OMB light instance; public IP status separate |
| Cloudbaik `103.30.146.23` | OpenCode, DSH, cloudflared; no Hermes |
| New/unknown VPS | not inventoried; do not assume |

The pilot may cover only Mac + zb-vela first if access/time is limited; the rest remain explicitly `UNCHECKED`, not “done.”

## 3. Read-only steps

1. **Record time and scope.** Date, operator, target nodes, commands/probes, and what is `UNCHECKED`.
2. **Inventory devices/agents**
   - Host/platform/role/status, resources, network/Tailscale/SSH access, hard rules/blockers.
   - Hermes: profiles, gateway state, config mode, cron job count/enabled count, skills/tools visible, state location (no contents/secrets).
   - OpenCode/DSH/OMB: service/runtime, ports, health, auth mode, dependencies.
3. **Inventory project/config**
   - Domains/services from `config/`; current status/evidence; old/new tunnel/DNS; rollback paths.
   - Repo list/index for projects; which are in `ecosystem-config` vs external repos.
   - Skills/tools/plugins: names, versions, provenance, whether already in skill bank/index.
4. **Inventory data/backup**
   - Databases (schemas, counts, dump/export path), files/storage (Google Drive/local), upload sessions/test data, archives.
   - Backup artifacts, restore-test status, retention, and where the only copy lives.
   - Do not dump/extract or copy large data during this pilot unless explicitly approved; inventory metadata only.
5. **Draft manifests**
   - One `NodeManifest` draft per node using the schema; include agents, profiles, config mode, capabilities, sync policy, last verified, constraints.
   - Keep drafts outside active `config/devices/` until reviewed; do not make them live config.
6. **Schema/dry-run validation**
   - Validate JSON Schema and YAML syntax.
   - In a scratch clone/worktree, fetch/pull the SSOT into scratch only; run diff and validators; no apply.
   - Check for duplicate IDs, missing files, stale references, secrets patterns, and unowned resources.
7. **Dry-run sync report**
   - What would change per node; what is non-destructive vs disruptive; rollback; expected downtime; approval needed.
   - No production writes; if a command would write, stop and report instead.
8. **Risk/go-no-go**
   - Update ADR risk register; list unknown/new VPS assumptions.
   - Acceptance: inventory complete or explicitly `UNCHECKED`; manifests schema-valid; dry-run diff understood; no secrets; rollback plan; owner sign-off for next phase.

## 4. Data-loss prevention checklist

- Identify the only copy for: DB dumps, user files, storage accounts, configs, cron definitions, Hermes profiles, skills/tools, DNS/tunnel state, credentials refs.
- Before any future migration: snapshot/export, checksum, row/file counts, restore test, and keep the old copy.
- No “cleanup” until a verified restore exists and separate gas is given.
- Prefer two independent copies + one offsite/encrypted where possible; do not claim 3-2-1 without evidence.
- Verify imports with counts and spot checks; compatibility is proven by test, not assumption (e.g. MariaDB dump → MySQL).
- Tag/releases before migration; keep rollback commit/artifact.

## 5. Stop conditions

Stop and report if any of: unknown write target, secret encountered, duplicate owner/writer, unexplained diff, service/health regression, data count mismatch, new repo/cron needed without freeze override, or backup/restore status unknown.

## 6. Deliverables

1. `docs/architecture/ecosystem-ssot-pilot-readonly.md` (this plan).
2. Inventory report with `VERIFIED` / `UNCHECKED` per node/agent.
3. Draft manifests + schema validation result.
4. Dry-run diff and risk update.
5. Go/no-go recommendation; no apply unless owner explicitly approves.

## 7. Proposed next decision

After pilot, decide: transport (git/installer vs package registry), gateway topology, profile policy, secret custody, and zb-vela cleanup timing. Do not combine cleanup with migration/verification.