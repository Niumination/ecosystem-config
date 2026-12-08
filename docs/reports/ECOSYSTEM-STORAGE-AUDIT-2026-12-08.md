# Audit Storage Ekosistem — Rekomendasi Hapus Lokal Proyek Matang

**Tanggal:** 8 Desember 2026 · **Jenis:** audit baca-saja (tidak ada penghapusan)
**Lingkup:** `~/Desktop/Niumination` — 50 akar repo + folder polos terkait
**Konteks:** volume Data 94% (bebas 7,5 GiB); tujuan memangkas bloat lokal
sementara semua proyek tetap tinggal utuh di GitHub dan bisa di-clone ulang
kapan pun.

## Metode & kriteria

Setiap proyek diukur (`du`), diperiksa status git-nya (bersih/kotor,
commit belum push, commit terakhir), lalu disilangkan dengan data GitHub
(188 repo org `Niumination`; 11 di antaranya archived).

Proyek baru masuk daftar **siap hapus lokal** bila SEMUA terpenuhi:

1. Working tree bersih (0 perubahan belum commit)
2. Tidak ada commit lokal yang belum ter-push (upstream `ahead=0`, atau
   `pushedAt` GitHub ≥ tanggal commit lokal terakhir)
3. Ada padanan repo di GitHub (remote terdaftar di org)
4. Bukan proyek aktif (bukan P1/P2 BACKLOG, bukan layanan live)

Kematangan ditandai oleh: terakhir commit >90 hari, atau berada di jalur
`inactive-2026-10/`, `sandbox/`, `archive/`, atau repo GitHub sudah archived.

## Tier 1 — Siap hapus lokal (20 proyek, ±2,35 GB)

Semua bersih dan ter-push penuh. Tiga terbesar berasal dari jalur
dormant/sandbox/archive.

| Proyek | Ukuran | Commit terakhir | Terakhir push GH |
|---|---|---|---|
| inactive-2026-10/niu-mission-control | 764 MB | 2026-09-26 | 2026-09-25 |
| sandbox/remotion-studio | 694 MB | 2026-10-15 | 2026-10-24 |
| archive/projects/niuterm | 621 MB | 2026-05-25 | 2026-05-25 |
| labs/eKinerja-AfrizalMunthe | 100 MB | 2026-08-06 | 2026-08-06 |
| desktop/joy-connect-for-mac | 52 MB | 2026-08-03 | 2026-08-03 |
| sandbox/aistudio-google | 45 MB | 2026-10-15 | 2026-10-24 |
| sites/spatial-vision | 38 MB | 2026-08-18 | 2026-10-21 |
| archive/projects/terax-ai | 26 MB | 2026-05-31 | 2026-05-31 |
| services/uacc | 5 MB | 2026-08-18 | 2026-08-18 |
| sandbox/niude | 2 MB | 2026-06-27 | 2026-06-27 |
| desktop/x-downloader | 2 MB | 2026-07-05 | 2026-07-05 |
| services/latticesend | 1 MB | 2026-07-28 | 2026-11-05 |
| desktop/didong-code | 1 MB | 2026-07-08 | 2026-07-07 |
| sites/tedeo-kanban | 1 MB | 2026-08-18 | 2026-08-18 |
| sites/audit-ti-at | 1 MB | 2026-08-13 | 2026-08-13 |
| labs/maze-3d | <1 MB | 2026-06-27 | 2026-06-27 |
| sandbox/arena.ai | <1 MB | 2026-10-15 | 2026-10-24 |
| sandbox/niutui | <1 MB | 2026-07-16 | 2026-07-15 |
| apps/ai-first-os | <1 MB | 2026-06-27 | 2026-06-27 |
| tools/pdf-inspector | <1 MB | 2026-08-20 | 2026-11-05 |

Catatan: `inactive-2026-10/niu-mission-control` adalah submodule root
terdaftar — penghapusannya lewat `git rm` di root repo (commit terpisah),
bukan `rm` folder biasa. `archive/projects/*` adalah repo mandiri di dalam
folder yang di-gitignore root (kedalaman 4, mudah terlewat scan dangkal).

Tidak ada Tier 1 yang sudah archived di GitHub — kematangan dinilai dari
dormansi (tidak disentuh ≥55 hari, mayoritas >90 hari) + jalur arsip.

## Tier 2 — Bersih & ter-push, tapi masih relatif aktif (18 proyek, ±3,78 GB)

