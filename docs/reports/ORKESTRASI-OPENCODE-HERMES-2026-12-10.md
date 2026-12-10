# Orkestrasi OpenCode→Hermes — Catatan Penutupan (10 Desember 2026)

Catatan ini merekam seluruh rangkaian pekerjaan yang **dikerjakan lewat
orkestrasi dari OpenCode**: OpenCode berperan sebagai Router/pemimpin —
membuat task, menentukan worktree dan model, menerima hasil worker,
me-review diff secara independen, mengulang verifikasi, lalu menerapkan,
meng-commit, dan meng-push. Hermes mengeksekusi sebagai worker kanban
(profile `default`, model Muse via 9router lokal), dan topic Telegram
13902 menerima notifikasi dispatch/selesai lewat subscription
`notify+wake`. Eksekusi dilakukan atas perintah operator per tahap.

## Mekanisme bridge yang dipakai

- Dispatch: task kanban Hermes (`hermes kanban create`) di workspace
  worktree terisolasi per pekerjaan, dengan subscription
  `notify+wake` ke topic Telegram tujuan.
- Pemantauan: skrip `bridge.py` di sisi OpenCode (`tick` deterministik):
  status task dibaca dari kanban, hasil ditangkap, kegagalan masuk
  tangga fallback (retry → pindah profil generalis → ganti model →
  parkir dengan `resume_point` persis).
- Automation OpenCode memanggil `tick` tiap 10 menit selama pekerjaan
  berjalan; automation itu **sudah dihapus** saat penutupan ini.
- Setiap hasil worker yang diterapkan wajib lolos verifikasi ulang
  Router di repo utama (test/typecheck/build) sebelum commit.

## Kronologi dan commit

Repo `Niumination/Niu-OSS-Dashboard` (live di niumination.web.id):

| Commit | Isi |
|---|---|
| `3909433` | Fase 5a: migrasi 7 studi dari `data/studies.json` ke `content/studies/*.mdx`; loader + gen-api membaca MDX |
| `745f4af` | UI/UX: pencarian+filter `/studies`, progress baca + anchor nav detail, reduced-motion, `.stitch/DESIGN.md` |
| `c4d904c` | fix(summary): window waktu berbatas bawah nol (timestamp masa depan tidak ikut terhitung); test determinisme diperbaiki |
| `ee464b2` | fix(security): upgrade Next.js 16.4.3 → 16.5.1 + `experimental.agentUpgrade: 'security'`; build pertama langsung lolos security gate |
| `9d7c9f3` | Fase 5b: heatmap kalender GraphQL (`toCalendarWeeks`) + overlay EN lengkap (RepoGrid dense, CommandMenu) |

Repo `Niumination/ecosystem-config` (bank skill):

| Commit | Isi |
|---|---|
| `f9449ce` | Vendor 16 skill Google Stitch (Apache-2.0) ke domain baru `skills/stitch/`, INDEX+manifest diperbarui |

Catatan hitungan bank: saat vendoring Stitch, manifest menghitung
**286 skill** (baseline INDEX 269 + 16 stitch + 1 selisih lama yang memang
sudah ada di filesystem). Di hari yang sama bank bertambah lagi lewat
promosi zb-vela (`d9da2dc`, +40 skill) sehingga manifest kini **326**;
counter di `skills/INDEX.md` masih tertulis 286 dan perlu diselaraskan
pada pekerjaan bank berikutnya — manifest adalah angka otoritatifnya.

## Model dan pelajaran ladder

Smoke task awal membuktikan tangga fallback bekerja nyata: profil
`research` (gpt-5.4-mini/openai) memakai API key placeholder
(`no-key-required`, HTTP 401); model gratis StepFun di profile `default`
sudah tidak gratis (404); dua kandidat 9router timeout di 600 detik;
satu kandidat kena quota wall Nous Portal hingga run diparkir dengan
resume point. Atas instruksi operator, kedua profile Hermes lalu
direpoint ke **model Meta via 9router**
(`muse/muse-spark-1.3-contributor`) dan semua kandidat fallback bridge
diganti ke keluarga Muse — sesudah itu smoke task tuntas
(`BRIDGE_OK`, run 8) dan semua task orkestrasi berikutnya berjalan di
model tersebut.

## Verifikasi akhir

- Suite dashboard: **70/70 passed** (termasuk 4 test `insights.test.ts`
  baru), typecheck bersih, build pertama pasca-upgrade hijau tanpa
  `SecurityFatalError`.
- Live: `/studies` memuat UI pencarian baru; `/system` memuat heatmap
  366 sel berlabel tanggal dengan legenda Sedikit→Banyak.
- Satu kegagalan lama `tests/summary.test.ts` terbukti pre-existing
  (gagal identik di HEAD bersih) lalu diperbaiki pada `c4d904c`.

## Penutupan dan pembersihan

- Worktree sementara Fase 5a beserta branch lokalnya dihapus (duplikat
  diff yang sudah ter-commit di repo utama; ±812 MB termasuk
  `node_modules` duplikat ikut bersih). Worktree keamanan dan Fase 5b
  sudah dihapus lebih dulu mengikuti pola yang sama.
- Automation loop OpenCode (`hermes-bridge-loop`) dihapus; tidak ada
  proses orkestrasi yang tertinggal berjalan.
- Perkakas kecil bridge (`bridge.py`, ledger state, brief task) tetap
  di `outputs/hermes-orchestration/` repo lokal eksperimental zv-rea
  sebagai perkakas lokal — catatan kanonis pekerjaan ini ada di repo
  GitHub: CHANGELOG+BACKLOG dashboard ini dan laporan ini.

## Yang masih terbuka

- Dashboard: Fase 6 (distribusi embed/badge/QR) dan Fase 7 (kualitas:
  E2E, Lighthouse per-PR, budget bundel, Sentry) di BACKLOG repo.
- Workflow generatif Stitch (generate-design, react-components, dst.)
  butuh Stitch MCP + API key dari akun operator; skill lokal
  (extract-design-md, taste-design, design-md, enhance-prompt) sudah
  bisa dipakai tanpa itu.
