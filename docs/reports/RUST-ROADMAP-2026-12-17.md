# Rust Roadmap 2026 — Audit Kapasitas Rust/WASM dan Tiga Kandidat Evaluasi

**Status:** DRAFT untuk keputusan owner — tidak ada kode diubah, tidak ada deploy, tidak ada commit/push.
**Tanggal:** 2026-12-17
**Lokasi:** `docs/reports/RUST-ROADMAP-2026-12-17.md`
**Batas:** dokumen ini hanya membaca dan mengevaluasi. Tidak menulis ke `vault/`, `SOUL.md`, `AGENTS.md`, bank skill, atau live remote. Tidak memunculkan secret/token.

---

## 1. Ringkasan eksekutif

- Kapasitas Rust di ekosistem **nyata, tetapi terkonsentrasi**: satu proyek dengan kode Rust yang bisa dibuild dan dites (`hypr-rust`, ~13.307 baris Rust), beberapa aplikasi Tauri yang memakai Rust hanya sebagai shell/native backend (`Flame-ADE`, `cc-switch`, `x-downloader`), satu spesifikasi layanan (`latticesend`), dan satu prototipe Rust/WASM (`spatial-vision`).
- **Tidak ada `Cargo.toml` di pohon ekosistem aktif.** `hypr-rust` dipindah ke staging `~/Backups/ecosystem-evakuasi-2026-12-08` pada 8 Des 2026 (417 MB), dan tiga repo Rust/stack lokal lain (`spatial-vision`, `x-downloader`, `latticesend`) dihapus sebagai clone lokal setelah diverifikasi identik dengan GitHub.
- Verifikasi ulang `hypr-rust` di salinan scratch: `cargo fmt --check` bersih, `cargo clippy --workspace --all-targets -- -D warnings` bersih, **29 test** `layout-core` + **2 test** `platform-macos` lulus, dan crate macOS ikut dicek dengan `MACOSX_DEPLOYMENT_TARGET=26.0`. Artinya asumsi lama "belum pernah di-compile" sudah tidak berlaku.
- **Rekomendasi:** evaluasi tiga kandidat — (1) CLI/tooling `layoutctl` di atas `layout-core`, (2) spike inti QUIC `latticesend`, (3) prototipe WASM `layout-core` di browser. Jangan rewrite web/UI; `dao-playables` tetap TypeScript; adapter native Windows belum layak di-prototipe karena tidak ada host Windows.
- **Adopsi hanya setelah metrik terukur** dan lulus gerbang 30/90/180 hari. Rust bukan alasan pemasaran; performa otomatis tidak dijamin, dan biaya maintenance harus sepadan.

---

## 2. Tujuan dan batas

1. Audit kapasitas Rust/WASM yang benar-benar ada, bukan yang hanya terdokumentasi.
2. Pilih tiga kandidat evaluasi yang spesifik: CLI/tooling, layanan high-frequency, dan satu prototipe WASM/native **jika layak**.
3. Beri kriteria keputusan yang bisa dipakai owner untuk go/no-go, bukan selera.
4. Pisahkan hal yang harus tetap web/JS/TS dan alasan `dao-playables` tidak dipaksa dimigrasi.
5. Beri rencana 0–30, 30–90, 90–180 hari dengan bukti verifikasi dan kriteria berhenti.

Batas yang berlaku (diikuti): tidak ada kode baru, tidak ada deploy/edit live, tidak ada `git add -f`, tidak ada penulisan ke vault/SOUL/AGENTS/skills bank, tidak ada commit/push. Semua pemeriksaan repo dilakukan read-only; build `hypr-rust` hanya di salinan scratch.

---

## 3. Metode audit

Yang diperiksa:

- Pohon aktif `/Users/zaryu/Desktop/Niumination`: struktur direktori, `Cargo.toml`/`Cargo.lock`, referensi Rust/WASM di `docs/registry/project-catalog.md`, `docs/DECISIONS.md`, `BACKLOG.md`, dan laporan terbaru.
- Arsip staging `~/Backups/ecosystem-evakuasi-2026-12-08/labs/hypr-rust`: workspace, Cargo manifests, ADRs, roadmap, quality plan, CI, dan sumber Rust.
- Metadata README repositori publik (`Niumination/spatial-vision`, `cc-switch`, `latticesend`, `Flame-ADE`) dan status URL `x-downloader` — read-only.
- Disk, toolchain Rust, dan kondisi git (hanya untuk konteks, bukan untuk mengubah).

