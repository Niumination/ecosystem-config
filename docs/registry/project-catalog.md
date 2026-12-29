## Project Catalog

### 🏛️ Pemerintahan & SPBE (Aceh Tengah)

| Projek | Path | Stack | GitHub | Deploy | Last Push | Status |
|--------|------|-------|--------|--------|-----------|--------|
|| **PemdiAcehTengah** | `apps/PemdiAcehTengah/` | Next.js 14, React 18, pure CSS (Ruang Kendali) | `github.com/Niumination/PemdiAcehTengah` | 🟢 Vercel — 52 OPD SSG, 67 pages, indeks asesor 1,24, CMS admin aktif (Neon pemdi-cms), menu Radial, rute `/asesor` | 27 Sep 2026 | ✅ **Selesai — apps/ 🏭 Patch 22 + CMS aktif + DOX sync (27 Sep 2026). Pengembangan lanjutan hanya atas instruksi pemilik** |
||| **LKH** | `apps/niu-lkh/` 🏭 | React 19, Vite 6, Tailwind v4, Supabase | `github.com/Niumination/Niu-LKH` | 🟢 GH Pages / Vercel — v3.2.0 | 07 Sep 2026 | ✅ **100% Done 🎉 — apps/ 🏭** |
||| **Niu-Gayo-Agroclimate** | `apps/niu-gayo-agroclimate/` ~~(dihapus 10 Nov 2026)~~ | React 19, Vite 6, Tailwind CSS, WeatherNext pipeline | `github.com/Niumination/niu-gayo-agroclimate` (halted) | ⚪ Moved to zb-vela | 07 Sep 2026 | 📦 **Dipindahkan ke ekosistem zb-vela (10 Nov 2026)** — repo `Niumination/niu-gayo-agroclimate` di-halt, PR #4 ditutup, folder lokal dihapus. Pengembangan lanjutan di zb-vela. Lihat `docs/registry/halted-repos.txt`. |
||| **zb-vela ecosystem (OMB, DSH-lama, 9Router, voice-gateway, niudrive-lama, yt-oauth)** | restore di Mac (jalur per laporan migrasi) | Node.js / Python / Docker / systemd→launchd | — (self-host via Cloudflare Tunnel Mac, Fase 4) | 10 Des 2026 | 📦 **Dimigrasikan DARI zb-vela ke ekosistem (10 Des 2026)** — kebalikan niu-gayo-agroclimate. VPS zb-vela berakhir 17 Des 2026; keputusan `D-2026-1210-01`. Restore & verifikasi: `docs/reports/MIGRATION-ZB-VELA-2026-12-10.md`. Domain lanjutan di zona `abstract.biz.id` via tunnel Mac. |
| **DiskominfoAT** | — (remote only) | HTML, CSS | `github.com/Niumination/DiskominfoAT` | 🟢 GH Pages | 13 Okt 2025 | ✅ Live |
| **Diskominfo-Web** | — (remote only) | HTML, CSS | `github.com/Niumination/Diskominfo-Web` | 🟢 GH Pages | 9 Okt 2025 | ✅ Live |
| **SPBE-DevOps-Academy** | — (remote only) | JS, HTML | `github.com/Niumination/SPBE-DevOps-Academy` | 🟢 GH Pages | 5 Nov 2025 | ✅ Live |
| **AuditTI-AT** | `sites/audit-ti-at/` | JS | `github.com/Niumination/AuditTI-AT` | 🟢 Vercel — Live | 24 Jun 2026 | ✅ Live |
| **Rekapitulasi-SPBE** | — (remote only) | JS | `github.com/Niumination/Rekapitulasi-SPBE` | ⚪ Not deployed | 1 Nov 2025 | ⚪ Stale |
| **Database-DiskominfoAT** | — (remote only) | — | `github.com/Niumination/Database-DiskominfoAT` | ⚪ Not deployed | 13 Okt 2025 | ⚪ Stale |
| **Automata** | — (remote only) | — | `github.com/Niumination/Automata` | ⚪ Not deployed | 8 Okt 2025 | ⚪ Stale |
| **Prakom-Surgawi** | — (remote only) | — | `github.com/Niumination/Prakom-Surgawi` | ⚪ Not deployed | 26 Sep 2025 | ⚪ Stale |
| **presensi-rekon** | `~/Desktop/zv-rea-uncen/projects/presensi-rekon` (ekosistem eksperimental, di luar root ini) | Flutter/Dart — Riverpod, Dio, flutter_secure_storage | `github.com/Niumination/presensi-rekon` 🔒 **PRIVATE** | 🟢 Local + GitHub (ter-push) | 29 Nov 2026 | 🟢 **Aktif** — Presensi ASN Aceh Tengah, rekonstruksi clean-room dari APK v1.0.0. `HEAD 23e3543`. **Dipindah 29 Nov 2026** ke root ekosistem eksperimental `zv-rea-uncen` (dimiliki Hermes agent); klon lama `presensi_rekon/` di root ini (979 MB) dihapus. **Absen via API mobile DIBLOKIR server** (`ERR_DEVICE_NOT_BOUND`, 7 kandidat device_id ditolak) → butuh reset perangkat Admin BKPSDM untuk NIP `199407272022031004`; absen harian lewat portal web (jalur Sanctum, tanpa gerbang device_id). Override lokasi/identitas berfungsi, `device_id` dipaku saat build (`9d229540-…`). 29 Nov: `flutter analyze` 0 error/0 warning, 18 test lulus, build APK sukses, repo 300→77 file. Status lengkap: `zv-rea-uncen/projects/presensi-rekon/docs/reports/2026-11-29-status-dan-rencana-pembersihan.md`. |
| **asn-admin** | `dinas/asn-admin/` | Markdown, Python, Shell, DOCX | `github.com/Niumination/asn-admin` 🔒 **PRIVATE** | ⚪ Local (agent thread 8853) | 8 Des 2026 | 🟢 **Active** — Admin ASN Diskominfo AT: format naskah dinas (Permendagri 1/2023), katalog 37 jenis naskah, PermenpanRB 6/2022 & 32/2020. Repo privat; output ASN dilarang masuk repo induk publik (`dinas/` di-gitignore root). HEAD `8f2f47a` (8 Des 18:49) — mekanisme post-commit sync ke `sites/asn-portal`.
| **GovTech Lab Aceh Tengah** | `dinas/govtechlab-aceh-tengah/` | Markdown, HTML, Python (7 skrip build), DOCX/XLSX/PDF | `github.com/Niumination/govtechlab-aceh-tengah` 🔒 **PRIVATE** | 🟢 `site/` 6 halaman siap diterbitkan ke GH Pages | 21 Nov 2026 | 🆕 **Diregistrasi 21 Nov 2026** — paket kerja **v1.0.0** pembentukan Klinik Inovasi Digital & AI Diskominfo Aceh Tengah: playbook 18 bab/24 hal, **8 naskah dinas** (Permendagri 1/2023 & Perbup 16/2024), buku kerja 7 lembar/23 aktivitas, kajian hukum ASN 13 hal, 3 showreel + poster. `check_package.py` **lolos** (41 berkas teks, 0 rahasia). Sumber: `~/Downloads/Gagasan-ASN-repo-baru.zip`. `dinas/` di-gitignore — tidak masuk repo publik. Override freeze: `D-2026-11-21-01` |

