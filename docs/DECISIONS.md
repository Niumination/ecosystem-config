# DECISIONS — Niumination Ecosystem (ledger, append-only)

> Ledger sebelumnya (D-2026-1013-xx s.d. D-2026-1016-02) tersimpan sebagai snapshot di
> `docs/audit-2026-10-13/kit/docs/DECISIONS.md`. Entri baru ditulis di file ini.
> Format tiap entri: **Status · Keputusan · Alasan · Verifikasi** (wajib — keputusan
> tanpa cara verifikasi adalah opini).
>
> Cara memakai:
> 1. Tambah keputusan baru di bawah — jangan pernah mengedit entri lama selain mengubah Status.
> 2. Bila membatalkan: tulis entri **baru** + tandai yang lama `DIGANTIKAN oleh D-xxxx`.

---

## D-2026-1017-01 — REGISTRASI hypr-rust: override sekali pakai freeze D-1013-05
- **Status:** BERLAKU
- **Keputusan:** Proyek **hypr-rust** didaftarkan ke ekosistem sebagai **pengecualian sekali pakai** dari freeze D-1013-05 (larangan #5 AGENTS.md: "jangan menambah proyek/repo/cron baru tanpa menutup satu yang lama"), atas **instruksi eksplisit pemilik (17 Okt 2026)**. Rincian:
  - Penempatan lokal: `labs/hypr-rust/` (kategori labs — fase riset: dokumentasi + scaffold `crates/layout-core`, belum aplikasi desktop fungsional).
  - Repo: `github.com/Niumination/hypr-rust` (**PUBLIK**, branch `main`).
  - Sumber: `~/Downloads/hypr-rust-full-workspace.zip` (27 berkas, diimpor utuh).
  - Freeze D-1013-05 **tetap berlaku** untuk penambahan proyek/repo/cron lain.
- **Alasan:** Instruksi langsung pemilik ("periksa zip, daftarkan ke ekosistem, buatkan repo baru hypr-rust, update dokumentasi root dan backlog"). Proyek memang sudah dibawa masuk via zip sebelumnya di luar ekosistem; registrasi = adopsi resmi, bukan pembukaan proyek benar-benar baru. Klarifikasi pemilik 17 Okt 2026 memilih opsi "override pemilik" + penempatan `labs/`.
- **Verifikasi:** `gh repo view Niumination/hypr-rust --json name,visibility,defaultBranchRef` → `hypr-rust | PUBLIC | main`; `git -C labs/hypr-rust log --oneline` → `5740cd5` initial import; scan rahasia tree → 0 temuan (pola api-key/token/secret/password/bearer/sk-/ghp-).

## D-2026-1018-01 — PULIHKAN `KEPUTUSAN-TETAP.md`: keputusan sadar wajib hidup di repo
- **Status:** BERLAKU
- **Keputusan:** Berkas `docs/registry/KEPUTUSAN-TETAP.md` (berisi **K-01** FileVault OFF dan **K-05** error cron bukan masalah struktural) **dipulihkan ke ekosistem** dan dijadikan registry kanonik keputusan sadar. Isi lengkapnya di sana; ledger ini hanya menunjuk.
- **Alasan:** Berkas itu **hilang dari disk** — `find ~/Desktop/Niumination ~/Downloads -name 'KEPUTUSAN-TETAP*'` → 0 hasil; `git log --all -S'KEPUTUSAN-TETAP'` → 0 hasil; tidak ada di `eco-map.zip`, `/Volumes/Mac Win`, maupun backup zip Hermes. Satu-satunya salinan tersisa ada di sesi OpenCode (`ses_ebb37d5f9ffe7W4f9otoiKJJZB`, 7 baris). Akibatnya, agen berikutnya (termasuk Hermes pada 18 Okt) membaca `fdesetup status` → `FileVault is Off.` sebagai **regresi**, padahal itu keputusan sadar. Ini persis pola "alarm palsu" yang menjadi akar masalah paling sering: keadaan yang disengaja tidak pernah tercatat, sehingga setiap pemeriksa membacanya sebagai kerusakan.
- **Konsekuensi:** keputusan yang tampak seperti masalah kini punya tempat tetap yang dibaca agen setiap sesi. Agen wajib memeriksa registry ini **sebelum** melaporkan keadaan sebagai temuan.
- **Verifikasi:** `grep -c 'K-01' docs/registry/KEPUTUSAN-TETAP.md` → **3**; `grep -c 'K-05' …` → **2**; berkas 7.698 B, commit terpisah dari perubahan lain.

## D-2026-1018-02 — BACKUP HERMES DIJADWALKAN: `eco-guard-backup.sh` (job `8281a448d857`)
- **Status:** BERLAKU
- **Keputusan:** Backup Hermes harian dijadwalkan sebagai job cron **no-agent** `Hermes Backup Harian` (`8281a448d857`, `30 5 * * *`), memakai wrapper `~/.hermes/scripts/eco-guard-backup.sh`, `deliver: local`, kegagalan dilaporkan ke thread 12595.
- **Alasan:** `eco-guard.sh backup` **tidak pernah dijadwalkan** (tidak ada cron job, `crontab` user kosong), sehingga isi `~/Backups/hermes` beku sejak **14 Okt**. Ditambah `hermes backup` pernah hang (timeout 120s) di FASE-FIX D sehingga meninggalkan arsip sementara `*.zip.<pid>-<n>.partial` (135 MB + 239 MB) yang terbukti **bukan zip valid** (`unzip -t` rc=9). Kedua hal itu membuat `eco-guard` menandai `[MASALAH] belum ada file backup` padahal backup sah ada di jalur lain.
- **Konsekuensi:** wrapper **wajib** dipakai — `eco-guard.sh` memparse lewat `case "${1:-}"`, jadi `--script eco-guard.sh` tanpa argumen hanya menampilkan usage lalu `exit 2` (job percobaan pertama `3fd70af21191` dibuang karena ini). `deliver: local` dipilih agar tidak melanggar larangan #8 (job otomatis wajib punya jalur keluar) sambil tidak menambah noise: stdout tetap tersimpan di `~/.hermes/cron/output/8281a448d857/`.
- **Verifikasi:** `hermes cron run 8281a448d857` → `Ran now: succeeded`; hasil `hermes-2026-10-18-0143.zip` 368 MB / 4.661 file, `unzip -t` → `No errors detected`; `bash ~/.hermes/scripts/eco-guard.sh verify` → `[ OK ] backup terbaru: hermes-2026-10-18-0143.zip` dan turun dari **2 masalah → 1 masalah**.

## D-2026-11-21-01 — REGISTRASI 2 PROYEK DARI ZIP: override sekali pakai freeze D-1013-05
- **Status:** BERLAKU
- **Keputusan:** Pemilik memerintahkan ("pelajari dan registrasi ke ekosistem kita saat ini") memasukkan isi `~/Downloads/Gagasan-ASN-repo-baru.zip` (101 MB, 232 berkas) ke ekosistem. Dua proyek diregistrasi dengan **override sekali pakai** atas larangan #5 (freeze D-1013-05). Freeze tetap berlaku untuk proyek lain.
- **Yang diregistrasi:**
  - **`dinas/govtechlab-aceh-tengah/`** → repo 🔒 PRIVATE `Niumination/govtechlab-aceh-tengah` (commit `4582964`, 118 berkas). Paket kerja v1.0.0 pembentukan Klinik Inovasi Digital & AI Diskominfo Aceh Tengah.
  - **`labs/hermes-showreel-engine/`** → repo 🔒 PRIVATE `Niumination/hermes-showreel-engine` (commit `15f4d34`, 44 berkas). Mesin showreel deterministik `spec.json` → MP4.
- **Alasan:** Larangan #5 mensyaratkan menutup satu proyek lama sebelum menambah baru; yang dipakai di sini adalah pola **override pemilik sekali pakai** seperti `D-2026-1017-01` (hypr-rust). Slot tersedia: dua repo berstatus halted (`hermes-office`, `niu-gayo-agroclimate`).
- **Visibilitas:** keduanya **PRIVATE**. Ini default paling aman — kalau dibuat publik lalu ternyata salah, dokumen internal pemerintah sudah terekspos dan harus diturunkan; sebaliknya (private → public) mudah.
- **Penempatan:** `dinas/` untuk govtechlab karena isinya **output ASN** dan `dinas/` di-gitignore (`"Output ASN dilarang masuk repo publik"`). `labs/` untuk engine karena alat generik tanpa data ASN. **Keduanya** di-ignore dari repo induk PUBLIC `ecosystem-config` (`.gitignore` baris 33 & 114) — terverifikasi `git check-ignore`.
- **Yang TIDAK diregistrasi** (redundan/basi, sengaja dikecualikan): `showreel/` (18 berkas, hash beda = versi lama), `fonts/` (duplikat `engine/assets/fonts/`), aset lepas di root (3 mp4 + 3 png + PDF + `kajian.html` — **identik** dengan `govtechlab/artifacts/`), `.sudo_as_admin_successful`.
- **Konsekuensi:** `govtechlab-aceh-tengah/engine/` **identik 100%** dengan `hermes-showreel-engine/` — dua sumber kebenaran untuk mesin yang sama. Docs govtechlab menyebut `engine/` sebagai *submodule* tapi `.gitmodules` tidak ada. **Tindak lanjut:** jadikan submodule, atau pilih satu kanonik.
- **Verifikasi:** `check_package.py` → 41 berkas teks, 0 rahasia, 6 halaman site, 0 berkas >50 MB; scan rahasia 0 pola literal di sumber **dan** di klon ulang; 0 glif CJK; `gh repo view` → `isPrivate: true`; `git ls-files` di repo induk → 0 (tidak bocor ke publik); uji engine **belum dijalankan** (butuh `numpy`/`playwright`).

## D-2026-11-22-01 — MEDIA LIBRARY TERPUSAT: katalog + rak hardlink, master TIDAK dipindah
- **Status:** BERLAKU
- **Keputusan:** Semua hasil produksi gambar/video/audio ekosistem dikumpulkan ke satu tempat: **`archive/media-lib/`** (sudah ada sebagai stub view Notion, kini diisi). Dua lapis: `INDEX.md` (katalog) + `deliverables/` (rak).
- **Alasan:** Media tersebar di enam+ repo proyek tanpa satu pun yang bisa menjawab "mana saja hasil produksinya". Tanpa pusat, status aset tidak terbaca.
- **Kenapa hardlink, bukan `cp`:** rak memakai **hardlink** ke master — inode yang sama, **nol tambahan disk** (terverifikasi `ls -i`: dua path, satu inode), dan isinya mengikuti master. Menyalin 570 MB kandidat akan menggandakan penyimpanan tanpa menambah kebenaran.
- **Kenapa master TIDAK dipindah:** `AGENTS.md` abstract-studio aturan #1 (one-home) dan #2 (`project/<slug>/output/` = source of truth) melarang artifak proyek berada di luar `project/<slug>/`. Memindahkan master juga akan merusak repo proyek yang sedang berjalan. Rak = panduan, bukan pengganti.
- **Generator:** `scripts/build-media-index.py` (stdlib murni, tanpa jaringan, hanya menulis di dalam `archive/media-lib/`). **Idempoten** — run kedua menghasilkan +0 hardlink.
- **Cakupan:** 108 berkas / 176.3 MB (23 video, 75 gambar, 10 audio); 18 deliverable final / 52.6 MB di rak.
- **Dikecualikan:** `archive/backup/`, `*/apk_extract/`, `*/_backup/`, `node_modules/`, `.git/`.
- **Konsekuensi:** `INDEX.md` dan `deliverables/` **tidak ter-track git** (`archive/` sebagian di-gitignore) — dengan sengaja, agar media tidak bocor ke repo induk PUBLIC. Konvensi yang ter-track ada di `docs/registry/media-library.md`.
- **Verifikasi:** inode identik pada master vs rak; `du -sh archive/media-lib` = 54 MB (data yang sama dengan master, bukan salinan baru); generator exit 0; run berulang idempoten.

## D-2026-1122-02 — REGISTRASI watch-fit-ai: override sekali pakai freeze D-1013-05
- **Status:** BERLAKU
- **Keputusan:** Daftarkan `labs/watch-fit-ai/` (repo 🟢 PUBLIC `Niumination/watch-fit-ai`, HEAD `279648c`) tanpa menutup repo lama — override sekali pakai, pola `D-2026-1017-01`.
- **Alasan:** Proyek dari pemilik langsung (zip `~/Downloads/watch-fit-ai.zip`), 5 patch upstream teraplikasi + verified (zero diff, selftest 5/5). Menutup repo lama butuh keputusan pemilik terpisah.
- **Verifikasi:** clone anonim HTTPS exit 0, secret scan kosong, `gh repo view` PUBLIC.

## D-2026-11-24-01 — PINDAH OTAK AGENT voice gateway: OpenCode → OpenMausBot (OMB)
- **Status:** BERLAKU
- **Keputusan:** Otak agent voice gateway `watch-fit-ai` dipindah dari **OpenCode** ke **OpenMausBot (OMB)** lewat `omb-relay-bridge`. OMB menjadi agent default produksi rantai suara (mic HP → `voice.abstract.biz.id` → ASR Groq → **OMB** → TTS piper → WAV → P2P Wear Engine → Watch Fit 5); endpoint OpenCode VPS v2.1.4 (`127.0.0.1:49374`) tidak dipakai lagi.
- **Alasan:** (1) OpenCode API v2 tidak kompatibel dengan rantai yang dibutuhkan; (2) saldo reviewer OpenCode habis; (3) OMB sudah berjalan di zb-vela dan terbukti stabil — perpindahan tidak menambah infrastruktur baru.
- **Konsekuensi:** webhook `humanoid` kini dipakai bareng (shared) antara jalur web/humanoid dan jalur voice gateway; perubahan pada bridge/webhook berpotensi mempengaruhi dua konsumen sekaligus.
- **Verifikasi:** rantai produksi terverifikasi dari Mac 24 Nov 2026 — HTTP 200, header `x-transcript-in`/`x-transcript-out` terisi, WAV 450.324 B / 14,07 dtk / 16 kHz mono, latensi 11,5 dtk (rincian di `docs/registry/deployment-status.md`). Pemberhentian endpoint OpenCode (`127.0.0.1:49374`) = **UNCHECKED** (tidak ada probe yang tercatat untuk keputusan ini).

## D-2026-1208-01 — SWEEP STORAGE LOKAL: gerbang push-penuh untuk penghapusan clone lokal

- **Status:** BERLAKU
- **Keputusan:** Penghapusan clone lokal di ekosistem hanya boleh bila repo terbukti identik dengan GitHub (fetch terbaru, HEAD = upstream, nol commit belum push di semua branch, nol stash, working tree bersih, nol berkas gitignored non-standar). Yang gagal syarat apa pun **dipindah** ke staging di luar pohon ekosistem, tidak dihapus. Gerbang ini dieksekusi pertama kali 8 Des 2026: 18 repo dihapus lokal, 19 repo + submodule + 5 folder dipindah ke `~/Backups/ecosystem-evakuasi-2026-12-08/`.
- **Alasan:** Hapus folder berbasis asumsi "sudah di GitHub" terbukti berbahaya — sweep menemukan .env asli & commit belum push yang bersembunyi di folder ignored. GitHub tetap sumber kebenaran proyek; clone lokal yang hilang selalu bisa dibangun ulang.
- **Verifikasi:** uji clone-balik latticesend dari GitHub utuh (HEAD dc8762f); log sweep `eco-sweep-2026-12-08.log`; rincian di `docs/reports/ECOSYSTEM-STORAGE-AUDIT-2026-12-08.md`.

## D-2026-1208-02 — RENCANA MAC WIN DITAHAN: arsip terenkripsi ±6,6 GB menunggu gas

- **Status:** BERLAKU (ditahan)
- **Keputusan:** Pemindahan arsip ke partisi Mac Win (exFAT) — staging evakuasi 3,7 GB, state-snapshot 441 MB, `_archive` 1,8 GB (tar + AES via passphrase vault), outputs + sisa kandidat-hapus (tar/pindah biasa) — **ditahan** atas perintah pemilik 8 Des 2026. Rencana terverifikasi 20 iterasi; eksekusi hanya setelah gas eksplisit.
- **Alasan:** Isi staging/snapshot/_archive memuat kredensial asli satu-salinan; exFAT tanpa enkripsi/permission tidak aman untuk itu. Pipeline tar→enkripsi→dekripsi→identik sudah terbukti via rehearsal.
- **Verifikasi:** rehearsal iterasi 14 (sha256 salinan Mac Win identik, dekripsi `cmp` identik); baseline staging 129.904 berkas + 82 symlink untuk paritas pasca-arsip. Rincian: `docs/reports/MACWIN-MOVE-PLAN-2026-12-08.md`.

## D-2026-1210-01 — MIGRASI zb-vela KE DALAM EKOSISTEM NIUINATION: override sekali pakai freeze D-1013-05

- **Status:** BERLAKU
- **Keputusan:** Pemilik memerintahkan migrasi seluruh ekosistem VPS **zb-vela** (`100.77.18.39`) ke dalam ekosistem Niumination di Mac sebelum VPS berhenti berlangganan **17 Des 2026**. Cakupan: layanan (OMB, 9Router, Hermes composition, niudrive, DSH lama, voice gateway, yt-oauth helper), state aplikasi, kredensial, peta domain `*.abstract.biz.id`, dan repo terkait. Migrasi memakai **override sekali pakai** atas larangan #5 (freeze `D-1013-05`). Freeze tetap berlaku untuk proyek lain. Slot yang dipakai: `niu-gayo-agroclimate` (halted, sudah dipindahkan ke zb-vela 10 Nov 2026 — kini kembali ke ekosistem induk bersama seluruh node zb-vela).
- **Alasan:** VPS zb-vela berakhir 17 Des 2026; tanpa migrasi seluruh layanan (OMB `zbmaus.abstract.biz.id`, DSH `dsh.abstract.biz.id`, 9Router, voice gateway, niudrive, yt-oauth) hilang. Premis arsitektur lama — `infrastructure-topology.md` §8 "perkembangan Lightvela & zb-vela TIDAK masuk ecosystem-config" — **berakhir** karena node sumber akan dimatikan; node #3 pada peta topologi digantikan peran Mac.
- **Paket migrasi (terverifikasi terkirim 10 Des 2026):** P3 OMB state (263 MB), P4 Hermes composition (439 MB), P5 9Router DB (60 MB), P6 kredensial (1,2 MB, GPG), P7 yt-oauth helper (120 KB), P1/P2 dokumen + unit systemd. Arsip: `migration-pack-20261210.tar.gz.gpg` 190 MB, GPG key `549F94537A2F3782`, sha256 `d41abbe67d70a3be28c3eb505b9fde05c7bca93efac0763b63e8c90c29cefdab`, terkirim via Taildrop ke Mac (`zhalls-macbook-pro`), **3 file diterima pemilik**.
- **Backup sumber:** final-backup 9 Des 2026 23:36–23:44 → niudrive (`zb-vela-final-backup`), checksum terverifikasi; cron cadangan 15 Des 02:00 tetap aktif; VPS dibiarkan hidup sampai 17 Des.
- **Yang TIDAK ikut migrasi:** `dsh.niumination.id` (VPS terpisah — tidak disentuh); Kaggle GPU (akun banned 2 Des 2026, tidak dipulihkan); noVNC/Netra runtime (kompetisi selesai, sengaja dimatikan).
- **Verifikasi:** paket sha256 cocok di sumber (`sha256sum -c` OK) dan file diterima di Mac (konfirmasi pemilik, 3 file); gate storage pra-eksekusi lolos (4,9 GB bebas vs kebutuhan <1 GB); inventaris sumber `docs/reports/MIGRATION-ZB-VELA-2026-12-10.md`; status per-fase dicatat di laporan tersebut. Restore di Mac = Fase 3, verifikasi akhir per aturan besi #7 (backup belum sah sebelum restore teruji).

## D-2026-1210-02 — ARSIP VOICE GATEWAY watch-fit-ai (OMB tidak running)

- **Status:** BERLAKU
- **Keputusan:** Voice gateway `watch-fit-ai` (gateway FastAPI + `watch-lite`) diarsipkan 10 Des 2026; tidak dijalankan, tidak ada service/container. Source tetap di `~/Migration/voice-gateway/voice-gateway/`; arsip `~/Migration/archive/voice-gateway-2026-12-10.tar.gz` (58.434.475 B; sha256 `fa8a1e1ddad9565ababfebb4a7b5447c7743e3e2122238659d23ee4611bb7ec54cbe067a1c`; 64 entri/49 file; `.env` nyata tidak ikut, mode 600 tetap di sumber). Alasan: OMB/OpenMausBot tidak running, source tanpa `gateway/config/agents.json`, `.env` menunjuk OMB bridge `172.18.0.1:8801` (VPS arsip) dan OpenCode `4096` (tidak listen), adapter model hardcode `"default"` tanpa context.
- **Batasan:** app repo `Niumination/watch-fit-ai` tetap active untuk build HAP/P2P; hanya gateway runtime yang diarsipkan. Domain/tunnel tidak diubah; setelah VPS zb-vela mati 17 Des, pastikan tidak ada trafik ke gateway mati.
- **Restore:** extract arsip; pulihkan `.env` dari sumber (jangan commit) atau regenerasi; pastikan 9Router/OMB/Piper; patch URL/context; uji selftest lalu jalur audio. Lihat `ARCHIVED.md`.
- **Verifikasi:** archive sha256 cocok; ekstrak ke scratch; `diff -qr` vs source (kecuali `.env`/pycache) 0 perbedaan; 49 file; tidak ada `.env` di arsip.

## D-2026-1212-01 — GO-LIVE zb-vela: niudrive & zb-humanoid cutover ke Mac; domain mati diarsipkan

- **Status:** BERLAKU (batasan: Mac = uji mitigasi; target 24/7 VPS baru; soak Mac bukan production 24/7)
- **Keputusan:** Pemilik memberi gas 12 Des 2026. Cutover `niudrive.abstract.biz.id` dan `zb-humanoid.abstract.biz.id` dari VPS `zb-vela` ke Mac `zhalls-macbook-pro` (tunnel `zb-mac`, UUID `e4b5ab99-8e6f-4f4a-be43-b01a5608a6f7`) — sesuai final P/A/M. `opencraft` dan `api/ombrelay` final A (tidak diputus/diarsipkan; VPS tetap), `pipatung` final M (arsip setelah konfirmasi proses), `voice` tetap P/archived. Domain mati tidak di-repoint DNS ke route yang tidak ada.
- **Data niudrive:** dump produksi MySQL VPS `mysql-prod.sql.gz` 20.728.403 B, sha256 `7b6e9dae7893a2be24a6f1424dbfe8cefdbabd3571dd7109f94cb249b7cd7590`; diimport ke DB lokal `9drive_prod` (19 tabel, 29 user, 9 connected accounts, 54.272 file, 64.224 upload session sebelum upload uji). Storage niudrive adalah Google Drive remote (54.272 file, semua `google_drive`); tidak ada file bytes di server disk, jadi tidak ada pemindahan file lokal. F5 arsip berisi repo/backup, bukan file upload pengguna.
- **Verifikasi niudrive:** Mac backend `:4000/health` 200; frontend `:5173/` 200 dan `/api/health` 200; public `https://niudrive.abstract.biz.id/` 200, `/api/health` 200, upload nyata POST `/api/v1/uploads` **201** dengan file uji (D42) ke Google Drive. Build frontend dengan `preview.proxy` ke `:4000` agar path `/api` dan `/api/v1` berjalan di preview.
- **Verifikasi zb-humanoid:** Mac `:3001/api/health` dan `/api/humanoid/status` 200; public API 200. Root 404 karena repo source `Niumination/zb-humanoid` tidak punya static `utils`/dist; ini status sama dengan VPS sebelum cutover, bukan regresi. VPS proses tetap hidup sampai soak.
- **Rollback:** DNS record `niudrive`/`zb-humanoid` balik ke UUID lama `3a74a97c-f6a7-452d-b0e4-a939e4b57591`; cloudflared lama VPS tidak dimatikan sebelum soak dan semua domain terverifikasi. Wave-2 deletion + cleanup temp part tetap butuh persetujuan terpisah.
- **Konsekuensi:** layanan Mac sekarang berjalan sebagai proses background (launchd load pending); disk Mac 108G dipakai / 3,7G bebas (97%). F5 restore proof service-level tetap berlaku; upload/OAuth/bot conversation tetap perlu uji lanjutan.
- **Verifikasi:** `scripts/validate-ecosystem.py` → OK 5 devices, 15 services, 9 domains, 1 backups; probe publik & lokal tercatat di `docs/reports/ZB-VELA-GOLIVE-2026-12-12.md`.

## D-2026-1212-02 — LAUNCHD TAKEOVER NIIDRIVE & ZB-HUMANOID

- **Status:** BERLAKU
- **Keputusan:** Setelah gas pemilik 12 Des 2026, proses background niudrive backend/frontend dan zb-humanoid dipindah ke launchd: `com.zbvela.niudrive-backend`, `com.zbvela.niudrive-frontend`, `com.zbvela.zb-humanoid`. Wrapper humanoid diberi PATH absolut karena launchd tidak memasukkan `~/.zshrc`; plist niudrive memakai wrapper dengan `/usr/local/bin/node` dan env file mode 600.
- **Verifikasi:** `launchctl print` ketiganya `running`/`active`, `last exit code = (never exited)`; lokal `:3001/api/health`, `:4000/health`, `:5173/api/health` 200; publik niudrive 200/200, upload 201, zb-humanoid API 200.
- **Batas:** soak Mac = mitigation soak, bukan production 24/7; wave-2/cleanup temp part dan penutupan VPS 17 Des ditunda sampai VPS baru hidup/migrasi/terverifikasi. Rollback: `launchctl bootout` label, lalu jalankan ulang proses background lama bila diperlukan.

## D-2026-1212-03 — MAC HANYA UJI MITIGASI; TARGET 24/7 VPSA BARU

- **Status:** BERLAKU (2026-12-12)
- **Keputusan:** Mac `zhalls-macbook-pro` tidak dipakai sebagai target 24/7. Cutover `niudrive` dan `zb-humanoid` ke Mac hanya untuk uji mitigasi/staging sementara. Layanan final 24/7 akan dipindah ke VPS baru dengan tata kelola ekosistem baru. DNS tetap menunjuk Mac untuk uji ini sesuai keputusan pemilik; rollback ke VPS lama `3a74a97c-f6a7-452d-b0e4-a939e4b57591` tetap tersedia.
- **Batas soak:** soak Mac = mitigation soak, bukan production 24/7 soak. 24 jam healthy kalau dijalankan hanya bukti tambahan; kriteria utama adalah skenario reboot, tunnel/port, DB/storage, dan upload. Hasil soak Mac tidak boleh diklaim sebagai bukti 24/7.
- **VPS lama:** tetap hidup sebagai target/fallback. Wave-2 deletion, cleanup temp part, dan penutupan VPS 17 Des ditunda sampai VPS baru hidup, DNS/data diverifikasi, dan migrasi selesai. Cleanup F5 tetap menunggu bukti/soak; jangan menghapus satu-satunya salinan.
- **Data:** DB niudrive sekarang di Mac `9drive_prod`; kalau balik ke VPS, perlu migrasi/import/verifikasi. Storage Google Drive remote tetap. `9drive_prod` +4 upload uji; keputusan bersihkan/bawa belum diambil.
- **Berikutnya:** target VPS baru dan tata kelola ekosistemnya harus ditetapkan. Reminder soak Mac disesuaikan menjadi laporan uji mitigasi; job final cleanup VPS ditahan sampai target baru jelas.

## D-2026-1212-04 — SSOT BIOME-LITE / ECOSYSTEM-CONFIG

- **Status:** Arah disetujui 2026-12-12; dokumen/ADR dan pilot read-only disiapkan, belum dieksekusi.
- **Keputusan:** `ecosystem-config` menjadi SSOT untuk definisi, registry, manifest device/agent, routing, index skill/tool/plugin, schema, cron definition, dan script sync/verify. Kode proyek, data, state runtime, dan kredensial tetap milik project/device; `docs/` untuk catatan/ADR; `niumination-restore` untuk backup/restore. Biome dipakai sebagai konsep lapisan, bukan repo baru; usulan `biome-control`/`biome-notes`/`biome-config-backup` ditolak karena duplikat dan risiko freeze `D-1013-05`.
- **Implementasi:** Node manifest per device/agent (`config/schema/ecosystem-node.schema.json`), contoh `docs/schemas/ecosystem-node.example.yaml`, ADR `docs/architecture/ecosystem-ssot-biome-adr.md`, pilot read-only `docs/architecture/ecosystem-ssot-pilot-readonly.md`. Distribusi pull-by-ID/version dengan checksum; apply idempotent; dry-run dan validasi wajib; disruptive butuh gas; rollback dan restore-test wajib.
- **Batas:** belum ada apply/migrasi/DNS/wave-2/cleanup. Satu penulis per sumber daya; state/log/cache tidak disinkron; kredensial hanya di vault/Keychain per device; profile Hermes lokal; mesin Hermes opsional overlay; kepemilikan kerja logis (`zb-vela/niudrive`) bertahan saat VPS diganti VPS baru.
- **Verifikasi:** `jsonschema` pada contoh manifest dan dua draf node `SCHEMA_OK`; validator ecosystem `OK: 5 devices, 15 services, 9 domains, 1 backups`. Pilot read-only Mac+zb-vela selesai: inventaris, draf manifest, validasi, dan dry-run terbatas; **belum ada apply/migrasi/DNS/cleanup**. Light/Cloud/new VPS tetap `UNCHECKED`.
- **Catatan delivery handoff (2026-12-13):** handoff dokumen `zb-vela-handoff-2026-12-13.md` dikirim ulang lewat SSH ke `/home/agentuser/zb-vela-handoff-2026-12-13.md` (6.127 B, SHA-256 cocok) karena `tailscale file cp` melaporkan "sent" tetapi tidak ada file di sisi tujuan; status/exit sender tidak diperlakukan sebagai bukti penerimaan. Rincian: `docs/reports/ZB-VELA-HANDOFF-DELIVERY-2026-12-13.md`.

## D-2026-1213-05 — DSH: ALAMAT MASIH DIPAKAI, LAYANAN DI MATIKAN KARENA STORAGE

- **Status:** BERLAKU (2026-12-13)
- **Keputusan:** `dsh.niumination.id` tetap dipakai; **jangan** dihapus dari DNS/route saat ini. Layanan DSH di matikan karena storage VPS tidak mencukupi, tetapi penghentian/penyalaan kembali tidak boleh dianggap otomatis memperbaiki disk atau rute. Saat ini:
  - `zb-vela` menjalankan `deepseek-harness.service` (enabled/active sejak 21 Nov 2026), PID `4149318`, `127.0.0.1:3080`, `--trusted-host dsh.abstract.biz.id`; `dsh.abstract.biz.id` → 401 token-gated. Ini bukan orphan; memori/disk DSH ~124M `.dsh` + ~499M `/opt/lightvela/dsh`.
  - `dsh.niumination.id` → **502** karena route Cloudflare Tunnel di Cloudbaik masih memuat config lama `dsh.niumination.id → 127.0.0.1:3080` dan `judol.niumination.id → 127.0.0.1:8080`, sedangkan config di disk sudah bersih dan tidak ada listener/origin DSH di Cloudbaik. Mengedit file saja tidak cukup; reload/restart cloudflared diperlukan, dan itu mengganggu semua route tunnel beberapa detik.
  - Cloudbaik disk 542M/98% (`/dev/vda1` 19G/18G/542M); zb-vela 3.0G/94%. DSH bukan penyumbang disk utama; menghentikan DSH di zb-vela tidak akan menyelesaikan 3.0G free. Rencana cleanup perlu pemeriksaan kepemilikan; tidak ada penghapusan.
  - Backup DSH di Mac: main 791,866 B SHA `fb554832…`, secrets 1,361 B SHA `d7320c21…`, gzip OK (207/7 entri), tanpa `node_modules`; restore butuh runtime node24/npm/pnpm/systemd dan **belum diuji restore**.
- **Batas:** tidak ada start/stop/restart DSH, tidak ada perubahan DNS/tunnel, tidak ada cleanup, tidak ada restore. `dsh.niumination.id` dan `judol.niumination.id` tetap; `judol` sudah tidak dipakai menurut catalog tetapi belum ada bukti use.
- **Berikutnya:** keputusan owner antara (a) halaman maintenance di `dsh.niumination.id` (perlu origin kecil + restart cloudflared + rollback), (b) biarkan 502 sampai restore, (c) restore DSH di target dengan runtime penuh, atau (d) cleanup storage aman setelah verifikasi kepemilikan. Jangan menghapus route/DNS atau memulai/hentikan layanan tanpa gas dan rollback/restore proof. Rincian: `docs/reports/DSH-STATUS-2026-12-13.md`.

## D-2026-1213-06 — DSH UNIFIED KE EKOSISTEM/VPS BARU

- **Status:** BERLAKU (2026-12-13)
- **Keputusan:** Semua DSH akan disatukan di ekosistem/VPS baru. Pemetaan: `dsh.abstract.biz.id` = DSH aktif di zb-vela (`deepseek-harness.service`, PID `4149318`, `:3080`, `--trusted-host dsh.abstract.biz.id`); `dsh.niumination.id` = alamat DSH untuk Cloudbaik, tetapi saat ini route Cloudflare stale ke `:3080` mati dan tidak ada listener/unit DSH di Cloudbaik. Storage yang membatasi adalah zb-vela (3.0G/94%), bukan Cloudbaik; Cloudbaik 542M/98%.
- **Batas:** jangan pasang halaman maintenance; jangan stop/start/restart DSH zb-vela; jangan ubah DNS/route; jangan cleanup/restore tanpa gas dan backup. DSH zb-vela tetap aktif sampai migrasi terverifikasi. Backup DSH zb-vela belum dibuat; backup Mac di `/Users/zaryu/Downloads/backup dsh.niumination.id/` hanya untuk alamat Cloudbaik, bukan data aktif zb-vela.
- **Berikutnya:** target VPS baru belum ada identitas/akses. Siklus: intake target → inventory/backup zb-vela DSH (`.dsh` 124M, `Documents/deepseek-harness` 611M, `/opt/lightvela/dsh` 499M) → freeze setelah backup → restore target → cutover DNS/route → verifikasi 401/token/303/200 → retire lama. Rincian: `docs/reports/DSH-MIGRATION-PLAN-2026-12-13.md`.

## D-2026-1213-07 — ZB-VELA TETAP, REBUILD KONFIGURASI TOTAL

- **Status:** BERLAKU (2026-12-13)
- **Keputusan:** zb-vela mendapat tambahan gratis 1 bulan; setelah pekerjaan ini tujuan tetap **zb-vela**, bukan VPS baru. Pemilik akan menghapus dan membuat ulang seluruh konfigurasi di sana. Semua DSH akan disatukan pada rebuild zb-vela. Data (`.dsh`, workspace, DB niudrive/OMB/9router, profil/state Hermes, opencode) harus dipertahankan; “konfigurasi” tidak boleh menghapus data.
- **Batas:** belum ada penghapusan, stop/start layanan, restore, atau DNS/route. Backup + verifikasi wajib sebelum delete. `cloudflared.service` saat ini active tapi **disabled**; perlu di-enable saat rebuild. `dsh.niumination.id` tetap route stale Cloudbaik; `dsh.abstract.biz.id` tetap DSH aktif zb-vela.
- **Berikutnya:** konfirmasi lingkup hapus/penyimpanan data, target backup, final hostname DSH, dan window maintenance; lanjut menyiapkan bundle rebuild/manifest dan dry-run. Rincian: `docs/reports/ZB-VELA-RECONFIG-PLAN-2026-12-13.md`.

## D-2026-1213-08 — TARGET REBUILD ZB-VELA: BACKUP MAC, HOSTNAME ABSTRACT

- **Status:** BERLAKU (2026-12-13)
- **Keputusan:**
  - Target rebuild tetap zb-vela; semua DSH disatukan di sana.
  - Hostname final DSH: **`dsh.abstract.biz.id`**. `dsh.niumination.id` dialihkan/di-retire setelah cutover, bukan disandikan sebagai hostname aktif.
  - Backup bundle disimpan di Mac **jika storage cukup**. Saat ini Mac `/` 7.9G free; bundle kritikal sedang dibuat (`zb-vela-rebuild-critical-2026-12-13.tar.zst.gpg`, ~0.8–1.2GB target, DERP ~200KB/s). Bundle harus lolos verifikasi `zstd`/SHA/list sebelum ada penghapusan.
  - Lingkup hapus **belum final**, nanti disesuaikan di zb-vela. Tetap wajib daftar path + verifikasi data sebelum delete.
  - “Tidak ada” pada jawaban window/downtime ditafsirkan sebagai **tidak ada jendela maintenance/downtime**. Jika ini benar, rebuild harus zero-downtime/blue-green atau switch route; kalau maksudnya “tidak ada window” saja, konfirmasi.
- **Batas:** belum ada penghapusan, stop/start, restore, atau DNS/route. `cloudflared.service` active tapi disabled; wajib di-enable saat rebuild. Critical bundle di Mac sedang dibuat/verifikasi; belum final.
- **Berikutnya:** siapkan bundle rebuild (config/data/manifest) ke Mac bila ruang cukup, verifikasi, lalu dry-run. Jangan hapus sampai lingkup hapus dan backup final disetujui. Rincian: `docs/reports/ZB-VELA-RECONFIG-PLAN-2026-12-13.md`.

## D-2026-1214-09 — ECOSYSTEM-CONFIG SATU SUMBER KEBENARAN (SSOT) SEMUA HERMES AGENT

- **Status:** BERLAKU (2026-12-14)
- **Keputusan:** `Niumination/ecosystem-config` adalah **satu sumber kebenaran** untuk seluruh Hermes agent di semua device (zb-vela, Mac zhalls, lightvela, cloudbaik, device baru). Setiap device **pull** dari repo ini; hanya satu penulis per resource (I1 sync contract). zb-vela menjadi **host utama + hub SSOT** (bukan decommission — mengesampingkan status lama `decommission-pending`). Manifest per device: `config/devices/*.yaml`; registry agent: `docs/registry/hermes-agents.md`; kontrak sinkron: `docs/architecture/ecosystem-sync-contract.md`.
- **Aturan:** tanpa secret di repo (vault refs saja); setiap perubahan device/agent dicatat di repo + DECISIONS; device lain tidak boleh menulis langsung ke `config/` kecuali lewat PR/commit yang ditinjau; status device wajib ada bukti probe + timestamp.
- **Berikutnya:** device lain (Mac) clone/pull repo ini dan mulai pelaporan drift; schema `ecosystem-node` dipromosikan dari draft saat apply pertama disetujui.

## D-2026-1214-10 — REPO LOKAL NON-SSOT DIHAPUS SETELAH VERIFIKASI GITHUB

- **Status:** BERLAKU (2026-12-14)
- **Keputusan:** semua repo lokal di VPS yang sudah terverifikasi identik (full-tree blob SHA) dengan GitHub dihapus dari VPS: `hermes-agent-os` (77/77), `zbmaus` (10/10, repo dibuat private), `PiForge` (27/27, repo dibuat private), `chain-forge-kit` (identik), `AgenticTrade` (identik). Sumber kebenaran kini hanya di GitHub; `ecosystem-config` tetap ada lokal sebagai SSOT kerja.
- **Bukti verifikasi:** perbandingan `git ls-files -s` vs `GITHUB_GET_A_TREE recursive` per repo → `IDENTICAL` tanpa mismatch/missing/extra.
- **Dikecualikan:** `niudrive` (produksi hidup), `ecosystem-config` (SSOT).

## D-2026-1214-11 — PERAN FINAL LIGHTVELA DAN ZB-VELA

- **Status:** BERLAKU (2026-12-14)
- **Keputusan pemilik Afrizal:** Lightvela = host produksi 24/7; zb-vela = hub SSOT/config/agents. zb-vela bukan host produksi utama dan bukan decommission; repo SSOT dikelola di Mac dan di-pull oleh device lain.
- **Klarifikasi D-2026-1214-09:** frasa “zb-vela host utama” tidak dipakai untuk peran produksi; peran zb-vela adalah hub SSOT/config/agents. D-2026-1214-01 tetap berlaku: Lightvela host tetap 24/7, tidak ada VPS baru.
- **Dampak:** layanan produksi live berada di Lightvela; zb-vela menjadi hub/fallback. Wave-2/cleanup tetap butuh backup sehat + gas; keputusan D-2026-1213-07/08 tidak otomatis membatalkan D-11.
- **Berikutnya:** registry diperbarui; VPS dan Lightvela pull; drift report Lightvela sah setelah pull.

## D-2026-1214-12 — PER-DEVICE HERMES / A2A / ORKESTRASI DI SSOT

- **Status:** BERLAKU (2026-12-14)
- **Keputusan:** konfigurasi Hermes, A2A peer, cron, dan bots masing-masing device dicatat di SSOT — `config/services/hermes-gateway-*.yaml`, `config/devices/*.yaml`, `config/nodes/*.yaml`, `docs/registry/hermes-agents.md`. Tanpa token/secret; pakai `vault_refs`.
- **Bukti live 2026-12-14:**
  - Lightvela: `hermes-gateway.service` active, `:9119` internal + `:9900` A2A; 3/3 cron; tanpa profile terpisah; A2A peers `mac`, `zb-vela`; bots aktif `a2a`, `lightclawbot`, `vela_im`; disk 13G/73%, uptime 52 hari.
  - zb-vela: `hermes-gateway.service` active, `:9119` internal + `:9900` A2A; 3/3 cron; profiles `default/developer/researcher/writer`; A2A peer `lightvela`; bots aktif `a2a`, `lightclawbot`, `telegram`, `vela_im`; disk 7.7G/84%, uptime 58 hari; tidak ada unit FAILED; `niudrive-backup` dinonaktifkan resmi.
- **Orkestrasi:** `delegate_task` untuk subagent terbatas; `hermes send` hanya delivery, bukan orkestrasi. Satu owner per jadwal cron; A2A hanya `:9900` Tailscale. Jangan menambah peer/cron dari ringkasan; verifikasi live dulu.
- **S1:** dump SatuData berisi data warga; jangan push dump mentah ke repo publik. Simpan lokal `satudata-acehtengah/backups/` (mode 700), GPG-encrypt bila masuk backup remote, atau backup offline saja. Keputusan cakupan backup masih terbuka.
- **Z3:** NodeManifest `mac`, `dsh`, `cloudbaik` masih pending (Mac/doc-only). `lightvela`/`zb-vela` sudah valid.
- **Reports:** `LAPORAN-ZB-VELA-2026-12-14.md` masuk `docs/reports/`; laporan eksekusi Lightvela ada di `EKSEKUSI-LIGHTVELA-PASCA-AUDIT-2026-12-14.md`. Jangan duplikasi versi berbeda.
- **Berikutnya:** Z3, keputusan S1, R1 upgrade cloudflared, qwen36, dan keputusan ombrelay A/B — satu per sesi.

## D-2026-1214-13 — Z3 MAC DITANGGUH DI MAC + HANDOFF SISA

- **Status:** BERLAKU (2026-12-14)
- **Keputusan:** Z3 `mac` selesai di Mac sebagai doc-only: `config/nodes/mac.yaml` valid, registry Mac row + A2A matrix diperbarui, S1 opsi ditulis. Z3 `dsh`/`cloudbaik` tetap handoff untuk device yang punya akses read-only.
- **Mac inventory:** role mitigation/staging, bukan 24/7; Hermes profiles default/developer/research/writer; A2A peer `cloud` (Lightvela); Telegram channel overrides; 27 job entries di `jobs.json` (verifikasi enabled/active).
- **Access:** Tailscale Mac sedang mati; OpenVPN terpasang tapi belum tunnel aktif; default route `en0`. Remote probes ke zb-vela/lightvela = UNCHECKED sampai Tailscale/OpenVPN terverifikasi.
- **S1:** keputusan pemilik tetap terbuka. Opsi A lokal saja, B lokal + GPG remote, C offline. Dump mentah tidak boleh masuk repo publik.
- **Handoff:** `docs/reports/HANDOFF-ZB-VELA-LIGHTVELA-2026-12-14.md` memuat sisa untuk Lightvela (Z3 dsh/cloudbaik, R1, S1 implementasi) dan zb-vela (Z3 dsh/cloudbaik, qwen36, ombrelay A/B).
- **Batas:** satu perubahan per sesi; gas untuk live; tidak ada perubahan DSH/DNS/route/ombrelay tanpa keputusan.

## D-2026-1214-14 — Z3 CLOUDBAIK SELESAI, DSH MUNGKIN

- **Status:** BERLAKU (2026-12-14)
- **Keputusan:** Z3 `cloudbaik` selesai di Mac dari live probe read-only: `config/nodes/cloudbaik.yaml` valid; registry Cloudbaik diperbarui. `dsh` tetap `unverified`/unknown address; tidak dibuat manifest tanpa probe.
- **Cloudbaik live:** anim3d-preview, ascii-studio, cloudflared, opencode, postgresql16, sahabatskp-api (synthetic local, tailnet only, NOT production); disk 75%, uptime 5 hari; tanpa Hermes.
- **Akses:** Tailscale aktif; SSH `agentuser@lightvela`, `agentuser@zb-vela`, `agentuser@100.107.73.10` berhasil. DSH belum ada alamat/akses terverifikasi.
- **Batas:** Z3 dsh tetap handoff bila akses `dsh-vps` tersedia; satu perubahan per sesi; gas untuk live/R1.

## D-2026-1214-15 — R1 CLOUDFLARED SELESAI DI LIGHTVELA

- **Status:** BERLAKU (2026-12-15)
- **Keputusan:** R1 cloudflared Selesai di Lightvela: 2026.10.0 → 2026.12.0, backup `.bak-20261215`, satu unit aktif, `cloudflared-tunnel.service` tetap disabled. Enam route publik 200. Commit `22aa610`; NodeManifest `lightvela`/`zb-vela` diupdate ke `lastAppliedCommit: 22aa610`.
- **Verifikasi:** `cloudflared --version` 2026.12.0 (built 2026-12-03); unit `cloudflared.service` active; listener `:20241`; maus/cuaca/www/mata/lightvela.ai/cuaca-api/healthz 200.
- **Sisa:** S1 keputusan A/B/C; DSH alamat+akses read-only; qwen36 akses queue; ombrelay A/B keputusan DNS.
- **Batas:** tanpa keputusan/akses, tidak ada perubahan live; satu perubahan per sesi.

## D-2026-1215-01 — UP-ECO v5.2 DEVICE CHECK READ-ONLY

- **Status:** BERLAKU (2026-12-15)
- **Keputusan:** `up-eco.sh` dapat `--devices` / `--devices-only` untuk membaca `config/nodes/*.yaml`, SSH/tailnet `agentuser@`, disk/uptime, cloudflared system/user, Hermes/cron, Docker, repo dirty/HEAD/behind, dan 6 route publik Lightvela. Tidak ada remote write, commit, pull, atau upgrade.
- **Exit:** `--devices-only` 0 OK, 1 drift, 2 unreachable. `cloudbaik` tanpa repo = UNCHECKED; `dsh` tetap tidak dicek.
- **Catatan:** `zb-vela` aktif cron 2 (bukan 3); output `hermes cron list` jadi sumber kebenaran. `lightvela` cloudflared user-active; 6/6 route 200.
- **Batas:** satu perubahan per sesi; live/upgrade per device tetap butuh gas terpisah.

## D-2026-1215-02 — KONTINUITAS TOTAL TANPA VPS BARU; MAC TARGET NON-24/7

- **Status:** BERLAKU (2026-12-15); keputusan pemilik Afrizal.
- **Keputusan:** Tidak ada perpanjangan langganan dan tidak ada VPS baru. Lightvela, zb-vela, dan Cloudbaik adalah worker free tier sementara. Mac adalah satu-satunya device yang diandalkan untuk kebutuhan non-24/7. Setelah **2027-01-17** tidak ada target 24/7; ini diterima.
- **Tanggal:** Lightvela sampai **2027-01-03**; zb-vela sampai **2027-01-17**; Cloudbaik sampai **2027-02-10**.
- **Peran:** Lightvela = worker produksi/stateless sementara. zb-vela = hub SSOT/config/agents + DB + OpenMausBot canonical + DSH. Cloudbaik = OpenCode sebagai pemilik **dan** pelaku/pejalan `zv-rea-uncen` sampai 2027-02-10; DSH dihapus total. Mac = kontrol/workspace/private-testing/standby manual; target `zv-rea-uncen` dan restore point non-24/7.
- **GitHub = dapur:** sumber kode, konfigurasi, keputusan, manifest, laporan, runbook. **Vault** = rahasia. **Niudrive/cloud/akun lain** = artefak/backup terenkripsi; minimal dua salinan independen bila memungkinkan, satu off-device; wajib restore test. OpenMausBot canonical di zb-vela; backup state non-regenerable; Mac target restore.
- **DSH:** canonical di zb-vela. Hapus total dari Cloudbaik setelah backup + cutover. Arahkan DSH zb-vela ke `dsh.niumination.id`; hentikan/hapus `dsh.abstract.biz.id`. Jangan hapus sebelum route baru terverifikasi; simpan rollback.
- **`zv-rea-uncen`:** Cloudbaik OpenCode pemilik + pelaku sampai 2027-02-10; pindah ke Mac sebelum tanggal itu. OpenCode zb-vela tidak bagian `zv-rea-uncen` dan tidak aktif untuk kebutuhan ekosistem. Antigravity/ecosystem baru luar biome dan luar `zv-rea-uncen`.
- **Freeze/export T-14:** Lightvela 2026-12-20; zb-vela 2027-01-03; Cloudbaik 2027-01-27. Final backup/restore proof T-7: 2026-12-27, 2027-01-10, 2027-02-03.
- **Batas:** tidak ada live cutover, DNS/route, stop/start, restore, atau penghapusan tanpa gas + backup/restore proof. Tanpa VPS baru, klaim 24/7 setelah 2027-01-17 dilarang. Rincian: `docs/reports/ECOSYSTEM-CONTINUITY-PLAN-2026-12-15.md`.
- **Menggantikan aspek:** `D-2026-1213-06` ("unified ke VPS baru") dan `D-2026-1213-08` ("hostname final `dsh.abstract.biz.id`") tidak lagi berlaku untuk target/hostname DSH. `D-2026-1214-11` tetap arsitektural, tapi peran 24/7-nya bersifat sementara sampai tanggal di atas. `D-2026-1212-03` tetap: Mac bukan target 24/7.

## D-2026-1215-03 — ZB-VELA FRESH START CONFIG-ONLY

- **Status:** BERLAKU (2026-12-15); keputusan pemilik Afrizal.
- **Keputusan:** fresh start untuk **konfigurasi ekosistem zb-vela** di upgrade ke konfigurasi biome penuh sesuai keputusan baru. Tidak ada aksi untuk Data/state kecuali memang tidak digunakan. Gas diberikan untuk semua fase; subagent dimaksimalkan.
- **Cakupan:** SSOT `Niumination/ecosystem-config` + manifest/registry/report zb-vela. **Bukan:** OS reinstall, migrate data, stop/start unit, hapus service, ubah DNS/tunnel, atau hapus state.
- **Normalisasi SSOT:** `dsh` pindah device dari `dsh` ke `zb-vela`; target `dsh.niumination.id`, rollback `dsh.abstract.biz.id`; cron zb-vela 4 defined / 2 aktif; cloudflared active tapi disabled boot; `zb-biome-collect.timer` dan `zb-biome-dash.service` dicatat; failed `vela-x11vnc.service`; `zb-humanoid`/`niudrive`/`9router`/scrub/OMB/zb-biome-dash/novnc-gate masuk coverage 10/10.
- **Eksekusi:** backup bundle `~/zb/ecosystem-config` sebelum pull; `git pull --ff-only` ke commit terbaru; validasi index + 4 NodeManifest di Mac; coverage matrix 10/10; perbaikan SSOT berbasis kenyataan live; commit/push; pull ulang; verifikasi hash/HEAD. Tanpa runtime restart.
- **Batas:** DSH cutover DNS/route dan `--trusted-host` tetap gas terpisah; `cloudflared` enable-at-boot, `hermes-agent-os-dashboard` path, `zb-humanoid` token/664, `zb-backup-full` ENOSPC, dan keputusan owner satu per fungsi tetap tindak lanjut terpisah. Data/state tidak disentuh. Rincian: `docs/reports/ZB-VELA-FRESH-START-2026-12-15.md`.

## D-2026-1216-01 — EKSEKUSI OWNER 16 DES: OWNER SEBAGAI ZB-VELA, FIX/ENABLE, UPGRADE, OMMBOT

- **Status:** BERLAKU (2026-12-16); keputusan pemilik Afrizal.
- **A1 owner niudrive/zb-humanoid/9router-scrub-proxy:** duplikat ownership di Mac diarahkan penuh ke zb-vela. `config/services/{niudrive,zb-humanoid,9router-scrub-proxy}.yaml` → `device: zb-vela`, `runtime: systemd-user`, unit Niudrive/zb-humanoid/scrub nyata. Domain dan device Mac tetap mencatat public target Mac sampai cutover terpisah; Mac unit jadi legacy/mirror. Public DNS/tunnel **tidak** diubah; jangan stop unit Mac karena masih publik.
- **A3/A4 zb-vela:** `cf-kaggle-token.md` → mode `600`; `openmausbot-computer` restart policy → `unless-stopped`; `cloudflared.service` → enabled at boot (symlink `/etc/systemd/system/multi-user.target.wants/...` dibuat), masih active.
- **A5 cleanup zb-vela:** dihapus `/tmp/node-compile-cache` (2.6 MB) dan `/tmp/.bun-0-73b412e2ff3bc470.so`, `/tmp/.bun-0-89812e6e6a68aaeb.so`, `/tmp/.bun-0-71b650bef1b3e52c.node` (12.8/13.7/0.5 MB); sisa root-owned lain tidak disentuh. Health tetap normal.
- **B3 ombrelay:** keputusan A berlaku — tidak ada cutover/stop DNS; `api.abstract.biz.id/health` 200; `ombrelay.abstract.biz.id/health` 404 masih dianggap normal sampai verifikasi route diakses. Catat status, jangan ubah live.
- **B4 OpenMausBot:** final di `~/Migration/omb-new-20261216-final` — 920M, 4.776 file, termasuk `messages.db.backup` 70,701,056 B dan `runtime.db.backup` 9,396,224 B. Data app-state cocok dengan source: rsync dry-run 0 file changed, total source 872,378,736 B / 5.452 entri; eksklusi `workspaces`/`task-workspaces`/`tools`, DB live, WAL/SHM, browser profiles. DB backup sha256: messages `ebfec4fb…`, runtime `9f582f5a…`; integrity/quick_check ok, 25.370 rows. Full-scope 6.0G tidak diambil karena disk; media/binaries 5.2G tetap di source. Draft lama `omb-new-20261216-tar` dan `omb-new-20261216` dihapus setelah final terverifikasi; disk Mac bebas ±3.0G.
- **B5 `zv-rea-uncen`:** Cloudbaik tidak punya sumber (tidak ada repo/volume/docker; 2.7G free vs 5.2G target). Mac target tetap kanonik 5.2G, local HEAD `e776674`, 1 commit di belakang `origin/main b5b2528`; 88 untracked di `presensi-rekon`. B5 ditutup **UNCHECKED / source missing**; tidak ada commit/push/hapus.
- **B6 DSH Cloudbaik:** SELESAI (route) / akses DSH token pending. Root cause DNS: `dsh.niumination.id` masih CNAME ke tunnel `vps-baik` (`4f016243-…`) sementara route DSH hanya ada di zb-vela v18; vps-baik v10 catch-all 404. CNAME diganti ke zb-vela (`3a74a97c-…`), rule `dsh.abstract.biz.id` ditambah di v18, tanpa restart/config v17/stale. Verifikasi: publik kedua host 401 (bukan 404); 401 itu tanda URL token DSH belum dipakai, bukan login. Lokal zb-vela tanpa Host 200, dengan Host DSH 401; service active. Token URL DSH pending dari opencode vpsbaik/hermes zb-vela. Handoff file `/home/agentuser/handoff-dsh-2026-12-16.md` update status selesai.
- **B7 upgrade cloudflared:** Lightvela/Cloudbaik 2026.12.0 (terverifikasi sebelumnya). zb-vela: `.deb` resmi 2026.12.0, `/usr/bin/cloudflared` terpasang, unit restart active; Mac: binary resmi 2026.12.0 di `/usr/local/bin/cloudflared` (backup symlink lama), tunnel `com.zbvela.zb-mac` dipanggil ulang, publik 200. Upgrade semua selesai untuk komponen ini.
- **Berdasarkan:** keputusan pemilik A/B 2026-12-16; D-2026-1215-02/03 tetap. Batas: tanpa gas terpisah, tidak ada cutover public niudrive/zb-humanoid/DSH, tidak ada stop unit, tidak ada hapus data/state. Rincian: `docs/reports/ECOSYSTEM-OWNER-EXEC-2026-12-16.md`.

## D-2026-1217-01 — KAGGLE HOLD: JANGAN HAPUS DNS/TUNNEL

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** DNS `kaggle-model`/`arbitrage-model` dan tunnel `kaggle-model`/`kaggle-arb` **tidak dihapus**. Owner menyatakan pekerjaan Kaggle masih aktif di zb-vela. Audit read-only hanya mendokumentasikan ID/status; tidak ada perubahan Cloudflare.
- **Data:** DNS record IDs `e8f3dd7669933faaa525da14607d9f39` dan `312bcdb66c48b20a223dcddecdd36780`; tunnel IDs `372d050f-ef74-4258-9a9e-55bef46148cc` dan `7685dd9e-def5-411f-b36a-f89f30c07d46`. Status tunnel saat audit `down`/0 koneksi, tetapi tidak dipakai sebagai alasan hapus karena owner menyatakan kerja aktif.
- **Pelindungan:** file token `~/Downloads/mac-cf.json` diubah mode ke `600`; report di `docs/reports/CF-KAGGLE-HOLD-2026-12-17.md`. Cleanup tunnel/DNS butuh gas eksplisit + konfirmasi jalur Kaggle aktif.
- **Verifikasi:** DNS Kaggle tetap ada menuju tunnel asli; tunnel ID tetap di akun; tidak ada perubahan DNS/tunnel.

## D-2026-1217-02 — DASHBOARD /produk LIVE

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Owner memberi gas push auto-deploy untuk `/produk` + section landing. Commit `dc9810f` (setelah rebase ke `origin/main` `58fd3d1`) ter-push ke `Niu-OSS-Dashboard`.
- **Alasan:** Meminta produk unggulan tampil di `niumination.web.id` sesuai arah kampanye, tanpa mengubah API/auth/data/DB.
- **Verifikasi:** `git push` → `58fd3d1..dc9810f main -> main`; `curl https://niumination.web.id/produk` → HTTP 200; `MATA Watchdog`, `Niu Gayo Agro-Climate`, `Kelas`, dan `Belum ada demo publik` ada di HTML; build 233 halaman dan 95 tests sebelum push.
- **Batas:** Hanya `/produk` + nav/i18n/sitemap/a11y. Tidak ada perubahan API/auth/data/payment. File lain yang dirty tidak saya commit/push.

## D-2026-1217-03 — KITAB SURGAI: SPONSORHIP DIPERBOLEHKAN

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Owner membolehkan sponsorship/promosi komersil di kitab-surgawi/ZBMaus, dengan syarat: label sponsor/promosi jelas, pemisahan dari materi religius/edukatif, tanpa klaim palsu, tanpa harga/offer tanpa keputusan, dan hak asset/data dihormati.
- **Alasan:** Owner meminta seluruh kebutuhan iklan komersil untuk konten channel tersebut.
- **Verifikasi:** `docs/content/kitab-surgawi/` memuat disclosure/kompliance, CTA/UTM, dan 30/60/90; tidak ada harga/claim yang dibuat.
- **Batas:** Tetap butuh review setiap materi sebelum publish; jangan campur sponsor ke bagian materi religius tanpa label.

## D-2026-1217-04 — DAO: JALUR PERMISSION

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Owner memilih Option A permission: ajukan permintaan izin tertulis kepada `be-of-dao`/DAO untuk public hosting lima karya, attribution, dan tanpa penjualan. Promosi ditahan sampai izin tertulis. Bila tidak segera, fallback Option B pivot original.
- **Rujukan:** `docs/reports/DAO-PLAYABLES-DIRECTION-AUDIT-2026-12-17.md`; draft request di `docs/reports/DAO-PERMISSION-REQUEST-2026-12-17.md`.
- **Batas:** Draft belum terkirim; tidak ada kontak resmi yang terverifikasi. Jangan promosikan sebelum izin; jangan mengklaim official/endorsement.

## D-2026-1217-05 — RUST 0–30 DIMULAI: BASELINE ONLY

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Owner memulai evaluasi Rust dengan baseline-only. Repo `hypr-rust` di-clone ke scratch, `cargo fmt --check` bersih, `cargo test --workspace` 29/29 lulus, `cargo build --release` sukses. `layoutctl` belum diimplementasi; tidak ada migrasi produk.
- **Rujukan:** `docs/reports/RUST-PILOT-0-30-2026-12-17.md`; roadmap `docs/reports/RUST-ROADMAP-2026-12-17.md`.
- **Berikutnya:** fixture JSON + spike `layoutctl`, ukur start/binary/determinisme, gate; baru pertimbangkan WASM. `latticesend` spike terpisah.

## D-2026-1217-06 — KIT CREATIVE KITAB SURGAI LOKAL SIAP-REVIEW

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Owner lanjut produksi creative lokal. Kit **40 file** dibuat: 18 markdown (15 naskah/spesifikasi + README/placeholder decisions) + 21 SVG draft + 1 manifest YAML. Tidak ada encoding video/audio, publikasi, atau commit ke repo produksi.
- **Rujukan:** `docs/content/kitab-surgawi/assets/` (`README.md`, `manifest.yaml`, `design-tokens.md`, `05-placeholders-and-decisions.md`).
- **Verifikasi:** `manifest.yaml` 14 assets/21 SVG; check SVG 21/21 pass; scan claim/price clean; commit `9b24a94`. Review terbaru (`AD-REVIEW-2026-12-17.md`) menetapkan **NO-GO publikasi**: 1/14 gate tertutup, 17/18 keputusan owner terbuka.
- **Batas:** Masih `DRAFT`; placeholder harga/offer/sponsor/CTA harus diisi owner sebelum publikasi.

## D-2026-1217-07 — RUST SPIKE `layoutctl` SELESAI (SCRATCH)

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Spike `layoutctl` selesai di scratch clone `hypr-rust` (`d7a5051`), tanpa commit/push ke repo produk. **Gate 30 hari: CONDITIONAL GO** dengan syarat link Windows, eksekusi arm64, dan harness startup terukur.
- **Bukti:** `cargo fmt --check` bersih; `cargo clippy --workspace --all-targets -- -D warnings` bersih; `cargo test --workspace` **52/52 lulus** (29 layout-core + 23 CLI black-box); 7 fixture (5 valid, 2 negative); clean `cargo clean` + `cargo build --release` sukses (43 s).
- **Metrik:** binary release host **1,191,944 B** (baseline 1,186,544 B, +0.45%); `--version` → `layoutctl 0.1.0`; startup median **0.0089 s** (30 run, direct exec); output 1,024 B; exit 0. Angka 0.0365 s sebelumnya tidak reproducible (`cargo run` 0.146–0.164 s) — gap harness, bukan regresi.
- **Cross-platform:** arm64 build OK (1,248,552 B, unstripped setelah `rust-objcopy` SIGABRT) tapi eksekusi exit 126 `Bad CPU type`; Windows `check` + `build --release` PASS (2,490,282 B PE32+ exe, sha `8d0ada89…`), tapi stock bottle `crt2.o` corrupt dan link butuh scratch repair; Windows runtime belum dieksekusi. MSVC/CI belum diuji.
- **Harness:** `scripts/startup-harness.py` 30 measured + 3 warmup per case, direct exec dan `cargo run`; all cases pass. Direct median 10.428–10.834 ms (termasuk Python subprocess overhead); cargo-run median 122.635–131.213 ms.
- **Perbaikan:** `fixture.rs` pre-check header schema sebelum deserialize v1; v2 multi-display → exit 3 `fixture_schema`, bukan `unknown field`. README diperbarui 7 fixture/23 test.
- **Rujukan:** `docs/reports/RUST-PILOT-0-30-2026-12-17.md`; `docs/reports/RUST-LAYOUTCTL-GATE-2026-12-17.md`; repo scratch: `crates/layoutctl/`.
- **Berikutnya:** jalankan smoke Windows/Wine jika gate butuh runtime; eksekusi arm64 pada hardware/CI arm64; dokumentasikan repair Windows. Gate tetap CONDITIONAL GO. `latticesend` spike terpisah.

## D-2026-1217-08 — REVIEW AD KITAB SURGAWI: NO-GO PUBLIKASI, REVIEW INTERNAL

- **Status:** BERLAKU (2026-12-17)
- **Keputusan:** Review internal dan perbaikan asset boleh dilanjutkan; **publikasi masih NO-GO**. 1/14 gate tertutup; **4/18 keputusan owner tertutup (OD-1…OD-4), 14 terbuka (OD-5/6/7, TC-1…TC-6, RD-1…RD-5)**.
- **Bukti:** `docs/reports/AD-REVIEW-2026-12-17.md` (337 baris) dan `docs/reports/OWNER-DECISIONS-2026-12-17.md` (216 baris, OD-1…7/TC-1…6/RD-1…5). Inventaris kit **52 file (29 MD/22 SVG/1 YAML)**; `assets/` 41 file.
- **Remediasi OD-2/3/4 (2026-12-17):** sponsor = Niumination; tiga demo, tanpa "unggulan"; semua harga/offer/syarat/pembayaran/refund/dukungan dihapus. 22/22 SVG punya `<title>`+`<desc>`; footer DRAFT dalam crop; 4 thumbnail dan 1 px edge diperbaiki; CTA carousel 4/5 konsisten; slide 5 carousel 4 ditambah; hardcode domain di CTA dihapus; disclaimer carousel 5 slide 7 ada; manifest/05 diselaraskan. Verifikasi: 22/22 XML valid, manifest 14 assets/22 SVG, 0 mismatch token, 0 `Rp`, 0 URL hardcode di CTA.
- **Masih terbuka:** OD-5/6/7, TC-1…TC-6, RD-1…RD-5; 8 placeholder aktif (`CTA_LINK`, `NAMA_PENGUCARA`, `TANGGAL`, `BUKTI`, `STATUS SERTIFIKAT`, `HALAMAN_PRIVASI`, `TARGET`, `AMBANG`); label fiktif `1.240` (RD-3); gate G2–G14 open.
- **Temuan awal:** 0/21 SVG punya `<title>`/`<desc>`; footer DRAFT di luar safe area pada 21/21; 4 thumbnail teks di luar safe/card; 1 carousel 1 px di dalam edge; inkonsistensi CTA carousel 4/5; 5 slide CTA hard-code domain; manifest/05 gap 12 asset vs 9 token.
- **Rujukan:** `docs/content/kitab-surgawi/assets/`; `docs/reports/AD-REVIEW-2026-12-17.md`; `docs/reports/OWNER-DECISIONS-2026-12-17.md`.
- **Berikutnya:** tutup OD-5/6/7 dan TC/RD, isi 8 placeholder, final QC 14/14 gate; jangan publikasi sebelum GO tertulis.
