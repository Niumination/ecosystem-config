---
name: credential-vault-backup
description: "Back up Niumination credentials into a single vault."
version: "1.0.0"
author: Niumination (Afrizal Munthe)
license: MIT
platforms: [macos, linux]
tags: [credentials, vault, backup, security, niumination]
---

# Credential Vault Backup

Back up and centralize credentials from across the Niumination ecosystem into a single vault directory.

## Trigger

User asks to back up, consolidate, or inventory credentials across the ecosystem.

## Procedure

### 1. Identify credential sources

Scan for:
- `.env` files (exclude `.venv/`, `node_modules/`)
- `config.json`, `config.yaml`, `config.yml` (service configs)
- `auth.json`, `auth/` directories
- Files matching `*key*`, `*secret*`, `*token*`, `*credential*`
- SSH keys (`~/.ssh/`)
- Service-specific credential files (`~/.hermes/`, `~/.9router/`, `~/.antigravity/`)

### 2. Copy to vault

Target: `~/Desktop/Niumination/vault/`

```bash
cp ~/.hermes/.env ~/Desktop/Niumination/vault/hermes.env.bak
cp ~/.hermes/auth.json ~/Desktop/Niumination/vault/hermes-auth.json.bak
cp ~/.env.local ~/Desktop/Niumination/vault/home-env-local.bak
cp ~/.9router/auth/cli-secret ~/Desktop/Niumination/vault/9router-cli-secret.txt
cp ~/.9router/jwt-secret ~/Desktop/Niumination/vault/9router-jwt-secret.txt
cp ~/.9router/machine-id ~/Desktop/Niumination/vault/9router-machine-id.txt
cp ~/.9router/model-catalog-raw.json ~/Desktop/Niumination/vault/9router-model-catalog-raw.json
```

### 3. Set permissions

```bash
chmod 600 ~/Desktop/Niumination/vault/*.bak ~/Desktop/Niumination/vault/*.txt
```

### 4. Create/update README index

Maintain `README.md` in vault with:
- Table of all credential files and their sources
- Last update timestamp
- Access policy (chmod 600, no git commit)

### 5. Verify

```bash
ls -la ~/Desktop/Niumination/vault/
```

### 6. Rotate a stored secret (kredensial pengganti dari user)

1. **Backup dulu:** copy tiap file yang akan diubah ke `vault/_backup-credentials/<nama>.<YYYYMMDD>`.
2. **Taruh nilai baru di temp file vault** (`vault/.rot-<nama>.tmp`), bukan di teks perintah — lalu regex-replace tepat pada baris `VAR=...` di tiap file target, assert jumlah replacement ≥1 per file, dan hapus temp file segera.
3. **Cakup semua salinan var yang sama:** `secrets.zsh` (live, di-source shell), file `.bak` terkait, dan `~/.hermes/.env` bila menyimpan var itu (cek dulu dengan `grep -c` nama var saja).
4. **Verifikasi tanpa mencetak nilai:** assert string cocok di semua file (cetak `COCOK/BEDA` saja), `chmod 600`, pastikan `git status` vault clean (vault wajib git-ignored).
5. **Lapor:** nama file + jumlah replacement + hasil uji key bila diminta — tidak pernah nilainya.
6. **Key provider baru:** pakai pola file khusus `vault/<provider>-key.md` (seperti `github-pat.md`, `explabs-key.md`) berisi env var, nilai (aman — dalam vault), dan catatan status uji (model mana yang lolos probe); tambah baris indeks di `vault/README.md`.

### 7. Receive an encrypted credential bundle (export from a VPS/agent)

When a remote machine sends its credentials as one encrypted archive (e.g. `cred-export-<ts>.tar.gz.gpg` via Taildrop):