### 🤖 AI & Coding Agent Ecosystem

| Projek | Path | Stack | GitHub | Deploy | Last Push | Status |
|--------|------|-------|--------|--------|-----------|--------|
|| **Flame-ADE** | `desktop/flame-ade/` | Tauri 2, Rust, React 19, TS | `github.com/Niumination/Flame-ADE` | ⚪ Desktop app | 20 Jun 2026 | ✅ v1.3.0 |
|| **JHermUSB-portable** | `inactive-2026-09/JHermUSB-portable/` | Shell, Hermes Agent v25+v27 | `github.com/Niumination/JHermUSB-portable` 🔒 **PRIVATE · DIARSIPKAN** | 💤 Dipensiunkan 18 Sep 2026 | 10 Agu 2026 (snapshot terakhir) | 💤 **Dipensiunkan** — digantikan `niumination-restore` (kredensial sebagai ciphertext); `config/.env` dikeluarkan dari repo |
|| **Niu-Flow** | — (remote only) | Python | `github.com/Niumination/niu-flow` | ⚪ Local | 20 Jun 2026 | 🟢 **Active** — 5 commits |
|| **VirtualAssistance** | — (remote only) | TS | `github.com/Niumination/VirtualAssistance` | 🟢 Vercel | 3 Jun 2026 | ✅ Live |
|| **Joy-Connect-for-Mac** | `desktop/joy-connect-for-mac/` | Swift 5.9, macOS 13+, ADB, scrcpy | `github.com/Niumination/joy-connect-for-mac` | ⚪ macOS Desktop | 3 Aug 2026 | 🟢 **Infinix device bridge — DOX pass done** |
|| **LatticeSend** | `services/latticesend/` | Rust, Flutter, QUIC, E2EE | lokal | ⚪ Spec phase | 22 Jul 2026 | 🆕 **P2P transfer — blueprint only** |
|| **Niu-MissionControl** | `inactive-2026-10/niu-mission-control/` | Next.js 16, React 19, TypeScript 5.9, better-sqlite3, Tailwind 4, SSE, dnd-kit, vitest | `github.com:Niumination/niu-mission-control.git` | ⚪ Archived | 9 Okt 2026 | 🗄️ **DIARSIPKAN 9 Okt 2026** — digantikan oleh MIRAI Mission Control (arena.ai). Service mati (port 5200 kosong), LaunchAgent dihapus. Repo utuh di `inactive-2026-10/` + GitHub; v4.1.1 Aether Sync adalah commit terakhir (`85f9923`). Sejarah v3.0→v4.1 lengkap: audit internal 24 Sep (orkestrasi 2.5/10, "cockpit mockup") → v4.0 Aether → v4.1 Aether Sync. |
|| **MIRAI** | `mirai/` | Python 3 stdlib, launchd, MediaPipe, SQLite | `github.com/Niumination/mirai` 🟢 **PUBLIC** | 🟢 **Active — :8800 Running** | 9 Nov 2026 | 🟢 **Mission control cockpit + wiki memory — proyek inti ekosistem, pengganti niu-mission-control. LaunchAgent `com.mirai.mission-control` hidup (PID 21985 per 9 Nov 2026 21:34 WIB — berubah tiap restart), bind `127.0.0.1:8800` only, host asing 403, `/api/health` **20/20**, mac-verify 22 PASS / 0 FAIL / 3 SKIP (9 Nov 2026). `/api/traffic` FIXED (200). Cron wiki di-pin `nous/stealth/crouton-alpha` 9 Nov 2026. Roster 11 agent (1 profile + 10 persona topic dari yaml). Console showreel MAX. AGENTS.md + 4 project-curated skill di `.agents/skills/` (bukan midudev autoskills). `data/` TIDAK di-track. Adopsi arena.ai workspace #5.** |
|| **Camofox-Browser** | `tools/camofox-browser/` | Node.js >= 22, Express, camoufox-js (Firefox fork C++ anti-detection) | upstream: `github.com/jo-inc/camofox-browser` | ⚪ Local — REST :9377 | 3 Agu 2026 | 🆕 **Stealth headless browser server — bypass Cloudflare/bot detection** |
|| **Spatial Vision** | `sites/spatial-vision/` | Rust, WASM, Axum, pinch gesture | `github.com/Niumination/spatial-vision` | ⚪ Prototype — localhost:3000 | 3 Aug 2026 | 🟢 **Active — spatial launcher + app modal + dwell-to-select** |
||| **orchestrator** | `inactive-2026-10/orchestrator/` | Python | `github.com/Niumination/orchestrator` | ⚪ Archived | 24 Jun 2026 | ✅ **Pushed** |
||| **didong-code** | `desktop/didong-code/` | Electron, React 18, TypeScript, Vite, Tailwind CSS | `github.com/Niumination/didong-code` | ⚪ Desktop app | 08 Jul 2026 | 🆕 **Gayo Heritage ADE** |
||| **Ultra** | `agents/Ultra/` | Node.js, Puppeteer, Express | `github.com/Niumination/ultra-automation` | ⚪ Local | 25 Jun 2026 | ✅ **Pushed** |
| **flame-code** | — (remote only) | TS | `github.com/Niumination/flame-code` | ⚪ Not deployed | 31 Mei 2026 | ⚪ Stale |
| **free-vps** | — (remote only) | TS | `github.com/Niumination/free-vps` | ⚪ Not deployed | 29 Mei 2026 | ⚪ Stale |
| **Devs-Niu** | — (remote only) | — | `github.com/Niumination/Devs-Niu` | ⚪ Not deployed | 8 Nov 2025 | ⚪ Stale |
| **Continue-Agent** | — (remote only) | — | `github.com/Niumination/Continue-Agent` | ⚪ Not deployed | 26 Okt 2025 | ⚪ Stale |
| **HermesV-Github** | — (remote only) | — | `github.com/Niumination/HermesV-Github` | ⚪ Codespaces | 11 Jun 2026 | 🔄 Stale |
| **AgentRouter** | ❌ **Distop** | Go reverse proxy | lokal | 🔴 **Dibersihkan** | 16 Jun 2026 | ❌ Upstream tidak stabil |
| **watch-fit-ai** | `labs/watch-fit-ai/` | FastAPI gateway (VAD+ASR+TTS+router), Kotlin Android (Tile+Telecom+P2P), lite-JS ES5 jam | `github.com/Niumination/watch-fit-ai` 🟢 **PUBLIC** | 🟡 **Gateway ARSIP 10 Des 2026** (tidak running; source `~/Migration/voice-gateway`) | 24 Nov 2026 | 🟢 **Active (app repo) — gateway ARSIP 10 Des 2026; rantai suara historis terverifikasi 24 Nov 2026 (HEAD `9168ede`).** Rantai: mic HP (Infinix X6873) → `voice.abstract.biz.id` → ASR Groq → agent OMB (`openmausbot`, bot ZB) → TTS piper (`id_ID`, news medium) → WAV ±450 KB → P2P Wear Engine → Watch Fit 5. Dari Mac: HTTP 200, header `x-transcript-in`/`x-transcript-out` terisi, WAV 450.324 B / 14,07 dtk / 16 kHz mono, latensi 11,5 dtk. Sisa: pemutaran audio di speaker jam (butuh build HAP `watch-lite/` + debug certificate Huawei) — **UNCHECKED**; `sendFileToWatch` — **UNCHECKED**; `@system.audio` butuh bundle masuk *control list* layanan musik Huawei (mekanisme tidak terdokumentasi) — **UNCHECKED**. Agent produksi historis = `omb` (gateway arsip); OpenCode VPS v2.1.4 (`127.0.0.1:49374`) tidak dipakai lagi. Device terdaftar: `and-5ddb4c9f`, `and-78ed6a33`, `and-zbvela-4277`. Override freeze: `D-2026-1122-02` |

