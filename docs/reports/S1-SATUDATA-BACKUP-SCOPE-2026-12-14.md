# S1-SATUDATA-BACKUP-SCOPE-2026-12-14

Status: PENDING OWNER DECISION — no production backup change made by this note.
Data: SatuData Postgres ~46.7 MB; resident personal data (SAPA/sadakah), contract 2027.
Current state: `satudata-pgdump.timer` enabled; first scheduled run 15 Dec 07:30; test dump `pgdump-20261214T184442Z.sql.gz` passed gzip/sha256 and 5 kernel tables; 14-dump retention.

## Constraint

Raw dump contains resident personal data. The public `ecosystem-config` repo must not receive a raw dump. Any remote backup must be encrypted or kept offline. Never commit a `.sql`/`.sql.gz` dump.

## Options

### A — Local only

- `pg_dump` daily → `satudata-acehtengah/backups/` on Lightvela.
- Directory mode `700`; files mode `600`; retention 14 dumps.
- No remote upload; no repo payload.
- Pros: simplest, smallest exposure.
- Cons: single host; loss = host/VM loss.

### B — Local + encrypted remote backup

- Local dump as in A.
- Encrypt with GPG public key before upload: `pg_dump | gzip | gpg --encrypt --recipient ...`.
- Upload `.gpg` + `.sha256` to the existing backup destination/remote backup.
- Private key stays in device vault; never in repo or plaintext.
- Pros: off-host copy, still encrypted.
- Cons: key management; need restore/GPG test.

### C — Offline / removable media

- Local dump + periodic copy to external/offline media.
- No remote upload; manual rotation.
- Pros: air-gap, good for policy.
- Cons: manual; not automatic; media custody/security required.

## Recommendation

If remote redundancy is required: **B** (local + GPG encrypted remote). If policy prefers no remote personal data: **A** (local only) with a documented offline copy if required. Do not choose plain upload.

## Acceptance after decision

- One successful scheduled dump.
- Integrity/hash check.
- If B: GPG decrypt test and restore/row-count check.
- Retention 14 works; old files pruned.
- No plaintext dump in repo, backup index, or public artifact.
- Backup job payload decision separate: encrypted artifact only, never raw dump.