Perintah dan hasil utama (rinci di Lampiran A):

- `find` untuk `Cargo.toml`/`Cargo.lock` di pohon aktif: **0 hasil**.
- `ls` untuk `labs/hypr-rust`, `sites/spatial-vision`, `apps/cc-switch`, `desktop/x-downloader`: **tidak ada** di pohon aktif.
- Salinan scratch `hypr-rust` (tanpa `target`) → `cargo fmt --check` exit 0; `cargo test --workspace` **29 passed, 0 failed**; `cargo clippy --workspace --all-targets -- -D warnings` bersih; `cargo check` crate `platform-macos` sukses; `cargo test` crate `platform-macos` **2 passed**.
- GitHub: `spatial-vision` ada (Rust/WASM/Axum, 0 bintang, 1 issue terbuka); `latticesend` 4 commit dan spesifikasi saja; `Flame-ADE` 24 commit; `cc-switch` fork dengan 2.138 commit; URL `x-downloader` mengembalikan **404** untuk anonimen.

Catatan kepercayaan: repositori remote-only tidak di-build di sini (tidak ada clone lokal), jadi klaim build mereka belum diverifikasi ulang. `x-downloader` 404 bisa berarti privat/dihan/rename — wajib dicek sebelum bergantung pada repo itu.

---

## 4. Inventaris Rust/WASM

| Proyek | Lokal | Stack | Kondisi | Peran Rust | Catatan |
|---|---|---|---|---|---|
| **hypr-rust** | staging (bukan pohon aktif) | Rust workspace; `layout-core` tanpa dependency OS; `platform-macos` crate terpisah | Kode+docs+ADRs; build/test lulus di scratch; host-validated macOS Tahoe | Inti perencanaan tiling + adapter AX | 13.307 baris Rust; 417 MB termasuk `target`; Windows belum diimplementasikan; `.app` lokal belum ditandatangani |
| **Flame-ADE** | tidak ditemukan (remote-only) | Tauri 2 + Rust + React 19; `portable-pty` | v1.3.0 menurut katalog; 24 commit; Apache-2.0 | PTY/native backend | Terminal emulator; UI tetap React/TS |
| **cc-switch** | tidak ditemukan (remote-only) | Tauri 2.8 + Rust + React 18/TS; SQLite | v3.17.0, release DMG siap; fork; 2.138 commit | Provider/MCP/proxy/session; proxy hot-switch | Sudah signed/notarized di macOS; butuh Rust 1.85+ |
| **x-downloader** | tidak ditemukan (remote-only) | Tauri 2 (Rust) + Vite 5 + React 18 + Three.js | v2.0.0 DMG menurut katalog; URL publik 404 anonimen | Downloader/native shell | Status repo wajib verifikasi (privat/dihan/rename) |
| **latticesend** | tidak ditemukan (remote-only) | Rust core + Flutter UI + QUIC/WebRTC/TLS + E2EE | **Spesifikasi/blueprint saja**, 4 commit | Core transfer/protokol/kripto | Rust 1.97.1 ter-pin; Flutter 3.44 (belum ada Flutter 4); ASVS 5.0 L2/MASVS 2.1 |
| **spatial-vision** | tidak ditemukan (remote-only) | Axum + wasm-bindgen + MediaPipe self-host (11 MB) | Prototipe; 0 bintang; 1 issue; 22 kontribusi | Deteksi pinch/palm/dwell di sisi klien | Kamera tidak dikirim ke backend; 5 unit test; CI ada |

### 4.1 hypr-rust — aset utama

