---
name: macos-launchd-services
description: Keep macOS always-on services alive; recover launchd plists.
version: 1.2.0
author: Hermes Agent
license: MIT
platforms: [macos]
metadata:
  hermes:
    tags: [macos, launchd, launchagent, caffeinate, nosleep, persistent-service, 9router, hermes-gateway, mission-control, insiden-recovery]
    related_skills: [niu-9router-maintain, env-doctor, dotfiles-maintenance]
---

# macOS Launchd Persistent Services

The Niumination workstation runs several always-on services that MUST stay up or Telegram routing / dashboards break. This skill covers verifying them, writing correct LaunchAgents, and recovering after a config-wipe incident (e.g. the 27-Agu-2026 jcode wrong-dir wipe that deleted `~/Library/LaunchAgents/*.plist`).

## When to Use
- "Mac ku kok bisa sleep / tidur?" → caffeinate/no-sleep LaunchAgent hilang
- "9router mati", "Mission Control mati", "gateway Hermes mati"
- After ANY bulk-delete / jcode wrong-directory incident — user-scoped LaunchAgents in `~/Library/LaunchAgents` are NOT in any git repo and get wiped silently
- "cek service lokal" / "cek ekosistem"
- macOS "background item added by <vendor>" notification the owner does not recognize → trace the label and publisher before touching anything

## Known Services (inventory)
Full table + exact health commands in `references/services-inventory.md`.

| Service | Port | Plist | Critical? |
|---|---|---|---|
| Hermes Gateway | ephemeral | `ai.hermes.gateway.plist` | ✅ `KeepAlive` — auto-restarts |
| 9router (model router) | 20128 | `com.zbvela.9router.plist` (PTY wrapper + CI=1) | ✅ Telegram channels depend on it; auto-restart |
| 9router cache-watch | — | `com.niumination.9router-watch.plist` | ⚪ NON-CRITICAL, can be dead |
| Mission Control UI | 5200 | `com.niumination.missioncontrol.plist` | ⚠️ UI-only; FastAPI backend is a separate process |
| No-sleep (caffeinate) | — | `com.niumination.nosleep.plist` | ✅ PREVENTS MAC SLEEP |

## Health-Check Recipe (read-only, run first)
```bash
# is a port listening?
lsof -iTCP:20128 -sTCP:LISTEN -P -n
# is a launchd service loaded/alive?
launchctl list | grep -iE "9router|missioncontrol|nosleep|hermes"
# is the process there?
pgrep -fl caffeinate
pgrep -fl "hermes_cli.main gateway"
# does the service actually respond?
curl -s -o /dev/null -w "%{http_code}" -m 8 http://localhost:20128/v1/models
```

## Unknown background-item notification: triage then cleanup
Full recipe in `references/background-item-triage.md`. Order: identify the launchd label → prove the publisher with `codesign` and record the SHA-256 → locate the originating app/support/preferences/cache → remove the system helper with user-run `sudo` → remove user-owned artifacts by explicit path → verify a similarly named wanted tool was untouched.

Standing rules for this class:
- A valid Developer ID signature proves **who published** the binary, not that the owner authorized it. Report both facts separately.
- Run read-only discovery first and label it as read-only. If the owner says stop, kill any running discovery process immediately, restate the exact read-only command, and do not resume until clarified.
- Never ask for an administrator password in chat. Hand over paste-ready `sudo` commands and verify the result afterward.

## Creating a LaunchAgent (correct pattern)
Every always-on service plist MUST have BOTH:
```xml
<key>RunAtLoad</key>
<true/>
<key>KeepAlive</key>
<true/>
```
Without `KeepAlive` the service won't restart if it crashes; without `RunAtLoad` it won't start at boot.

Load / restart:
```bash
# first load (fails if already loaded):
launchctl load ~/Library/LaunchAgents/com.niumination.nosleep.plist
# restart an already-loaded service (preferred over load):
launchctl kickstart -k gui/$(id -u)/com.niumination.nosleep
# verify:
launchctl list | grep nosleep
pgrep -fl caffeinate
```

## Taking over from a background process