### 🌐 Web Apps & Personal Tools

| Projek | Path | Stack | GitHub | Deploy | Last Push | Status |
|--------|------|-------|--------|--------|-----------|--------|
|| **arch-web-dashboard** | `apps/arch-web-dashboard/` 🏭 | Next.js 14, React 18, TypeScript, Tailwind | `github.com/Niumination/arch-web-dashboard` | 🟢 GitHub | 22 Jun 2026 | ✅ v1.0.0 — **apps/ 🏭** |
||| **mac-web-dashboard** | `apps/mac-web-dashboard/` 🏭 | Next.js 14, React 18, TypeScript, Tailwind | `github.com/Niumination/mac-web-dashboard` | 🟢 GitHub | 11 Jul 2026 | ✅ v1.1.0 — **+AI Workspace (6 tabs)** |
||| **CC.Switch** | `apps/cc-switch/` 🏭 | Tauri 2, React, Rust, multi-CLI switcher | `github.com/Niumination/cc-switch` | 🟢 GitHub | 20 Jul 2026 | ✅ v3.17.0 — **release DMG ready** |
|| **AI-First-OS**
| **Niumination** (Profile) | `agents/profile/` | README, config, scripts | `github.com/Niumination/Niumination` | 🟢 GitHub | 22 Sep 2026 | ✅ **GitHub Profile** — HEAD `68c7577` (22 Sep): cc-acehtengah hiatus/pindah ke sapa-ai, repo archived+private |
|| **niu-vermilion** | `apps/niu-vermilion/` 🏭 | Next.js 16, React 19, Supabase, TipTap | `github.com/Niumination/Niu-Vermilion` | 🟢 Vercel | 29 Jul 2026 | ✅ **+Modul Indikator page, seeded ecosystem data** |
||| **niu-cast** | `services/niu-cast/` | Python 3, ADB mac-connect | `github.com/Niumination/niu-cast` | ⚪ macOS Desktop | 20 Jul 2026 | ✅ v3.6.0 — Mac Connect Bridge |
|| **cc-acehtengah** | ~~`services/cc-acehtengah/`~~ | Next.js 16, Supabase | `github.com/Niumination/cc-acehtengah` | 💤 **Hiatus — folder lokal dihapus** | 21 Sep 2026 | 💤 **Pindah ke `sapa-ai` (permintaan client)** — backup 75 MB diarsipkan ke **`vault/_arsip-sensitif/cc-acehtengah-2026-09-21/`** (656 berkas, SHA-256, chmod 600/700); repo arsip privat terpisah `github.com/Niumination/arsip-sensitif` (private + archived, branch `main` saja); restore lihat `docs/reports/HIATUS-CC-ACEHTENGAH-2026-09-21.md` |
||| **sapa-ai** | `services/sapa-ai/` 🔧 | Next.js 16, TypeScript, AI (`deepseek-v4.1-flash` via OpenCode Go), SPLP gateway, tanpa DB/auth | `github.com/Niumination/sapa-ai` — **PUBLIK** (branch `dev`) | 🟢 **Live + dev siap** | 1 Okt 2026 | 🔀 **Dev 0.2.0-dev lengkap** — patch arena `0054`–`0067` (14) terpasang, `dev` `e2f736a` (70 komit di atas `main`; tag `v0.2.0-dev` = `052f2f0`), pohon `2b8d13500e7a` sinkron lokal↔remote. Gerbang: **794 uji/48 berkas**, `tsc` 0, uji terima **exit 0**, eval **120/120** dua mode, a11y **11 rute** (9/9 sabotase, 25/25 kontras), OWASP **10 vektor 0 PATUH**. Produksi `main` `ff00eb8` (0.1.0) 🟢 hidup — AI ON, 2.081 record. **`main` tak tersentuh** (promosi = keputusan pemilik). Backlog aktif: **7 butir** (P8 P12 P13 P14 P15 P16 FR-13/14) → `services/sapa-ai/docs/usulan-ai-tingkat-lanjut/37-BACKLOG-TAHAP-BERIKUTNYA.md` |
|| **niu-dash-fullstack** | `sites/niu-dash-fullstack/` | Next.js 16, React 19, Prisma 7, TanStack Query | `github.com/Niumination/niu-dash-fullstack` | ⚪ Local | 13 Jul 2026 | ⏸️ **Paused** (Vercel 503) |
||| **Niu-OSS-Dashboard** | `sites/niu-oss-dashboard/` | Next.js 16.3.5, React 19.2.8, TS 7, Tailwind 3.4, R3F, Vitest 5 | `github.com/Niumination/Niu-OSS-Dashboard` | 🟢 Vercel — **✅ LIVE** (domain `niumination.web.id` Verified, 206 halaman SSG, 52 unit + 12 E2E lulus) | 29 Des 2026 | 🆕 **Landing + dashboard OSS 100 entri snapshot (33 fork/53 archived), API publik v1, PWA, i18n id/en — 14 commit; domain live; audit 2026.5 + BreadcrumbList + next/image avatar** |
|| **asn-portal** | `sites/asn-portal/` | HTML/CSS/JS statis (deploy CLI, bukan repo GitHub) | — | 🟢 Vercel — `asn.abstract.biz.id` | 08 Des 2026 | 🟢 **Active** — portal pekerjaan ASN; auto-sync dari `dinas/asn-admin` via post-commit hook (pekerjaan, agenda, skor PEMDI, bahan dokumen). DNS A `76.76.21.21` DNS-only di Cloudflare |
|| **qurananak-privasi** | — (remote only) | HTML statis | — | 🟢 Vercel — `qurananak-privasi.vercel.app` | 16 Des 2026 | 🟢 **Active** — halaman statis "QuranAnak — Kebijakan Privasi" (bahasa Indonesia); belum ada folder lokal di root ini |
|| **niu-dash** | `apps/niu-dash/` 🏭 | HTML/CSS/JS Vanilla | `github.com/Niumination/niu-dash` | 🟢 GH Pages — v2.16.8 | 22 Jun 2026 | 🟢 **Audit 27/27 ✅** |
||| **niumination-workspace** | `labs/niumination-workspace/` | Next.js 16, Prisma, Three.js, TanStack Query | `github.com/Niumination/niumination-workspace` | ⚪ Local | 24 Jun 2026 | ✅ **4 commits — pushed** |
|| **niu-kanban-dash** | `sites/niu-kanban-dash/` | React 19, Vite, Tailwind v4 | `github.com/Niumination/niu-kanban-dash` | localhost:5199 | 24 Jun 2026 | ✅ **Pushed** |
|| **maze-3d** | `labs/maze-3d/` | HTML, JS | `github.com/Niumination/Maze-3D-Game---Web-Based` | 🟢 GH Pages | 21 Mei 2026 | ✅ Live |
|| **eKinerja-AfrizalMunthe** | `labs/eKinerja-AfrizalMunthe/` | Dokumen (DOCX/PDF/TXT) | `github.com/Niumination/eKinerja-AfrizalMunthe` | 🔒 Private | 6 Agu 2026 | 🆕 **Bukti dukung eKinerja Sem 1 2026 — SKP/DEKP/PAK** |
| **chain-forge-kit** | `labs/chain-forge-kit/` | TypeScript, OpenCode V2 plugin API, depth engine, setup scripts | `github.com/Niumination/chain-forge-kit` 🔒 **PRIVATE** | ⚪ Local (tracking) | 27 Nov 2026 | 🆕 **Diregistrasi 28 Nov 2026** — plugin kit OpenCode untuk rantai instruction-depth, hook `Plugin.define`, dan setup script Hermes/DeepSeek. HEAD `7f49442` (fix plugin V2: object export dengan id+setup, session hooks, part-array content). Disimpan di ekosistem untuk tracking; isi repo tidak diubah saat registrasi. |
| **strata-kaggle** | `labs/strata-kaggle/` | Python, Jupyter, Kaggle CLI | `github.com/Niumination/strata-kaggle` 🟢 **PUBLIC** | Local + GitHub | 29 Nov 2026 | **Diregistrasi 29 Nov 2026** dari temuan up-eco — launcher GPU Kaggle T4 untuk model Strata, HEAD `895262c`. Status LIVE 25 Nov via tunnel `arbitrage-model.abstract.biz.id`. Isi repo tidak diubah saat registrasi. |
|| **MATA-AIHackFest2026** | `labs/mata-aihackfest-2026/` | Python 3, SQLite, Hermes Agent, systemd | `github.com/Niumination/mata-aihackfest-2026` | ⚪ Local (VPS kompetisi) | 13 Sep 2026 | 🟢 **Watchdog akuntabilitas pengadaan — AI HackFest Batch 3 (11–15 Sep) — labs/ 🆕** |
|| **MATA-Watchdog-Pi** | `apps/pi-app-studio-mata/` | HTML/CSS/JS (Pi Browser), Node.js Express, Pi SDK + Pi Payments | `github.com/Niumination/mata-watchdog-pi` (web/) | ⚪ Pi App Studio — Testnet | 16 Sep 2026 | 🟢 **MATA Watchdog untuk Pi Network (Pi App Studio AI Beta) — apps/ 🆕** |
|| **aihackfest-mata-media** | `labs/mata-aihackfest-2026/assets/media/` (submodule) | Git LFS | `github.com/Niumination/aihackfest-mata-media` 🔒 **PRIVATE** | ⚪ Submodule MATA | 13 Sep 2026 | 🆕 **Submodule media (video final, screenshot, audio) — submit 15 Sep** |
|| **x-downloader** | `desktop/x-downloader/` | Tauri 2 (Rust) + Vite 5 + React 18 + Three.js 3D orb | `github.com/Niumination/x-downloader` | 🟢 GitHub | 06 Jul 2026 | ✅ **v2.0.0 — DMG release** |
| **niu-private** | — (remote only) | TS | `github.com/Niumination/niu-private` | 🟢 GH Pages | 8 Jun 2026 | ✅ Live |
|| **ai-file-manager-android** | `apps/ai-file-manager-android/` 🏭 | Android (Kotlin, Jetpack Compose, Gradle), Google Gemini | `github.com/Niumination/ai-file-organizer-android` | 🟢 GitHub | 23 Jun 2026 | ✅ **apps/ 🏭** |
||| **Mobile-Harness** | ~~`apps/Mobile-Harness/`~~ | ~~Android (Kotlin, Jetpack Compose), PRoot Linux, Claude Code CLI~~ | ~~`github.com/Niumination/Mobile-Harness`~~ | 🔴 **Dihapus permanen 24 Sep 2026** — integrasi Hermes tidak tercapai | 08 Sep 2026 | ❌ Dihapus permanen — lihat `docs/reports/HAPUS-PERMANEN-MOBILE-HARNESS-2026-09-24.md` |
||| **kune-ya.com** | `apps/kune-ya.com/` 🏭 | TS, Next.js 15 | `github.com/Niumination/kune-ya.com` | 🟢 Vercel | 29 Jul 2026 | ✅ **apps/ 🏭** |
| **Niu-Startpage** | — (remote only) | HTML, CSS | `github.com/Niumination/Niu-Startpage` | 🟢 GH Pages | 22 Okt 2025 | ✅ Live |
| **NiuHomePage** (fork) | — (remote only) | CSS | `github.com/Niumination/NiuHomePage` | 🟢 GH Pages | 13 Okt 2025 | ✅ Live |
| **zaryu.startpage** (fork) | — (remote only) | JS | `github.com/Niumination/zaryu.startpage` | 🟢 GH Pages | 13 Okt 2025 | ✅ Live |
| **Niu-Cyber-Search-Engine** | — (remote only) | TS | `github.com/Niumination/Niu-Cyber-Search-Engine` | 🔴 Vercel 404 | 22 Okt 2025 | ❌ Down |
| **Kelas Niumination** | `sites/kelas/` | Next.js 16, TypeScript, Tailwind v4, Supabase, Midtrans, MDX, Sonner (toast) | `github.com/Niumination/kelas` 🔒 **PRIVATE** | 🟢 Live — `kelas-hazel.vercel.app` + `kelas.niumination.web.id` | 16 Nov 2026 | 🆕 **Platform kelas gratis+berbayar — "AI Agent Self-Host" — 6 modul/22 pelajaran/19.578 kata MDX. Early bird Rp 99.000. Repo private (materi berbayar di content/) dibuat 10 Okt 2026, CI hijau (run 38037209046, 44s). Fase 0 verifikasi hijau (npm ci/verifikasi/build exit 0, 39 uji). Supabase project `kelas-niumination` + 6 migrasi live (T-01/T-02 selesai 11 Okt). T-03 (OAuth), T-04 (Midtrans), T-17 (SMTP) pending. **16 Nov 2026: toast via Sonner** (dipilih lewat skill `pick-ui-library`) — `<Toaster/>` di root layout, `toast.error()` di `FormMasuk`, token Sonner dipetakan ke design token; commit `b966ca3`, deploy produksi terverifikasi (SHA deploy cocok, bundle + CSS live mengandung Sonner)** |