- `crates/layout-core`: geometry + 5 layout (BSP, master/stack, monocle, columns, rows), rules/exclusions, clamp-aware diagnostics, **nol dependency OS**, `#![forbid(unsafe_code)]`. 29 test termasuk property-based dan golden.
- `crates/platform-macos`: AX adapter, shell menu-bar, hotkey `⌥⌘R`, auto-tiling opt-in, reflow strict no-partial, fixture token/flock. **Bukan workspace member** supaya `cargo build/test --workspace` tetap valid di Windows; crate macOS di-build terpisah dengan manifest sendiri.
- Bukti host: Path O (reflow nyata, clamp-skip), Path P (hotkey), Path Q (auto-tiling event-driven), Path R (IPC read-only). Semua host-bound: Hackintosh Intel i5-10310U, macOS Tahoe 26.7.1, satu layar 1920×1080. **Tidak** mengklaim Apple-branded Mac, macOS lain, atau Windows.
- ADRs 0001–0009: batas produk, core/adapters, workspace native, batch multi-window, rollback, reflow nyata, hotkey, auto-tiling, ekstensi (draft).
- CI: `.github/workflows/ci.yml` memakai runner `macos-26`, toolchain **1.98.1** (dipinah agar rustfmt sama dengan host), dan menjalankan fmt/clippy/test untuk kedua crate. Catatan di CI menyebut "27 tests", sedangkan run lokal menghasilkan 29 + 2; ini selisih dokumentasi yang perlu diselaraskan, bukan kegagalan.

### 4.2 Temuan inventaris

1. **Kapasitas Rust tidak merata.** Satu basis yang bisa dibuild/dites (`hypr-rust`); sisanya app Tauri yang sudah ada atau spesifikasi. Tidak ada fondasi Rust kedua yang sebanding.
2. **Clone lokal hilang karena sweep 8 Des.** 18 repo dihapus, 19 repo+folder dipindah ke staging. `x-downloader`, `spatial-vision`, `latticesend` dihapus lokal setelah verifikasi identik dengan GitHub; `hypr-rust` dipindah karena memuat `.env`/state/commit belum push.
3. **Katalog sudah tidak akurat di beberapa baris.** Entri `hypr-rust` masih menyebut "belum pernah di-compile" dan lokasi `labs/`, padahal sekarang staging dan build lulus; daftar "tetap lokal" masih memuatnya. Ini kandidat pembaruan registry (bukan edit agent — registry milik manusia).
4. **Tauri sudah memakai Rust untuk yang benar.** Backend/native di Rust, UI di React/TS. Migrasi UI ke Rust hanya menambah biaya tanpa bukti kebutuhan performa.
5. **`latticesend` belum layak disebut layanan.** Ini blueprint; evaluasi harus dimulai dari review protokol/keamanan, bukan menulis kode.
6. **`spatial-vision` prototipe klien-side.** Beratannya 11 MB MediaPipe, bukan pipeline server. Perpindahan ke WASM task API belum punya dasar terukur.
7. **`dao-playables` adalah proyek TypeScript**, bukan kandidat Rust (lihat bagian 10).
8. **Ruang disk ketat:** 9,7 GiB free (92% terpakai) di `/System/Volumes/Data`. Build Rust/`target` dan clone bersamaan bisa cepat memakan ruang; bersihkan sebelum build besar.

---

## 5. Kriteria keputusan

Bobot adalah prioritas ekosistem ini, bukan universal:

| Kriteria | Bobot | Pertanyaan audit | Indikator/ambang |
|---|---:|---|---|
| **Correctness** | 30% | Apakah hasilnya benar dan terbukti? | Test unit/property/integration; determinisme; rollback/read-back; tidak ada "false success"; 0 bug kritis terbuka |
| **Maintenance** | 25% | Siapa yang bisa merawat, dan seberapa mudah? | Jumlah dependensi/inti kecil; license jelas; fmt/clippy; CI dua platform; docs/ADR; waktu build; bus factor ≥1 orang yang bisa merge + reviewer |
| **Performance** | 20% | Apakah lebih baik **dan terukur** dibanding baseline? | p50/p99 latensi, throughput, CPU/RAM, startup, ukuran biner/wasm; ≥20% lebih baik atau manfaat koreksi/memori yang jelas; tanpa regresi lain |
| **Deploy** | 15% | Apakah bisa dipasang/diperbarui dengan aman? | Packaging, sign/notarize, cross-platform, update path, CI; signed/notarized atau keterbatasan tertulis |
| **Team/learning** | 10% | Apakah ada kapasitas dan waktu? | Minimal satu owner yang bisa ship; review; onboarding; kurva belajar realistis |

Aturan skor (1–5 per kriteria): skor berbobot = Σ(skor × bobot). **≥4,0** → lanjut prototipe; **3,0–3,99** → pilot dengan kriteria berhenti; **<3,0** → tetap pakai solusi existing.

