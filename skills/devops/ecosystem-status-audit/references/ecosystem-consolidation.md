# Ecosystem consolidation — multi-node playbook

Depth for §6c of SKILL.md. Distilled from the zb-vela→Mac consolidation; rules are class-level, node names are examples.

## Node inventory method (read-only)

Per node, record exactly:
- identity: hostname, tailnet IP, access path (SSH user / local), uptime, load, `df -h /`
- supervision model: launchd labels vs user systemd units vs docker — do NOT assume parity across hosts
- services: every unit + its listener port (`ss -ltnp`), flag units enabled-but-failing
- Hermes: version, `hermes status` active/total, profiles dir, skills manifest count
- public probes: every owned domain → HTTP code, from a defined vantage point (note which host probed)
- timers/cron: last-run result read from JOURNALS, not `Result=` (it can be stale-successful)

Coverage labels: **Full observed / PARTIAL / UNCHECKED**. An UNCHECKED node must say what would settle it (owner supplies identity/access → probe set). Never let a not-in-scope node read as healthy.

## Master report shape
1. Result summary — reachable nodes, verdict per node, what was NOT attempted.
2. Master inventory table: node | access | coverage | uptime | disk free/total | Hermes | status/caveat.
3. Per-node sections: observed + risks/notes (tunnel restart counts, soak-clock resets, disk consumers).
4. Risk register: risk | evidence | watch/mitigation | action needed.
5. "What would settle UNCHECKED" table: item | read-only method | success criteria | out of scope.
6. Validation/evidence: exact commands, vantage points, timestamps; state which writes were NOT made.

## Migration phases (status-tracked, artifacts required)

| Phase | Content | Proof to record |
|---|---|---|
| F0 | final backup of source (system/db/home/manifests) | checksums, cleanup of synced repos |
| F1 | encrypted pack (tar.gz+GPG) transferred (taildrop) | sha256 verified at BOTH ends, owner confirms receipt |
| F2 | registry & docs commit in ecosystem-config | commit sha |
| F3 | runtime restore: secrets, DBs, services. **Merge, don't overwrite**: if the target's DB/config is richer, back it up (`.bak-<step>`) and attach only the source's unique delta | restore test results, per-service probe |
| F4 | tunnel/DNS replace-style: new hostname/CNAME per service, full ingress + catch-all 404, Bot Fight Mode OFF | per-hostname public probe |
| F5 | go-live: service-level restore drill first, then cut DNS, then cleanup (delete only drill artifacts, keep originals) | drill proof (ports up, row counts), disk before/after |

Rollback path must be documented BEFORE F4: old tunnel UUID/config readable from an authorized vantage (a root-only token file is not "readable" — confirm explicitly), old DNS targets written down, old cloudflared stays alive until soak passes.

## Gates that block "tuntaskan hari ini"
- Target node identity/access unrecorded → owner must supply; do not assume any unlisted VPS is the 24/7 target.
- Backup pipeline unproven (any failing timer) → treat all source-host backups as unproven until one clean run + restore check.
- Disk-critical node → monitor + cleanup plan only; no deletion, no restarts, no DNS change without owner gas.
- Decommission: keep the legacy host as fallback until target is live AND verified; deadline pressure does not waive the gate.

## Consolidation = registry work, not necessarily host migration
Clarify scope with the owner FIRST: "penyatuan ekosistem" can mean (a) migrate hosts, or (b) the hosts stay put and only the configuration/project state centralizes in the SSOT repo. In case (b) the deliverable is registry commits, not F0–F5: upgrade the chosen node's manifest (role, full internal inventory from a live probe), append the decision that closes any open "target VPS" question, write one dated report, and hand the follow-up work to the repo-owning agent as a numbered checklist (fill missing indexed files, per-service config docs, refresh other node manifests, write the cross-node writer rule). Verify repo-wide claims with `git log --all` before calling something "pre-existing" — an index can reference files that were never committed, which a look at HEAD alone would never reveal.

### Multi-agent SSOT repo workflow (when several Hermes agents write the same repo)
When each host runs its own Hermes and all edit the SSOT, keep collaboration clean:
- **Pull `--ff-only` before every commit** and push immediately after — several agents commit in parallel and a stale local HEAD silently diverges.
- **Commit device-registry facts with the probe that proves them in the same session.** Role changes (e.g. a node promoted to primary host) are decisions made by the owner; agents only record them — cross-check that registry files (agent table, device manifests) carry the same role as DECISIONS before pushing a fix that "just syncs" them.
- **Correct errors append-only.** A wrong claim in a pushed report is fixed by a dated correction file that states old claim → fact → lesson; never edit the original report in place.
- **Shallow clones are evidence of absence of commits, not files.** Before concluding "X never existed in git", check `.gitignore` (an ignore pattern like `services/` silently swallows nested `config/services/` and makes untracked-but-existing files invisible), and check on a FULL clone. Untracked files never clone, so a fresh clone shows nothing either way.
- **Handoff files must be refreshed after ownership shifts** — read the newest handoff before executing its task list; an earlier agent's claims may have been corrected since.

