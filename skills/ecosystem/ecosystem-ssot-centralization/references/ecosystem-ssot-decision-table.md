# Ecosystem SSOT Decision Table

Use this table when deciding what belongs in the SSOT, what stays local, and who may change it. It is a decision aid, not a substitute for the current inventory: an absent row means the path is unknown, not safe.

| Artifact | In SSOT? | Where it lives | Sync / apply | Owner | Failure mode |
|---|---|---|---|---|---|
| Device identity, runtime, profile schema | Yes | `devices/` or manifest | Pull/validate | Ecosystem owner | Stale manifest makes a node look compliant when it is not |
| Service definitions (ports, health, start method) | Yes | `services/` | Pull/apply | Ecosystem owner | A device-local override becomes a second source of truth |
| Domain, DNS, tunnel route definitions | Yes | `domains/` | Definition only; apply is a separate disruptive step | Infrastructure owner | DNS/tunnel changed without the verified new origin |
| Schemas, manifests, registry indexes | Yes | `schema/`, `manifests/` | Pull/validate | Ecosystem owner | Unknown fields silently ignored |
| Skills, tools, plugins | Yes, as a catalog/version | Bank or pull source | Pull by logical ID/version + SHA | Skill/tool owner | Manual clone duplicates and bypasses upgrades |
| Cron/A2A definitions | Yes | `cron/` or policy | Define; runtime scheduler owns firing | One schedule owner | Definition plus node scheduler runs twice |
| Hermes active profiles, machine config | No | Device-local | Optional template/schema pull; no active-state sync | Device owner | Normalizing profiles away loses legitimate differences |
| Hermes runtime state, sessions, logs | No | Device-local | Not synced | Device/service owner | Synced state creates conflicts and stale history |
| Credentials, tokens, vault keys | No | Device vault/Keychain | Per-device reference and rotation | Security owner | Plaintext in a shared repo is the original failure |
| User data, project databases | No | Service data plane | Migration with counts/key-row merge, not sync | Data owner | A green pull hides stale or missing rows |
| Remote storage, file bytes, upload sessions | No | Provider/service | Verify provider, counts, permissions, upload separately | Data owner | A complete DB dump can coexist with an empty or stale object store |
| Backups, archives, restore drills | No | Separate destination/tool | Schedule + drill; not a sync artifact | Backup owner | A backup that is never restored is an assumption |
| Helper scripts, launchd/systemd units | Yes, as source | `scripts/` or source repo | Pull/install with checksum, verify service | Platform owner | Target shell/runtime differs from author's environment |
| Decisions, ADR, policy | Yes | `decisions/` or repo | Pull/read; human writes authoritative entries | Ecosystem owner | Multiple decision logs diverge |

## Change classes and gates

- **Non-destructive:** manifest/schema edits, versioned skill/tool pulls, non-critical installs, config templates. Apply after validation; record source commit/tag and verify health. No extra approval beyond normal change control.
- **Disruptive:** DNS/tunnel cutover, service stop/restart, firewall/port changes, data-plane migration, replacing a live origin. Keep the old path alive until the new path is verified; have a rollback before the change; explicit owner approval/gas.
- **Irreversible:** deletion, cleanup, wave-2 removal, credential rotation on live systems, wipe/replace of state. Separate gate; restore proof and explicit gas. Do not let a successful sync, soak, or pilot approve these by implication.

## Rollback shape

Every disruptive change should name: the previous definition/commit, the previous tunnel/origin or service unit, the exact command to restore, and the probe that proves the rollback. If the rollback cannot be stated before the change, the change is not ready.

## Evidence rule

A table row is not evidence. For each claimed row, record the command, output/hash, and time that settled it. `UNCHECKED` is a valid value; a guessed value is not.

## Role/topology interview

Use when upgrading a final role/topology decision. Ask one batch of at most five questions with mutually exclusive choices (and an open-text option for exceptions):

1. What changes: role, topology, data/DB ownership, failover, or constraints?
2. Production topology: active-active stateless, active-passive, per-service, or other?
3. Data/DB owner and single point: where it lives, backup/restore, and whether downtime is accepted?
4. Standby/failover: manual or automatic, trigger, owner, and always-on/mobile constraint?
5. Zero-downtime scope: public only, DNS, data, or config? Keep data-safety a separate question.

If the answer overlaps multiple options or is conditional, ask one disambiguation with concrete examples or mutually exclusive choices; do not merge the answers into policy. Record the decision, accepted risks, and open items; mark it final only after the owner confirms the remaining open items.