Batas penting:

- **Performance tidak boleh berdiri sendiri.** Jika korrektness/maintenance lebih baik tapi performa hanya sedikit lebih baik, tetap boleh; jika performa lebih baik tapi correctness/maintenance jelek, tolak.
- **Baseline wajib diukur lebih dulu.** Tanpa baseline, klaim "lebih cepat" tidak sah. Rust tidak otomatis lebih cepat untuk semua beban (startup, ukuran biner, waktu compile, debugging bisa lebih mahal).
- **Rust adalah pilihan boundary, bukan edge.** Gunakan untuk native/core/hot path/system integration; biarkan UI/konten di TS/JS.

---

## 6. Tiga kandidat evaluasi

Nama kandidat sementara; bukan penentuan final. Semua skor di bawah adalah **prioritas kualitatif**, belum data terukur — ganti dengan hasil 0–30 hari.

### Kandidat 1 — CLI/tooling: `layoutctl` di atas `layout-core`

**Yang diuji:** CLI kecil (dan library pendukung) yang membaca snapshot platform (layar, jendela, rules/exclusion) dalam JSON, menghasilkan layout plan + diagnostics + exit code, tanpa API OS. Tujuannya: memberi antarmuka deterministik untuk `hypr-rust`, CI, dan tooling lain, bukan mengganti core.

**Kenapa Rust layak:** `layout-core` sudah zero-dep, `#![forbid(unsafe_code)]`, 29 test, dan semantik deterministik. CLI Rust memberi binary tunggal, startup cepat, distribusi sederhana, dan konsistensi tipe/error dengan core. Ini area di mana biaya belajar paling kecil dan manfaat paling langsung.

**Metrik:** cold start; ukuran binary release; waktu test; determinisme (jalankan berulang, bandingkan output); kesesuaian exit code; jumlah kasus error yang tercakup. Bandingkan dengan skrip/ad-hoc yang ada — **baseline harus diukur dulu**; jika tidak ada alat existing, bandingkan dengan "tidak ada alat" (nilai ergonomis, bukan performa).

**Lingkup v0.1:** 5 layout, rules/exclusions, clamp/diagnostic, schema JSON versi, CLI read-only. **Non-goal:** kontrol jendela nyata, macOS/Windows runtime, server, atau UI.

**Gate/berhenti:** semua test existing + test CLI lulus; satu sumber kebenaran (`layout-core` library, CLI hanya pemanggil); build Windows lulus; schema terdokumentasi. Berhenti jika CLI hanya menyalin logika yang sudah ada tanpa nilai baru, atau jika binary/startup tidak layak dipakai.

**Risiko:** duplikasi logika (hilang dengan satu library), perubahan schema, UX exit code, nilai internal terbatas. Risiko keseluruhan: **rendah–sedang**.

**Skor kasar:** correctness 5, maintenance 4, performance 3, deploy 5, team 4 → **4,25** (lanjut prototipe).

### Kandidat 2 — Layanan high-frequency: spike inti QUIC `latticesend`

**Yang diuji:** spike teknis untuk inti transfer P2P: discovery, transport QUIC (dengan fallback WebRTC/TLS/TCP sesuai spesifikasi), verifikasi chunk/resume, batas E2EE. Fokus "high-frequency" = banyak file kecil/koneksi dan operasi per-chunk, bukan hanya satu file besar; ukur throughput **dan** latensi/churn.

**Kenapa Rust layak (hipotesis):** async I/O, buffer pooled/zero-copy best-effort, stack QUIC matang, dan kripto bisa memakai kriptografi matang (bukan primitif buatan sendiri). Spesifikasi sudah mem-pin Rust 1.97.1 dan memisahkan core/hexagonal agar Flutter bisa memakai FFI. Namun ini **hipotesis**, belum bukti.

**Metrik:** throughput MB/s; p95/p99 latensi; memori per koneksi; CPU/energi; akurasi verify/resume/restart; kasus tamper dan putus koneksi. Baseline: tools transfer existing atau referensi yang dipilih sebelum spike. Tanpa baseline, jangan klaim unggul.

**Lingkup spike:** loopback/LAN saja; tidak ada publikasi, tidak ada build mobile, tidak ada kripto kustom. Wajib review protokol/keamanan dulu (ASVS 5.0 L2, MASVS 2.1) dan pastikan "LatticeSend" lolos pengecekan nama/trademark.