Secara teknis aman dihapus lokal (clone ulang = pulih 100%), tetapi commit
terakhirnya <90 hari. Hapus hanya bila pemilik menyatakan proyeknya dormant.

| Proyek | Ukuran | Commit terakhir |
|---|---|---|
| apps/niumination-restore | 1.226 MB | 2026-11-14 |
| services/niu-cast | 926 MB | 2026-11-22 |
| apps/abstract-studio | 644 MB | 2026-11-03 |
| labs/hypr-rust | 417 MB | 2026-11-09 |
| labs/mata-aihackfest-2026 | 397 MB | 2026-10-06 |
| dinas/govtechlab-aceh-tengah | 82 MB | 2026-11-22 |
| labs/watch-fit-ai | 62 MB | 2026-11-25 |
| apps/niu-dash | 5 MB | 2026-10-19 |
| labs/hermes-showreel-engine | 4 MB | 2026-11-22 |
| labs/deepweb-ops | 3 MB | 2026-11-21 |
| apps/kune-ya.com | 2 MB | 2026-10-30 |
| apps/niu-vermilion | 2 MB | 2026-10-06 |
| labs/chain-forge-kit | 1 MB | 2026-11-29 |
| apps/pabrik-aplikasi-gas | 1 MB | 2026-10-25 |
| apps/pi-app-studio-mata | 1 MB | 2026-10-06 |
| labs/strata-kaggle | <1 MB | 2026-11-25 |
| sites/landing-web-id | <1 MB | 2026-10-19 |
| apps/kopi-aceh-app-android | <1 MB | 2026-10-15 |

## Terblokir — jangan hapus dulu

- **tools/ponytail** (4 MB) — clone repo eksternal (DietrichGebert/ponytail),
  ada 1 commit lokal belum ter-push. Hapus lokal = hilang permanen.
  Selesaikan dulu: push ke fork sendiri atau buang commit lokal sadar risiko.

## Tetap lokal (aktif / pengecualian)

- sites/kelas (874 MB), services/sapa-ai (856 MB, P1 BACKLOG),
  sites/niu-oss-dashboard (787 MB), mirai (127 MB, submodule + layanan :8800),
  labs/edu-content (121 MB), dinas/asn-admin (45 MB, kerja harian),
  agents/profile (33 MB), dotfiles/zaryu-terminal-dotfiles (28 MB),
  docs/audit-2026-10-13 (2 MB, snapshot audit)
- brain (35 MB) — ada 1 perubahan belum commit; wiki (744 KB) — ada 3 commit
  belum push. Keduanya gudang pengetahuan, bukan kandidat hapus; catat saja
  sebagai hutang sinkronisasi.

## Folder tanpa git — BUKAN kandidat hapus dari GitHub (tidak ada di GitHub)

Folder ini tidak ter-track root repo (di-gitignore) dan tidak punya repo
sendiri. Menghapusnya = hilang permanen kecuali disalin dulu.

- **archive/backup (293 MB)** — backup tertanggal (2026-06-27,
  from-usb-unixhome-2026-08-20, zshrc backup). Satu-satunya salinan.
  Rekomendasi: **pindah ke volume eksternal**, jangan hapus.
- **sandbox/ui-sdk (83 MB)** — eksperimen UI SDK (gitignore by design).
  Satu-satunya salinan; sebagian sudah didokumentasikan di
  `docs/reports/UI-SDK-RISIKO-AUDIT-TI-AT-2026-11-24.md`.
- **archive/media-lib (54 MB)**, archive/Belum disentuh (23 MB),
  archive/labs (5 MB), inactive-2026-10/orchestrator (124 KB) — kecil;
  keputusan pemilik per folder.

## Catatan higiene

- `.gitmodules` root masih menunjuk 5 submodule `inactive-2026-09/*`
  (Ultra, niu-studio, zen, niumination-workspace, JHermUSB-portable) yang
  foldernya sudah tidak ada di disk — entri basi, layak dibersihkan saat
  Tier 1 dieksekusi.
- 11 repo GitHub sudah archived (AnachonisticHypr, JHermUSB-portable,
  Online-Ryu_OBS, Zaryu-Dotfiles, ZaryuHive, arsip-sensitif, cc-acehtengah,
  hive-dotfiles, niu-speedtest, zaryu-dev, zaryu.dev) — tidak ada yang
  masih ter-clone lokal; aman, tidak perlu tindakan.

## Rekomendasi eksekusi bertahap