### 🖥️ Linux Desktop / Dotfiles (Arch Hyprland)

~25 repositori fork — tidak ada yang ter-clone lokal.

| Projek | GitHub | Deskripsi | Last Push |
|--------|--------|-----------|-----------|
| **dotfiles** | `github.com/Niumination/dotfiles` | 1.6MB — main Arch dotfiles | 17 Des 2024 |
| **Zaryu-HyDE** (fork) | `github.com/Niumination/Zaryu-HyDE` | 1.3GB — rework hyprdots | 17 Jun 2025 |
| **RyuDE** | `github.com/Niumination/RyuDE` | C++ — personal DE | 28 Mei 2025 |
| **hyprnix** | `github.com/Niumination/hyprnix` | NixOS/Hyprland config | 24 Feb 2025 |
| **agsv1-hyprpanel** | `github.com/Niumination/agsv1-hyprpanel` | TS — AGSv1 panel | 9 Jan 2025 |
| **(+ ~20 fork lain)** | — | hyprfloat, Windots, dll | — |

### 🧪 Riset Window Manager — labs/ (proyek asli, bukan fork)

| Projek | Path | Stack | GitHub | Status |
|--------|------|-------|--------|--------|
| **hypr-rust** | `labs/hypr-rust/` | Rust workspace — `crates/layout-core` (geometry + layout deterministik, tanpa OS deps) | `github.com/Niumination/hypr-rust` 🟢 **PUBLIC** | 🆕 **Registered 17 Okt 2026** — riset tiling WM/controller untuk **Windows 11 x64 & Intel macOS Ventura 13+** (bukan port Wayland compositor). Kondisi awal: dokumentasi lengkap (PRD, ARCHITECTURE, ROADMAP, QUALITY, RESEARCH-PLAN, PLATFORM-SPIKES, ADR×3, AGENT-HANDOFF/WORKFLOW) + scaffold layout-core; `cargo fmt/clippy/test` **belum pernah dijalankan** (menunggu CI/mesin dev — per README repo). Override freeze D-1013-05: keputusan `D-2026-1017-01` (`docs/DECISIONS.md`) |
| **hermes-showreel-engine** | `labs/hermes-showreel-engine/` | Python — Playwright/Chromium, imageio-ffmpeg, numpy, pillow; `spec.json` → MP4 + poster | `github.com/Niumination/hermes-showreel-engine` 🔒 **PRIVATE** | ⚪ CLI + MCP (`hermes/`: MCP server, `tools.json`, `runner.py`, `skill.md`) | 21 Nov 2026 | 🆕 **Diregistrasi 21 Nov 2026** — mesin showreel deterministik: satu `spec.json` menghasilkan video vertikal/horizontal + soundtrack sintetis + poster + QA otomatis, tanpa After Effects/langganan. 27 uji (`numpy`/`playwright` belum terpasang di Mac — **belum dijalankan**). Menjadi sumber media `govtechlab-aceh-tengah`. Sumber: `~/Downloads/Gagasan-ASN-repo-baru.zip` |