**Gate/berhenti:** review keamanan lulus; uji tamper/resume/restart; jika performa/memori tidak jelas unggul dari baseline **atau** tidak ada pemilik yang bisa merawat → berhenti, tetap pakai spesifikasi/tools existing. Risiko: **tinggi** (kripto/key management, interoperabilitas QUIC/middlebox, SDK mobile, Flutter 4 belum ada, 4 commit tanpa kode).

**Skor kasar:** correctness 2 (belum diuji), maintenance 3, performance 3 (unknown), deploy 2, team 2 → **2,45** (pilot/kill; jangan commit implementasi penuh sebelum spike).

### Kandidat 3 — Prototipe WASM: `layout-core` → `wasm32`

**Yang diuji:** kompilasi `layout-core` ke `wasm32-unknown-unknown` dengan `wasm-bindgen`, lalu demo HTML kecil yang merender plan dari snapshot. Sampel test dibagi lewat `wasm-bindgen-test` agar kebenaran core tidak duplikat.

**Kenapa layak (jika):** core tidak bergantung OS/unsafe dan hasilnya deterministik; toolchain wasm bisa diuji murah tanpa permission atau perangkat; ada potensi reuse untuk preview/launcher dan pemahaman toolchain sebelum komitmen produksi. Ini **prototipe**, bukan pengganti `spatial-vision`.

**Metrik:** ukuran wasm (gzip), waktu init, latensi plan di browser, lulus test, memori. Bandingkan dengan implementasi JS/TS untuk planner yang sama bila ada; tujuan utama adalah **berbagi core dan menguji toolchain**, bukan mengalahkan JS di performa. Jika tidak ada manfaat selain itu, pertimbangkan menunda.

**Lingkup:** demo statis lokal; **non-goal:** menggantikan pipeline MediaPipe JS, kamera, produk, atau server.

**Gate/berhenti:** versi `wasm-bindgen`/`wasm-opt` dipinah; CI membangun target; debug/debugging wajar; fallback native/JS tersedia. Berhenti jika kompleksitas build/toolchain lebih besar dari nilai bersama.

**Risiko:** drift toolchain, ukuran bundle, debugging wasm, dua runtime (Rust wasm vs JS), duplikasi perilaku jika test tidak dibagi. Risiko: **sedang**.

**Skor kasar:** correctness 5, maintenance 3, performance 2, deploy 4, team 4 → **3,65** (pilot only; jangan dijadikan janji performa).

---

## 7. Kandidat lain yang ditunda/ditolak

| Kandidat | Keputusan | Alasan |
|---|---|---|
| Adapter native Windows 11 (`hypr-rust`) | **Tunda** | Arah benar, tetapi butuh host Windows/bukti runtime, bukan kode. Prototipe sekarang tidak bisa diverifikasi. |
| Ganti MediaPipe JS di `spatial-vision` dengan WASM task API | **Tunda** | Jalur sudah berfungsi; 11 MB adalah payload satu kali, belum ada bottleneck terukur. Ulangi hanya bila ada ukuran/start/offline yang melanggar. |
| Rewrite UI Flame-ADE/cc-switch/x-downloader ke Rust | **Tolak** | UI/React/TS, ekosistem, kecepatan iterasi; Rust hanya untuk native/backend. |
| Rewrite web/content/Telegram/otomasi ke Rust | **Tolak** | Tidak ada constraint performa/keadilan memori; TS/JS/Python/shell lebih tepat dan lebih murah dirawat. |
| Migrasi penuh `dao-playables` ke Rust | **Tolak** | Lihat bagian 10; blocker-nya arah produk, bukan bahasa. |

---

## 8. Yang tetap web/JS/TS

