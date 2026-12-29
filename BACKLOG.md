## 2026-12-26 — Referensi: Blood (bahasa pemrograman Anomaly)
- Riset bahasa sistem pre-alpha anomalyco/blood (MIT, 11.8K stars) tersimpan: docs/reports/REFERENSI-BLOOD-LANG-2026-12-26.md
- Status: kandidat pantauan, DILARANG produksi (crypto/TLS belum diaudit). Tidak ada aksi infra.

# 📋 BACKLOG — Niumination Ecosystem — MASTER DOCUMENTATION

> **UPDATE: December 10, 2026** — **MIGRASI ZB-VELA → NIUMINATION DIMULAI** (keputusan [D-2026-1210-01](docs/DECISIONS.md), override sekali pakai freeze D-1013-05). VPS zb-vela berakhir 17 Des 2026. Fase 0 (final-backup → niudrive, checksum OK) & Fase 1 (paket terenkripsi 190 MB via Taildrop, sha256 terverifikasi, diterima di Mac) SELESAI. Fase 2 (registry & dokumentasi) SELESAI (commit a20d33e). Lanjutan: Fase 3 restore runtime di Mac, Fase 4 tunnel Cloudflare replace-style, Fase 5 go-live & dekomisi. Rincian: [docs/reports/MIGRATION-ZB-VELA-2026-12-10.md](docs/reports/MIGRATION-ZB-VELA-2026-12-10.md).

> **UPDATE: December 10, 2026** — Orkestrasi OpenCode→Hermes untuk dashboard Niu-OSS tuntas & ter-push: Fase 5a MDX (`3909433`), UI/UX pencarian+filter (`745f4af`), fix summary (`c4d904c`), upgrade keamanan Next.js 16.5.1 (`ee464b2`), Fase 5b heatmap GraphQL + overlay EN (`9d7c9f3`) — semua live di niumination.web.id. Bank skill: 16 skill Google Stitch tervendor ke domain baru `skills/stitch/` (`f9449ce`, Apache-2.0). Catatan lengkap orkestrasi + pembersihan worktree/automation: `docs/reports/ORKESTRASI-OPENCODE-HERMES-2026-12-10.md`.

> **UPDATE: December 8, 2026** — [docs/reports/AKTIVITAS-EKOSISTEM-2026-12-08.md](docs/reports/AKTIVITAS-EKOSISTEM-2026-12-08.md). Storage sweep terverifikasi (18 repo dihapus lokal — semua identik di GitHub; 19 repo + submodule + 5 folder dipindah ke staging), portal ASN live di `asn.abstract.biz.id` (auto-sync dari asn-admin), `~/Backups` 12G→4,6G, home dibersihkan ±12,2 GB regenerabel (disk 94%→73%), insiden 9router dyld diperbaiki (plist → node standalone), token Cloudflare master diamankan ke vault. Rencana pindah Mac Win **DITAHAN** (`D-2026-1208-02`). Bootout loop retry 9router selesai 8 Des sore (instance manual melayani sampai reboot). Pending pemilik: keputusan transfer staging 3,7 GB; job backup Hermes masih paused.

> **UPDATE: November 28, 2026** — Ringkasan eksekusi lengkap: [docs/reports/AKTIVITAS-EKOSISTEM-2026-11-28.md](docs/reports/AKTIVITAS-EKOSISTEM-2026-11-28.md). Up-eco tuntas, `chain-forge-kit` terdaftar, root tersinkron, 8 repo Tier 1 diarsipkan dengan backup mirror terverifikasi, dan skill bank tersinkron. Detail arsip: [docs/reports/HIATUS-TIER1-GITHUB-2026-11-28.md](docs/reports/HIATUS-TIER1-GITHUB-2026-11-28.md).

> **UPDATE: November 25, 2026** — SSOT segar: [docs/STATUS-EKOSISTEM-2026-11-25.md](docs/STATUS-EKOSISTEM-2026-11-25.md).
> Sorotan: paket humanoid **P14 (plate parametrik) + P15 (napas MIRA) + P16 (jam dinding APEX) tayang produksi** — paritas APEX terukur 7,31→**6,97** MAE penuh; akar divergen `daily-hermes-backup.sh` dipatch; disk 90%→78%; plugin **superpowers** terpasang (15 skill proses); skill openai/plugins diadopsi (remotion/web-apps/notion skillhub, 15 skill). Isu terbuka utama: climateOutlook kedaluwarsa (12 Nov), hermes-office inactive+404, Composio 401, 9router `/v1/models` hang.

> **UPDATE: October 17, 2026** — Registrasi **hypr-rust** (`labs/hypr-rust/`, repo publik `github.com/Niumination/hypr-rust`) — override sekali pakai freeze D-1013-05 via `D-2026-1017-01`. Sync sebelumnya: October 11, 2026 — provider & katalog model (2 akar masalah `/model` + otomasi sync mati 6 hari + cron baru `034116abd040`), orkestrasi Hermes 5 fase (Fase 1-4 done, Fase 5 deferred), 10 thread Telegram aktif (1 · 802 · 803 · 804 · 1172 · 7402 · 8853 · 12595 · 12707 · 13902), A2A Mac↔Cloud verified, mac-relay online, Skill Bank 238 skill/1176 file, 14 cron job aktif. macOS 26.7.1.
>
> ⚠️ **Key `huancheng` hidup (probe 18 Nov 2026: HTTP 200, 21 model terdaftar, completion nyata OK)** — `sensenova-6.8-flash-lite` **sudah pulih** (sebelumnya 503). Check-in harian **wajib lewat mini-program WeChat**; panel tidak lagi memberi quota langsung. Thread 8853 (ASN) memakai `DeepSeek-V4.1-Flash` @ huancheng. Lihat seksi Provider & Katalog Model.

---

## Perubahan — 29 Des 2026 — Reconciliasi Vercel registry (25 proyek) + `config/` = infra tracked

**Sumber kebenaran:** `vercel project ls --all` (scope `archk4lis-projects`) + `curl` per hostname, 29 Des 2026. Total **25 proyek** — bukan 20/22/24.

| Kategori | Jumlah | Proyek |
|---------|:------:|-------|
| 🟢 Live (200/307) | 13 | niu-oss-dashboard, qurananak-privasi, asn-portal, mira-humanoid-niu, niu-humanoid, townhall-scribe-ember, tedeo-web, kelas, dao-playables, site, zbmaus-humanoid, zb-humanoid, sapa-ai (307) |
| ⏸️ Paused (503 `DEPLOYMENT_PAUSED`) | 8 | pemdi-aceh-tengah, niu-dash-fullstack, niu-vermilion, cc-acehtengah, kune-ya-com, landing, virtual-assistance, niu-private |
| 🔒 Auth-gated (302 SSO, bukan down) | 1 | tedo-web |
| 🔴 404 production | 2 | truthtrail, truthtrail-mcp |
| ⚪ Never deployed (tanpa URL) | 1 | niutui |
| **Total** | **25** | 13 + 8 + 1 + 2 + 1 |

**Temuan:**
1. **4 "ghost" up-eco bukan ghost.** `cc-acehtengah`, `kune-ya-com`, `landing-beige-theta`, `niu-private` ada di baris 21–25 `ls --all` (status `Paused`, updated 2026-09-18). `vercel project ls` default hanya menampilkan 20 baris; halaman 2 (`--next=1791269159119`) = 5 baris: 4 ghost + `niutui`. up-eco ter-paginasi — 22 + 4 = 26 ≠ 25 karena 4 project itu sudah dihitung sebagai paused (bukan ghost) dan `niutui` (never) dihitung 0.
2. **`qurananak-privasi` live 200** (updated 16 Des 2026) — belum ada di BACKLOG/Project Catalog. Ditambahkan ke `docs/registry/deployment-status.md`; masukan catalog lewati karena langkah terpisah, bukan bagian reconcile ini.
3. **Tidak ada row yang dihapus** di BACKLOG maupun `deployment-status.md`. 4 project "ghost" tetap ada dengan status PAUSED + bukti probe 29 Des 2026.

**`config/` = infra tracked, bukan proyek backlog.** 48 file tracked (index `ecosystem.yaml` + 25 services, 9 domains, 5 devices, 4 nodes, 1 backup, 2 schema, README). Tanpa `.env` di repo; `config/.DS_Store` hanya di-ignore lokal. Karena itu **hanya perlu dokumentasi AGENTS.md**, bukan row BACKLOG/Project Catalog — menambahkannya ke catalog akan menimpa SSOT `ecosystem-config`.

---

## Perubahan — 8 Des 2026 — Sweep storage, portal ASN live, insiden 9router

Ringkasan: `docs/reports/AKTIVITAS-EKOSISTEM-2026-12-08.md`. Poin eksekusi hari ini:

- **Sweep ekosistem terverifikasi (D-2026-1208-01):** 18 repo dihapus lokal (semua identik di GitHub, gerbang push-penuh), 19 repo + submodule niu-mission-control + 5 folder polos dipindah ke staging `~/Backups/ecosystem-evakuasi-2026-12-08/` (3,7 GB — berisi .env asli & commit belum push, jangan dihapus). `.gitmodules` dibersihkan (tersisa `mirai`).
- **Portal ASN live:** `https://asn.abstract.biz.id` — dashboard pekerjaan ASN (pekerjaan, agenda, skor PEMDI, bahan dokumen) dengan auto-sync dari repo ini via post-commit hook. Bahan AKD + analisis PEMDI terbit untuk sosialisasi 9 Des.
- **~/Backups 12G→4,6G:** mirror hibernasi dihapus (paritas GitHub 8/8 identik), zip Hermes lama dipangkas (sisakan 29 Nov + 8 Des, keduanya terverifikasi), snapshot Agustus dihapus. Job backup harian **masih paused** sejak 29 Nov — hidupkan lagi dengan retensi terbatas.
- **Home dibersihkan ±12,2 GB** (cache regenerabel terverifikasi per item; disk 94%→73%).
- **Insiden 9router:** autostart launchd crash-loop dyld (libada hilang untuk node keg 26.7.0) pasca-reboot 15:15; plist diarahkan ke `/usr/local/bin/node`, instance manual jalan (96 model). **Selesai:** bootout dikerjakan pemilik 8 Des sore — loop berhenti (error log beku 518.885 B), instance manual tetap melayani.
- **Token Cloudflare master** diamankan salinannya ke vault; token mati `cf-token.md` dibuang (INVENTARIS-KUNCI item 6).
- **Rencana pindah Mac Win DITAHAN (D-2026-1208-02)** — ±6,6 GB terverifikasi bisa dipindah, eksekusi menunggu gas terpisah.

## Perubahan — 24 Nov 2026 — watch-fit-ai: voice gateway live dengan agent OMB

Rantai AKTIF dan terverifikasi 24 Nov 2026 (repo publik `Niumination/watch-fit-ai`, HEAD `9168ede`): mic HP (Infinix X6873) → `voice.abstract.biz.id` → ASR Groq → agent **OMB** (`openmausbot`, bot ZB) → TTS piper (`id_ID`, news medium) → WAV ±450 KB → P2P Wear Engine → Watch Fit 5.

| Pemeriksaan | Hasil |
|---|---|
| Endpoint dari Mac | HTTP 200; header `x-transcript-in`/`x-transcript-out` terisi |
| WAV | 450.324 B, 14,07 dtk, 16 kHz mono |
| Latensi | 11,5 dtk |
| Gateway | VPS zb-vela, `~/zb/voice-gateway`, container `gateway-gateway-1`; upstream `c0685fb` + patch lokal port |
| Device terdaftar | `and-5ddb4c9f`, `and-78ed6a33`, `and-zbvela-4277` |
| Otak produksi | `omb`; OpenCode VPS v2.1.4 (`127.0.0.1:49374`) tidak dipakai lagi |

**Backlog (item tunggal):**
- `watch-fit-ai`: build & pasang HAP pemutar audio (DevEco Studio 3.1 + debug certificate Huawei); lalu uji kirim-WAV-P2P + playback; risiko *control list* `@system.audio` (bundle harus masuk daftar layanan musik Huawei, mekanismenya tidak terdokumentasi). Status: `sendFileToWatch` dan pemutaran speaker jam = **UNCHECKED**.

Docs tersinkron: `docs/registry/project-catalog.md`, `docs/registry/deployment-status.md`, `docs/ECOSYSTEM-STATUS.md`, `docs/DECISIONS.md` (`D-2026-11-24-01`). Laporan riset OMB lama dibiarkan.

## Arsip — 10 Des 2026 — voice gateway watch-fit-ai