### 📚 Knowledge & Notes

| Projek | Path | GitHub | Deskripsi |
|--------|------|--------|-----------|
|| **brain** | `brain/` | lokal | Obsidian vault — catatan harian, knowledge base |
|| **vault** | `vault/` | lokal | 🔐 **Personal Inventory** — API keys, credentials — **RAHASIA** |
|| **archive** | `archive/` | lokal | Arsip proyek lama |
|| **labs** | `labs/` | lokal | Lab eksperimen |
|| **dotfiles** | `dotfiles/` | lokal | Terminal dotfiles (standalone repo) |
| **Folder Icons** | `.folder-icons/` | lokal | 🖼️ Custom Finder icons (PNG + @2x) — 16 folder root, untuk tampilan Finder, tidak di-track git |

### 🚚 Delivery Service

| Projek | Path | Deskripsi |
|--------|------|-----------|
| **TEDEO-Kanban** | `sites/tedeo-kanban/` | Kanban board untuk TEDEO — ✅ Vercel deployed |

---

### 🎬 Konten Kreator (Kreator)

| Projek | Path | Stack | GitHub | Deploy | Last Push | Status |
|--------|------|-------|--------|--------|-----------|--------|
| **ZARYU ABSTRACT STUDIO** | `apps/abstract-studio/` 🔒 | Mode A tanpa GPU — HyperFrames, FFmpeg, Gemini TTS | `github.com/Niumination/abstract-studio` (privat) | ⚪ Lokal — manual, tanpa Postiz | 21 Sep 2026 | 🆕 **Rumah produksi Kreator** — repo PERTAMA ekosistem yang memakai **Git LFS**; pilar terkancing 4→2→3 |