| Lapisan/surface | Tetap | Alasan | Batas Rust |
|---|---|---|---|
| UI Tauri (Flame-ADE, cc-switch, x-downloader) | React/TS + Tauri | Ekosistem komponen, aksesibilitas, i18n, iterasi cepat | Rust hanya native/backend |
| Dashboard Next.js (niu-oss-dashboard, sapa-ai, niu-vermilion, dsb.) | Next.js/React/TS | SSR/SSG, SEO, ecosystem, data fetching | Rust untuk service/int tertentu bila terukur |
| Telegram bot, konten, pipeline | JS/TS/Python | Orchestration dan konten bukan hot path memori | Tidak dipertimbangkan |
| `spatial-vision` MediaPipe | JS (self-host) | Berjalan, offline, satu payload | Revisit bila terukur |
| Otomasi shell/Python (eco-guard, sweep, sync) | Shell/Python | Cukup untuk operasi; performa bukan kendala | Tidak otomatis di-Rust |
| `dao-playables` | TypeScript | Reconstruction berbasis aturan, browser | Migrasi penuh tidak dibenarkan |

Aturan: **Rust di boundary** (native core, system integration, hot path), **bukan di edge** (UI, konten, SEO, aksesibilitas).

---

## 9. Mengapa `dao-playables` tidak dipaksa dimigrasi ke Rust

Fakta yang teramati:

- Repositori `Niumination/dao-playables` berbahasa TypeScript, mendeskripsikan **rekonstruksi mandiri 5 playable be-of-dao** (CIRCUIT/CHAOS/GATHER/PANDORA/WAKE) ditulis ulang dari aturan, **tanpa kode/aset sumber**.
- 0 bintang, 0 fork, terakhir di-push 2026-11-18; deploy `dao-playables.vercel.app` melaporkan **200 LIVE**, tetapi arah produk masih "direction fix required" (bukan demo sampai arah diperbaiki).
- Ini proyek browser/playables yang bernilai dari **fidelitas aturan dan iterasi**, bukan throughput atau kontrol memori bahasa.

Alasan tidak memaksa migrasi:

1. **Tidak ada bukti masalah performa.** Tiga game kecil di browser tidak otomatis butuh Rust; tanpa metrik CPU/memori/start, migrasi hanya menambah build/tooling.
2. **Rust bukan native fitur browser untuk ini.** Port menyalin aturan dan aset ke stack lain, menambah risiko regresi dan kehilangan jejak reconstructi.
3. **Blocker nyata adalah arah produk**, bukan bahasa. `PRODUCT-DEMO-LAUNCH-2026-12-17` sudah menegaskan audit goal/stack dan "perbaikan arah total" adalah proyek terpisah.
4. **Biarkan yang sudah berjalan.** TypeScript adalah pilihan yang benar untuk iterasi cepat, aset, dan ekosistem browser; migrasi penuh tidak punya manfaat pengguna yang terukur.
5. **Urutan yang benar:** (a) audit goal/stack + perbaiki arah; (b) ukur apakah modul tertentu (renderer/gestur/aset) benar-benar CPU/memori-bound; (c) hanya itu modul yang dipertimbangkan untuk WASM/native, dengan test dan fallback. Default tetap TS.

---

## 10. Rencana 0–30 / 30–90 / 90–180

Prinsip: evaluasi dulu, prototipe kecil, satu perubahan per sesi, backup bila menyentuh config/state, dan patuh freeze D-1013-05 (repo baru hanya setelah proyek lama ditutup; override hanya instruksi eksplisit owner). Tidak ada komitmen kalender sebelum scope/staffing disepakati.

### 0–30 hari — evaluasi dan baseline (tanpa implementasi produk)

| Aksi | Output | Verifikasi | Exit/kill |
|---|---|---|---|
| Tetapkan ruang kerja scratch/work area; re-clone repo remote-only hanya untuk baca/CI; catat HEAD dan kebersihan tree (gate D-2026-1208) | Inventaris commit+status | `git fetch`, HEAD = upstream, nol commit belum push/stash/ignored non-standar | Jangan hapus clone tanpa gate penuh |
| Baseline `hypr-rust`: **selesai** — HEAD `d7a5051`, toolchain 1.98.1, `cargo fmt --check` bersih, `cargo test --workspace` 29/29 lulus, release build sukses | Dokumen baseline + scratch clone | Ulangi perintah di scratch; bandingkan dengan CI config | Jika regresif, selidiki sebelum lanjut |
| Spike `layoutctl`: CLI baca JSON fixture → plan + diagnostic; ukur start/ukuran; tanpa OS | Skeleton spike + metrik | Fixture + determinisme + exit code | Jika hanya memindahkan logika, hentikan |
| Review `latticesend`: baca `SPECIFICATION.md`, protokol, ancaman; definisikan baseline & metrik; cek nama/TM | Ringkasan keputusan + baseline | Dokumen + checklist keamanan; tidak ada kode | Jika protokol/kripto tidak layak, hentikan |
| Prototipe WASM `layout-core` di scratch: build wasm32, ukur ukuran/init | Data ukuran/init | Build target + test dibagi | Jika toolchain lebih mahal dari nilai, tunda |
| Audit arah `dao-playables` terpisah (bukan Rust) | Temuan arah/stack | Dokumen; tidak edit live | — |
| Gate day 30: perbarui skor dengan data; go/no-go per kandidat | Keputusan tertulis | Skor + bukti; tanpa metrik, tetap "no-go" | Tanpa bukti, jangan prototipe |