If the app currently runs as a manual/background process, its port is already bound. Do the takeover in this order:

1. Record the old PID/command and the exact start command/wrapper; keep them for rollback.
2. Make a staging plist and wrapper. Use absolute interpreter/binary paths (`/usr/local/bin/node`, not `node`) and an env file mode 600 if secrets are needed. Never put credentials in the plist's `EnvironmentVariables`; launchd agents are mode 644 by default.
3. Ensure the wrapper has a launchd-safe PATH (`export PATH=/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:/usr/sbin:/sbin`) if the app needs node or CLI tools. A missing `node` often surfaces as `exit 127` and a `command not found` in `StandardErrorPath`, not as a visible crash in `launchctl list`.
4. Stop/kill the old owner and wait for the port to clear (`lsof -nP -iTCP:<port> -sTCP:LISTEN`). A stale listener keeps the new job crash-looping even with a correct plist.
5. Bootstrap/load the new label. `bootstrap`/load is refused inside a supervised Hermes shell; do not try to evade that with verb changes. Stage the takeover commands in a script with `write_file`, then run the script from a separate Terminal via `osascript`/Terminal — the separate shell is the authorized path. A staged plist is not active until loaded.
6. Verify after a short settle (5-10s; server startup races are real): `launchctl print gui/$(id -u)/<label>` shows `running`/`active` and a PID; `lsof` shows LISTEN on the actual port; the app's own `/health` or real endpoint returns the expected body; and the public hostname/DNS route returns the expected code. `launchctl list` alone is not proof; a label can be running while the wrapper exits or another process holds the port.
7. If `127.0.0.1:<port>` fails but `[::1]:<port>` works, check the bind address before editing code: the server may be IPv6-only; either bind the intended address explicitly or point the proxy/client at the working family. Record which family the public path uses.
8. Rollback: `bootout` the new label, stop the new instance, and restart the old wrapper/process; verify the old port/endpoint before declaring rollback done.

**Multi-label takeover is not one operation.** Load and verify one label at a time. A label can show `spawn scheduled` or `last exit 127` while another is healthy; a loop that bootstraps several labels can leave a partial state. For each label check `launchctl print gui/$(id -u)/<label>` for `state=running`, a PID, and `last exit code=(never exited)`, then `lsof` on its port and its real endpoint. Fix a failed wrapper/PATH/staging before loading the next label. Do not report "all services live" until every label and its hostname pass; one public 200 may still be another origin.

## Build-first remediation

When a repair includes a frontend/backend build, build before start and treat build success as layer 1 only:

1. Install/link dependencies and run the real build (`npm ci && npm run build`) before starting a preview/server. A preview server serves `dist/`; without it a healthy-looking process returns 404.
2. If the build fails on missing source modules, stop/disable the job and leave it stopped. Do not let `KeepAlive` restart a build that cannot produce the artifact. Record the missing modules and whether reconstruction is needed; a rebuild from a reconstructed file is a deliberate change, not a silent fix.
3. Stop the old owner before starting the new process if it holds the port: `launchctl bootout`/`disable` the job, kill the old PID, and wait for `lsof -nP -iTCP:<port> -sTCP:LISTEN` to clear. A stale listener makes the new job crash-loop even with a correct plist.
4. Start, then verify in order: `launchctl print gui/$(id -u)/<label>` for `state`/`pid`/`last exit`; `lsof` LISTEN on the real port; the app's own health or a marker only it produces; and a client call. Build exit 0 and a running PID are not a working service.
5. If build/start still fails, leave the job disabled/stopped and report the exact blocker. Do not leave a crash loop or a stale PID on the port; a stopped job is a valid final state when the owner asked to stop hung work, but say so explicitly.

## TTY-Gated CLI Apps

LaunchAgents have no TTY. A CLI that forces a TUI or tray when `stdin` is not a TTY can print a menu, then exit or hang; launchd sees a crash and retries forever. For those, wrap the command in a PTY and set a headless marker:

```bash
/usr/bin/script -q /tmp/<name>.typescript /usr/local/bin/node /path/to/cli.js --no-browser
```

