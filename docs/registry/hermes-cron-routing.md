# Hermes Cron Routing — Registry

**Update:** 30 Des 2026 — diukur langsung dari runtime
**Sumber kebenaran:** `~/.hermes/cron/jobs.json` (runtime) · dokumen ini = cermin status routing
**Verifikasi:** 29 job total · 3 `enabled` (`034116abd040`, `8f01d093b214`, `42ad3ba382bb`) · 26 tidak aktif (25 `paused` + 1 `completed`). Snapshot 30 Des 2026 01:45 WIB; angka ini bukan konstanta — ukur ulang setiap sesi.

> ⚠️ Catatan 2026-12-11 (maxinerja 9router): 8 job tadinya paused tidak masuk rencana maxinerja — penyebabnya bukan provider 9router. Semua di-pause dalam satu batch 14 Nov 2026 ~15:00 WIB; empat gagal karena kredensial `openai` kosong (HTTP 404 `No active credentials`: `6789760172b1`, `69fe96da4c90`, `524a941977dd`, `f431f7c358b1`), satu gagal guard skill (`e439b66b40b4`), dan tiga terakhir `ok` sebelum di-pause (`15d9127ab8b0`, `525b540c1e86`, `d0ab0fde1b2e`). Jangan jadikan scope 9router sampai provider `openai` aktif (mengandai perubahan global, bukan subset per-thread).

## Ringkasan ukuran runtime (29 Des 2026)

| Ukuran | Nilai | Cara membaca dari `jobs.json` |
|---|---|---|
| Total job | 29 | `len(jobs)` |
| Enabled | 3 | `enabled == true` → `034116abd040`, `8f01d093b214`, `42ad3ba382bb` |
| Tidak aktif | 26 | 25 `state: paused` + 1 `state: completed` |
| Terakhir error | 14 | `last_status: error` (semua non-enabled) |
| Terakhir ok | 11 | `last_status: ok` (semua non-enabled) |
| Belum pernah jalan | 1 | `b8b863ee3970` (`last_run_at: null`) |
| Di-pause batch 14 Nov 2026 | 24 | `paused_at` 2026-11-14 ~15:00 WIB |
| Di-pause 12 Des 2026 | 1 | `b8b863ee3970`, 23:36 WIB, sebelum first run |
| `paused_reason` terisi | 0 | tidak disimpan; penyebab hanya terbaca dari `last_error` + `paused_at` |
| Routine monitor | 2 | `8f01d093b214` (agent+monitor) dan `42ad3ba382bb` (agent tanpa monitor) |

Cara mengukur ulang: `hermes cron list` (29 job, 3 aktif) untuk manusia; `~/.hermes/cron/jobs.json` → `jobs` untuk mesin. Jangan mengetik ulang angka dari dokumen ini.

## Thread Telegram Mission Control

| Thread ID | Nama | Fungsi |
|-----------|------|--------|
| `1` | General / Command Center | Interaktif — percakapan pemilik, patch arena, laporan |
| `802` | Research | Riset |
| `803` | Builder | Kode |
| `804` | QA / Pengawas | Audit |
| `1172` | Konten Kreator | Konten |
| `7402` | Serbaguna / Cadangan | Flex-thread (tugas umum saat thread lain sibuk) |
| `12595` | **Cron & Otomasi** | **Output cronjob Hermes (terjadwal)** |
| `12707` | Edu Content | Pipeline buku edukasi |
| `8853` | ASN | Administrasi dinas, SKP/eKinerja |
| `13902` | Orkestrator | Koordinator ekosistem |

## Routing cron saat ini (29 job)

Snapshot 30 Des 2026 01:45 WIB. Status = `enabled`/`state` di runtime; catatan terakhir = `last_status` + `last_run_at`.