### 30–90 hari — prototipe kecil, berurutan

| Aksi | Output | Verifikasi | Exit/kill |
|---|---|---|---|
| `layoutctl` v0.1: CLI + test + build Windows; integrasi ke CI hanya jika gate lulus | Tool v0.1 + ADR/ops note | Test existing+baru; determinisme; build Windows | Berhenti bila nilai tidak terbukti |
| Prototipe WASM: demo + test dibagi; ukur bundle/init | Prototipe + data | Build target, test, ukuran; fallback | Tunda bila kompleksitas > nilai |
| Spike `latticesend` (loopback/LAN) **hanya jika** review keamanan lulus: benchmark churn/chunk/resume | Data benchmark + temuan | Uji tamper/resume/restart; baseline | Berhenti bila tidak unggul jelas / tak punya pemilik |
| Satu perubahan per sesi; backup bila perlu; perbarui docs/ADR | Riwayat perubahan | Verifikasi eksplisit; catat perintah/keluaran | Pertahankan satu perubahan, satu verifikasi |

### 90–180 hari — keputusan adopsi atau berhenti

| Aksi | Output | Verifikasi | Exit/kill |
|---|---|---|---|
| Jika lulus: CI matriks, signing/notarize (atau keterbatasan tertulis), docs/ADR, rencana rollout/rollback | Rencana adopsi | Uji di target OS; izin/sign; rollback | Jangan adopsi sebelum gate |
| Jika tidak: dokumentasikan "not adopted" dengan bukti; pertahankan stack existing | Keputusan tertulis | Skor + data; catat kapan perlu ditinjau | Berhenti, bukan menjalankan proyek setengah jadi |
| Ukur ulang pasca-adopsi; review kuartalan; cukupkan prototipe mati | Laporan review | Metrik vs baseline; biaya maintenance | Usurp/hentikan bila tidak sepadan |
| Perbarui registry/katalog **setelah** verifikasi (owner menulis) | Registry akurat | Cek path/status/build | Jangan mengedit registry sendiri tanpa approval |

---

## 11. Risiko dan mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Disk hanya 9,7 GiB free (92%) | Build/cache gagal, clone bersamaan melimpah | Bersihkan `target`/cache sebelum build; pakai scratch; jangan clone besar bersamaan |
| Tidak ada clone lokal untuk repo remote-only | Build/verifikasi menunggu re-clone; konteks hilang | Re-clone dengan gate D-1208; catat HEAD; jangan hapus tanpa verifikasi penuh |
| Freeze D-1013-05 | Repo baru diblokir | Tutup/proses kanal lama lebih dulu; override hanya instruksi eksplisit owner |
| Kapasitas tim/bus factor | Rust jadi proyek satu orang; maintenance lambat | Satu owner + reviewer; skala kandidat sesuai kapasitas; jangan adopsi tanpa pemilik |
| Drift toolchain/rustfmt | Diff/font formatting liar; CI gagal | Pin `rust-toolchain`/versi 1.98.1; lockfile; CI dan host sama |
| macOS permission/signing; Windows belum teruji | Klaim runtime berlebihan | Bedakan host-bound vs reproducible; jangan klaim Apple/Windows tanpa bukti; target Ventura tetap unverified |
| Keamanan/kripto `latticesend` | Kebocoran/kesalahan kripto | Tidak ada primitif buatan sendiri; review ASVS/MASVS; uji tamper/resume; legal/TM |
| Toolchain/ukuran WASM | Bundle besar/debugging susah | Pin versi; batas ukuran; fallback; test dibagi |
| "Rust = lebih cepat" | Keputusan tanpa baseline | Ukur baseline dulu; correctness/maintenance lebih berat; tolak jika tidak sepadan |
| Drift docs/registry | Status menyesatkan | Perbarui registry setelah verifikasi; satu penulis; catat tanggal dan bukti |
| Secret/PII | Kebocoran | Tidak menulis secret ke laporan/dokumen; vault tetap milik manusia |