Gateway runtime diarsipkan; tidak dijalankan, OMB tidak running. Source: `~/Migration/voice-gateway/voice-gateway/`; arsip: `~/Migration/archive/voice-gateway-2026-12-10.tar.gz` (58,4 MB; sha256 `fa8a1e1d…8985df`); `.env` tidak ikut. App repo `watch-fit-ai` tetap active untuk build HAP/P2P. Riwayat 24 Nov dipertahankan.

---

## 📦 Registrasi 2 Proyek — 21 Nov 2026 (dari `Gagasan-ASN-repo-baru.zip`)

Sumber: `~/Downloads/Gagasan-ASN-repo-baru.zip` (101 MB, 232 berkas) — perintah pemilik "pelajari dan registrasi". Override sekali pakai freeze D-1013-05: **`D-2026-11-21-01`** (`docs/DECISIONS.md`).

| Proyek | Path | Repo | Isi |
|---|---|---|---|
| **GovTech Lab Aceh Tengah** | `dinas/govtechlab-aceh-tengah/` | 🔒 `Niumination/govtechlab-aceh-tengah` (`4582964`, 118 berkas) | Paket kerja **v1.0.0** pembentukan Klinik Inovasi Digital & AI Diskominfo AT: playbook 18 bab, 8 naskah dinas, buku kerja 7 lembar/23 aktivitas, kajian hukum ASN, 3 showreel, `site/` 6 halaman, 7 skrip build, CI |
| **hermes-showreel-engine** | `labs/hermes-showreel-engine/` | 🔒 `Niumination/hermes-showreel-engine` (`15f4d34`, 44 berkas) | Mesin showreel deterministik `spec.json` → MP4 + poster; 27 uji; integrasi Hermes (MCP server, `tools.json`, `runner.py`, `skill.md`) |

- **Visibilitas PRIVATE** (default aman — publik→privat sulit, sebaliknya mudah).
- **Keduanya di-gitignore** dari repo induk PUBLIC (`labs/` baris 33, `dinas/` baris 114) → terverifikasi tidak bocor ke publik.
- **Dikecualikan** (redundan/basi): `showreel/` (versi lama), `fonts/` (duplikat), aset lepas di root (identik dengan `artifacts/`), `.sudo_as_admin_successful`.
- **Tindak lanjut:** ~~`govtechlab/engine/` identik 100% dengan `hermes-showreel-engine/`~~ → **SELESAI 21 Nov 2026**: `engine/` kini submodule pada `Niumination/hermes-showreel-engine` @ `15f4d34` (commit `de451aa`, terverifikasi ter-isi saat klon `--recurse-submodules`). Uji engine **belum dijalankan** (butuh `numpy`/`playwright`).

---

## 🗂️ Media Library Terpusat — 21 Nov 2026

Semua hasil produksi gambar/video/audio kini punya satu pintu: **`archive/media-lib/`** (di-gitignore).

- `INDEX.md` — katalog **108 berkas / 176.3 MB** (23 video, 75 gambar, 10 audio) dengan proyek, ukuran, tanggal, SHA-256.
- `deliverables/` — **18 deliverable final (52.6 MB)** di-**hardlink** ke master di repo proyek. Inode sama → **nol tambahan disk**, isi mengikuti master.
- Generator: `scripts/build-media-index.py` (stdlib murni). Ulangi dengan `python3 scripts/build-media-index.py` — **idempoten** (run kedua: +0).
- **Master tidak dipindah** — one-home rule abstract-studio #1/#2 tetap dijaga.
- Dikecualikan: `archive/backup/`, `apk_extract/`, `_backup/`, `node_modules/`.
- Konvensi: `docs/registry/media-library.md` · Keputusan: `D-2026-11-22-01`.

---

## 🔄 Alur Kerja Multi-Tempat — 18 Sep 2026

**Klarifikasi pemilik (dikonfirmasi 18 Sep 2026):** ekosistem ini adalah platform utama, tetapi **bukan satu-satunya tempat kerja**. Proyek ekosistem juga dikerjakan di luar (arena.ai, designarena.ai) dan eksperimen berjalan di sandbox terpisah — itu **disengaja** (agar fokus per proyek; pelajaran dari insiden jcode yang merusak internal Mac), **bukan drift**.

Alurnya: hasil dari luar → **konfirmasi ke ekosistem sebelum adopsi besar** → ekosistem memeriksa & melaporkan → keputusan akhir tetap di pemilik. Konflik di masa lalu muncul karena ekosistem memperlakukan pekerjaan luar sebagai anomali; aturan ini menutup celah itu.

- Aturan mengikat ada di `AGENTS.md` → Global Agent Rules: *"Kerja di luar ekosistem & gerbang adopsi"*
- Prosedur auditnya: skill bank `ecosystem/external-pr-audit`
- Pola `skills-lock.json` + skill vendored dari registry upstream (Vercel/Anthropic/addyosmani) = **pola autoskills yang sudah diadopsi ekosistem** (lihat `docs/architecture/autoskills-pattern-adoption.md`), bukan hal asing

**Kasus pertama di bawah aturan ini — PR #5 `PemdiAcehTengah`** (245 berkas, `app/arena-ai-coding-agent`), diaudit 18 Sep 2026:

| Pemeriksaan | Hasil |
|---|---|
| CI (`lint-build`, Vercel) | hijau — tapi **`npm test` belum dijalankan CI** |
| Rahasia di seluruh diff (termasuk dokumen baru) | 0 temuan |
| Import ke 20 komponen yang dihapus | 0 tersisa (bukan fitur hilang) |
| CSP `connect-src 'self'` | aman — Supabase selalu server-side (diverifikasi via grep) |
| SEO (`robots.txt`/sitemap dihapus dari repo) | aman — `next-sitemap` + `postbuild` tetap membuatnya |
| Perubahan DB | aditif saja (`CREATE OR REPLACE FUNCTION`), 0 perintah destruktif |
| Skill vendored `.agents/skills/` + `skills-lock.json` | sesuai pola autoskills; sumber + hash + lisensi tercatat |

**Syarat sebelum merge:** (1) keluarkan 3 dokumen `audit/` dari repo publik (peta kelemahan + pernyataan internal sensitif), (2) perbaiki regresi `.gitignore` (`.data/*.bak-*` → `data/*.bak-*`; 4 berkas backup di disk jadi tidak ter-ignore), (3) `/api/health` berhenti membocorkan `error.message` + nama env ke pemanggil anonim.

**Status: MERGED 18 Sep 2026** sebagai squash `96e018a` (squash dipilih agar commit yang menambahkan `audit/` tidak masuk riwayat `main`; cabang Arena dihapus). Arena mengerjakan ketiganya di cabang (`89f6d4a`); diverifikasi independen: `audit/` 0 entri di cabang & `main`, `.gitignore` membaik, `/api/health` respons generik (detail hanya di `console.error`), 20/20 tes regresi dijalankan sendiri (`node --test`), CI hijau. Tindak lanjut: `ci.yml` menambahkan langkah `npm test` (`c5bdb0a`, dikerjakan pemilik — token GitHub App ditolak GitHub untuk berkas workflow).

**Catatan pasca-merge: SELESAI 18 Sep 2026** — SQL RPC (`bump_rate_limit`, `skm_stats_dimensi`, `rate_limits` + RLS) sudah diterapkan di Supabase (dicek di SQL Editor: 4 fungsi + RLS aktif, counter atomik 1→2). Rate limit kini berjalan di jalur atomik, dan `/api/skm/stats` memakai 1 panggilan RPC. Diverifikasi dari luar: `/api/health` 200 `db:ok`, `/api/skm/stats` 200 terisi, `/api/skm` 200 (view tetap benar setelah ditimpa).

---

## 🧠 Bank Skill — Konsolidasi 18 Sep 2026

Enam skill `skill-bank-*` mendokumentasikan prosedur yang sama (manifest SHA-256 + sync seluruh folder + lockfile) dengan trigger nyaris identik → prosedur yang dipakai bergantung urutan load, bukan mana yang benar. Dikonsolidasikan menjadi **satu**: `ecosystem/skill-bank-management` (naik ke v2.0.0).

- Diserap ke dalamnya: `skill-bank-integrity` (10 poin unik), `skill-bank-maintenance` (10), `skill-bank-ops` (3), `skill-bank-operations` (2), `skill-bank-sync` (0 — murni duplikat)
- Berkas pendukung **dipindah, bukan dibuang**: `autoskills-patterns.md` (gabungan dua versi lama), `cases-2026-08.md`, `skill-bank-manifest-sync.md`, `home-pruning-f4-2026-08-20.md`, `scripts/check-rtk.sh`
- Dihapus di **dua tempat** (bank + target Hermes) karena sync bersifat non-destruktif — skill yang dihapus dari bank tetap hidup di target bila tidak dibersihkan
- **Bank: 149 → 144 skill**, 711 berkas · `--check` 0 mismatch · `--verify-target --structure domain` 0 masalah · lockfile 144 = manifest 144
- `skills/INDEX.md` diperbarui: 5 baris dihapus, counter 121 → 144

**Fakta yang ikut terdokumentasi** (temuan saat verifikasi): target Hermes berisi **bank + skill bawaan Hermes** (±54 skill, author `Hermes Agent`/`Nous Research`/`community` — mis. `apple/*`, `autonomous-ai-agents/codex`). Angka otoritatif "skill kita" adalah isi `manifest.json`, **bukan** jumlah direktori di target. Sinkronisasi sengaja tidak pernah menghapus agar skill bawaan Hermes aman.

**Tindak lanjut (sesi yang sama):**

- **`scripts/up-eco.sh` diperbaiki — bug serius.** `check_backlog_sync` berakhir dengan `[ "$issues" -eq 0 ] && pass ...`; saat ada issue, fungsi mengembalikan *false* → di bawah `set -euo pipefail` **seluruh script mati**. Akibatnya **Phase 5 s/d 12 tidak pernah berjalan** (GitHub Pages, PR, integritas bank skill, SOUL drift, sync status, Mission Control, Telegram, MCP, plugin, Composio) — tanpa pesan error, jadi tampak seperti laporan normal. Bukti perbaikan: keluaran 27 → **245 baris**, exit 0. Dipindai: hanya 1 dari 15 fungsi yang punya pola rawan ini; diberi `return 0` + komentar.
- **Guard baru di Phase 6b-2:** baris counter `> **Status:** N ✅ Aktif` di `skills/INDEX.md` kini dibandingkan dengan `skillCount` manifest (angka otoritatif). Diuji dua arah: counter 999 → ⚠️ mismatch + rekomendasi; counter 144 → ✅ sinkron.
- **`scripts/check-rtk.sh` dipindah** dari bank skill ke `ecosystem/hermes-provider-config/scripts/` (RTK = plugin shell-rewrite, bukan urusan bank; rumah baru sudah punya `references/rtk-verification.md`). Lokasi lama dibersihkan juga di target Hermes.
- **~~Temuan tersisa — belum dikerjakan (menunggu keputusan):~~ ✅ SELESAI 19 Sep 2026** — `skills/INDEX.md` sempat kehilangan **27 baris skill** (ecosystem 6 · creative 6 · mlops 5 · devops 4 · root 4 · development 1 · smart-home 1) — drift lama yang baru terlihat karena up-eco sekarang berjalan penuh. Baris-baris itu sudah dilengkapi. Selisih sisa **144 vs 145** ternyata bukan tabel yang kurang (lihat "Perbaikan Konsistensi & Cron — 19 Sep 2026" di bawah): akarnya manifest/sync ikut menghitung folder tersembunyi.

---

## 🔧 Perbaikan Konsistensi, Cron & Housekeeping — 19 Sep 2026