| ID | Nama | Jadwal | Tujuan (deliver) | Status | Catatan terakhir |
|---|---|---|---|---|---|
| `6789760172b1` | Daily Tab Stash Update & Categorize | `0 22 * * *` | thread 12595 | paused | error 14 Nov 00:37 · openai 404 |
| `69fe96da4c90` | Daily Brain — Top 10 URL Update | `0 8 * * *` | thread 12595 | paused | error 14 Nov 14:47 · openai 404 |
| `15d9127ab8b0` | Model Status Probe — Daily | `0 9 * * *` | thread 12595 | paused | ok 14 Nov 14:47 · non-agent |
| `525b540c1e86` | DR Snapshot Refresh — Minggu 21:00 | `0 21 * * 0` | thread 12595 | paused | ok 14 Nov 00:45 |
| `e439b66b40b4` | up-eco-lightfix | `30 23 * * *` | thread 12595 | paused | error 14 Nov 00:37 · exit 1 (guard skill) |
| `d0ab0fde1b2e` | Ecosystem Health Check | `0 */2 * * *` | thread 12595 | paused | ok 14 Nov 14:47 |
| `524a941977dd` | Dettack Daily Security Check | every day at 9am | thread 12595 | paused | error 14 Nov 14:47 · openai 404 |
| `f431f7c358b1` | A2A Cloud Health Check | `0 10 * * *` | thread 12595 | paused | error 14 Nov 14:47 · openai 404 |
| `6bef77289daf` | wiki-dropbox | `*/30 * * * *` | local | paused | error 14 Nov 14:47 · model `stealth/crouton-alpha` 404 |
| `0c82a4b64495` | wiki-librarian | `35 2 * * *` | local | paused | error 14 Nov 14:47 · model 404 |
| `59f3d966b912` | wiki-lint | `55 2 * * *` | local | paused | error 14 Nov 14:47 · model 404 |
| `67400ef79e74` | wiki-opening-snapshot | `20 2 * * *` | local | paused | ok 14 Nov 02:20 |
| `b5fdcff7dcd3` | wiki-closing-snapshot | `10 3 * * *` | local | paused | ok 14 Nov 14:47 |
| `034116abd040` | **Sync 9router models to config** | every 30m | thread 12595 + local (`telegram:-1004204696417:12595,local`) | **enabled** | last ok · next per runtime |
| `8f01d093b214` | **ecosystem-routine** | `0 */6 * * *` | DM utama 2077300493 | **enabled** | monitor `ecosystem-routine-monitor.sh`; first run 30 Des 01:39 ok · next 06:00 |
| `42ad3ba382bb` | **biome-audit** | `0 6 * * 0` (Sun 06:00) | DM utama 2077300493 | **enabled** | skill `devops/ecosystem-status-audit`; next 3 Jan 06:00 · read-only |
| `7ed84187d331` | Skill Audit Mingguan | `0 21 * * 6` | thread 12595 | paused | error 7 Nov 21:01 · openai 404 |
| `be7dc5154b2c` | Eco Guard Verify | `0 8,20 * * *` | thread 12595 | paused | error 14 Nov 14:47 · exit 1 (ECO-GUARD berubah) |
| `87b9519fd58d` | Env Writers Scan | `30 21 * * 6` | thread 12595 | paused | error 7 Nov 21:31 · openai 404 |
| `5c0a4110251c` | HC Heartbeat Verify | `0 7 * * *` | local | paused | ok 14 Nov 14:47 |
| `c8bdadec1cd1` | HC Heartbeat Backup | `0 3 * * *` | local | paused | ok 14 Nov 14:47 |
| `f0e21adde714` | HC Heartbeat Wiki | `0 4 * * *` | local | paused | ok 14 Nov 14:47 |
| `502dde3d5886` | Restic Backup Harian | `0 4 * * *` | local | paused | ok 14 Nov 14:47 |
| `b98f01e230fe` | Restic Retensi Mingguan | `0 5 * * 1` | local | paused | ok 9 Nov 06:43 |
| `8281a448d857` | Hermes Backup Harian | `30 5 * * *` | local | paused | error 14 Nov 14:48 · exit 1 (backup) |
| `9526b7893d2c` | niu-oss-dashboard secret restore reminder | every monday 9am | origin → DM pemilik | paused | error 9 Nov 10:23 · openai 404 |
| `130145524e03` | ASN Daily Register Reminder | `0 16 * * *` | thread 8853 (ASN) | paused | error 13 Nov 16:00 · openai 404 |
| `b8b863ee3970` | zb-vela final cleanup report | `30 2 15 12 *` (15 Des 02:30) | thread 13902 | paused | belum pernah jalan · di-pause 12 Des 23:36 |
| `6f087a8b5bba` | zb-vela Mac mitigation test report | `30 22 13 12 *` (13 Des 22:30) | thread 13902 | completed | ok 13 Des 23:21 |