In the plist use `/usr/bin/script` as `ProgramArguments[0]`, pass the typescript path and command, and add `CI=1` to `EnvironmentVariables`. Then verify `launchctl print gui/$(id -u)/<label>` shows `runs=1` (not climbing), `lsof -iTCP:PORT -sTCP:LISTEN` shows LISTEN, and the endpoint returns 200. Do not use `--tray` without this PTY wrapper.

A stale duplicate job can also hold the port and keep the new job crash-looping. Bootout old labels before loading the new plist, and check `launchctl list | grep -i <label>` plus `lsof` after reload.

## The No-Sleep / Caffeinate Case (most common loss)
After a config-wipe the no-sleep LaunchAgent disappears and `pmset sleep` reverts to `1` → Mac sleeps and kills everything (gateway, 9router, MC).
Recovery: deploy `templates/nosleep.plist` (caffeinate `-s -d -i -m`) and load it.
Verify the assertion is actually held:
```bash
pmset -g assertions | grep -i "PreventUserIdleSystemSleep"
# expect: pid <X>(caffeinate): ... PreventUserIdleSystemSleep named: "caffeinate command-line tool"
pmset -g | grep sleep   # shows "sleep prevented by caffeinate"
```
Flags: `-s` AC-powered, `-d` display, `-i` idle, `-m` disk.

## 9router Sync Notification Spam Fix
The `9router-sync.sh` script (hybrid watcher) fires `osascript display notification` on EVERY model-list delta. When the 9router model catalog flip-flops (e.g., 517↔521 every ~60s due to provider connection churn), this floods the macOS notification center.

**Fix (apply to `scripts/9router-sync.sh`):**
1. **Remove the `osascript` notification block entirely** — log-only is sufficient. The notification was a UX regression, not a feature.
2. **Add debounce window (120s):** record the first change timestamp to `~/.cache/niumination/9router-models.stable`. Only commit the change if the hash stays stable for the full window. Flip-flops within the window are discarded.
3. **Raise curl timeout 10s→30s** — the catalog is large post-update (`model-catalog-raw.json` 528K+), and 10s times out silently.
4. **Remove redundant `com.niumination.9router-watch.plist`** (StartInterval 60s, too aggressive) — `com.niumination.9router-sync.plist` (300s + WatchPaths) is sufficient. Two pollers racing on the same hash file cause duplicate notifications.

Verify fix: run the script twice within 30s — the second run should print "change pending" and exit without committing.

**Post-fix launchctl state:**
- `com.zbvela.9router` → running (server, PTY wrapper + CI=1)
- `com.zbvela.9router-scrub-proxy` → running (local proxy)
- `com.niumination.9router-sync` → running (single watcher)
- `com.niumination.9router-watch` → removed

## Script-Job Cron: Kenapa `--script` Polos Sering Tidak Melakukan Apa-Apa

Job `no_agent` menjalankan `--script` **tanpa argumen**. Skrip yang memparse subperintah lewat
`case "${1:-}"` (pola `eco-guard.sh` v3) akan jatuh ke cabang `usage` lalu `exit 2` — job
laporkan `ok`, tidak ada error, dan **tidak ada pekerjaan yang terjadi**. Ini bentuk paling halus dari
"job jalan tapi tidak berbuat apa-apa": tidak ada baris error untuk ditangkap.

**Aturan:** sebelum menjadwalkan skrip sebagai `--script`, uji tanpa argumen dari shell polos:
```bash
bash <skrip>            # harus benar-benar mengerjakan tugasnya, bukan menampilkan usage
```
Kalau skrip butuh subperintah, bungkus:
```bash
# wrapper: paksakan subperintah, tidak mengubah skrip asli (satu file = satu penulis)
exec bash "$HOME/.hermes/scripts/eco-guard.sh" backup
```