- **Akar selisih 144 vs 145 (bank skill) — diselaraskan.** Bukan tabel INDEX yang kurang: tabel sudah memuat **144 skill aktif**, dan satu-satunya `SKILL.md` tanpa baris adalah `skills/.archive/cc-acehtengah-maintain` (memang diarsipkan, wajar tidak diindeks). Yang keliru justru **manifest + sync + registry** — ketiganya hanya mengecualikan `.git`, sehingga skill arsip ikut terhitung (145) dan bahkan **terkirim ke target Hermes** (`~/.hermes/skills/.archive/`), padahal `up-eco.sh` sudah memakai aturan `find … -not -path '*/.*'` (144). Perbaikan: `scripts/skill-manifest.py` (semua dot-directory diabaikan), `skills/sync-to-agents.sh` (perintah `find` + `os.walk` registry), counter INDEX 145 → 144, salinan arsip di target dibuang. Verifikasi: filesystem **144** = INDEX **144** = counter **144** = manifest **144** (711 berkas), dan skill arsip **0 kemunculan** di manifest/registry/lockfile.
- **Cron rusak 9–11 hari — akar & perbaikan.** Dua job (`Daily Tab Stash Update`, `Daily Brain — Top 10 URL`) gagal berulang dengan `HTTP 404: No active credentials for provider: meituan`. Akar: `~/.hermes/config.yaml` memaku sesi cron ke `cron.model: meituan/longcat-2.0:free` via `model_provider: 9router`, sementara provider `meituan` **sudah tidak ada lagi** di katalog router (98 model; provider aktif: kr 44 · gh 33 · cf 13 · gemini 8). Perbaikan: `cron.model` → **`gemini/gemini-3.8-flash`**, diuji HTTP 200 **dan tool-calling OK** (syarat wajib — job memakai toolset terminal/file/brain). Cadangan config: `~/.hermes/config.yaml.bak-cron-model-20260919-021552`.
- **Housekeeping cabang — repo `PemdiAcehTengah`.** `verifikasi-arena` (isinya sudah masuk `main` sebagai squash `96e018a`), `fix/sprint-redesign-award-level`, dan `salvage/old-award-redesign` dihapus. Dua cabang lama memuat 2 commit Juni 2026 yang **tidak pernah ada di `main`** → diarsipkan lebih dulu sebagai tag lokal `arsip/2026-06-sprint-redesign` dan `arsip/2026-06-salvage-old-redesign` (pemulihan: `git branch <nama> <tag>`). **Tag belum di-push**, jadi belum ikut cadangan GitHub — menunggu keputusan pemilik.
- **Arsip audit eksternal diselamatkan.** 6 dokumen audit Arena (±104 KB) ternyata hanya hidup di sandbox ephemeral mereka (komentar PR bahkan menyebutnya "disimpan pemilik di lokasi privat" — tidak akurat). Dipulihkan dari objek git `89f6d4a^` ke `vault/_arsip-audit-eksternal/` (izin 600, git-ignored) + README asal-usul. Utang komunikasi ditutup dengan balasan penutup di PR #5 (`issuecomment-5734905208`).
- **Semua mapping model dipindahkan ke provider `nous` (bawaan Hermes) — 19 Sep 2026.** Ditemukan 7 mapping yang menunjuk `explabs` (provider yang sudah tidak ada di katalog 9router): 5 channel Telegram (1/802/803/804/1172), `auxiliary.delegation`, dan `x_search` — dengan bukti nyata (24 sesi `explabs/gpt-5.4-mini` di state.db + 7 error kredensial di log). Akun nous ternyata **tier gratis tanpa kredit**, jadi hanya model `:free` yang bisa dipakai; 7 model gratis diuji dan semuanya lolos HTTP-200 + tool-calling. Mapping kini: delegation & channel 804 → `stepfun/step-3.7-flash:free`; x_search → `upstage/solar-pro4:free`; channel 1/802/803/1172 → `ling-3.0-flash-fin:free` / `ling-3.0-flash-sante:free` / `meituan/longcat-2.0:free` / `poolside/laguna-s-2.1:free`; `cron.model` kembali ke `meituan/longcat-2.0:free` (kini di nous). Detail + tabel lengkap: `docs/registry/model-mapping.md`. Verifikasi: probe katalog+tool-calling, sesi CLI nyata di provider nous, dan cron run ulang.
- **Tindak lanjut (19 Sep, keputusan pemilik: gratis selamanya):** mapping disesuaikan ke opsi gratis terverifikasi. Slot berat (`auxiliary.delegation`, channel 804) → model `:free` OpenRouter (`nvidia/nemotron-3-ultra-550b-a55b:free`, `deepseek/deepseek-v4-flash-0731:free`); sisanya tetap nous `:free`. **`opencode-free` tidak bisa dipakai** — upstream menolak klien luar: `403 FreeTierError "OpenCode's free tier can only be used from within OpenCode"`. Inventaris lengkap (12 model OpenRouter `:free` lolos tool-calling, 7 nous `:free`, jalur cadangan 9router) ada di `docs/registry/model-mapping.md`. **`model.key_env` di blok provider nous dihapus** — provider OAuth, tidak butuh env key; diverifikasi masih jalan lewat uji CLI nyata.
- **Rekomendasi up-eco ditutup — skill-audit.py dipertajam (41 → 0).** Ke-41 temuan diperiksa satu per satu: 21 `path` (dokumentasi SSH sah + fixture uji + komentar kode), 14 `url` (placeholder `HOST`/`PORT`/`{host}`/`url`, fixture `evil.*`), 6 `exfil` (installer vendor: rustup, composio, installer Hermes sendiri, hf.co). Tiga aturan diperbaiki tanpa melonggarkan kategori `secret`: (a) URL placeholder/fixture — host huruf besar, template `{…}`, single-label, `.local/.example/.invalid/.test`, dan berkas di `tests|fixtures|examples|samples|mocks`; (b) `curl … | sh` hanya jadi temuan bila sumbernya bukan domain vendor/allowlist; (c) transmisi dari path sensitif hanya jadi temuan bila satu baris memuat transmisi keluar DAN path privat (kunci publik `.pub` dikecualikan, komentar dikecualikan). **Verifikasi dua arah:** bank nyata 0 temuan; bank umpan berbahaya tetap 8 temuan (kunci privat + installer non-vendor + token sk- + /etc & chmod 777).
- **Kredensial mati dibersihkan.** `SUPABASE_PG_URL` (project `xwljsn…`; password sudah dirotasi di sisi Supabase, entri lokal tak pernah diperbarui) dihapus dari `~/.hermes/.env` setelah dipastikan tidak ada pemakai — MCP `hermes-postgres` yang dulu membacanya sudah tidak ada. Diagnosis lengkap: `docs/reports/SECURITY-AUDIT-2026-09-18.md` → addendum 19 Sep (lokal, git-ignored).

---

## 💤 Pensiun Proyek — 18 Sep 2026

**`JHermUSB-portable` dipensiunkan** (keputusan pemilik). Digantikan oleh `niumination-restore`, yang menyimpan kredensial sebagai ciphertext terenkripsi alih-alih `.env` plaintext.

- Repo `Niumination/JHermUSB-portable`: **diarsipkan (read-only)**, tetap privat
- `config/.env` (20 rahasia nyata) **dikeluarkan dari repo** — commit `d7f5703`; berkas lokal tetap utuh. Nilai lama masih ada di riwayat repo privat
- Folder lokal dipindah: `apps/JHermUSB-portable/` → `inactive-2026-09/JHermUSB-portable/` (27 MB)
- Diverifikasi sebelum dipindah: tidak ada skrip/cron/wrapper maupun entri allowlist DR yang merujuk repo ini
- Temuan sampingan (gate kredensial repo itu): gate **memblokir penghapusan `.env`** (positif palsu yang menghalangi perbaikan) dan punya bug `grep -c … || echo 0` yang menghasilkan nilai `0\n0` sehingga **bisa meloloskan `.env` asli**. Keduanya diperbaiki dan diuji dua arah: `git add -f` berkas `.env` → **diblokir**; penghapusan `.env` → **lolos**.

---

## 🗂️ Struktur Root Ekosistem — Niumination v4.0 — Aug 26, 2026

> ⚠️ **SNAPSHOT HISTORIS — 26 Agustus 2026. Jangan dipakai sebagai kondisi terkini.**
> Angka pada blok di bawah sudah berubah. Untuk keadaan hari ini pakai `AGENTS.md` § Directory
> Structure atau `docs/registry/project-catalog.md`. Perbandingan cepat (terukur 2 Okt 2026):
> `apps/` 16 folder · `services/` 5 · `sites/` 7 · `desktop/` 4 · `agents/` 3 · `labs/` 3 ·
> `sandbox/` 6 · `inactive-2026-09/` 5 · skill bank **210** (bukan 121/144).
> Catatan: `agents/Ultra` kini ada di `inactive-2026-09/`, dan empat folder yang tidak
> tercatat di sini sudah ada di disk: `apps/abstract-studio`, `apps/kopi-aceh-app-android`,
> `labs/mata-aihackfest-2026`, `sandbox/remotion-studio`.

```
Desktop/Niumination/
├── apps/               🏭 15 proyek — deployed & battle-tested
├── services/           🔧 6 proyek — backend & engines
├── sites/              🌐 5 proyek — frontend apps
├── desktop/            🖥️ 4 proyek — native apps
├── agents/             🤖 3 proyek — AI agents + characters + profile
├── labs/               🔬 2 proyek — experiments
├── sandbox/            🧪 7 proyek — dormant (ex-incubator)
├── archive/projects/   📦 2 proyek — archived (niuterm, terax-ai)
├── docs/               📚 Dokumentasi terpadu (reference/, reports/, notebooklm/, dox/)
├── scripts/            ⚙️ 21 ecosystem automation scripts
├── skills/             🧠 **121 skill terpusat** (Layer 1-4 ✅, ecosystem domain, design, software-development, dll)
├── tools/              🛠️ Ponytail MCP + pdf-inspector
├── vault/              🔐 Secrets & credentials (gitignored)
├── brain/              🧠 Obsidian vault (git, terpisah)
├── dotfiles/           🐚 Terminal dotfiles (gitignored)
├── AGENTS.md           📋 Root DOX — AI orchestration rules
├── BACKLOG.md          📋 Master doc ini
└── .gitleaks.toml      🔒 Security config
```

---

## ⚙️ Kompresi & Backup

| Lapisan | Mekanisme | Fungsi |
|---------|-----------|--------|
| 🗂️ **File** | `BACKLOG.md` | Source of truth utama |
| 🧠 **Memory (Hermes)** | Persistent memory | Compact snapshot survive kompresi |
| 🔄 **Cron checkpoint** | `memory-checkpoint` tiap 6 jam | Backup otomatis |
| 🔍 **Session DB** | SQLite session store | Full transcript via `session_search()` |
| 📓 **Obsidian Vault** | `brain/` | Catatan harian & audit |

---

## 🎯 KANBAN SYSTEM — Jul 29, 2026

**Data source:** `kanban.db` + filesystem audit
**Board:** Niumination Ecosystem
**Status:** 15 apps, 9 services, 5 sites, 4 desktop, 3 agents, 2 labs, 5 sandbox, 6 archived, **70 skills**

### 🏭 apps/ — 15 Proyek Production

| Proyek | Status | Deploy | Aktivitas Terakhir | Notes |
|--------|:------:|:------:|:------------------:|-------|
| **abstract-studio** | 🆕 **Rumah Produksi Kreator** | Lokal (manual) | **2026-09-21** | `apps/abstract-studio/` 🔒 ZARYU ABSTRACT STUDIO — niche audit keamanan sistem AI; pilar terkancing 4→2→3; **repo PERTAMA ekosistem yang memakai Git LFS** (13 ekstensi biner); satu proyek = satu folder `project/<slug>/`; `output/` = source of truth, `~/Movies/` hanya tujuan unggah. Skill Hermes studio sengaja TIDAK masuk (milik `skills/content/`) — lihat `apps/abstract-studio/AGENTS.md` |
| **PemdiAcehTengah** | ⏸️ **Paused** | Vercel | **2026-10-07** | Rumus resmi PermenPANRB 8/2026 + matriks kebutuhan bukti L1-L2 (NotebookLM). Patch 8–22 + CMS admin aktif (Neon `pemdi-cms`, 2 peran: koordinator + PJ OPD). 232 bukti (18 diterima/19 revisi/12 draf/183 belum). DOX audit lengkap — 10 drift diperbaiki (`ec57d1a`). **Deployment Vercel PAUSED 7 Okt 2026 — tidak dilanjutkan sementara.** Probe 29 Des 2026: 503 `DEPLOYMENT_PAUSED`. Pengembangan lanjutan hanya atas instruksi pemilik. Catatan: sandi CMS produksi masih `admin123` (sementara) — ganti ke `openssl rand` saat instruksi pengembangan lanjutan |
| **Niu-LKH** | ✅ Done | GH Pages | 2026-08-18 | v3.1.1 — clean |
| **niu-vermilion** | 💤 Paused | Vercel | 2026-08-07 | Stable — V1-V5 fixed. ⏸️ **Deployment PAUSED** — probe 29 Des 2026 = 503 `DEPLOYMENT_PAUSED` |
| **kune-ya.com** | 💤 Paused | Vercel | 2026-07-13 | Stable — K1-K5 fixed. ⏸️ **Deployment PAUSED** — probe 29 Des 2026 = 503 `DEPLOYMENT_PAUSED`. ⚠️ Domain kustom `kune-ya.com` DNS NXDOMAIN (8 Okt 2026) |
| **niu-dash** | 🟢 Active | GH Pages | 2026-08-21 | v2.16.8 — clean |
| **kopi-aceh-app-android** | ⚪ Sandbox | GitHub | — | Rancangan & source app Android Gerobak Kopi Keliling Aceh Tengah |
| **JHermUSB-portable** | ✅ Done | GitHub | 2026-08-21 | committed 2 file skill sync |
| **mac-web-dashboard** | ✅ Done | GitHub | 2026-08-18 | v1.0.0 |
| **arch-web-dashboard** | ✅ Done | GitHub | 2026-08-18 | v1.0.0 |
| **ai-file-manager-android** | 🟢 Active | Device | 2026-08-10 | Published & tested |
| **ai-first-os** | ⚪ Minor | GitHub | 2026-06-27 | Build kit — AGENTS.md missing |
| **Niumination** (profile) | ⚪ Minor | GitHub | **2026-08-26** | Animated terminal README — live |
| **CC.Switch** | 🟢 **Active** | GitHub | 2026-08-30 | Tauri 2 multi-CLI |
| **pabrik-aplikasi-gas** | 🟢 **Active** | Google Apps Script | **2026-09-07** | Pabrik Aplikasi GAS — Pilot 1: Inventaris Aset TI LIVE (v3). Repo mandiri: Niumination/pabrik-aplikasi-gas |