**Dihapus dari daftar 11 Okt 2026:** `Pemdi Health Watch` — tidak ada di runtime (29 job; tanpa ID ini). Job `model-status-probe-cron.sh` masih ada lewat `15d9127ab8b0`.

**13 job yang tidak tercatat di tabel 11 Okt 2026 kini dimuat:** `7ed84187d331`, `be7dc5154b2c`, `87b9519fd58d`, `5c0a4110251c`, `c8bdadec1cd1`, `f0e21adde714`, `502dde3d5886`, `b98f01e230fe`, `8281a448d857`, `9526b7893d2c`, `130145524e03`, `b8b863ee3970`, `6f087a8b5bba`.

**Koreksi jadwal:** `wiki-librarian` `30 2 * * *` → `35 2 * * *`; `wiki-lint` `50 2 * * *` → `55 2 * * *` (runtime, bukan ingatan).

## Tambahan 30 Des 2026 — routine otomatis & pengecualian

- `8f01d093b214` **ecosystem-routine** — `0 */6 * * *`, agent + monitor `ecosystem-routine-monitor.sh`, deliver DM utama `2077300493`. Monitor hanya memakai pemeriksaan stabil (eco-guard findings ternormalisasi, git dirty, skill manifest/guard, cron counts, Vercel count, 9router version). Jika output byte-identik, agen tidak dijalankan. Pertama dijalankan manual 30 Des 01:39 WIB: monitor berubah, agen menjalankan `up-eco` read-only; **tidak** commit/push, **tidak** lightfix (tanpa drift skill), **tidak** restart/config/DNS; laporan dibawa ke DM dengan daftar keputusan. Next 06:00.
- `42ad3ba382bb` **biome-audit** — `0 6 * * 0` (Minggu 06:00), agent + skill `devops/ecosystem-status-audit`, deliver DM utama. Menjalankan §7 Up-biome: full sweep §5b LightVela, cross-host Tailscale SSH (laporkan arah), disk trend JSON, archive integrity, data-warga guard. Read-only; next 3 Jan 06:00.
- `034116abd040` **Sync 9router** — 30 Des diubah ke DM utama `2077300493`, lalu dikembalikan ke thread 12595 + local (`telegram:-1004204696417:12595,local`). Jangan kirim ke DM utama.
- **Pengecualian keputusan:** tidak ada cron yang mengeksekusi Vercel non-live, disk cleanup, Composio install/removal, penghapusan/arsip data, penghapusan/merge skill, upgrade Mac Hermes, config/DNS/ingress/restart, atau perubahan produsen. Semua dilaporkan sebagai keputusan.
- **Pengecualian rutin:** `up-eco-lightfix` dan `Eco Guard Verify` tetap paused; lightfix hanya dipanggil routine bila ada drift skill/INDEX/registry, sedangkan eco-guard masuk ke monitor routine. Job lain tidak diaktifkan.
- **Verifikasi:** monitor dua run berturut-turut byte-identik (`sha256 5f110c9d042eb153f8579bc6849ff22c73a42b8c633bb26ed4c264aff1dd6e30`); `hermes cron status` = 3 active; root repo clean.

## Job: Sync 9router models to config (`034116abd040`)