**Bukti kasus nyata (18 Okt 2026):** `hermes cron create ... --script eco-guard.sh --no-agent`
membuat job yang hanya mencetak usage tiap tick. Gejalanya justru kelihatan sebagai *kegagalan*:
`hermes backup` ditinggalkan di tengah jalan meninggalkan arsip sementara `*.zip.<pid>-<n>.partial`
(135 MB + 239 MB) yang bukan zip valid (`unzip -t` rc=9), sementara `eco-guard.sh verify`
melaporkan `[MASALAH] belum ada file backup di ...`. Dua gejala yang tampak tidak berhubungan itu
berakar pada satu hal: subperintah `backup` tidak pernah benar-benar dipanggil.

Setelah wrapper dipasang (`~/.hermes/scripts/eco-guard-backup.sh`), job harus **dijalankan manual sekali**
(`hermes cron run <job_id>`) dan hasilnya diverifikasi dari luar — file zip benar-benar muncul,
`unzip -t` bersih, sha256 cocok — bukan hanya membaca `Last run: ok`.

## Deteksi "Alat Menganggur" yang Merujuk ke Diri Sendiri (self-referential check)

Jebakan saat memeriksa "apakah skrip X sudah dijadwalkan": mencari nama `X` di dalam **`cron/jobs.json`**. Masalahnya, keluaran pemeriksaan itu sendiri (`[PERIKSA] alat ini ada tapi TIDAK dipanggil penjadwal mana pun: X …`) disimpan ke `last_error` job **yang sama**, sehingga:
1. Alat dilaporkan menganggur → teks laporan masuk `jobs.json`.
2. Run berikutnya `grep` menemukan nama itu di `last_error` → alat dianggap **terjadwal**.
3. Baris hilang → daftar temuan berubah → lapor lagi → `jobs.json` berubah lagi → loop.

Gejala: satu baris temuan **berflap** (muncul-hilang) dan `jobs.json` berubah setiap kali job pemeriksa berjalan.

**Aturan:** saat memeriksa penjadwalan, baca hanya field yang memang mendefinisikan penjadwal (`script`, `prompt`, `schedule`), **jangan** seluruh JSON. Atau abaikan `last_error`/`last_status` secara eksplisit:
```bash
python3 -c "import json;d=json.load(open('$HOME/.hermes/cron/jobs.json'));jobs=d['jobs'] if isinstance(d,dict) else d;print(any(j.get('script')=='trio-watch.sh' or 'trio-watch.sh' in str(j.get('prompt','')) for j in jobs))"
```

**Pelajaran terkait (dedup laporan):** jangan membandingkan stdout mentah untuk memutuskan "ada perubahan". Hitung-mundur (`kedaluwarsa dalam 0.4 jam`) dan angka kotor (`17 baris error/blocked (OK: 38)`) membuat fingerprint berubah tiap tick. Normalisasi dulu: buang timestamp, bulatkan angka ke kelas `<N>`, dan jadikan daftar nama satu kelas. Tanpa itu, wrapper "laporkan hanya bila berubah" akan berisik selamanya.

## Cakupan Backup: `hermes backup` TIDAK Memuat Repo Ekosistem

`hermes backup` mengarsipkan **`~/.hermes` saja** — ia **tidak** memuat `~/Desktop/Niumination` (repo, `docs/`, `vault/`, `skills/`). Jangan pernah menganggap "sudah `hermes backup`" berarti seluruh ekosistem aman.

Jalur off-site untuk repo ekosistem (dua-duanya wajib diperiksa setelah menulis berkas penting):
1. **Push GitHub** — `git -C ~/Desktop/Niumination status -sb` harus `## main...origin/main` tanpa `[di depan N]`. Cek dengan `git log --oneline @{u}..HEAD | wc -l` (harus 0).
2. **Restic** — `restic-backup.sh` memuat `~/.hermes/config.yaml`, `auth.json`, `SOUL.md`, `cron/`, `Niumination/vault`, `Niumination/docs`, `Niumination/brain`, `Niumination/wiki`. Jalankan manual lalu **verifikasi isinya**, bukan hanya snapshot-nya dibuat:
```bash
restic -r '/Volumes/Mac Win/Backups/restic' --password-file "$HOME/.config/restic/pass" dump latest <path-berkas> | grep -c '<kata-kunci>'
```