### 🔧 services/ — 6 Backend & API

| Proyek | Priority | Status | Aktivitas Terakhir | Notes |
|--------|:--------:|:------:|:------------------:|-------|
| **cc-acehtengah** | **P2** | 📦 **Diarsipkan** | **2026-09-21** | Repo GitHub di-archive + private (tag `v-hiatus-2026-09-21`). Folder lokal `services/cc-acehtengah/` sudah dihapus. Restore: `docs/reports/HIATUS-CC-ACEHTENGAH-2026-09-21.md` |
| **niu-mission-control** | **P2** | 📦 **Diarsipkan** | **2026-10-09** | 🗄️ **Diarsipkan 9 Okt 2026** — digantikan oleh **MIRAI** (lihat baris bawah) |
| **MIRAI** | **P1** | 🟢 **Active — :8800** | **2026-10-10** | 🟢 **Pengganti niu-mission-control (arena.ai workspace #1). Repo publik `github.com/Niumination/mirai` di `mirai/` (root ekosistem, 90 file, `.gitignore` ketat). LaunchAgent `com.mirai.mission-control` hidup (PID 29236) bind `127.0.0.1:8800` only, mac-verify 20 PASS. Wiki `wiki/` + 5 cron job jalan. 3 bug fix macOS portability.** · `wiki/` = repo git lokal mandiri (no remote GitHub) di root ekosistem, dialihkan dari `dotfiles/` 10 Okt 2026 (`CREW_WIKI_DIR`). Folder root, didaftarkan whitelist `up-eco.sh` |
| **niu-cast** | P2 | 🟢 **Active** | 2026-07-21 | v3.6.0 — Mac Connect Bridge |
| **Niu-Flow** | P2 | 🟢 **Remote only** | 2026-07-28 | github.com/Niumination/niu-flow |
| **latticesend** | P3 | 🟢 Active | 2026-08-10 | P2P file transfer — ✅ sudah punya remote |
| **uacc** | P2 🆕 | 🟢 Active | 2026-08-18 | Universal AI Computer Control — MCP server |
| **sapa-ai** | P1 🔄 | 🔀 **Dev 0.2.0-dev siap, 7 butir lanjutan** | 2026-10-01 | SAPA Smart AI — SPLP-only. Produksi `main` `ff00eb8` 0.1.0 🟢 hidup (AI `deepseek-v4.1-flash` ON, 2.081 record). Cabang `dev` `052f2f0` = 0.2.0-dev, tag `v0.2.0-dev`, 67 komit, gerbang hijau (794 uji · uji terima exit 0 · eval 120/120 · a11y 11 rute · OWASP 10 vektor) — **belum dipromosikan, `main` utuh**. Backlog aktif: 7 butir (P8 fokus peramban · P12 eval model nyata · P13 panel penilai manusia · P14 latihan mundur · P15 top-up semantik · P16 data desa · FR-13/14 embeddings) — **keputusan pemilik 1 Okt 2026: dikerjakan semua di repo ini**. Rincian `services/sapa-ai/docs/usulan-ai-tingkat-lanjut/37-BACKLOG-TAHAP-BERIKUTNYA.md` |
| **camofox-browser** | P3 🆕 | ⚪ Third-party | 2026-08-18 | Anti-detection browser |

### 🏛️ dinas/ — 2 Sistem Profesional (kategori sendiri, di luar pipeline)

> Kategori terpisah karena sifat berbeda: alat kerja wajib Government, bukan produk.
> **Tidak masuk repo induk publik** — `dinas/` di-ignore `.gitignore` root.
> Output ASN DILARANG masuk `Niumination/ecosystem-config` (repo publik).

| Proyek | Priority | Status | Aktivitas Terakhir | Notes |
|--------|:--------:|:------:|:------------------:|-------|
| **presensi-rekon** | P2 🆕 | 🟢 **Active** | **2026-11-29** | Rekonstruksi clean-room aplikasi Presensi ASN Aceh Tengah. Flutter/Dart — Riverpod, Dio, flutter_secure_storage. **Lokal di `~/Desktop/zv-rea-uncen/projects/presensi-rekon`** — root ekosistem eksperimental `zv-rea-uncen` (dimiliki Hermes agent), di luar root ini. Klon lama `presensi_rekon/` dihapus 29 Nov 2026 (979 MB, tertinggal 3 commit, isi sudah di GitHub). Remote GitHub private `Niumination/presensi-rekon`, ter-push 29 Nov (`23e3543`). Status: absen via API mobile diblokir `ERR_DEVICE_NOT_BOUND` (butuh reset Admin BKPSDM); absen harian lewat portal web. Repo 300→77 file, `flutter analyze` 0 error, 18 test lulus. |
| **asn-admin** | P2 | 🟢 **Active** | **2026-10-03** | Sistem administrasi ASN — format naskah dinas (Permendagri 1/2023), katalog naskah, pranata komputer. Repo **PRIVAT** `Niumination/asn-admin`. Sumber kebenaran regulasi = `dinas/asn-admin/references/` (4 katalog, VERIFIED dari PDF JDIH). Gate keamanan = `pre-commit-scan.py` (16 skenario uji, 0 gagal). PR arena `asn-admin#1` sudah **MERGED** 26 Sep 2026. **Jalur A produksi DOCX+PDF berfungsi 3 Okt 2026** (LibreOffice 26.8.0 terpasang). ✅ **5 skill asn-* [TO BUILD] selesai dibuat** (asn-surat-dinas, asn-notulensi-rapat, asn-ekinerja-upload-package, asn-dinas-jurnal, asn-regulasi-lookup) — 4 Nov 2026. ✅ Cron reminder harian 16:00 WIB → thread 8853 (job 130145524e03). Sisa: register harian (aktivitas-log.csv) masih kosong — isi manual oleh user |

### 🌐 sites/ — 7 Frontend

|| Proyek | Priority | Status | Aktivitas Terakhir | Notes |
||--------|:--------:|:------:|:------------------:|-------|
|| **TEDEO-Kanban** | P2 | 🟡 95% | 2026-08-18 | Vite/React/Zustand |
|| **niu-dash-fullstack** | P3 | ⏸️ Stale | 2026-07-30 | Next.js 16 |
|| **niu-kanban-dash** | P3 | ⏸️ | 2026-08-18 | Vite/React |
||| **AuditTI-AT** | P3 | ✅ Live | 2026-08-13 | GH Pages. UI SDK **DITAHAN** 24 Nov 2026 — kunci OpenRouter di bundle klien, tanpa auth agent, auto-deploy tanpa staging, tanpa test. Analisis: `docs/reports/UI-SDK-RISIKO-AUDIT-TI-AT-2026-11-24.md`. Sandbox terverifikasi terpisah di `docs/reports/UI-SDK-SANDBOX-2026-11-24.md` |
||| **landing-web-id** | P3 🆕 | ⚪ Ready | 2026-08-30 | Landing page Bahasa Indonesia — niumination.web.id — Vercel deploy ready |
||| **niu-oss-dashboard** | P2 🆕 | 🟢 Active | 2026-09-19 | Next.js 16.3 + React 19.2 + TS 7 + Vitest 5 — landing + dashboard OSS 91 repo, API v1, PWA, i18n id/en — repo `Niu-OSS-Dashboard` (stack 2026, CVE-2025-66478 tertutup). ✅ **Live** di niumination.web.id (HTTP 200, verified 4 Nov 2026). Fase 4 go-live selesai. |"
||| **spatial-vision** | P3 | 🟢 Active | 2026-08-18 | Rust/WASM 3D vision |


### 🆕 apps/ — Newly tracked

|| Proyek | Status | Deploy | Aktivitas Terakhir | Notes |
||--------|:------:|:------:|:------------------:|-------|
|| **niu-gayo-agroclimate** | 📦 Moved to zb-vela | — | 2026-11-10 | Dipindahkan ke ekosistem zb-vela (10 Nov 2026). Repo `Niumination/niu-gayo-agroclimate` di-halt, PR #4 ditutup, folder lokal dihapus. Lihat `docs/registry/halted-repos.txt`. |
|| **pi-app-studio-mata** | 🟢 Active | Pi App Studio (Testnet) | 2026-09-16 | MATA Watchdog di Pi Network — `web/` repo mandiri `Niumination/mata-watchdog-pi`, `server/` Express Pi Payments |

### 🖥️ desktop/ — 4 Native

| Proyek | Priority | Status | Aktivitas Terakhir | Notes |
|--------|:--------:|:------:|:------------------:|-------|
| **Flame-ADE** | P2 | ⏸️ Stale | 2026-06-27 | Tauri/Rust |
| **didong-code** | P2 | 🟢 Active | 2026-07-07 | Electron ADE Gayo |
| **joy-connect-for-mac** | P2 🆕 | 🟢 Active | 2026-08-03 | Swift/ADB bridge |
| **x-downloader** | P3 | ✅ Phase 3 | 2026-07-15 | Tauri 2 |

### 🤖 agents/ — 3 AI & Automation

| Proyek | Priority | Status | Notes |
|--------|:--------:|:------:|-------|
| **profile** (`Niumination/Niumination`) | ⚪ Minor | 🟢 Live | Animated terminal README |
| **orchestrator** | P3 | ⏸️ Stale | Python multi-agent |
| ~~**Ultra**~~ | **Archived** | → inactive-2026-09 | Puppeteer automation |
| **characters/** | ⚪ | 🟢 Active | 4 herdr agents (arsitek, pembangun, pengawas, penjaga) |
| **_shared/** | ⚪ | 🟢 Active | Incident & path registry (INCIDENT.md, PATHS.md) |

### 🔬 labs/ — 10 Experiments

| Proyek | Priority | Status | Notes |
|--------|:--------:|:------:|-------|
| **maze-3d** | P3 | ✅ Live | GH Pages |
| ~~**niumination-workspace**~~ | **Archived** | → inactive-2026-09 | Next.js 16 |
| **eKinerja-AfrizalMunthe** | ⚪ Minor | 🟢 Active | Bukti dukung eKinerja Sem 1 2026 — 🔒 private repo |
| **edu-content** | P2 | 🟢 Active | Pipeline PDF→web book (Papermorph Edu) — 4/4 bab selesai (ch01-04), quiz interaktif ditambahkan (4 chapter), deployed Vercel (site-pearl-seven-23.vercel.app). Custom domain edu.niumination.web.id ✅ LIVE (HTTP 200, verified 7 Nov 2026). Deploy CF Pages blocked (token invalid). |
| **mata-aihackfest-2026** | P2 | 🟢 Active | Watchdog akuntabilitas pengadaan — AI HackFest Batch 3 (11–15 Sep 2026) |
| **hypr-rust** | P3 🆕 | 🆕 **Spike + core tiling + M1 AX adapter (merged) + M2 keyboard-first (merged) + M2 native verify + multi-window probe (read-only)** | **21 Okt 2026** — riset Rust tiling WM/controller (Windows 11 x64 & Intel macOS 13+). Repo publik `Niumination/hypr-rust`, lokal `labs/hypr-rust/`. Spike macOS #1 PASS (AX window control), workspace native DISABLED (public API only); core tiling: min-size constraints + overflow policy (13/13 test); **M1: Rust AX adapter `crates/platform-macos` — PR #3 MERGED ke main (`07f6059`)** (adapter code `3d3df82`): F1b registrasi lifecycle-bounded + flock (EWOULDBLOCK-only), F2 rollback penuh semua kegagalan pasca-mutasi, FrameOps seam + 9 mock test, token gate fail-closed → exit 5, 21/21 test. **M2: keyboard-first — PR #4 MERGED ke main (`efaaba4`; docs tip `736a1b9`)**: `ax-keyboard` select/move/resize/raise eksplisit pada fixture terdaftar, `fixture.rs` shared gate, no loop/hotkey/auto-tiling, failure bertipe + rollback status + best-known frame untuk SEMUA varian error; 23/23 test. **Jalur A — verifikasi native M2 owner-host PASS** (main `736a1b9`, working tree bersih): select/move/resize/raise PASS · invalid geometry tidak mengubah fixture (exit 1) · no-token exit 5 · stale exit 4 · permission-denied NOT RUNTIME TESTED · hasil hanya host/build ini. **Probe multi-window baca-saja PASS** (2 & 3 jendela fixture-sendiri, repeat): `AXWindows` per-PID, `AXUIElementGetPid` match, `AXPosition`/`AXSize` read-back finite/positif, `IsAttributeSettable` dilaporkan; **tanpa mutasi AX**; **Kueri `AXWindows` sebelum `NSApplication.run()` → raw `-25208` = `notImplemented`** (koreksi arena: `-25204` = `cannotComplete`; dikonfirmasi empiris via enum SDK). **Per elemen, sinyal — BUKAN bukti lintas-fixture:** `AXSize settable=false` berasal dari **fixture probe**; M2 resize PASS berasal dari **fixture berbeda** (jalur terdaftar M2); **tidak ada write yang pernah dicoba pada elemen probe yang sama** — settable bukan indikator keberhasilan runtime ke dua arah. **Gerbang no-partial tetap berlaku** — batch tiling belum lolos gerbang, tidak ada perubahan repo. PR #1 (`0eb9a25`)/#2 (`51cfced`) terbuka. Host: Hackintosh — OpenCore `SystemProductName=MacBookPro16,2` di ThinkPad X13 Yoga Gen 1 (i5-10310U). Brief: `docs/ARENA-VERIFICATION.md` (C15/C16 M2). Override freeze D-1013-05 → `D-2026-1017-01` |

| **deepweb-ops** | P2 🆕 | 🟢 Active | Operasi deepweb via Tor Android (ADB) — riset keamanan defensif. Repo 🔒 **PRIVATE** `Niumination/deepweb-ops`, HEAD `29c9795` sesi ini. Stack: dashboard HTML statis (`dashboard/index.html` + `data.json` + `victims-id.json`), probe Python baca-saja (`probe-tor-status.py`), Tor Browser 16.0.2 (tanpa Orbot/root, tanpa SOCKS adb). Isi: **161 korban ID via API tracker**, **ONION-LIST-001** (3 leak site .onion, 200 via Tor). Deploy privat — lokal saja, tanpa deploy publik. |
| **watch-fit-ai** | P2 🆕 | 🟢 Active | Suara dua arah AI agent dari Huawei Watch Fit 5 via HFP. Repo 🟢 **PUBLIC** `Niumination/watch-fit-ai`, HEAD `279648c` (5 commit, zero diff). Stack: gateway FastAPI (VAD+ASR groq/openai+TTS+router), app Android Kotlin (Tile+Telecom+P2P), jam lite-JS ES5. Verifikasi: selftest 5/5 PASS, pytest 33 UNCHECKED (tanpa pytest lokal). Fase 0 fisik (S1-S7) menunggu HP+jam. Override freeze: `D-2026-1122-02`. |
| **chain-forge-kit** | P3 🆕 | 🟢 Active | OpenCode chain-forge plugin kit V2 — depth engine, hook surface, setup scripts untuk Hermes dan DeepSeek. Repo 🔒 **PRIVATE** `Niumination/chain-forge-kit`, lokal `labs/chain-forge-kit/`, HEAD `7f49442` (27 Nov 2026). Sengaja disimpan di ekosistem untuk tracking. Tidak diubah saat registrasi. |
| **strata-kaggle** | P3 | Active | Launcher GPU Kaggle T4 untuk model Strata. Repo 🟢 **PUBLIC** `Niumination/strata-kaggle`, lokal `labs/strata-kaggle/`, HEAD `895262c`. Status LIVE 25 Nov 2026 via `arbitrage-model.abstract.biz.id`. Terdaftar 29 Nov dari temuan up-eco; isi repo tidak diubah saat registrasi. Watchdog/auto-relaunch tidak diaktifkan. |
### 🧪 sandbox/ — 5 Dormant (ex-incubator)

| Proyek | Last Activity | Alasan |
|--------|:------------:|--------|
| ~~niu-studio~~ | **Archived** | → inactive-2026-09 |
| niude | Stale 54d | Low priority |
| niutui | Stale 36d | Low priority |
| ~~zen~~ | **Archived** | → inactive-2026-09 |
| aistudio-google | Stale | Game files only |
| arena.ai | Active | Eksperimen — AI HackFest Batch 3 (11-15 Sep 2026), MATA Watchdog Pi Network. Repo `Niumination/mata-aihackfest-2026`. PR #5 PemdiAcehTengah merged 18 Sep 2026. |
| x-downloader-backup | Stale 46d | Backup of x-downloader |
| remotion-studio | Stale | Video rendering with Remotion |

### 📦 archive/projects/ — 2 Archived

| Proyek | Size | Alasan |
|--------|:----:|--------|
| niuterm | 621MB | Stale 87 hari |
| terax-ai | 216MB | Stale 81 hari |

---

## 📊 SCOREBOARD EKOSISTEM — 21 Aug 2026 (audit git real)

```text
Repo (rel path)                          Days  Status  Remote  Dirty
-----------------------------------------------------------------
.                                          0  🟢     yes     no
agents/orchestrator                        2  🟢     yes     no  — inactive-2026-10/
agents/profile                            23  🟡     yes     no
agents/Ultra                              56  ⏸️     yes     no
apps/JHermUSB-portable                     0  🟢     yes     no
apps/PemdiAcehTengah                       2  🟢     yes     no
apps/arch-web-dashboard                    2  🟢     yes     no
apps/mac-web-dashboard                     2  🟢     yes     no
apps/niu-lkh                               2  🟢     yes     no
apps/ai-file-manager-android              10  🟢     yes     no
apps/niu-dash                             10  🟢     yes     no
apps/niu-vermilion                        23  🟡     yes     no
apps/cc-switch                            26  🟡     yes     no
apps/kune-ya.com                          38  ⏸️     yes     no
apps/ai-first-os                          54  ⏸️     yes     no
apps/Mobile-Harness                       0  ❌ Dihapus permanen 24 Sep 2026 — integrasi Hermes tidak tercapai; lihat docs/reports/HAPUS-PERMANEN-MOBILE-HARNESS-2026-09-24.md
apps/mac-web-dashboard/hexstrike/repo    115  📦     yes     no
brain                                      0  🟢     yes     no
desktop/joy-connect-for-mac               17  🟡     yes     no
desktop/didong-code                       44  ⏸️     yes     no
desktop/x-downloader                      46  ⏸️     yes     no
desktop/flame-ade                         54  ⏸️     yes     no
dotfiles/zaryu-terminal-dotfiles           0  🟢     yes     no
labs/eKinerja-AfrizalMunthe               14  🟢     yes     no
labs/maze-3d                              54  ⏸️     yes     no
labs/niumination-workspace                58  ⏸️     yes     no
sandbox/niutui                            36  ⏸️     yes     no
sandbox/x-downloader-backup               46  ⏸️     yes     no
sandbox/niude                             54  ⏸️     yes     no
sandbox/niu-studio                        62  📦     yes     no
sandbox/zen                               66  📦     yes     no
services/niu-mission-control               1  🟢     yes     no
tools/camofox-browser                       2  🟢     yes     no
services/uacc                              2  🟢     yes     no
services/cc-acehtengah                     8  🟢     yes     no
services/latticesend                      24  🟡     yes     no
services/niu-cast                         30  🟡     yes     no
sites/niu-kanban-dash                      2  🟢     yes     no
sites/spatial-vision                       2  🟢     yes     no
sites/tedeo-kanban                         2  🟢     yes     no
sites/audit-ti-at                          7  🟢     yes     no
sites/niu-dash-fullstack                  21  🟡     yes     no
tools/pdf-inspector                        1  🟢     yes     no
tools/ponytail                            34  ⏸️     yes     no
archive/backup/*                           12-70 📦     yes     no (5 backup repos, non-aktif)
archive/projects/terax-ai                 81  📦     yes     no
archive/projects/niuterm                  87  📦     yes     no
```

**Total: 50 repos** — 🟢 Active ≤14d: 22 · 🟡 15–30d: 7 · ⏸️ Stale 31–60d: 12 · 📦 Archive/>60d: 8

*Audit 2026-08-21 dari `git log` real (days = sejak commit terakhir). Tidak ada repo tanpa remote. `archive/backup/*` ter-scan tapi bukan proyek aktif.*

---

## 📊 FILESYSTEM AUDIT — Real Count (Jul 29, 2026 — Ecosystem v4.0)

```
Kategori                 Count  Size    Notes
─────────────────────────────────────────────
apps/                     12   10 GB    Production & deployed
services/                  5   2.1 GB   Backend engines
sites/                     5   1.3 GB   Frontend apps
desktop/                   4   949 MB   Native apps
agents/                    4   33 MB    AI agents + profile + characters
labs/                      3   1.2 GB   Experiments
sandbox/                   5   400 MB   Dormant (ex-incubator)
archive/projects/          2   837 MB   Archived (niuterm, terax-ai)
docs/                     24   240 KB   Documentation (merged from docs/dox/reports)
scripts/                  21   128 KB   Automation scripts
tools/                     1   25 MB    Ponytail MCP
vault/                     3   10 KB    Secrets (gitignored)
brain/                     1   25 MB    Obsidian vault (git, terpisah)
dotfiles/                     1   7.3 MB   Terminal dotfiles
─────────────────────────────────────────────
Total git repos           ~41   18 GB
```

### ⚠️ Dirty Repos (0 — all resolved 2026-08-21)

Semua repo bersih per audit 2026-08-21 (45 repo discan). 3 repo yang sempat dirty telah di-commit+push:
1. `dotfiles/zaryu-terminal-dotfiles` — lazy-lock.json
2. `brain` — ops/ (untracked → committed)
3. `apps/JHermUSB-portable` — 2 file skill sync

Sebelumnya (BACKLOG Jul 28) mencatat niu-dash/Niu-LKH dirty — sudah tidak valid (verified clean 2026-08-21).

---

## 🔐 DEPLOYMENT TRACKING

| Target | Status | Detail |
|--------|:------:|--------|
| GH Pages (lokal) | 5/5 ✅ | Niu-LKH, niu-dash, maze-3d, AuditTI-AT, DiskominfoAT |
| GH Pages (remote) | 5/5 ✅ | Niu-Startpage, niu-private, NiuHomePage, zaryu.startpage, SPBE-DevOps-Academy |
| Vercel | **13/25 🟢 live** | Re-probe 29 Des 2026 via `vercel project ls --all` (25 proyek) + `curl` per hostname. **Live (13):** niu-oss-dashboard (niumination.web.id), qurananak-privasi, asn-portal, mira-humanoid-niu, niu-humanoid, townhall-scribe-ember, tedeo-web, kelas, dao-playables, site (edu.niumination.web.id), zbmaus-humanoid, zb-humanoid, sapa-ai (307). **⏸️ PAUSED (8):** pemdi-aceh-tengah, niu-dash-fullstack, niu-vermilion, cc-acehtengah, kune-ya-com, landing (landing-beige-theta), virtual-assistance (virtual-assistance-pi), niu-private. **🔒 AUTH-GATED (1):** tedo-web (302 → Vercel SSO, bukan down). **🔴 404 (2):** truthtrail, truthtrail-mcp. **⚪ Never deployed (1):** niutui. *Perubahan vs 5 Des: `qurananak-privasi` live (baru dicatat, updated 16 Des); 4 "ghost" up-eco (cc-acehtengah/kune-ya-com/landing/niu-private) ternyata baris 21–25 `ls --all` — `vercel project ls` default hanya 20 baris, jadi up-eco ter-paginasi, bukan ghost. Total aktual 25, bukan 20/22/24.* Detail + kategori per proyek: `docs/registry/deployment-status.md` |

---

## 🚨 Insiden 13 Okt 2026 — Profile `research` Dihapus

**Kejadian:** Profile `research` muncul di `~/.hermes/profiles/research` (config 50 byte, SOUL 144 byte, 58 skills, 1 cron `wiki-dropbox`). Profile ini dilarang oleh `mirai/docs/ADOPT-MAC.md` L18 ("`create-fleet.sh` dilarang. 3 SOUL research/writer/developer tidak dipasang") dan L44 ("menyalin 3 SOUL generik ke ~/.hermes/profiles/" = terlarang). Tidak ada jejak eksekusi di shell history.

**Dampak:**
- Gateway modern auto-load profile research saat startup (multi-profile hosting)
- Jam 15:34–15:47 desktop GUI jalan di profile research → owner alami "profile berubah dan bikin kacau"
- Jam 01:57 `run_profile_reconcile` menyentuh kedua profile → SOUL.md + config.yaml terpotong paralel (kerusakan 3167→105 byte dan 33420→134 byte)

**Tindakan (13 Okt 2026, owner approval):**
- `rm -rf ~/.hermes/profiles/research` — profil dihapus dari disk
- Verifikasi: `hermes profile list` → hanya `default` (Atria-Dawn-Preview)
- Dokumen root diupdate sesuai kondisi aktual

**Pencegahan:**
- Jangan jalankan `mirai/fleet/scripts/create-fleet.sh` tanpa review owner
- Script ini tetap ada di repo MIRAI tapi tidak boleh dieksekusi di ekosistem Niumination

**Status:** ✅ SELESAI — profil research tidak ada lagi.

---

## 📌 Backlog Tertunda — 4 Okt 2026

### Per-thread Hermes profiles (DEFERRED — butuh approval eksplisit)

**Latar:** Analisis 7 Telegram thread (memori, otoritas, scope, capability) selesai 4 Okt 2026. Item 7 = per-thread Hermes profiles. **Tidak dikerjakan** karena aturan keras: *"Do not modify another profile's skills/plugins/cron/memories unless the user explicitly directs you."* (SOUL.md + MEMORY.md).

**Masalah yang ingin dipecahkan:** Semua thread Telegram berbagi satu profile `default`. Akibatnya:
- Memory thread tercampur (thread ASN vs thread Pemdi vs thread pribadi)
- Skills yang relevan untuk satu thread ikut termuat di thread lain
- Cron job tidak bisa di-scope per-thread
- Model mapping per-thread sudah ada di `docs/registry/model-mapping.md` tapi tidak terisolasi penuh

**Rencana kalau disetujui:**
1. Buat profile per-thread utama (misal `asn`, `pemdi`, `personal`) di `~/.hermes/profiles/<name>/`
2. Pindahkan skills/cron/memori yang thread-specific ke profile masing-masing
3. Thread Telegram di-map ke profile via `~/.hermes/config.yaml` atau env per-thread
4. Profile `default` tetap sebagai fallback

**Blocker:** Butuh approval eksplisit pemilik untuk menyentuh `~/.hermes/profiles/` (di luar scope sesi ini).

**Status:** MENUNGGU KEPUTUSAN PEMILIK.

**Catatan hasil riset (5 Okt 2026):** Item ini **tidak layak dilanjutkan** apa adanya. Verifikasi terhadap source Hermes (`hermes_cli/`) menunjukkan:
- **Hermes profile = isolasi sesi CLI/TUI**, bukan isolasi Telegram channel.
- Telegram channel isolation yang benar-benar tersedia: `channel_overrides` (model+provider ✅), `channel_prompts` (system prompt ✅), `channel_skill_bindings` (skills ✅).
- **Memory dan cron bersifat global** — tidak ada mekanisme per-channel. Jadi "cron job di-scope per-thread" di atas **tidak bisa** dikerjakan dengan profile.
- Implikasinya: memory tercampur **tidak bisa** dipecahkan via profile. Butuh mekanisme lain (mis. session-scoped memory) yang belum tersedia di Hermes.

**Rekomendasi:** Tutup item ini. Kalau nanti butuh memory terisolasi per-thread, ajukan sebagai feature request ke upstream Hermes, bukan sebagai task operasional ekosistem.

---

## 📋 Orkestrasi Hermes — 5 Okt 2026

Rencana 5 fase orkestrasi, Fase 1-4 selesai, Fase 5 deferred.

| Fase | Nama | Status | Commit / Bukti |
|------|------|--------|----------------|
| 1 | Stabilize — bersihkan dead components | ✅ Done | `41f5026` — 56 files, +1263/-185 |
| 2 | Optimize cron routing — thread 12595 | ✅ Done | `3a59b9e` — 3 cron jobs re-route |
| 3 | Cross-thread dispatch manual | ✅ Done | `e810fc1` — `scripts/dispatch-to-thread.py` |
| 4 | Monitoring — health check cron | ✅ Done | `7bdf4e0` — `scripts/ecosystem-health.py`, job `d0ab0fde1b2e` |
| 5 | Future — multi-agent orchestration | 📌 Deferred | Keputusan pemilik 5 Okt 2026: belum dibutuhkan |

### Fase 1 — Stabilize (DONE)

- `agents/orchestrator/` → `inactive-2026-10/orchestrator/` (nested `.git` dihapus)
- `agents/characters/` → `git rm -r` + `rm -rf` (4 persona: arsitek, pembangun, pengawas, penjaga)
- 5 referensi stale → `docs/references/archive/`: observer-ecosystem-integration, niumination-model-selection, munder-difflin-reference, analisis-optimalisasi-hermes-2026-08-18, +1 lainnya
- 9 file referensi di-update agar tidak menunjuk path mati
- Manifest di-regenerate (230 skills, 1158 files), pre-commit gate pass

### Fase 2 — Optimize Cron Routing (DONE)

- Thread `12595` **"Cron & Otomasi"** dibuat 5 Okt 2026 (chat `-1004204696417`), dipisah dari flex-thread 7402
- 3 cron job di-route ke 12595: Daily Tab Stash (`6789760172b1`), Daily Brain (`69fe96da4c90`), DR Snapshot (`15d9127ab8b0`)
- 7/8 thread di-rename + custom emoji icon 5 Okt 2026 (thread 1 = DM tidak bisa, bukan forum topic)

### Fase 3 — Cross-Thread Dispatch (DONE)

- `scripts/dispatch-to-thread.py` (50 baris) — kirim pesan ke thread mana pun via Bot API
- **Rencana result-collection DIBATALKAN.** `scripts/collect-result.py` dibuat lalu dihapus: Bot API tidak bisa membaca message bot sendiri di forum topic. Bukti: `getUpdates` → `total: 0`, `getWebhookInfo` → `url: ""`. Tidak ada endpoint pengganti. User baca hasil langsung dari thread.

### Fase 4 — Monitoring (DONE)

- `scripts/ecosystem-health.py` — cek gateway (PID, runs, A2A E2E), mac-relay (PID, presence), cron (jobs aktif, last run), disk, thermal, Tailscale
- Cron job `d0ab0fde1b2e`, jadwal `0 */2 * * *`, deliver `telegram:-1004204696417:12595`
- Script di-copy ke `~/.hermes/scripts/`; delivery di-output via stdout saja (Hermes cron yang kirim ke Telegram — menghindari double delivery)

### Fase 5 — Multi-Agent Orchestration (DEFERRED)

**Keputusan pemilik 5 Okt 2026:** belum dibutuhkan.

**Yang akan dibutuhkan kalau diaktifkan:** orchestrator (split task, assign, collect), beberapa worker agent dengan profile berbeda, kanal komunikasi (A2A atau shared state), state management + retry. Beban: resource naik, debugging lebih sulit.

**Kapan direvisi lagi:** kalau ada use case concrete yang butuh paralel — pipeline konten multi-tahap, atau review paralel multi-role.

---

## 🔌 Provider & Katalog Model — 11 Okt 2026

Diagnosis keluhan pemilik: "banyak model provider huancheng dan 9router tidak bisa dipakai saat
switch dari Telegram dengan `/model`". Dua akar masalah berbeda, **keduanya bukan kerusakan model**.

### Akar 1 — `/model` menampilkan daftar kosong (bug jalur gateway)

Jalur chat gateway membaca katalog provider **cache-only**
(`non_blocking_catalogs=True, probe_custom_providers=False`). Provider custom yang bukan endpoint
aktif tidak di-probe live, jadi saat cache dingin hanya menyisakan `default_model`.

| Kondisi | 9router | huancheng |
|---|---|---|
| Cache hangat (WARM) | 141 model | 14 model |
| Cache dingin (COLD) | **0 model** | **1 model** |

Dipicu commit upstream `4243abd633` (20 Sep 2026) yang masuk tree lokal pada merge 20–21 Sep.

**Perbaikan:** deklarasikan `models:` (allowlist bentuk `list`) untuk `providers.9router` dan
`providers.huancheng`. Dipilih di level config, bukan patch kode Hermes, supaya **aman terhadap
upgrade**. Verifikasi WARM dan COLD kini sama-sama lengkap.

**Temuan kunci:** `models:` adalah **fallback, bukan pin** — cache hangat menang. Jadi mengedit
`models:` saja tidak membersihkan picker; cache `~/.hermes/provider_models_cache.json` (TTL 1 jam)
harus di-invalidate juga. Ini kesalahan yang sempat terjadi dan sudah dikoreksi.

### Akar 2 — Otomasi sync mati diam-diam 6 hari

Job launchd `com.niumination.9router-sync` memakai `sha256sum`, yang di macOS ada di `/sbin` —
**di luar PATH launchd**. Fallback `|| shasum` tidak pernah jalan karena exit code pipeline diambil
dari `cut` (0), bukan `sha256sum` (127). Akibatnya `HASH` keluar kosong, sama dengan `PREV_HASH`
kosong → skrip selalu memilih cabang "tidak ada perubahan" dan keluar tanpa pernah menulis hash.

**Senyap sejak 5 Okt 2026** (perubahan terakhir tercatat `77 models hash` kosong).
Perbaikan: `_hash_ids()` dengan `command -v` + guard hash kosong (`exit 1`) — gagal keras, bukan
commit hash kosong.

### Pembersihan katalog

- **`pixz`** — key lama mati (401 di `/v1/models` dan `/chat/completions`, diuji langsung ke
  `api-inference.pixz.dev`); provider dinonaktifkan, 50 model terbuang dari katalog 135 → 85.
  **Kemudian pemilik mengganti key** (`pxr_live_rYH…gvNA` → `pxr_live…7TlP`), `/v1/models` kembali
  200, audit ulang **70/83 model OK**. Katalog naik kembali ke 168.
- **`muse`** — TIDAK diubah. Laporan awal saya keliru ("provider mati tapi 5 model masih muncul");
  setelah dicek, `muse/*` sudah bersih dari katalog.
- **`oc-combo-2`** — TIDAK diubah. Laporan awal saya keliru ("rusak"); error 400 itu artefak probe
  `max_tokens=5`, model mensyaratkan ≥16. Dengan `max_tokens=64` modelnya **sehat**.

### `huancheng` — key HIDUP (diverifikasi ulang 18 Nov 2026)

```
$ curl -s -w "\nHTTP %{http_code}\n" https://api.hcnsec.cn/v1/models -H "Authorization: Bearer $HUANC..._KEY"
{"data":[...21 model...],"object":"list","success":true}
HTTP 200
```

Key `sk-qCB…SDID` (len 51) di `~/.hermes/.env` dan `vault/secrets.zsh` **identik** — **HIDUP**.
Laporan "key MATI (401)" di sesi 10 Okt 2026 **tidak berlaku lagi**; provider pulih.
Completion nyata: `DeepSeek-V4.1-Flash` → HTTP 200, `usage.total_tokens 21`.

**Siklus quota:** check-in harian **hanya lewat mini-program WeChat** — panel tidak lagi
memberi quota langsung (tombol check-in langsung sudah dihapus admin). 10 soal/hari →
maks 10.000 quota. Jalur non-WeChat: `enable_task` (pusat tugas) + undangan.
Detail: `docs/registry/model-mapping.md`.

### Otomasi baru: cron sinkronisasi `034116abd040`

- Script `scripts/sync-models-to-config.py` — sinkron `models:` 9router + invalidate cache picker
- Jadwal `every 30m`, `--no-agent`, deliver `telegram:-1004204696417:12595,local`
- **Guard anti-flapping:** katalog 9router terukur bergerak `168 ↔ 126` dalam hitungan detik
  (pixz keluar-masuk agregat; pixz langsung stabil di 83 → flapping ada di agregasi 9router).
  Script hanya bertindak kalau **dua bacaan berturut-turut sama**; katalog bergerak → diam.
- Tanpa guard ini, job 30 menit akan mengirim notifikasi ke thread 12595 tiap kali katalog bergoyang.

### Pelajaran yang sudah masuk skill

`niu-9router-maintain` diperbarui dengan empat jebakan: flapping katalog (jangan putuskan dari satu
sampel), jangan verifikasi dengan fetch ulang katalog (berlomba dengan endpoint yang flapping),
`--no-agent` memakai interpreter Hermes **tanpa PyYAML**, dan `~/.hermes/config.yaml` punya **dua**
`9router:` (`providers` dan `model_catalog`) sehingga parser wajib cek parent key.

**Laporan lengkap:** `docs/reports/DIAGNOSIS-PROVIDER-HUANCHENG-9ROUTER-2026-10-10.md`
**Registry:** `docs/registry/hermes-cron-routing.md` (job + aturan routing) ·
`docs/registry/model-mapping.md` (status provider)

**Sisa untuk pemilik:** (1) jangan biarkan saldo huancheng mentok — check-in mini-program
setiap hari; (2) kalau mini-program tidak bisa diakses dari Indonesia, pakai jalur
`enable_task`/undangan atau alihkan thread 8853 ke provider lain.

---

## 🧠 AI ECOSYSTEM

| Komponen | Provider | Model | Status |
|:---------|:---------|:------|:------:|
| **Hermes (main)** | opencode-zen | **nemotron-3-ultra-free** (default) / hy3-free / big-pickle | ✅ **Live** (free tier) |
| **Nous Portal** | OAuth2 Hermes | model `:free` ter-update | ✅ **Live** (login aktif, exp 13:43 WIB) |
| **Claude Code** | ANTHROPIC_API_KEY | claude-sonnet-4 | ✅ **Live** |
| ~~**JCode**~~ | — | — | ⚪ **Dihapus Sep 2026** — referensi dibersihkan dari pipeline |
| **Delegation** | gemini | gemini-2.5-flash | ✅ Off (concurrent=1, depth=0) |
| **AI-Memory-Collection** | 12 AI tools | Snapshot ~1.7GB | ✅ **Referenced** |

---

## 🚀 Aktivitas 14 Hari (Jul 14 — Jul 28)

| Proyek | Commits | Highlight |
|--------|:-------:|-----------|
| **niu-mission-control** | **33** | Ecosystem scanner, sidebar, gateway monitoring, v2.6.0 |
| **cc-acehtengah** | **27** | Tema Gayo Highlands, Analytics, GIS, AI orchestrator, QueryBar |
| **niu-cast** | **27** | v3.6.0, Mac Connect Bridge, macOS native install |
| **PemdiAcehTengah** | **3** | 57 bukti dukung + preview + 42 file lampiran |
| **cc-switch** | **8** | Tauri 2, build fixes |
| **Niumination (profile)** | **7** | Rename + automation |

### ⏸️ Stale (0 commit 14 hari):
Ultra, AuditTI-AT, Niu-Flow, didong-code, x-downloader, flame-ade, niu-vermilion, kune-ya.com, arch-web-dashboard, ai-file-manager-android, Niu-LKH, JHermUSB-portable, incubator/*

---

## 🔴 Perubahan Hari Ini — Sep 7, 2026 — Niumination Ecosystem sync

- 🏛️ **Ecosystem restructure** — Ekosistem diorganisir ulang ke maturity pipeline:
  - `Production/` → `apps/` (12 proyek deployed)
  - `projects/` → split ke `services/` (5), `sites/` (5), `desktop/` (4), `agents/` (2), `labs/` (2)
  - `incubator/` → `sandbox/` (7 dormant)
  - `characters/` → `agents/characters/` — ❌ archived 5 Okt 2026
  - `Production/Niumination` → `agents/profile/`
  - `PI/` → `vault/`
- 📚 **Dokumentasi terpadu** — `docs/` + `dox/` + `reports/` → `docs/` (reference/, reports/, notebooklm/, dox/)
- 🗑️ **Niu-Flow** — Dihapus dari tracked root repo, ditambah ke .gitignore
- 📦 **Archive** — `niuterm` (621MB) dan `terax-ai` (216MB) dipindah ke `archive/projects/`
- 📖 **README.md, AGENTS.md, BACKLOG.md** — Update semua path & struktur ke v4.0
- 🔐 **Root remote** → `ecosystem-config` (sudah dipisah dari profile repo)
- ⚠️ **latticesend** — Masih tanpa remote GitHub (perlu dibuatkan repo)
- 🧪 **Sandbox** — 7 proyek sisa dengan total ~600MB

---

## 🔴 Perubahan — 21 Aug 2026 — up-eco Follow-up

*Dokumen diverifikasi langsung dari tool output (up-eco.sh, git, gh, ps, curl, skill-audit) 2026-08-21.*

- 🔧 **Mission Control** — `services/niu-mission-control` v2.6.2 **UP** (port 5200, health ok). venv lama rusak (symlink ke `/Volumes/HermesAgent` USB tidak ter-mount) → recreate venv lokal penuh + install requirements.
- 📦 **Ecosystem audit** — 45 git repos terdeteksi (root + 44 sub). Semua punya remote. 3 dirty repo di-commit+push.
- 🔀 **PemdiAcehTengah PR#4** — squash-merged 2026-08-21 (commit `0369891`). Rumus PermenPANRB 8/2026 + matriks bukti L1-L2.
- 🧠 **Skill Bank** — 68 skill (bank pusat), INDEX+manifest sinkron, 0 duplikat. Skill-audit: 32 finding **warning-only** (url=26 contoh dokumentasi domain security, secret=0).
- 📝 **Root ecosystem** — commit `6391be7` (session-models.json snapshot).
- 🖥️ **Mac** — macOS 26.5 (build 25F71), ReduceMotion=ON.
- 📚 **BACKLOG.md** — diperbarui faktual (Pemdi, MC, JHermUSB, latticesend, dirty repos, AI ecosystem model).

*Catatan: era konstitusi/core governance sudah DIHAPUS dari ekosistem (keputusan pemilik, 24 Agu 2026). Tidak ada file tersegel; semua folder terbuka untuk agen sesuai DOX.*

---

## 🔴 Perubahan — 26 Aug 2026 — BACKLOG Sync + Entire.io Discovery

*Dokumen diverifikasi langsung dari GitHub org (`gh repo list Niumination`) + filesystem audit 2026-08-26.*

- 📊 **GitHub Org Audit** — 77 repositori terdeteksi (public ~45, private ~32). Fokus: AI Agents, Desktop Apps (Tauri/Electron), Web Dashboards, GovTech, Infra.
- 🏆 **Top Active (Aug 2026):** `Niumination` (profile, Aug 26), `cc-acehtengah` (Aug 24), `hermes-agent` fork (Aug 24), `ecosystem-config` (Aug 24), `niu-mission-control` (Aug 20), `PemdiAcehTengah` (Aug 21).
- 🧠 **Skill Bank** — 42 skill aktif (INDEX.md) — naik dari 22 (Jul 28) / 68 (audit bank pusat Aug 21).
- 🔧 **cc-acehtengah** — DTSEN Multi-Source → AI Smart Query (PR-4b/4c/4d), EWS, KPI Pimpinan, Laporan Eksekutif. 200/200 Vitest passing.
- 🤖 **Entire.io Discovery** — Organisasi open-source untuk **agent memory layer**. Repo kunci: `cli` (⭐5k checkpoint search), `skills` (⭐217 cross-agent), `entire-graph` (entity graph), `external-agents` (Hermes/Claude/Codex/OpenCode plugins), `git-sync`, `pgr` (MCP search). Relevan untuk mengatasi amnesia agen + handoff antar agen di swarm.
- 📝 **BACKLOG.md** — sync faktual: update tanggal, aktivitas terakhir (bukan "14 hari"), hapus "dirty" yang sudah resolved, perbaiki agents 4→5, tools +pdf-inspector.

**Rekomendasi Tindak Lanjut:**
1. Evaluasi `entire-cli` di `ecosystem-config` untuk checkpoint sesi Hermes/OpenCode.
2. Fork `entireio/skills` → `skills/ecosystem/entire-skills/` sebagai upstream skill bank eksternal.
3. Archive ~10 repo Linux ricing lama di GitHub (`ryuland`, `Zaryu-HyDE`, `RyuDE`, dll) yang sudah di-archive lokal.

---

## 🔴 Perubahan — 24 Aug 2026 — cc-acehtengah: DTSEN Multi-Source → AI Smart Query

- 🔀 **DTSEN agregat → AI pipeline** — `src/services/ai-orchestrator.ts` diintegrasikan dengan `fetchDtsenAgregatPublik()`. Pertanyaan DTSEN agregat (desil, bansos, pembagian wilayah) kini menjawab berdasarkan gabungan SAPA + DTSEN (one door), bukan hanya SAPA.
- 🎯 **Provenance tracking** — setiap evidence DTSEN dilabeli `opd="DTSEN (Kemensos/BPS)"`, `id="dtsen:..."`; narasi WAJIB menyertakan provenance chip + teks "Menurut DTSEN…".
- 🔒 **Privacy tetap** — NIK/per-orang tetap defleksi ke konsol DTSEN terbatas (audit trail, UU 27/2022). k-anonymity sensor k≥5 diterapkan saat publish, bukan di query.
- ✅ **200/200 Vitest passing**, production build clean, TypeScript `tsc --noEmit` clean.
- 📄 **AGENTS.md** — update arsitektur diagram, stack, feature table, dan dokumentasi integrasi DTSEN-AI (DOX pass).
- 🚀 **Push** — commit `f6d7cb2` ke `github.com:Niumination/cc-acehtengah`.

---

## 🔴 Perubahan — 27 Aug 2026 — Pabrik GAS LIVE + MC Retheme + Trio Gov v2

*Dokumen diverifikasi langsung dari tool output (clasp, gh pr, up-eco.sh) 2026-08-27.*

- 🏭 **pabrik-aplikasi-gas** — Pilot 1 **LIVE** (Google Apps Script v3). Inventaris Aset TI ter-deploy: dashboard CRUD + riwayat + self-healing tab Sheet. Repo mandiri: `Niumination/pabrik-aplikasi-gas` (private). Fix: `doGet` createHtmlOutputFromFile + serialisasi Date di `_readAsetRaw`. URL web app verified working.
- 🎨 **niu-mission-control PR#10** — MERGED → Redesign total APEX-MC (faithful replika https://apex-ui-xi.vercel.app). 12 pages → 1 orb view: golden ring R=220 + sound waves + particle core (SVG dots, pengganti three.js) + equalizer + reasoning graph nodes orbit + overview HUD + status bar. Vanilla JS/CSS (zero deps, no FontAwesome/-400k lines). Reduced-motion guard (Mac REDUCE-MOTION ON). Source APEX-UI: https://apex-ui-xi.vercel.app (bukan GitHub repo). PR#11 (apex5) — iterasi tambahan particle core + equalizer kiri/kanan, pending review.
- 🎨 **niu-mission-control PR#6** — MERGED (`8a8b631`) → Mission Core retheme (token APEX gold-ring + cyan-core, 12 halaman). Produksi direstart (pid baru), `healthz`/`readyz` 200. WCAG AA lulus, reduce-motion hormati OS. Issue #5 auto-closed.
- 📜 **Trio Governance v2** — commit `1442732`: intent-based, bukan folder-bound. Aturan dampak + klarifikasi sebelum eksekusi.
- 🧠 **Skill Bank** — 70 skill (bank pusat), INDEX+manifest sinkron. Sync-to-agents jalan ke Hermes saja (JCode dihapus dari pipeline Sep 2026). 3 conflict MC = **abaikan** (bank = katalog, tidak jalan barengan).
- 📊 **Struktur** — apps 13 (tambah pabrik-aplikasi-gas), services 6, agents 4. Mac REDUCE-MOTION ON.

*Status: ekosistem sehat & stabil. PR bot (Niu-LKH#1, afoa#2) masih menganggur — tahan review.*

---

## 🔴 cc-acehtengah — DIARSIPKAN 21 Sep 2026

Repo GitHub di-archive + private. Folder lokal `services/cc-acehtengah/` sudah dihapus. Tindakan lanjutan berikut **tidak berlaku lagi** (catatan historis):

- ~~Credential Broker Phase B~~ — tidak lagi aktif
- ~~Rencana eksekusi 100% cc-acehtengah~~ — tidak lagi aktif
- ~~Audit berkas cc-acehtengah-v7.zip~~ — tidak lagi aktif

Detail lengkap: `docs/reports/HIATUS-CC-ACEHTENGAH-2026-09-21.md`

---

## 🔴 MATA × AI HackFest — ⏳ Menunggu Penilaian

Sprint 11–15 Sep selesai. Deadline 15 Sep sudah lewat. Saat ini menunggu penilaian dewan juri. Branch dev siap dilanjutkan kapanpun pemilik ada waktu.

---

## 🔴 Perubahan — 16 Sep 2026 — Proyek baru: pi-app-studio-mata (MATA di Pi Network)

- 🆕 **`apps/pi-app-studio-mata/`** — MATA Watchdog dibawa ke Pi Network via Pi App Studio AI (Beta). Isi: DOX proyek (`AGENTS.md`), BACKLOG sprint, 3 dokumen teknis + prompt, 2 referensi strategi, demo data 48 records.
- 🌐 **`web/`** — front-end Pi (repo mandiri `github.com/Niumination/mata-watchdog-pi`, sudah punya remote).
- 🔐 **`server/`** — Express backend Pi Payments; `PI_API_KEY` di `.env` **tidak di-track** (`.env.example` disediakan sebagai gantinya).
- 📦 **Repo proyek** — `git init` + commit awal `fe6b3c0` (17 file). `web/` di-ignore di repo proyek karena punya repo sendiri.
- 🧹 **Higiene ekosistem** — `docs/reference/` (regresi dari thread #General MC) dihapus ulang; 5 dokumen PI dipindah ke `docs/reports/`; aturan struktur docs ditambahkan ke Global Agent Rules + prompt 5 thread MC.
- 🧠 **SOUL.md** — pointer lama `docs/reference/` → `docs/registry/` di ketiga salinan (kanonik + portable).

---

## 🔴 Perubahan — 17 Sep 2026 — DR: repo `niumination-restore` DIBANGUN & TERVERIFIKASI

- 🆕 **Repo privat `Niumination/niumination-restore`** — memulihkan Hermes + kredensial + data ekosistem ke device baru **dari GitHub** (tanpa disk eksternal). Tiga lapis, semua **ciphertext**: L1 Hermes (aset Release `*.zip.enc.part-NN`, 130 MB), L1 kredensial (`credentials/*.enc`), L2 data gitignored (`l2-data/*.tar.zst.enc`, 105 berkas → 31 MB).
- ✅ **Drill macOS end-to-end dari GitHub: 20 lulus / 0 gagal** — klon repo dari remote → unduh+verifikasi+dekripsi L1 → `hermes import` (77 sesi) → SOUL.md symlink otomatis → 7 kredensial → L2 156 entri → substitusi **125 berkas** (32 placeholder + **355 path lama**, aman untuk username berbeda) → verify.
- 🧭 **Sisi BUILD** di `scripts/dr-restore/` — `build-credentials.sh`, `build-l2.sh`, `build-services.sh`, `build-l1-release.sh`, `sync-all.sh` (satu perintah refresh), `drill.sh` (bukti dari GitHub).
- 🧯 **Insiden ditutup di hari yang sama:** blob L1 versi pertama terunggah **plaintext** (memuat `~/.hermes/.env`). Release lama dihapus total → diganti ciphertext. Aturan baru: rahasia terenkripsi di **semua** lapis sebelum menyentuh GitHub.
- 🐞 **9 cacat ditemukan & diperbaiki** lewat build+drill (semuanya kelas "lolos-diam-diam"): urutan restore salah (credentials sebelum clone), `openssl -iter` beda build/restore (semua dekripsi akan gagal), `*.age` vs `*.enc` (loop 0 berkas), nama blob L2 (dilewati senyap), target `9router-auth` ke path direktori, `unzip -l | grep -q` + pipefail (laporan "HILANG" palsu), `GH_TOKEN` warisan basi, `python3` di jalur pra-restore, `mapfile` (bash 3.2).
- 📈 **Temuan kecepatan:** `api.github.com/…/assets` **2,35 MB/s** vs `codeload`/git-over-HTTPS **30 KB/s** pada saat yang sama → `fetch-release.sh` memakai API + `curl -C -` (resume).
- 📚 **Docs:** `docs/reports/DR-BUILD-2026-09-17.md` (baru), UJI 7 di `DR-DRILL-2026-09-17-rev3-uji.md`; di repo restore: `README.md` (panduan macOS/Linux/Windows), `docs/UPDATE.md` (mekanisme refresh), `AGENTS.md` (kontrak 9 aturan).
- ⏭️ **Berikutnya:** uji nyata di **Windows** dan **Arch Linux** (belum divalidasi — status ditandai eksplisit, tidak diklaim). Layanan launchd/systemd/Task Scheduler disiapkan tapi belum dijalankan saat drill (sengaja: me-restart gateway dari dalam sesi akan memutus sesi).
- 🔐 **Gate ditutup:** passphrase enkripsi sudah disalin ke cloud oleh pemilik (sebelumnya hanya di Keychain = satu titik kegagalan total).
- ⏰ **Refresh otomatis aktif:** Hermes cron **non-agent** job `525b540c1e86` — **setiap Minggu 21:00 WIB**, menjalankan `~/.hermes/scripts/dr-restore-sync.sh` (membangun ulang 4 lapis → commit → push → pangkas rilis L1 lama), hasilnya dikirim ke **#General grup Niu-MissionControl** (`telegram:-1004204696417:1`). Non-agent = **tanpa LLM**: nol biaya token dan tidak bergantung pada provider model (dua job agent lain di mesin ini sedang `error` dengan `No active credentials for provider: meituan`).
- 🧪 **Terbukti sebelum dipakai:** uji nyata dalam lingkungan mirip cron (`env -i`, PATH minimal) → **exit 0, 7m 45s**, commit `6f52e4d` ter-push, rilis `l1-2026-09-18` lengkap (3 bagian + SHA256SUMS). Dua cacat ditemukan lewat uji itu, bukan ditebak: (1) wrapper menimpa `PATH` sehingga `hermes` hilang → gagal di langkah 4/6 (perbaikan: tambah PATH + guard `command -v`); (2) `gh release upload` tanpa retry — satu `connection reset by peer` menghapus seluruh rilis (perbaikan: unggah per bagian dengan backoff 4 percobaan).
- 🔒 **Audit pasca-cron menemukan tiga celah**, semuanya ditutup: repo restore sama sekali **tidak punya gate anti-rahasia** (`git add -f` adalah satu-satunya jalan rahasia lolos ke riwayat) → `.githooks/pre-commit` baru, diuji 5 kasus, `sync-all.sh` mengaktifkannya otomatis; **kredensial tak dikenal dulu dilewati diam-diam** (restore tetap "sukses" padahal rahasia hilang) → kini restore berhenti + penjaga kontrak di sisi build (7/7 kredensial terpetakan); gate baru saya sempat **memblokir commit sendiri** karena README yang mendokumentasikan pola dianggap kebocoran → pola kini menuntut nilai realistis ≥20 karakter.
- 🧰 **Autoskills (manifest SHA-256) di repo restore:** `integrity.sha256` (40 berkas) + `scripts/integrity-check.sh`; `restore.sh` menjalankannya sebagai **langkah 0** sebelum menyentuh apa pun. Dua bug implementasi tertangkap pengujian: manifest berbasis berkas-di-disk menuduh klon sehat sebagai rusak (atribut `eol` di `.gitattributes`) → kini hash **blob git** dari index + deteksi perubahan lokal; `tr` gagal pada berkas biner → `LC_ALL=C`.
- 🧠 **Premortem** (`apps/niumination-restore/docs/PREMORTEM.md`): 10 cara restore gagal di device lain + tanda peringatan dini + status mitigasi. Tiga langsung ditutup: **klon bisa menggantung selamanya** (terukur 0 KB/30 detik, proses hidup, tanpa error) → timeout 120s ×2 + fallback HTTPS + tarball API; **`--apply` bisa menimpa mesin hidup** (`TARGET_HOME` default `$HOME`) → `live_guard` menolaknya; dan integritas tooling. Tripwire yang belum tertutup: **passphrase dari salinan cloud belum pernah diuji** — semua drill membaca Keychain.

---

## 🔴 Perubahan — 17 Okt 2026 — Registrasi hypr-rust (override freeze D-1013-05)

*Dokumen diverifikasi langsung dari tool output (unzip, grep audit rahasia, git, gh) 2026-10-17.*

- 🆕 **hypr-rust terdaftar di ekosistem** — riset Rust tiling window manager/controller untuk **Windows 11 x64 & Intel macOS Ventura 13+** (bukan port Wayland compositor). Sumber: `~/Downloads/hypr-rust-full-workspace.zip` (27 berkas, 93 KB) → diekstrak utuh.
- 📁 **Penempatan: `labs/hypr-rust/`** — kategori labs karena kondisi sekarang fase riset/spike: dokumentasi lengkap (PRD, ARCHITECTURE, ROADMAP, QUALITY, RESEARCH-PLAN, PLATFORM-SPIKES, REFERENCES, ADR×3, AGENT-HANDOFF, AGENT-WORKFLOW) + satu crate `crates/layout-core` (geometry + layout deterministik, tanpa OS deps). Target akhirnya aplikasi desktop — dipindah ke `desktop/` kalau sudah fungsional.
- 🌐 **Repo baru: `github.com/Niumination/hypr-rust` (PUBLIK)** — branch `main`, commit awal `5740cd5`, visibility publik mengikuti workflow handoff yang diminta docs proyek itu sendiri ("share the public repo URL").
- 📜 **Override freeze D-1013-05 (larangan #5)** — klarifikasi pemilik 17 Okt 2026 memilih "override pemilik": pengecualian **sekali pakai** untuk registrasi ini; freeze tetap berlaku untuk proyek lain. Tercatat sebagai keputusan `D-2026-1017-01` di `docs/DECISIONS.md` (ledger hidup dibuat ulang di path kanonik; ledger lama D-2026-1013-xx s.d. D-2026-1016-02 tetap sebagai snapshot `docs/audit-2026-10-13/kit/docs/DECISIONS.md`).
- 🔐 **Audit rahasia sebelum push: 0 temuan** — grep pola api-key/token/secret/password/bearer/sk-/ghp- atas seluruh tree hanya menyentuh kalimat dokumentasi.
- ⚠️ **Status build jujur:** `cargo fmt/clippy/test` **belum pernah dijalankan** (workspace dibuat di lingkungan tanpa rustc — per README repo). Tidak ada klaim kompilasi. Task lanjutan: jalankan toolchain + isi `docs/PLATFORM-SPIKES.md` di mesin target asli.
- 📚 **Dokumen terkait yang diupdate:** `README.md` root (peta labs 2 → 5 + tabel Labs baru), `docs/registry/project-catalog.md` (seksi baru "Riset Window Manager"), `docs/DECISIONS.md` (keputusan D-2026-1017-01), tabel `labs/` di dokumen ini.

## 🔴 Perubahan — 17 Okt 2026 (sesi 2) — Toolchain terverifikasi, spike macOS, core tiling

*Dokumen diverifikasi langsung dari tool output (cargo, swiftc, git, gh) 2026-10-17.*

- ✅ **Toolchain hijau di main `d2fc8ed`** — `cargo fmt` diterapkan, 2 clippy error diperbaiki, `cargo test --workspace` 6/6 PASS. Status "belum pernah di-compile" di README repo diperbarui.
- ✅ **Spike macOS #1 (branch `spike/macos-spike-1` @ `a2d899b`, PR #1)** — mesin Intel macOS 26.7.1 (25G241), i5-10310U, 1 display 1920×1080 @1.0x, AX GRANTED. Spike 1 (ordinary window management via AX): **PASS** (discovery/read/move×3/resize/AXRaise/stale-handle). Spike 2 (native workspaces): **DISABLED** — detect/switch/cross-Space move NOT AVAILABLE via public API; `activeSpaceDidChangeNotification` terdaftar, tidak terbukti live. Tanpa CGS/SkyLight, tanpa API private, target uji window sendiri.
- ✅ **Spike rerun (`fb120d9`)** — semua hasil reproducible identik; tidak ada perubahan keputusan. Laporan verifikasi: `docs/reports/MACOS-SPIKE-1-2026-10-17.md` (format house: environment + tool output + checklist reproduksi).
- ✅ **Core tiling (branch `core/tiling-constraints` @ `51cfced`, PR #2)** — Phase 1 increment: per-window minimum-size constraints + kebijakan overflow clamp+report (ARCHITECTURE §6, QUALITY §2), tanpa dependensi baru. Golden + property-style tests (LCG deterministik, 400×5 kinds). `fmt`/`clippy -D warnings` hijau, **13/13 test PASS**.
- 🔗 **Semua perubahan ter-push ke repo publik** — `main` @ `d2fc8ed`, `spike/macos-spike-1` @ `ea50040`, `core/tiling-constraints` @ `51cfced`; PR #1 & #2 terbuka. Dapat diverifikasi dari arena.ai.
- ⏭️ **Berikutnya:** review PR #1/#2 → merge; task inti berikutnya (adapter AX terisolasi / reducer lifecycle) sesuai `docs/ROADMAP.md` + `docs/AGENT-HANDOFF.md`; spike ulang di mesin multi-Space/multi-display bila ada.