---

## 12. Keputusan yang diajukan (proses, belum ditulis ke `DECISIONS.md`)

1. **D-2026-1217-01 — Kebijakan batas Rust:** Rust untuk native/core/hot path/system integration; web/UI tetap JS/TS; tanpa rewrite massal.
2. **D-2026-1217-02 — Tiga kandidat untuk evaluasi saja:** `layoutctl`, spike `latticesend`, prototipe WASM; komitmen implementasi menunggu gate 30/90/180.
3. **D-2026-1217-03 — `hypr-rust` sebagai referensi Rust:** `layout-core` jadi sumber kebenaran tunggal; crate `platform-macos` tetap terpisah agar workspace aman di Windows.
4. **D-2026-1217-04 — `dao-playables` tetap TypeScript:** arah produk di-perbaiki sebagai proyek terpisah; migrasi penuh tidak disetujui.

Semua butuh persetujuan owner sebelum ditulis ke `DECISIONS.md`; laporan ini hanya usulan.

---

## Lampiran A — Perintah dan hasil pemeriksaan

| Tujuan | Perintah (ringkas) | Hasil |
|---|---|---|
| Cari manifest Rust aktif | `find . -name Cargo.toml -o -name Cargo.lock` (pohon aktif) | 0 |
| Cek path katalog | `ls labs/hypr-rust sites/spatial-vision apps/cc-switch desktop/x-downloader` | Tidak ada di pohon aktif |
| Ukur `hypr-rust` | `find crates -name '*.rs' \| xargs wc -l` | 13.307 baris |
| Build/test scratch | `cargo fmt --check` | exit 0 |
| | `cargo test --workspace` | 29 passed, 0 failed |
| | `cargo clippy --workspace --all-targets -- -D warnings` | bersih |
| | `cargo check --manifest-path crates/platform-macos/Cargo.toml --all-targets` (dengan `MACOSX_DEPLOYMENT_TARGET=26.0`) | sukses |
| | `cargo test --manifest-path crates/platform-macos/Cargo.toml` | 2 passed |
| Metadata repo | `web_extract` README GitHub | `spatial-vision`: Rust/WASM/Axum, 0 bintang, 1 issue; `latticesend`: 4 commit, spesifikasi; `Flame-ADE`: 24 commit; `cc-switch`: fork, 2.138 commit |
| Status URL | `web_extract` `api.github.com/repos/Niumination/x-downloader` / halaman repo | 404 anonimen |
| Disk | `df -h` | 9,7 GiB free, 92% terpakai |
| Git | `git status --short` | Laporan ini baru muncul sebagai file untracked; perubahan lain pada repo bukan hasil task ini; tidak ada edit kode oleh task ini |

Salinan build: `/Users/zaryu/.hermes/cache/scratch/hypr-rust-check` (tanpa `target`, dibuang dari arsip). Arsip asli dan pohon ekosistem tidak diubah oleh build ini. Tidak ada kode produk yang ditulis.

**Batas bukti:** hasil build di atas untuk `hypr-rust` pada macOS 26.7.1/toolchain 1.98.1; tidak ada bukti Windows atau Apple-branded. Repositori remote-only tidak di-build. Klaim deploy `spatial-vision`/`x-downloader` tetap UNVERIFIED kecuali di-probe ulang.

## Lampiran B — Kerangka keputusan singkat

- Kandidat 1 (`layoutctl`): lanjut prototipe jika skor ≥4,0 dan baseline jelas.
- Kandidat 2 (`latticesend`): hanya spike; lanjut implementasi hanya bila review keamanan + metrik + pemilik ada.
- Kandidat 3 (WASM): pilot; lanjut bila nilai berbagi core/toolchain terbukti, bukan karena "Rust lebih cepat".
- Semua lain: tunda/tolak sampai ada bukti atau kebutuhan yang berubah.