**Jebakan:** menjalankan backup lalu melaporkan "sudah tercadangan" tanpa memeriksa isi. Pada 18 Okt 2026, berkas keputusan baru yang sudah di-commit **tidak ada** di zip `hermes backup` terbaru (karena memang bukan cakupannya) dan belum ada di restic (snapshot terakhir lebih tua dari berkas itu). Kedua jalur harus ditutup eksplisit.

## Keputusan yang Sengaja: Cari Registry Dulu, Jangan Ukur Dulu

Keadaan yang **disengaja dipilih** terlihat identik dengan kerusakan saat diperiksa mentah. Dua contoh nyata di ekosistem ini:
- **K-01** — FileVault OFF. `fdesetup status` → `FileVault is Off.` Tampak seperti regresi keamanan. Nyatanya keputusan sadar: pada Hackintosh (macOS Tahoe + OpenCore) FileVault menyebabkan sandi akun ditolak di layar boot; bug resmi `acidanthera/bugtracker#2499` punya gejala sama dan penyelesaiannya justru mematikan enkripsi.
- **K-05** — error cron bukan masalah struktural (penyebab: model rate-limit / combo tanpa fallback).

**Aturan:** sebelum melaporkan keadaan sebagai temuan, periksa registry keputusan (`docs/DECISIONS.md`, `docs/registry/KEPUTUSAN-TETAP.md`). Bila keadaan itu ada di sana → **bukan temuan**, dan jangan diangkat sebagai alarm. Menyalakan FileVault di mesin Hackintosh = membuat pemilik terkunci di layar boot.

**Kesalahan yang pernah terjadi (18 Okt 2026):** agen menjalankan `fdesetup status`, melihat `FileVault is Off.`, lalu menulisnya sebagai "regresi dari target G9.8" di laporan — tanpa menelusuri sesi agen lain yang memuat keputusan aslinya. Koreksi ditemukan hanya karena pemilik menegur. Gejala khasnya: **laporan berisi kata "regresi"/"celah" untuk keadaan yang sebenarnya sudah diputuskan.** Bila ragu, tanya pemilik dulu; jangan ubah keadaan yang tampak seperti keputusan.

