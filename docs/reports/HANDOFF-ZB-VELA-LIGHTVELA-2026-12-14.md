# HANDOFF-ZB-VELA-LIGHTVELA-2026-12-14

Handoff ID: HH-2026-12-14
Created: 2026-12-14 (WIB)
Status: Mac side done for Z3 `mac` + S1 options; R1 done on Lightvela; remaining S1/DSH decisions and qwen36/ombrelay inputs
Scope: documentation + execution handoff only; no live service changes by this note

## What Mac completed here

- Added `config/nodes/mac.yaml` — NodeManifest `mac-zhalls`, valid `ecosystem-node/v1`.
  - Role: `mitigation-staging`, not 24/7.
  - Agents: `hermes-mac`, `omb`, `niudrive`, `zb-humanoid`.
  - Hermes profiles: default/developer/research/writer; A2A peer `cloud` (Lightvela).
  - Sync last applied: `56b898b`; last verified: `2026-12-14`.
- Added `config/nodes/cloudbaik.yaml` — NodeManifest `cloudbaik`, valid schema.
  - Client workstation, no Hermes; live services include anim3d-preview, ascii-studio, opencode, postgresql16, sahabatskp-api (synthetic), cloudflared.
  - Disk 19G/14G used/4.7G free (75%); uptime 5 days; last verified 2026-12-14.
- Updated `docs/registry/hermes-agents.md` Mac/cloudbaik rows and A2A matrix.
  - Mac A2A peer is `cloud` (`100.65.20.34:9900`).
  - zb-vela has no Mac peer entry; Mac has no zb-vela peer entry. Verify before adding either.
  - Mac: Telegram channel overrides; 27 job entries in `jobs.json` (verify enabled/active).
- Added `docs/reports/S1-SATUDATA-BACKUP-SCOPE-2026-12-14.md` with options A/B/C; no decision made.
- Current repo: `ef93f4b` (docs follow-up; config baseline `22aa610`).

## Access status

Tailscale is active again. SSH works as `agentuser@lightvela`, `agentuser@zb-vela`, and `agentuser@100.107.73.10` (cloudbaik). DSH has no verified address/access; do not probe further without the owner-supplied host and read-only scope.

## Remaining for Lightvela

1. **Z3 dsh NodeManifest** — if you have read-only access to `dsh-vps`.
   - Add `config/nodes/dsh.yaml` from device YAML + live probes.
   - Validate schema + repo validator.
   - DSH is out of migration scope; doc-only, no DSH service/DNS/route changes.
   - `config/devices/dsh.yaml` is still `unverified` with unknown address; mark any unprobed field `UNCHECKED`.
   - Cloudbaik is completed here (`config/nodes/cloudbaik.yaml`).

2. **R1 cloudflared upgrade — DONE on Lightvela.**
   - 2026.10.0 → 2026.12.0, config backup `.bak-20261215`, six routes 200, `cloudflared-tunnel.service` still disabled.
   - No action here. Rollback documented in `docs/reports/R1-UPGRADE-CLOUDFLARED-2026-12-15.md`.

3. **S1 implementation after owner decision** — implement on Lightvela.
   - Option A local only; B local + GPG encrypted remote; C offline.
   - Never push raw dump to public repo; encrypted artifact only if remote.
   - Acceptance: scheduled dump, hash/integrity, retention 14, decrypt/restore test if B.

## Remaining for zb-vela

1. **Z3 dsh NodeManifest** — if you have read-only access to `dsh-vps`.
   - Add `config/nodes/dsh.yaml` from device YAML + live probes.
   - Validate schema + repo validator.
   - DSH is out of migration scope; doc-only, no DSH service/DNS/route changes.
   - `config/devices/dsh.yaml` is still `unverified` with unknown address; mark any unprobed field `UNCHECKED`.
   - Cloudbaik is completed here (`config/nodes/cloudbaik.yaml`).

2. **qwen36 cancel + re-push once** — if queue/API access is available.
   - Only when v4 is `QUEUED` and no run is active.
   - One cancel + one re-push; if stuck >1 hour, check quota/outside busy hours; do not loop.
   - Report exact status before/after.

3. **Ombrelay A/B** — owner decision first.
   - A: archive + verify, then stop cloudflared VPS; fallback B.
   - B: leave until VPS is off.
   - After decision, execution can be done here if VPS access is restored.

4. **S1 decision** — owner decides A/B/C. Implementation belongs to Lightvela.

## Shared acceptance

- Z3: both manifests valid; validator still OK; no unindexed service claimed managed.
- R1: six routes 200; rollback path known; one session.
- S1: no plaintext dump in repo; restore/integrity path documented.
- qwen36: status recorded; no repeated cancel/repush loop.
- Ombrelay: decision recorded; execution or explicit no-op.

## Do-not

- No DSH service/DNS/route changes.
- No cloudflared upgrade combined with another change.
- No raw SatuData dump to repo/public artifact.
- No repeated qwen36 cancel/repush loop.
- No ombrelay stop before owner decision.