## Dedup maintenance changes (duplicate units, config copies)
Inventories often surface two units running the SAME config (e.g. `foo.service` + `foo-tunnel.service`, same ExecStart, different metrics ports). Cleanup pattern, with owner gas:
1. Pick the keeper (the unit enabled first / the one other docs reference), `systemctl --user disable --now <duplicate>`.
2. Verify EVERY public route the tunnel/unit serves (one HTTP probe per ingress hostname) — a route going dark is the only real failure mode, and port-8xx metrics alone prove nothing.
3. Record the rollback command in the report BEFORE declaring done, and push the report as a commit so the peer agent sees the new state.
When the change is on the host you run on, execute it LOCALLY — an external agent's SSH path can hang mid-run; local `systemctl` is the controllable route, and report the result for the peer to reconcile in the SSOT.

## Single-node maintenance items queued in the SSOT (upgrade, backup scope, manifest gaps)
- **Queue items from the handoff are executed under the owner's bare "lanjutkan"** — that word authorizes the NEXT queued item only, one per session. Before executing, re-pull the SSOT (`git pull --ff-only`) and re-read `DECISIONS.md`: a peer agent may have landed a decision or fix since the queue was written; executing a stale task list duplicates work or contradicts a newer decision.
- **`python3 scripts/validate-ecosystem.py` depends on a `yq` binary (mikefarah-style `yq -o=json . <file>`).** On hosts without it the validator fails with a confusing `FAIL: cannot read index/schema` — install real yq, or a minimal Python shim at `~/.local/bin/yq` (yaml.safe_load → json.dump of the file argument) is enough for this validator's usage.
- **Upgrading a deb-packaged tool whose apt repo lags (e.g. cloudflared): download the official `.deb` from the project's GitHub release, verify it is a real Debian package (`file` output) before `sudo dpkg -i`, then RESTART the user/system service (dpkg does not restart running daemons) and re-probe every public route the service serves — a version bump without the restart leaves the old binary in memory and the report would claim an upgrade that isn't live. Backup the tool's config before touching anything.

## Post-consolidation audit sweep (after the SSOT is "done", audit the runtime it governs)
Centralizing config does NOT fix runtime rot the registry can't see. After declaring consolidation complete, run a follow-up audit pass and expect findings OUTSIDE the SSOT scope:
- **Timers that look "active" but never fire** — check `UnitFileState` (disabled + old `LastTriggerUSec` = the gap) and journal last-run; a reboot wipes manually-started timers. This class broke a production alerting loop unnoticed for days.
- **Databases with one-time migration archives but no recurring dump** — grep cron/jobs + timers for dump commands and check the backup target's newest file before trusting any "backed up" claim.
- **Backup payloads narrower than the ecosystem** — a daily backup job that succeeds every run proves the JOB, not the COVERAGE: read its include list and diff it against discovered critical state (app DBs, container volumes, bot data) before reporting backup health.
- Registry coverage gaps (core services without a `config/services/` entry) are non-blocking but list them, since the validator only enforces the index.
Rank findings critical/medium/light with the exact fix command per item, push the audit report as a commit so peer agents see it, and gate each fix on owner gas (one change per session).
- **A timer showing `active (elapsed)` with `Trigger: n/a` is a DEAD schedule, not a running one.** Timers started with `systemctl --user start` but never `enable`d survive only until the next reboot; after a reboot they read active-but-never-firing while a companion manually-started timer keeps working and masks the gap. Diagnose with `systemctl --user show <timer> -p UnitFileState -p LastTriggerUSec` (`disabled` + old LastTrigger = the gap), and fix ALL sibling timers in one pass with `systemctl --user enable --now ...` — an audit that only reads "active" will call the broken timer healthy.
- **A one-time migration/drill archive is not a backup pipeline.** A data-carrying DB (state db, postgres volume) with only a dated tar.gz on disk and no recurring dump in cron/timers will silently age past recovery; verify a REAL recurring dump exists (grep cron/jobs + timers for pg_dump/mysqldump, then check the backup target's newest file) before calling any database "backed up". When creating the recurring dump: schedule it as a systemd user timer (Persistent=true) rather than a crontab line so it appears in `list-timers` alongside the rest of the SSOT-audited schedule, verify the dump's payload (`gzip -t` + `CREATE TABLE` count matching the known schema), and keep dumps of resident/personal data local (mode 700) — never into a public repo unencrypted.
- Merge rule on restore: compare record/connection counts first; the richer side wins and the other side's unique rows get attached as delta, never a blind overwrite.
- Transfer receipt is part of the proof: sha256 at source AND owner-confirmed receipt on the destination.
- Cleanup after F5 deletes only DRILL artifacts (extracts, split parts, test DBs) — gzip-test the original archive you keep.
- **Cross-node report delivery: SSH/`cat >` fallback beats file-transfer tools.** Taildrop can exit 0 while the file never lands on the destination — after any transfer, verify the file exists AND its sha256 matches at the destination before reporting delivery; if the transfer tool is flaky, ship the report over the already-proven SSH path (`ssh <host> 'cat > <path>'`) and verify the hash there.
- **A file-verification warning from a peer agent means ITS write failed, not yours** — before investigating, check the artifact on YOUR host (file exists + sha256) and only then reconcile; the failure is usually scoped to the peer's filesystem.
- **Manifests need periodic refresh, not just creation** — uptime/disk drift makes `last_verified` stale within days; a follow-up probe (same read-only battery) updates disk/uptime and re-validates the schema in minutes, keeping the SSOT trustworthy between audits.