## Pitfalls
- **PATH is an inherited value too, and a missing binary fails SILENTLY inside a pipeline.** launchd's PATH is minimal — `sha256sum` (in `/sbin`) is typically absent, as are `sysctl` (`/usr/sbin`) and `vm_stat` (`/usr/bin`). The `cmd_a || cmd_b` idiom does **not** rescue it, because a pipeline's exit status comes from its LAST command, so the `||` never fires and the variable ends up empty; a script comparing that empty value to a stored empty value takes the "nothing changed" branch forever. Probe with `command -v`, guard the empty result with `exit 1`, and test under `env -i PATH=<plist PATH>`.
- **Python services under LaunchAgent: `subprocess.run(["sysctl", ...])` returns empty string silently.** The same PATH gap affects Python code that calls system commands by name. In MIRAI health.py, `_mac_memory()` returned 0.0 GB because `_sysctl("hw.memsize")` returned "" in the LaunchAgent context (Python 3.9, PATH without /usr/sbin). Fix: use absolute paths with fallback — `for candidate in ("/usr/sbin/sysctl", "sysctl")`. Always probe with `command -v` or test under the real launchd environment before reporting a metric as zero. Full mechanism + correct `_hash_ids()` pattern in `references/launchd-env-not-shell-env.md`.
- **A job that runs but does nothing is harder to notice than one that fails.** A self-perpetuating silent no-op (exit 0, no output, no error) leaves no trace in logs or notifications. When a scheduled job appears healthy but its effect never appears, check whether the state/hash file it should be writing is zero bytes or frozen — that is the signature of a pipeline that never produced output, not of a job with nothing to do.
- **`launchctl load` fails with I/O error** if the agent is already loaded/collides → use `launchctl kickstart -k gui/$(id -u)/<label>` instead.
- **Do NOT edit `~/.hermes/config.yaml` via patch/write_file** — agent is blocked (security). Use `hermes config set <key> <value>`.
- **Mission Control `/api/*` → 404 is normal** if only the Next.js UI (`apex-ui`) runs and the FastAPI backend process is not up — that's a separate process, not a routing failure.
- **9router provider management** belongs in `niu-9router-maintain`, not here.
- User-scoped LaunchAgents are NOT in any git repo → back the plist files up so a future incident can't wipe them silently. Confirm the destination is actually tracked with `git check-ignore -v <path>`; in this repo `dotfiles/` is ignored, so use a tracked location such as `scripts/launchd/<label>.plist`. A backup under an ignored path is not a backup.
- **`KeepAlive:false` = SILENT DEATH (most dangerous mistake).** Unlike `KeepAlive` missing, a plist with `KeepAlive:false` LOADS FINE and the process shows up in `launchctl list` — but when the server child exits (common in tray-mode apps without a TTY), launchd does NOT restart it. Symptom: `launchctl list` shows the PID, yet `curl → 000` and `lsof -iTCP:PORT -sTCP:LISTEN` is EMPTY. 29-Agu: `com.9router.autostart` had `KeepAlive:false` → 9router died every few minutes, Telegram routing broke, and it looked "alive" in launchctl. Fix: set `KeepAlive` to `<true/>` (not just present — must be boolean true), unload+load, then verify with `lsof` (must show LISTEN), not just `launchctl list`.
- **Network dependency at boot/login:** if a service needs outbound network/DNS immediately after `RunAtLoad`, it can fail before the macOS network stack is ready. Symptom: launchd runs the service at login, then the service logs DNS/network errors and exits; `KeepAlive` restarts it, but the first message may already be missed. This happened with Hermes Gateway: Telegram notification delivery failed on the first startup after boot because DNS was not yet available. Fix: add a small network-wait wrapper before the real service command, with a bounded timeout so boot does not hang indefinitely.
- **Race condition on startup:** after `load`/`kickstart`, a server may take ~10s before it binds the port. `curl → 000` in the first seconds is NOT a crash — retry 3-5× with 2s gaps before concluding it's dead.
- **NEVER put a credential in a plist's `EnvironmentVariables`.** `~/Library/LaunchAgents/*.plist` are mode 644 by default — world-readable, and any `.bak` you make is a second plaintext copy. Put the secret in the app's own env file (`~/.hermes/.env`, mode 600, git-ignored) and leave only non-secret settings (`A2A_HOST`, ports, paths) in the plist. If one already leaked in: `chmod 600` the plist, delete the `.bak`, then move the secret to the app env file — add to the new location FIRST and prove the app resolves it, only then delete from the plist, or you create an auth outage.
- **A plist edit does not apply to the running process.** Editing the file then reporting "fixed" is unverified; the service keeps the old env until reload. After editing: `plutil -lint`, then `bootout` the old label, stop/kill any old instance still holding the port, and `load -w` the new plist. `kickstart` may not re-read a changed plist, and `bootstrap` is refused inside a supervised gateway — use `load -w` or a separate shell. Verify `launchctl print gui/$(id -u)/<label> | grep -E 'state|pid'` and prove the *new* value resolves by running the app's own config loader in a separate process.
- **`bootout` can leave a live child/parent holding the port.** A job can show `bootout` success while a tray/parent process still listens. Check `lsof -iTCP:PORT -sTCP:LISTEN -P -n` and `pgrep -fl <app>` before reloading a replacement; kill the old instance first. A stale listener makes the new job crash-loop even with a correct plist.
- **`.env` beats plist in Hermes** (`gateway/run.py` calls `load_hermes_dotenv(..., override=True)`), but only for keys the `.env` actually defines — a missing key leaves the plist value live. So "the plist is redundant" is unsafe to assume: verify with `grep -c '^<KEY>' ~/.hermes/.env` before removing anything.
- **Broad `grep -i <app>` false-positives on substrings** — e.g. searching `herd` also matches `weatherd` and `localizationswitcherd`. Anchor to the exact bundle label or path component when reporting leftovers; filter lookalike wanted tools explicitly.
- **A broad unified-log query can burn the whole timeout and return assertiond noise.** Start with filesystem evidence: plist birth time, helper birth time, codesign authority, app-support directory, and package-manager cache. Use `log show --start ... --end ...` only for a narrow window and never retry the same expensive predicate.
- **Cache mtime is not install time.** A cached installer DMG may predate the helper by weeks; use the helper/plist birth time as the install moment. Do not claim an artifact was downloaded during this session just because a `find` printed it.
- **Never hardcode a Homebrew Cellar keg path in ProgramArguments** (`/usr/local/Cellar/<formula>/<version>/bin/<bin>`). Brew upgrades/cleanups remove old kegs and their library deps; the binary then aborts at dyld on every launch and KeepAlive turns it into a retry loop (`launchctl print` shows `runs` climbing and `last exit reason = OS_REASON_DYLD`; StandardErrorPath fills with `Library not loaded: /usr/local/opt/<dep>/lib/...`). Point the plist at the stable install (`/usr/local/bin/<bin>`), back the plist up first, and prove the dep chain with `otool -L <binary>` plus `<binary> --version` before reloading.
- **`launchctl bootstrap`/`submit` are refused inside a supervised gateway.** To restore a dead service immediately, start the same command as a tracked background process, verify the port answers, then hand the owner the `bootout` (stops the retry spam now) and `bootstrap` (only after the manual instance is stopped, or the port clash restarts the crash loop) commands. A plist edit alone changes nothing for the loaded job -- the fix applies at next load/reboot.
- **Flushing the macOS resolver cache: `sudo killall mDNSResponder` -- no dash.** `killall -mDNSResponder` parses as flags on BSD killall (`illegal option -- D`). Signature of a stale negative cache: `dig` resolves a fresh record while curl/browser report `Could not resolve host`; `dscacheutil -flushcache` alone does not clear it and the daemon is root-owned, so the owner must run the sudo command (never ask for the password in chat).