**Catatan:** satu proyek = satu folder `project/<slug>/` (one-home rule). Video
final di `project/<slug>/output/` adalah *source of truth*; `~/Movies/` hanya
tujuan unggah. Repo ini sengaja TIDAK memuat skill Hermes studio — milik skill
bank pusat `skills/content/`. Aturan lengkap di `apps/abstract-studio/AGENTS.md`.

### 🛟 Backup & Disaster Recovery

| Projek | Path | Deskripsi | GitHub | Status |
|--------|------|-----------|--------|--------|
| **niumination-restore** | `apps/niumination-restore/` 🔒 | Restore penuh (Hermes + kredensial + data ekosistem) ke device baru dari GitHub — 3 lapis terenkripsi, tanpa disk eksternal | `github.com/Niumination/niumination-restore` (privat) | ✅ **Drill macOS 20/20** — Windows/Arch belum divalidasi |
| **Sisi BUILD DR** | `scripts/dr-restore/` | Membangun snapshot dari device hidup: kredensial, L2 (gitignored), template layanan, L1 Hermes → Release, plus `sync-all.sh` & `drill.sh` | (bagian ekosistem) | 🟢 Aktif |
| **JHermUSB-portable** | `inactive-2026-09/JHermUSB-portable/` 🔒 | 💤 **DIPENSIUNKAN 18 Sep 2026** — Backup Hermes portable (USB); digantikan `niumination-restore` (kredensial sebagai ciphertext). Repo GitHub **diarsipkan (read-only)**, `config/.env` dikeluarkan dari repo (commit `d7f5703`) | `github.com/Niumination/JHermUSB-portable` | 🟡 snapshot terakhir 10 Agu 2026 |