1. **Tier 1 dulu** (±2,35 GB): bebas naik 7,5 GB → ±9,9 GB. Hapus folder,
   khusus niu-mission-control lewat `git rm` submodule di root.
2. Uji pulih: clone ulang 1 proyek Tier 1 terbesar, pastikan utuh.
3. **Tier 2 per konfirmasi**: terutama niumination-restore (1,2 GB) dan
   niu-cast (926 MB) bila pemilik menyatakan dormant → bebas ±12 GB.
4. Pindah (bukan hapus) archive/backup ke volume eksternal bila perlu ruang
   tambahan tanpa risiko.

Tidak ada tindakan yang diambil dari audit ini (tahan atas instruksi
pemilik); eksekusi menunggu perintah eksplisit per tier.

## Bukti

- `df -h` → Data 104Gi/128Gi (94%), bebas 7,5 Gi; eksternal bebas 133 Gi
- `du -sk` per akar proyek (48 repo kedalaman ≤3) + 2 repo archive (kedalaman 4)
- `git status --porcelain` + `rev-list --count @{u}..HEAD` + `log -1` per repo
- `gh repo list Niumination --limit 300 --json name,archivedAt,pushedAt`
  → 188 repo, 11 archived
- `git ls-files archive` → hanya 4 berkas ter-track; `git check-ignore -v`
  → archive/projects, archive/backup, archive/media-lib di-gitignore root

## Addendum Eksekusi — 8 Desember 2026

Atas perintah pemilik ("lanjutkan bersih bersih" + gerbang push-penuh),
sweep dieksekusi dengan gerbang per repo: fetch terbaru, HEAD harus sama
upstream, nol commit di semua branch yang belum ter-push, nol stash,
working tree bersih, dan nol berkas gitignored non-standar (di luar
node_modules/build/cache regenerabel). Gagal satu syarat = dipindah, bukan
dihapus. Volume eksternal NTFS terbukti read-only di macOS, jadi staging
sementara di `~/Backups/ecosystem-evakuasi-2026-12-08/` (3,7 GB) — di luar
pohon ekosistem, siap dipindah ke eksternal saat bisa ditulis.

- **Dihapus lokal (18 repo, ±2,7 GB):** remotion-studio, niuterm,
  niumination-restore, eKinerja-AfrizalMunthe, spatial-vision, uacc,
  x-downloader, latticesend, didong-code, maze-3d, ai-first-os,
  pdf-inspector, hermes-showreel-engine, deepweb-ops, chain-forge-kit,
  strata-kaggle, landing-web-id, kopi-aceh-app-android. Semua terverifikasi
  identik dengan GitHub sebelum dihapus; uji clone-balik latticesend lolos
  (HEAD dc8762f di GitHub, clone bersih).
- **Dipindah ke staging (19 repo):** kebanyakan tertahan berkas lokal
  berharga yang tak pernah masuk GitHub — `.env`/`.env.local` asli
  (tedeo-kanban, audit-ti-at, niutui, arena.ai, pi-app-studio-mata),
  backup audio MP3 (abstract-studio), profil browser (mata-aihackfest),
  model .onnx (watch-fit-ai), output preview (govtechlab), build Swift
  (niu-cast). Dua tangkapan nyata gerbang: `apps/pabrik-aplikasi-gas`
  terbukti punya commit lokal belum push (tanpa upstream) dan
  `apps/kune-ya.com` tanpa upstream — keduanya utuh di staging.
- **Submodule `inactive-2026-10/niu-mission-control` (764 MB):** HEAD =
  upstream, tetapi mengandung `.env.local` + database SQLite lokal —
  dipindah ke staging; gitlink dicabut dari index root via `git rm --cached`.
- **Folder polos dipindah (5):** archive/backup, archive/media-lib,
  archive/Belum disentuh, archive/labs, sandbox/ui-sdk — salinan lokal
  satu-satunya, tidak ada di GitHub. `inactive-2026-10/orchestrator`
  dilewati: masih berisi berkas ter-track root.
- **`.gitmodules` dibersihkan:** 6 blok basi dicabut (5× inactive-2026-09
  yang foldernya sudah hilang + niu-mission-control); tersisa hanya `mirai`.
- **Ruang bebas:** 7,5 GiB (94%) → 9,9 GiB (92%).

Log sweep: `~/.hermes/cache/scratch/eco-sweep-2026-12-08.log`
(script: `eco-sweep.sh`).