1. **Locate + fingerprint before touching:** find the file (Taildrop lands in `~/Downloads`), record size + `shasum -a 256`. A 644 bundle in Downloads is world-readable — it goes to the vault now.
2. **Passphrase from a file, never typed into command text.** Use the passphrase file that arrived with the handoff or already sits in the vault (`--passphrase-file <file>`); do not paste the secret into the command line — commands persist in logs and output caches. If no passphrase file exists, ask the owner to place one, or state plainly that it must be typed once and the bundle rotated afterward; never echo a value into a shell string to work around it. Decrypt with `gpg --batch --quiet --pinentry-mode loopback --passphrase-file <file> -d <bundle>`.
3. **Verify against the in-bundle manifest before storing:** decrypt to a 600 temp tarball *inside the vault subdir*, hash every member in memory, compare to `MANIFEST.txt` (`path | mode | owner | sha256`). Use `scripts/verify-cred-bundle.py` — it prints counts only and deletes its plaintext temp in `finally`. If reconciling by hand (script unavailable): lines are `path | mode | owner | sha256` with spaces around the pipes, tar members carry a `./` prefix, and a `#` header line may exist — strip every field, strip the `./` prefix on both sides, skip comments, and treat directories as non-entries (the manifest does not list them; MANIFEST.txt itself is not an entry). Require `matched == entries, mismatched == 0, missing == 0, unlisted == 0` (excluding MANIFEST.txt) before proceeding; a pass showing 100% missing is a parsing bug, not data loss. On mismatch stop and report names only.
4. **Store the bundle still encrypted.** Do NOT extract individual credentials into the vault — the encrypted bundle + its passphrase file (600) + a provenance `README.md` (no secret values) in `vault/vps-<host>-cred-export-<date>/` is the backup. Creating loose plaintext credential files multiplies exposure. A permission census of the tar is informational only: those modes belong to the original host, so the encryption is the protection — re-apply 600/700 on extraction instead of trusting archived modes.
5. **Delete the plaintext verification tarball immediately** after the hash pass; move (don't copy) the `.gpg` out of Downloads (`mv` + sha256 re-check) so no second copy lingers.
6. **Record it:** add an item to `vault/INVENTARIS-KUNCI.md` (location, contents by category, test command, recovery note) and confirm `git check-ignore -v` still covers the vault.
7. **Flag rotation:** if the passphrase also exists in the sender's session transcript or chat, tell the owner it is interim and should be re-encrypted with their own passphrase (`gpg -d ... | gpg -c --cipher-algo AES256 > baru.gpg`); the sender's on-host archive copy should be deleted once receipt is confirmed.
8. **Reconcile both sides before calling it received.** Compare the hash of the received copy with the sender's `.sha256` record and any handoff note; sender checksum files often embed absolute paths (`/tmp/…`), so compare hash values directly instead of running `sha256sum -c` locally. Then probe the sender host for plaintext remnants the export may have left behind (`/tmp` tarballs, duplicate `.gpg`/pack files, DB backups) — list path + size + what each contains. Delete nothing on the sender: report and wait for owner approval, because that is a destructive action on a remote host.

## Pitfalls

- **Never commit vault to git.** The vault directory must be in `.gitignore` of all repos. Credentials in vault are for local backup only.
- **chmod 600 for all sensitive files.** World-readable credentials are a security risk. Verify with `ls -la` after copy.
- **Exclude runtime files.** Don't copy databases (`*.db`, `*.sqlite`), logs (`*.log`), or `__pycache__/`. These are not credentials and may be large.
- **Use `git add -f` for ignored files.** When a file is git-ignored but should be tracked (like a config template), use `git add -f` to override.
- **Don't echo secrets to chat.** When reporting, show file names and metadata only. Never print API keys, tokens, or passwords in conversation.
- **Never pass secret values in command text.** Terminal commands persist in output caches/logs — a key inside `export FOO=...` or an inline script is a write to log. Hand a new secret to scripts via a temp file inside the git-ignored vault, read it programmatically, delete immediately after.
- **An encrypted bundle is the backup — don't unbundle it into loose files.** Extracting dozens of plaintext credentials into the vault replicates the exposure the encryption removed. Verify by hash against the manifest, delete the plaintext working copy, store bundle + passphrase file (both 600).
- **Name-pattern scans miss credential text files.** Sweeping Downloads/staging folders by filename (`*key*`, `*token*`, `*.env`) misses live credentials in plain `.txt`/`.md` files (backup-agent passwords, SSO notes, tunnel docs). Content-check suspicious text files (grep for password/token/secret shapes, read heads with values redacted) before categorizing a folder clean; move hits to `vault/_backup-credentials/` mode 600.
- **Extract tokens with a ≥40-char run, never exactly-40.** Prefixed provider tokens (`cfk_…`, `cfut_…`) are 52–53 chars; an exactly-40 regex with word boundaries silently matches nothing and the failure looks like "token invalid". Extract `[A-Za-z0-9_-]{40,}` runs and try each candidate programmatically — never print candidates.
- **Diagnose a Cloudflare token before blaming the API.** `GET /user/tokens/verify`: 401/9109 = dead token. HTTP 200 `active` with `policies: 0` and zero zones/accounts visible = token is scoped to something else and cannot read or write zone DNS at all. Stop renegotiating endpoints at that point — the DNS change is a manual dashboard step for the owner.
- **Tailnet SSH policy, not sshd, usually blocks you.** Probe candidate identities with `BatchMode=yes` (root and the primary account are often denied even when the host is reachable), use the permitted one, and `sudo -n` for root-owned paths. A `permission denied` on `/root` is policy, not a missing file.
- **A checksum file from the sender is not a verifier.** If it embeds the sender's absolute path, `sha256sum -c` fails on your machine while the hash itself is correct — compare hash values directly and keep a path-less line if the file must be reusable later.
- **Sender-host cleanup is a destructive remote action.** List first (path, size, contents), then wait for explicit approval; never bulk-delete `/tmp` or archives on a live host on your own initiative.

## Verification

```bash
# Check vault contents
ls -la ~/Desktop/Niumination/vault/

# Verify permissions (should be -rw-------)
find ~/Desktop/Niumination/vault -type f ! -name ".DS_Store" -exec ls -la {} \;
```