Dibuat 11 Okt 2026 untuk menutup celah yang membuat picker `/model` menampilkan daftar kosong.

**Masalah yang diselesaikan:** jalur chat gateway membaca katalog provider *cache-only*
(`non_blocking_catalogs=True, probe_custom_providers=False`). Provider custom yang bukan endpoint
aktif tidak di-probe live, sehingga saat cache dingin hanya menyisakan `default_model`. Reproduksi:
WARM 9router 141 / huancheng 14; COLD 9router 0 / huancheng 1.

**Perilaku:** menyinkronkan `models:` 9router di `~/.hermes/config.yaml` dengan katalog live, lalu
menghapus entri `provider_models_cache.json` agar picker langsung memakai daftar baru.
`models:` adalah **fallback, bukan pin** — cache hangat menang, jadi keduanya harus dilakukan bersama.

**Guard anti-flapping.** Katalog 9router terukur berflapping `168 ↔ 126` dalam hitungan detik
(provider pixz 83 model keluar-masuk agregat saat upstream-nya error lalu pulih; pixz langsung ke
`api-inference.pixz.dev` stabil di 83, jadi flapping ada di lapisan agregasi 9router). Script membaca
katalog 3× jeda 3 detik dan hanya bertindak kalau **dua bacaan berturut-turut sama**. Katalog yang
masih bergerak → job diam, run berikutnya menangkap nilai stabil. Tanpa guard, job 30 menit akan
mengirim notifikasi ke thread 12595 setiap kali katalog bergoyang.

**Output:** hanya bicara kalau `models:` benar-benar berubah. Tidak ada perubahan → senyap
(exit 0 tanpa stdout). Error → exit 1, dikirim ke `--failure-deliver`.

## Aturan routing

- **Output cron Hermes → thread `12595`** (Cron & Otomasi). Thread 7402 (Serbaguna) hanya untuk flex-thread. Thread 1 (General) hanya untuk interaksi pemilik.
- **Cron dari DM** (dibuat di chat pribadi) → kembali ke DM pemilik.
- **Cron `local`** → hanya tulis ke `~/.hermes/cron/output/`, tidak ada notifikasi Telegram.

### ⚠️ `origin` = konteks PEMBUATAN, bukan maksud

`origin` menyelesaikan ke **thread/sesi tempat job dibuat**, bukan ke tempat job itu "seharusnya"
berada. Konsekuensinya: job yang dibuat dari thread 802 (Research) akan mengirim outputnya ke thread
riset **selamanya**, bahkan setelah tujuannya berubah.

Karena itu, **jangan pakai `origin` untuk job yang tujuannya sudah diketahui** — pakai bentuk
eksplisit `telegram:<chat_id>:<thread_id>[,local]`. Ini pernah membuat job `034116abd040` salah arah
(lihat riwayat di bawah).

## Cara mengubah tujuan cron

```bash
# 1. Ambil ID dari daftar — jangan pernah mengetik ulang dari ingatan
hermes cron list

# 2. Ubah target
hermes cron edit <id-dari-list> --deliver "telegram:-1004204696417:12595,local"
hermes cron edit <id-dari-list> --failure-deliver "telegram:-1004204696417:12595"

# 3. Baca ulang untuk konfirmasi — exit 0 dari edit BUKAN bukti
hermes cron list | grep -A 9 <id>
```

Format `deliver`:
- `telegram:<chat_id>:<thread_id>[,local]` — **bentuk yang dianjurkan**; `,local` menyimpan artefak juga
- `origin` — kirim ke tempat job dibuat (hindari; lihat peringatan di atas)
- `local` — hanya file, tanpa pesan Telegram

**Catatan:** `hermes cron update` bukan verbnya; yang benar `hermes cron edit`. Perubahan target
**tidak butuh restart gateway**.

## Riwayat