**Catatan:** repo restore adalah **snapshot**, bukan sinkronisasi hidup — ia hanya berubah saat `bash scripts/dr-restore/sync-all.sh` dijalankan di device hidup. Mekanisme lengkap: `apps/niumination-restore/docs/UPDATE.md`.

### 📦 Status Clone Lokal — Diperbarui 8 Des 2026

Sweep storage 8 Des 2026 (gerbang: bersih + ter-push penuh + tak ada stash +
nol berkas ignored non-standar, baru boleh hapus lokal). Semua proyek di
bawah ini **tetap ada utuh di GitHub** — yang berubah hanya clone lokal.
Detail: `docs/reports/ECOSYSTEM-STORAGE-AUDIT-2026-12-08.md`.

- **Dihapus lokal (18):** remotion-studio, niuterm, niumination-restore,
  eKinerja-AfrizalMunthe, spatial-vision, uacc, x-downloader, latticesend,
  didong-code, maze-3d, ai-first-os, pdf-inspector, hermes-showreel-engine,
  deepweb-ops, chain-forge-kit, strata-kaggle, landing-web-id,
  kopi-aceh-app-android — clone ulang kapan pun dari GitHub
- **Dipindah ke staging `~/Backups/ecosystem-evakuasi-2026-12-08/` (3,7 GB):**
  19 repo (berisi `.env` asli / commit belum push / data lokal — daftar per
  repo di laporan audit) + submodule niu-mission-control (gitlink dicabut
  dari root) + 5 folder polos (archive/backup, media-lib, Belum disentuh,
  archive/labs, sandbox/ui-sdk)
- **Tetap lokal:** seluruh proyek aktif (sapa-ai, kelas, niu-oss-dashboard,
  mirai, edu-content, asn-admin, dotfiles, brain, wiki, agents/profile,
  govtechlab, watch-fit-ai, niu-cast, abstract-studio, hypr-rust,
  mata-aihackfest) — daftar lengkap di laporan audit

---
