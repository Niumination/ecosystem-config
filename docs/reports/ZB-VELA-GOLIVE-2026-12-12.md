# GO-LIVE zb-vela — niudrive & zb-humanoid cutover ke Mac

Tanggal: 2026-12-12 (WIB)
Status: **cutover terbukti, soak 24 jam per domain berjalan; wave-2 & cleanup temp part menunggu gas terpisah**

## Keputusan yang dieksekusi

- `niudrive.abstract.biz.id` → Mac `zhalls-macbook-pro`, tunnel `zb-mac` (`e4b5ab99-8e6f-4f4a-be43-b01a5608a6f7`), target `:5173` (frontend preview; `/api` → `:4000`).
- `zb-humanoid.abstract.biz.id` → Mac `:3001` (API-only).
- `opencraft` dan `api/ombrelay` final **A** — tidak diputus, tidak diarsipkan, tidak di-repoint DNS.
- `pipatung` final **M** — arsip setelah konfirmasi proses; tidak ada cutover.
- `voice` tetap **P/archived**.
- Cloudflared lama VPS (`3a74a97c-f6a7-452d-b0e4-a939e4b57591`) tetap hidup; tidak dihapus/dimati.

## Koreksi data: niudrive tidak menyimpan file bytes di server

- Storage niudrive adalah **Google Drive remote**: 54.272 file, semua `google_drive`; 29 user, 9 connected accounts, 64.224 upload session (sebelum upload uji).
- F5 arsip berisi repo/backup, bukan file upload pengguna. Tidak ada pemindahan file lokal; cutover memakai dump MySQL produksi + remote storage yang sudah tersimpan.
- Dump produksi: `mysql-prod.sql.gz`, 20.728.403 B, sha256 `7b6e9dae7893a2be24a6f1424dbfe8cefdbabd3571dd7109f94cb249b7cd7590`.
- Import lokal: DB `9drive_prod`, 19 tabel/29 user; verifikasi COUNT cocok.

## niudrive

| Tahap | Bukti |
|---|---|
| DB lokal | `9drive_prod`; 19 tabel, 29 user, 9 account, 54.272 file, 64.224 session |
| Backend Mac | `:4000/health` → 200 `{"status":"ok"}` |
| Frontend Mac | `:5173/` → 200; `/api/health` → 200 |
| Public DNS | `niudrive.abstract.biz.id` CNAME → `e4b5ab99-8e6f-4f4a-be43-b01a5608a6f7.cfargotunnel.com` (proxied) |
| Public UI | `/ ` → 200 |
| Public API | `/api/health` → 200 |
| Public upload | POST `/api/v1/uploads` → **201** (file uji 42 B; provider `google_drive`, status `active`) |

Build frontend memakai `preview.proxy` ke `:4000` untuk `/api` (dan `/api/v1` tidak di-rewrite); ini diperbaiki agar upload API lewat 5173/publik bekerja. Proses backend/frontend berjalan background; launchd load masih pending.

## zb-humanoid

| Tahap | Bukti |
|---|---|
| Backend Mac | `:3001/api/health` → 200; `/api/humanoid/status` → 200 (`particles: 300000`, `connectedBrowsers: 0`) |
| Public DNS | CNAME → `e4b5ab99-…cfargotunnel.com` |
| Public API | `/api/health` 200; `/api/humanoid/status` 200 |
| Public root | 404 |

Root 404 sudah ada sebelum cutover: source repo `Niumination/zb-humanoid` tidak memuat static `utils` dan tidak menghasilkan `dist`; VPS juga 404. Bukan regresi. VPS proses tetap hidup.

## Domain mati / final A

- `opencraft.abstract.biz.id` → public 401; **no cutover, no DNS repoint**; VPS origin tidak diubah.
- `api.abstract.biz.id` / `ombrelay.abstract.biz.id` → public 404; **no cutover, no DNS repoint**; VPS relay bridge 8801 tetap.
- `pipatung.abstract.biz.id` → public 502; **M**, arsip setelah konfirmasi proses; tidak ada cutover.
- `voice.abstract.biz.id` → 404, tetap archived.

## Rollback & soak

- Rollback DNS: balik record ke UUID lama `3a74a97c-f6a7-452d-b0e4-a939e4b57591`; cloudflared VPS lama tetap.
- Soak 24 jam per domain sebelum wave-2 deletion. Wave-2 + cleanup temp part masih butuh gas terpisah.
- Mac disk: 108G dipakai / 3,7G bebas (97%); proses background di macOS, launchd load pending.

## Batas bukti