- **11 Okt 2026 — job `034116abd040` salah arah, diperbaiki.** Dibuat dengan `--deliver local` +
  `--failure-deliver origin`. `origin` di sini berarti thread 802 (Research) karena job dibuat dari
  sana — output sinkronisasi 9router akan mendarat di thread riset. Diperbaiki ke
  `telegram:-1004204696417:12595,local` dan failure-deliver ke thread yang sama. Konvensi sekarang:
  9 dari 9 job otomasi non-wiki mengarah ke 12595.
- **11 Okt 2026 — tabel routing disinkronkan.** Ditemukan 4 drift dari runtime: DR Snapshot dan
  up-eco-lightfix tercatat `local` padahal thread 12595; Dettack dan A2A tidak tercatat; Pemdi Health
  Watch sudah tidak ada; 5 job wiki belum tercatat. Semua dikoreksi di atas.
- **5 Okt 2026 — thread 12595 dibuat.** Cron output dipindah dari flex-thread 7402 untuk
  memisahkannya dari percakapan serbaguna.
- **24 Sep 2026** — perubahan routing massal. Backup: `~/.hermes/cron/jobs.json.bak-20260924-184243`.
- **29 Des 2026 — rekonsiliasi registry ↔ runtime (27 job).** Diukur langsung dari `jobs.json` (`updated_at` 2026-12-29T18:27:41+07:00): 27 job, 1 `enabled` (`034116abd040`), 26 tidak aktif (25 `paused` + 1 `completed`). Set diff ID: dokumen 14 → runtime 27; 13 ID hilang, 0 ID basi. Ditambahkan: `7ed84187d331`, `be7dc5154b2c`, `87b9519fd58d`, `5c0a4110251c`, `c8bdadec1cd1`, `f0e21adde714`, `502dde3d5886`, `b98f01e230fe`, `8281a448d857`, `9526b7893d2c`, `130145524e03`, `b8b863ee3970`, `6f087a8b5bba`. Koreksi jadwal: `wiki-librarian` 30→`35 2 * * *`, `wiki-lint` 50→`55 2 * * *`. `paused_reason` kosong di semua job (0 terisi), jadi penyebab pause hanya terbaca dari `last_error` + `paused_at`: 24 job batch 14 Nov 2026 ~15:00, `b8b863ee3970` 12 Des 2026 23:36 (belum pernah jalan), `6f087a8b5bba` `completed` setelah run 13 Des 23:21. Tidak ada job diaktifkan.
- **30 Des 2026 — dua job routine ditambah, 1 target diubah.** Runtime 29 job, 3 `enabled` (`034116abd040`, `8f01d093b214`, `42ad3ba382bb`), 26 tidak aktif. Ditambah `8f01d093b214` **ecosystem-routine** (`0 */6 * * *`, monitor `ecosystem-routine-monitor.sh`, DM utama) dan `42ad3ba382bb` **biome-audit** (Minggu 06:00, skill `devops/ecosystem-status-audit`, read-only, DM utama). `034116abd040` diubah deliver/failure-deliver ke DM utama 2077300493 (dari 12595), lalu dikembalikan ke thread 12595 + local (bukan DM utama) sesuai permintaan owner. Monitor diverifikasi dua run byte-identik (`sha256 5f110c9d042eb153f8579bc6849ff22c73a42b8c633bb26ed4c264aff1dd6e30`). Pertama run routine manual 30 Des 01:39 ok; monitor berubah sehingga agen menjalankan `up-eco` read-only, tanpa commit/push/lightfix/restart/config/DNS. Pertanyaan keputusan dilaporkan ke DM, tidak dieksekusi.

## Catatan

- **Pemintasan:** gateway Hermes membaca `jobs.json` per-turn — perubahan langsung aktif tanpa restart.
- **Cron output tidak masuk riwayat percakapan thread tujuan.** Setiap pengiriman berjalan di sesi
  sendiri dengan frame header/footer, agar pergantian pesan thread utama tetap utuh. Jangan berharap
  job cron menjadi konteks percakapan di thread tujuannya.