## Hybrid Watcher Pattern (WatchPaths + StartInterval)
For poller/notifier services that should run on a schedule AND instantly when a watched file changes, use BOTH keys (don't pick just one):
```xml
<key>StartInterval</key>
<integer>300</integer>            <!-- poll every 5 min -->
<key>WatchPaths</key>
<array>
  <string>/Users/zaryu/.9router/db/data.sqlite</string>   <!-- trigger instantly on change -->
</array>
```
Used by `com.niumination.9router-sync.plist` (see `templates/9router-sync.plist`): polls `/v1/models` every 5 min AND fires the moment `providerConnections` changes in the 9router DB, then hashes model IDs and posts a macOS notification only on delta. Backup copy lives in `~/Desktop/Niumination/scripts/com.niumination.9router-sync.plist`.

## Portable backup convention
Any LaunchAgent plist that is modified for a network-wait or recovery fix should be backed up into the portable Hermes repo:
`~/Desktop/Niumination/apps/JHermUSB-portable/config/launchd/<label>.plist`
This keeps the local `~/Library/LaunchAgents/` file and a git-tracked copy aligned.

## Skill-sync conflict pattern
When `sync-to-agents.sh` reports a target skill newer than bank, do **not** assume the target is always the source of truth.
1. Inspect whether the target edit is a local runtime mutation or a real content improvement.
2. If it is a real improvement, backport target → bank (`cp`) then regenerate manifest and re-sync.
3. If it is only a local artifact, overwrite target with bank.

## References
- `references/services-inventory.md` — full service table + exact health commands
- `references/launchd-env-not-shell-env.md` — what launchd does NOT inherit (env vars, PATH), the silent-pipeline-failure trap, and how to test under the real launchd environment
- `templates/nosleep.plist` — ready-to-deploy caffeinate LaunchAgent
- `templates/9router-sync.plist` — hybrid WatchPaths+StartInterval notifier (realtime model-change alerts)
- `references/gateway-network-wait-fix-2026-08-30.md` — Hermes Gateway DNS-at-boot incident and wrapper fix
- `references/browser-capture-waf-bypass.md` — Playwright browser capture on laptop for WAF-blocked endpoints (Jalur G2)
- `references/background-item-triage.md` — trace an unrecognized background-item notification from launchd label to publisher to cleanup, without destructive broad patterns