- Upload API publik **201** terbukti; UI login + session upload (`/api/uploads`) belum diuji end-to-end. Upload API key lewat `/api/v1/uploads` 201.
- zb-humanoid root 404; static build belum tersedia.
- F5 service-level restore proof lulus, tetapi upload/OAuth/bot conversation lanjutan belum diuji.
- Config validator: `OK: 5 devices, 15 services, 9 domains, 1 backups`.

## Berkas terkait

- `config/domains/niudrive.yaml`, `config/domains/zb-humanoid.yaml`
- `config/domains/opencraft.yaml`, `api-ombrelay.yaml`, `pipatung.yaml`, `voice.yaml`
- `config/devices/mac.yaml`, `config/services/niudrive.yaml`, `config/services/zb-humanoid.yaml`
- `docs/DECISIONS.md` → `D-2026-1212-01`
- `/Users/zaryu/Migration/niudrive-cutover-2026-12-12/`
## Launchd takeover — 2026-12-12 ~19:20Z

Setelah gas, proses background niudrive/zb-humanoid dipindah ke launchd:

- `com.zbvela.niudrive-backend` → PID 44540, `:4000`
- `com.zbvela.niudrive-frontend` → PID 44547, `:5173`
- `com.zbvela.zb-humanoid` → PID 45247, `:3001`

Verifikasi lokal: `:3001/api/health`, `:4000/health`, `:5173/api/health` semuanya **200**. Publik: niudrive `200/200`, upload API `201`; zb-humanoid `/api/health` **200**. Dua plist niudrive dan wrapper humanoid sudah diperbaiki (PATH absolut); `launchctl print` menunjukkan ketiganya `running`/`active`, `last exit code = (never exited)`.

## Final dump verification — 2026-12-12

Remote file: `/home/agentuser/mysql-prod-final-20261212.sql.gz` on zb-vela
Size: **18.682.882 B**
SHA-256: `4a8f77e7136645c388487393a46ae6ad5d92791c5e616ccc95f23f6f15903fe9`

Imported in background into isolated DB `9drive_final_check` (streamed via SSH + `gunzip`; no partial file used, live `9drive_prod` untouched):

- import exit `0`
- **19 tables**
- counts: `users` 29, `connected_accounts` 9, `files` 54.272, `folders` 10.481, `storage_accounts` 9, `upload_sessions` 64.224, `api_keys` 2

`9drive_prod` has 54.276 files / 64.228 sessions, i.e. +4 test uploads after the final production baseline. Final dump is the clean production baseline; compatibility with local MySQL 8.4 is proven by this import and by the earlier `7b6e9dae…` import.

## UI/OAuth soak probe — 2026-12-12

- Login/register pages: `200` HTML.
- API session login: `accessToken`/`refreshToken`/`user` returned; session upload via `POST /api/uploads` with Bearer JWT → **201** (Google Drive, status active).
- `/api/auth/google/url` → **200** with Google OAuth URL; full Google consent/bot conversation not exercised.
- Browser automation/CDP was not reachable for an interactive click-through; UI interactive login remains **UNCHECKED** beyond API session behavior and page HTTP 200.

## Soak clock / cleanup status — 2026-12-12

- niudrive backend/frontend launchd start: 02:18:21 WIB; zb-humanoid: 02:20:08 WIB.
- 24-jam soak selesai paling cepat: 13 Des 2026 02:18 WIB.
- Saat update: soak masih berjalan (sekitar 50 menit). Cleanup F5 dan wave-2 **tidak dijalankan**.
- F5 arsip lokal: 10G total, extract 4.1G; tetap disimpan.
- Copy lengkap dump final ke Mac via SCP stagnan di 18.350.080 B; file partial tidak dipakai. File lengkap tetap di VPS `/home/agentuser/mysql-prod-final-20261212.sql.gz` (SHA 4a8f77e7…3fe9).

## Full dump copy to Mac — 2026-12-12

Background SCP completed. Local copy verified:

- size: **18.682.882 B**
- SHA-256: `4a8f77e7136645c388487393a46ae6ad5d92791c5e616ccc95f23f6f15903fe9`
- `gzip -t`: OK

File now available at `/Users/zaryu/Migration/niudrive-cutover-2026-12-12/mysql-prod-final-20261212.sql.gz`.

## Reboot test — 2026-12-12

- Mac rebooted; auto-login configured for `zaryu` (`defaults read ... autoLoginUser` → `zaryu`).
- After reboot: three launchd labels `running`; ports `:3001`, `:4000`, `:5173` listening; public niudrive `200/200`, zb-humanoid `/api/health` `200`; disk 10G free / 91%.
- Post-reupload upload retest not completed due test credential extraction issue; pre-reupload session upload was `201`.
- Soak clock reset by reboot; measurement restarts from this boot. If continuous, 24h target 13 Dec ~22:18 WIB; otherwise use 24h cumulative healthy time.
