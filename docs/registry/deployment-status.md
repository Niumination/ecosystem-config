## Custom Domains (idwebhost.com)

| Domain | Status | Last Verified | Catatan |
|--------|--------|---------------|---------|
| `niumination.web.id` | ✅ **LIVE — 200 (28 Okt 2026, dipulihkan)** · ⚠️ **NS mismatch**: resolver publik → Vercel, dashboard idwebhost → NS idwebhost | 28 Okt 2026 | Dipulihkan: `niu-oss` dihapus dari Vercel pagi ini (→404), **dibuat ulang sebagai proyek baru `niu-oss-dashboard`** (linked repo `Niumination/Niu-OSS-Dashboard`, auto-deploy `main` aktif, domain `niumination.web.id` verified apex+www 200). ✅ Data GitHub **live: true, source: github-api** (classic PAT shared dari `~/.hermes/.env`, `GH_TOKEN`). Secret Midtrans/Stripe/TRTC/CS masih belum dipasang. Dulunya Niu-OSS-Dashboard |
| `mata.niumination.web.id` | ✅ Existing (Cloudflare) | 21 Sep 2026 | |
| `abstract.biz.id` | 🔴 **DNS REFUSED** — semua nameserver mati | 8 Okt 2026 | Tidak bisa diresolve. Perlu perbaikan NS/registrar sebelum bisa dipakai. ⚠️ **USANG 24 Nov 2026:** zona kini diarahkan lewat Cloudflare Tunnel remote-managed (dikelola Composio) dan subdomain `*.abstract.biz.id` aktif — mis. `voice.abstract.biz.id`, `zbmaus.abstract.biz.id`. Klaim "nameserver mati" tidak lagi berlaku; baris ini sengaja dipertahankan sebagai penanggalan lama |
| `kelas.niumination.web.id` | 🟢 **LIVE** — HTTPS 200, Supabase + **7** migrasi, OAuth aktif, sertifikat terverifikasi, patch arena #1+#2 ter-deploy | 12 Okt 2026 | T-01/T-02/T-03/T-13 selesai. Repo tetap PUBLIK (keputusan pemilik 12 Okt — belum disebar). Sisa: T-04 (Midtrans), T-08 (Ollama), T-17 (Resend SMTP), T-18 (uji visual), T-19 (uji Google di browser) |
| `kune-ya.com` | 🔴 **DNS NXDOMAIN** | 8 Okt 2026 | Domain tidak terdaftar/expired. Cek registrar |

---

## Domain Allocation Plan

### niumination.web.id — Stable Hub

| Subdomain | Target | Status |
|-----------|--------|--------|
|| `niumination.web.id` | Landing page (link ke semua proyek) | 🟢 **LIVE (200, 28 Okt 2026)** — dipulihkan via proyek baru `niu-oss-dashboard`. Dulu 404 |
|| `mata.niumination.web.id` | MATA Watchdog | ✅ Existing (Cloudflare) |
| `dash.niumination.web.id` | Deployment status / monitoring | 🔴 Planned |
| `docs.niumination.web.id` | Dokumentasi ekosistem | 🔴 Planned |

### abstract.biz.id — Experimental Sandbox

| Subdomain | Target | Status |
|-----------|--------|--------|
| `abstract.biz.id` | Pi Network App Studio aggregator | 🔴 Planned |
| `agents.abstract.biz.id` | A2A agent registry / directory | 🔴 Planned |
| `api.abstract.biz.id` | API gateway (microservices) | 🔴 Planned |
| `lab.abstract.biz.id` | Playground / experimental UI | 🔴 Planned |
| `asn.abstract.biz.id` | Portal ASN (pekerjaan ASN, auto-update dari asn-admin) | ✅ LIVE (Vercel, 8 Des 2026) |

---

## Deployment Status

### 🟢 Vercel — 13 Live, 8 Paused, 1 Never Deployed, 1 Auth-Gated, 2×404 (25 proyek)

> ✅ **Verifikasi ulang 8 Des 2026** — `vercel project ls` 2 halaman = **24 proyek** + probe HTTP tiap hostname: **12 LIVE** (200/307), 8 PAUSED (body `DEPLOYMENT_PAUSED`), 1 auth-gated (302 SSO), 2×404 (`truthtrail`, `truthtrail-mcp` — proyek baru, production 404), 1 never deployed (`niutui`, tanpa production URL). Perubahan vs 21 Nov: **baru `asn-portal`** (live di `asn.abstract.biz.id`, deploy CLI dari `sites/asn-portal/`), `site`/`edu.niumination.web.id` hidup kembali (21 Nov DNS mati → kini 200), `niu-private` kini terdaftar di `project ls` (21 Nov masih ghost), `townhall-scribe-ember` kini tercatat (sebelumnya lolos dari tabel).
> **Verifikasi 21 Nov 2026** via `vercel project ls` (scope `archk4lis-projects`, 20 proyek) + probe HTTP ke tiap hostname (up-eco 21 Nov 21:33). Status **PAUSED** dikonfirmasi dari body respons `DEPLOYMENT_PAUSED`, bukan dari kode 503 saja.
> Perubahan vs 20 Nov: `tedeo-web` paused→live (200), `tedo-web` proyek baru (302); total 19 → 20 proyek.
> ⚠️ Seksi ini tadinya mengklaim "5 Live" dengan `kms-spbe` + `virtual-assistance` HTTP 200 — **keduanya salah**: `kms-spbe` tidak ada di akun Vercel (DNS mati, HTTP 000), dan `virtual-assistance` hostname sebenarnya `virtual-assistance-pi` yang ternyata **PAUSED**.
> ⚠️ **8 Okt 2026:** `kms-spbe` dan `niu-cyber-search-engine` **tidak lagi muncul** di `vercel project ls` (13 proyek, sebelumnya 15 dengan keduanya). Keduanya tidak bisa diverifikasi — dihapus dari tabel di bawah, bukan dianggap live.
> ⚠️ **28 Okt 2026:** `niu-oss` **tidak lagi muncul** di `vercel project ls` (13 proyek, sebelumnya 14 dengan niu-oss). Dulu ✅ 200 LIVE (verifikasi 8 Okt); `niumination.web.id` + `www` kini **HTTP 404** (terprobe 28 Okt). Dihapus dari tabel live, bukan dianggap live. **`kelas`** (`kelas-hazel.vercel.app`, 200) dikonfirmasi LIVE dan **ditambahkan** ke tabel — sebelumnya terlewat dari doc ini (sudah ada di BACKLOG).
> ✅ **28 Okt 2026 sore — DIPULIHKAN:** `niu-oss` **dibuat ulang sebagai proyek baru `niu-oss-dashboard`** (linked repo `Niumination/Niu-OSS-Dashboard`, auto-deploy `main` aktif). Domain `niumination.web.id` re-verified (attached+verified), apex+www kembali **200**. Catatan: build env-less → data GitHub **fallback snapshot**; secret produksi (GITHUB_TOKEN/Midtrans/Stripe/TRTC/CS) **belum** dikembalikan ke proyek baru.

> ✅ **Re-probe 29 Des 2026 — sumber kebenaran terkini.** `vercel project ls --all` (scope `archk4lis-projects`) = **25 proyek**; `curl` per hostname → **13 LIVE** (200/307), **8 PAUSED** (body `DEPLOYMENT_PAUSED`, HTTP 503), **1 auth-gated** (302 Vercel SSO), **2×404** (`truthtrail`, `truthtrail-mcp`), **1 never deployed** (`niutui`, tanpa production URL). Total 13+8+1+2+1 = **25**.
> **Temuan reconcile vs up-eco (22 proyek + 4 ghost):** 4 "ghost" (`cc-acehtengah`, `kune-ya-com`, `landing-beige-theta`, `niu-private`) **bukan proyek hilang** — semuanya ada di baris 21–25 `--all`, status `Paused`, di-update 2026-09-18. `vercel project ls` **default hanya menampilkan 20 baris** lalu "Next page"; baris terakhir halaman 1 = `niu-vermilion`. Halaman 2 (`--next=1791269159119`) = `cc-acehtengah`, `kune-ya-com`, `landing`, `niutui`, `niu-private`. up-eco ter-paginasi. Angka up-eco: 13 live cocok; 4 paused (padanan 4 dari 8 yang dihalangi halaman 1) + 0 never (padanan `niutui` yang lolos) + 5 other. Setelah koreksi: 13 live + 8 paused + 0 never (up-eco) + 1 never (`niutui`) + 1 auth-gated (`tedo-web`) + 2×404 = 25. Tidak ada row yang dihapus.
> **Baru:** `qurananak-privasi` (`qurananak-privasi.vercel.app`, updated 16 Des 2026) → **200 LIVE**, belum ada di BACKLOG/Project Catalog.
> **Kolom Last Verified 8 Des 2026** di bawah = status asli saat itu; hasil re-probe 29 Des 2026: tidak ada status yang berubah kecuali penambahan `qurananak-privasi`. Semua 25 baris di bawah tetap valid 29 Des 2026.
>
> #### Kategori per proyek — 29 Des 2026
>
> | Kategori | Jumlah | Proyek |
> |---------|:------:|-------|
> | 🟢 Live (200/307) | 13 | `niu-oss-dashboard`, `qurananak-privasi`, `asn-portal`, `mira-humanoid-niu`, `niu-humanoid`, `townhall-scribe-ember`, `tedeo-web`, `kelas`, `dao-playables`, `site`, `zbmaus-humanoid`, `zb-humanoid`, `sapa-ai` (307) |
> | ⏸️ Paused (503 `DEPLOYMENT_PAUSED`) | 8 | `pemdi-aceh-tengah`, `niu-dash-fullstack`, `niu-vermilion`, `cc-acehtengah`, `kune-ya-com`, `landing`, `virtual-assistance`, `niu-private` |
> | 🔒 Auth-gated (302 SSO, bukan down) | 1 | `tedo-web` |
> | 🔴 404 production | 2 | `truthtrail`, `truthtrail-mcp` |
> | ⚪ Never deployed (tanpa production URL) | 1 | `niutui` |
> | 👻 "Ghost" — label klasifikasi, bukan kategori tambahan | 4 | `cc-acehtengah`, `kune-ya-com`, `landing`, `niu-private` — semuanya sudah dihitung di 8 PAUSED; hanya tak muncul di halaman 1 `vercel project ls` |
> | 🌐 Unreachable / 404 DNS | 0 | — |
> | **Total** | **25** | 13 + 8 + 1 + 2 + 1 |
>
> | Proyek | Hostname | Status | Last Verified | Catatan |
|--------|----------|--------|---------------|---------|
| `asn-portal` | `asn.abstract.biz.id` | ✅ **200 LIVE** | 8 Des 2026 | **Proyek baru 8 Des 2026** — portal pekerjaan ASN (folder `sites/asn-portal/`, deploy CLI, bukan repo GitHub). Auto-sync dari `dinas/asn-admin` via post-commit hook (pekerjaan, agenda, skor PEMDI, bahan dokumen). DNS: A `76.76.21.21` DNS-only di Cloudflare |
| `niu-oss-dashboard` | `niumination.web.id` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200. Dibuat ulang 28 Okt 2026 (linked repo `Niumination/Niu-OSS-Dashboard`, auto-deploy `main`). Secret produksi (GITHUB_TOKEN/Midtrans/Stripe/TRTC/CS) **belum** dikembalikan ke proyek baru |
| `niu-humanoid` | `niu-humanoid.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `mira-humanoid-niu` | `mira-humanoid-niu.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `dao-playables` | `dao-playables.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `zbmaus-humanoid` | `zbmaus-humanoid.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `zb-humanoid` | `zb-humanoid.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `kelas` | `kelas-hazel.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200. Custom domain `kelas.niumination.web.id` juga LIVE (HTTPS 200, Supabase + OAuth) |
| `sapa-ai` | `sapa-smart-ai.vercel.app` | ✅ **307 LIVE (redirect)** | 8 Des 2026 | Probe 8 Des ✅ 307 redirect ke `/dashboard`. Produksi tetap 0.1.0. Repo **PUBLIK** — jangan masukkan data tak boleh dipublikasikan |
| `tedeo-web` | `tedeo-web.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200 |
| `townhall-scribe-ember` | `townhall-scribe-ember.vercel.app` | ✅ **200 LIVE** | 8 Des 2026 | Probe 8 Des ✅ 200. Baru tercatat di tabel ini 8 Des (sebelumnya lolos) |
| `site` | `edu.niumination.web.id` | ✅ **200 LIVE** | 8 Des 2026 | **Hidup kembali** — 21 Nov DNS mati/000, probe 8 Des ✅ 200 |
| `qurananak-privasi` | `qurananak-privasi.vercel.app` | ✅ **200 LIVE** | 29 Des 2026 | **Baru dicatat 29 Des 2026** (updated 16 Des 2026) — belum ada di BACKLOG/Project Catalog. Probe 29 Des ✅ 200, halaman "QuranAnak — Kebijakan Privasi" (statis, bahasa Indonesia) |
| `tedo-web` | `tedo-web-archk4lis-projects.vercel.app` | ⚠️ **302 (auth-gated)** | 8 Des 2026 | Probe 8 Des = 302 (Vercel SSO). Tetap live di balik auth |
| `pemdi-aceh-tengah` | `pemdi-aceh-tengah.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED. PemdiAcehTengah — 52 OPD SSG, 67 pages, CMS admin aktif · Patch 8–22 · 59 tes |
| `kune-ya-com` | `kune-ya-com.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED. ⚠️ Domain kustom `kune-ya.com` **DNS NXDOMAIN** (8 Okt 2026) |
| `cc-acehtengah` | `cc-acehtengah.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED. Sesuai hiatus 21 Sep 2026 — produksi di-pause pemilik |
| `niu-vermilion` | `niu-vermilion-archk4lis-projects.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED |
| `niu-dash-fullstack` | `niu-dash-fullstack-archk4lis-projects.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED |
| `virtual-assistance` | `virtual-assistance-pi.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED. ⚠️ Hostname tanpa `-pi` tidak pernah ada |
| `landing` | `landing-beige-theta.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED |
| `niu-private` | `niu-private.vercel.app` | ⏸️ **PAUSED** (503) | 8 Des 2026 | Probe 8 Des = 503 DEPLOYMENT_PAUSED. **Kini terdaftar** di `vercel project ls` (21 Nov masih ghost tak terdaftar). Situs tetap live via GitHub Pages (`niumination.github.io/niu-private`) |
| `truthtrail` | `truthtrail.vercel.app` | 🔴 **404** | 8 Des 2026 | Proyek baru (updated <1 hari sebelum probe) — production 404 |
| `truthtrail-mcp` | `truthtrail-mcp.vercel.app` | 🔴 **404** | 8 Des 2026 | Proyek baru (updated <1 hari sebelum probe) — production 404 |
| `niutui` | — | ⚪ **Never deployed** | 8 Des 2026 | Tidak ada production URL |

#### 📌 Catatan keputusan — `docs/references/akun-login.md` (26 Sep 2026)

`docs/references/akun-login.md` ada di repo **PUBLIK** `Niumination/ecosystem-config` sejak commit `bbd01ae` (init, ±2 bulan). Isinya **tidak memuat nilai API key** — hanya catatan status rotasi. Yang ada:

- Kredensial seed TEDEO (nomor HP + `admin123`) — baris 14
- Catatan `OPENAI_API_KEY` belum dirotasi

**Keputusan pemilik 26 Sep 2026: tidak perlu rotasi sekarang, cukup pause Vercel.** ⚠️ **Update 21 Nov 2026: `tedeo-web` kini LIVE (200) — bukan PAUSED lagi. Endpoint login kembali terekspos; kredensial seed TEDEO di `docs/references/akun-login.md` (repo PUBLIK `Niumination/ecosystem-config`, commit `bbd01ae`) masih terbaca di riwayat git. Rotasi kredensial sekarang WAJIB sebelum login dipakai, atau pause ulang deployment.** Nilai kredensial **tidak** dihapus dari riwayat git (perbaikan butuh `git filter-repo` + force-push + klon ulang semua pihak).

**Sisa risiko (diterima pemilik):** kredensial tetap terbaca di arsip git publik. Selama deployment paused, risiko praktisnya rendah. Kalau proyek di-unpause, **harus** rotasi dulu.

### 🟢 GitHub Pages (8 Live, 3 Broken)

> **Verifikasi 8 Okt 2026; probe ulang 8 Des 2026** — per-status: 8 URL membalas 301 (redirect canonical ke konten live), 3 URL 404.

| URL | Status | Last Verified | Catatan |
|-----|--------|---------------|---------|
| `niumination.github.io/Niu-LKH` | ✅ v3.2.0 (Merged PR #1 + Fix toLocalISODate) | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/niu-dash` | ✅ **LIVE (diperbaiki)** | 8 Des 2026 | 8 Okt 🔴 404 tidak published → probe 8 Des 301 (kini published) |
| `niumination.github.io/niu-private` | ✅ | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/Niu-Startpage` | ✅ | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/DiskominfoAT` | 🔴 **404** | 8 Des 2026 | Sebelumnya ✅ (26 Sep) — probe 8 Des 404, status berubah |
| `niumination.github.io/Diskominfo-Web` | 🔴 **404** | 8 Des 2026 | Sebelumnya ✅ (26 Sep) — probe 8 Des 404, status berubah |
| `niumination.github.io/SPBE-DevOps-Academy` | ✅ | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/Maze-3D-Game---Web-Based` | ✅ | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/AuditTI-AT` | 🔴 **404** | 8 Des 2026 | Sebelumnya ✅ (26 Sep) — probe 8 Des 404, status berubah |
| `niumination.github.io/zaryu.startpage` | ✅ (fork) | 8 Des 2026 | Probe 8 Des: 301 → live |
| `niumination.github.io/NiuHomePage` | ✅ (fork) | 8 Des 2026 | Probe 8 Des: 301 → live |

---

## 🖥️ Local Services

> **Verifikasi 8 Okt 2026; probe ulang 8 Des 2026** (MIRAI :8800 HTTP 200, 9router :20128 HTTP 307, Camofox :9377 HTTP 200, apex-ui :3000 tidak aktif).

| Service | Port | Status | Last Verified | Catatan |
|---------|------|--------|---------------|---------|
| Mission Control apex-ui | :3000 | 🔴 **Tidak aktif** | 8 Des 2026 | Tidak berjalan (probe 8 Des tetap mati). Perlu di-start manual |
| **MIRAI Mission Control** | :8800 | ✅ **Running — audit 9 Nov 2026: health 20/20, mac-verify 22/0/3** | 8 Des 2026 | Probe 8 Des: HTTP 200. PID 21985 (capture 21:34 WIB 9 Nov, berubah tiap restart), bind `127.0.0.1:8800` only, host asing 403. **Avatar WebP animated** (`{kode}.webp` + `{kode}-still.webp`, ~600 KB total — turun dari ~19 MB PNG). **`/api/house`**: jendela Niumination, 10 kursi Telegram + thread id, status wiki/gateway/cron, read-only. `smoke.sh` + `prove.sh` exit 0. Repo `github.com/Niumination/mirai` @ `28e8ae4` (9 Nov 2026: `.hero-inner`/`.actions`, KPI contrast+wrap, hermetic smoke/prove). Di `mirai/` (root ekosistem). **DITAHAN**: `.hermes/` paket (config gpt-5.4-mini + SOUL "Executor" = konten palsu), `_new/` (master PNG). ~~Bug pra-existent: /api/traffic 500~~ — **FIXED, 200 ok (9 Nov 2026)**. Cron wiki (dropbox/librarian/lint) di-pin ulang ke `nous/stealth/crouton-alpha` 9 Nov 2026 (sebelumnya `combo-delegasi`→openai tanpa kredensial, heartbeat mati 21 hari) |
| 9router | :20128 | ✅ Running (instance manual) | 8 Des 2026 | Model router lokal. **8 Des 2026:** autostart launchd crash-loop dyld (`libada.4.dylib` hilang untuk node keg Cellar 26.7.0; 686 retry pasca-reboot 15:15) — plist diperbaiki ke `/usr/local/bin/node`, instance manual jalan (96 model). Loop retry lama dihentikan via bootout pemilik (8 Des sore; ukuran error log beku 518.885 B). Autostart plist baru aktif otomatis pada reboot berikutnya. Detail: laporan aktivitas 8 Des 2026 |
| Camofox | :9377 | ✅ Running | 8 Des 2026 | Stealth browser (probe 8 Des: HTTP 200) |

---

### Voice Gateway (watch-fit-ai) — `voice.abstract.biz.id`

Layanan di VPS **zb-vela** — **ARSIP 10 Des 2026**, tidak running; bukan layanan aktif Mac.

| Item | Nilai |
|---|---|
| Hostname | `voice.abstract.biz.id` (Cloudflare Tunnel `zb-vela`) |
| Lokasi | VPS zb-vela — folder `~/zb/voice-gateway`, container `gateway-gateway-1` |
| Kode | upstream `c0685fb` + patch lokal (port) |
| Otak agent | **OMB** (`openmausbot`, bot ZB) — agent default produksi |
| Backend | ASR **Groq** + TTS **piper** (`id_ID`, news medium) |
| Verifikasi 24 Nov 2026 | dari Mac: HTTP **200**, header `x-transcript-in`/`x-transcript-out` terisi, WAV **450.324 B**, **14,07 dtk**, **16 kHz mono**, latensi **11,5 dtk** |
| Device terdaftar | `and-5ddb4c9f`, `and-78ed6a33`, `and-zbvela-4277` |
| Belum teruji (**UNCHECKED**) | pemutaran audio di speaker jam (butuh build HAP `watch-lite/` + debug certificate Huawei); `sendFileToWatch`; `@system.audio` butuh bundle masuk *control list* layanan musik Huawei (mekanismenya tidak terdokumentasi) |
| Tidak dipakai | OpenCode VPS v2.1.4 (`127.0.0.1:49374`) |
| Status | **ARSIP 10 Des 2026** — gateway tidak dijalankan; OMB tidak running; source di `~/Migration/voice-gateway/`; arsip `~/Migration/archive/voice-gateway-2026-12-10.tar.gz` (58,4 MB) |

---

## Global Conventions

### 🔐 Autentikasi & Keamanan
- **GitHub**: SSH keys only (`git@github.com:`) — jangan pakai HTTPS
- **GitHub Account**: `Niumination` (ID: 123625275) — user account, bukan org
- **API keys**: Hanya di `PI/` — **tidak pernah** di commit ke repo publik
- **Vercel**: CLI auth via `com.vercel.cli/auth.json` di `~/.local/share/`

### 💻 Stack Preferensi
| Kategori | Pilihan |
|----------|---------|
| Web framework | Next.js (14.x/15.x) / React (18.x/19.x) |
| Styling | Tailwind CSS / pure CSS |
| Diagram | Excalidraw, architecture-diagram (SVG dark) |
| Deployment | Vercel (web), GitHub Pages (statis) |
| Desktop | Tauri 2 + Rust |
| AI Agent | Hermes Agent v0.16.0 — opencode/hy3-free/nemotron-3-ultra-free |

**Catatan Profile (13 Okt 2026):** Ekosistem menggunakan **1 profile saja: `default`** (model: Atria-Dawn-Preview, provider: atria). Profile `research` sudah dihapus — lihat insiden di `BACKLOG.md`. Script `mirai/fleet/scripts/create-fleet.sh` tidak boleh dieksekusi (membuat profile research/writer/developer yang dilarang).

### 📝 Output
- Bahasa Indonesia untuk semua output
- Terstruktur (tabel, layer breakdown, data-driven)
- 🔴🟡🟢 priorities

### 📝 Comment Conventions
Gunakan marker berikut untuk melacak technical debt dan konteks penting di kode:

- `ponytail:` — Deliberate shortcut dengan ceiling dan upgrade path yang diketahui. Format: `ponytail: <ceiling>, <upgrade path>` (dilacak oleh ponytail-debt).
- `NOTICE:` — Workaround dengan removal condition. Format multi-line: `NOTICE: why needed, root cause, source, removal condition`.
- `REVIEW:` — Concern atau keputusan yang perlu second opinion. Tidak ada format baku, tapi harus jelas apa yang direview.

### 📁 Struktur Repo — Niumination Ecosystem v4.0
- `main` branch utama
- **Remote root repo (index):** `origin` = `git@github.com:Niumination/ecosystem-config.git`
- **Remote profile README:** `agents/profile/` → `git@github.com:Niumination/Niumination.git`
- ⚠️ Dua repo berbeda — jangan tertukar
- **Ecosystem maturity pipeline:** `sandbox💤 → labs🔬 → services/sites/desktop/agents🔧 → apps🏭 → archive📦`
- `.gitignore` melindungi: `apps/`, `services/`, `sites/`, `desktop/`, `labs/`, `sandbox/`, `vault/`, `brain/`, `dotfiles/`, `tools/`, `archive/`
- `agents/characters/` dan `docs/` di-track di root repo 🔄

---

## DOX Chain Rules — Niumination Ecosystem v4.0

```
AGENTS.md (root — ~/Desktop/Niumination/)
  ├── apps/niu-lkh/AGENTS.md                                             ✅
  ├── apps/PemdiAcehTengah/AGENTS.md                                     ✅ + data/ + components/ sub-DOX
  ├── apps/niu-dash/AGENTS.md                                            ✅
  ├── apps/kune-ya.com/AGENTS.md                                         ✅
  ├── apps/niu-vermilion/AGENTS.md                                       ✅
  ├── apps/abstract-studio/AGENTS.md                                     ✅ (21 Sep 2026 — ZARYU ABSTRACT STUDIO, repo Kreator, Git LFS)
  ├── ~~services/cc-acehtengah/AGENTS.md~~                                  💤 **HIATUS** (21 Sep 2026 — folder dihapus; arsip sensitif di `vault/_arsip-sensitif/cc-acehtengah-2026-09-21/`, repo privat `arsip-sensitif`)
  ├── services/niu-cast/AGENTS.md                                        ✅
  ├── tools/camofox-browser/DOX.md                                        ✅ (3 Agu 2026 — clone upstream, AGENTS.md milik upstream)
  ├── sites/spatial-vision/AGENTS.md                                     ✅ (3 Aug 2026)
  ├── labs/niumination-workspace/AGENTS.md                               ✅
  ├── desktop/didong-code/AGENTS.md                                      ✅
  ├── desktop/flame-ade/AGENTS.md                                        ✅
  ├── desktop/x-downloader/AGENTS.md                                     ✅
  ├── desktop/joy-connect-for-mac/AGENTS.md                              ✅ (3 Aug 2026)
  ├── agents/Ultra/AGENTS.md                                             ✅
  ├── agents/profile/AGENTS.md                                           ✅
  ├── agents/characters/                                             ❌ (archived 5 Okt 2026)
  └── docs/skill-ecosystem-guide.md                                      ✅ (panduan skill ecosystem)
```

**Cara navigasi:**
1. Mau kerja di proyek X → baca AGENTS.md induk (ini) → cari proyek X di catalog
2. Navigasi ke folder baru sesuai maturity: `apps/`, `services/`, `sites/`, `desktop/`, `agents/`, `labs/`, `sandbox/`
3. Baca AGENTS.md proyek X (jika ada) untuk detail teknis
4. Jika proyek X tidak punya AGENTS.md, baca README.md atau direktori utamanya
5. Selesai kerja → update DOX yang relevan sebelum commit

---

## Quick Links — Niumination Ecosystem v4.0

| Sumber | Path/Link |
|--------|-----------|
| **BACKLOG Master** | `BACKLOG.md` |
| **Ecosystem Map** | `README.md` |
| **Secrets & Credentials** | `vault/` — **RAHASIA** (chmod 600 ✅) |
| **Obsidian Vault** | `brain/` |
| **Niu-Flow Pipeline** | Ke remote: `github.com/Niumination/niu-flow` (tidak di lokal) |
|| **AI Agent Hooks** | `scripts/hooks/` — 13 hook scripts (claude, codex, copilot, dll) |
|| **Skill Sync Script (Layer 2)** | `skills/sync-to-agents.sh` — auto-sync bank pusat ke Hermes, cron every 6h |
|| **Profile README** | `agents/profile/` → `gh:Niumination/Niumination` |
|| **Agent Characters** | `agents/characters/` — 4 herdr agents (arsitek, pembangun, pengawas, penjaga) — ❌ archived 5 Okt 2026 |
|| **Skill Ecosystem Guide** | `docs/skill-ecosystem-guide.md` — Panduan lengkap sistem skill (Hermes, Claude Code, OpenCode, Orca, Herdr) |
|| **Cron Routing Registry** | `docs/registry/hermes-cron-routing.md` — routing output cron Hermes ke thread Telegram (thread **12595** = Cron & Otomasi; thread 7402 = Serbaguna/flex) |
|| **Telegram Thread Registry** | `docs/registry/telegram-threads.md` — persona + model + skill binding per thread group (10 thread + DM, 29 Des 2026; di-rename + icon 5 Okt 2026) |
|| **Cross-Thread Dispatch** | `scripts/dispatch-to-thread.py <thread_id> "<msg>"` — kirim pesan antar-thread via Bot API (MC OFF) |
|| **Ecosystem Health Check** | `scripts/ecosystem-health.py` — gateway/relay/cron/disk/system/Tailscale; cron `0 */2 * * *` → thread 12595 |
|| **Orkestrasi Fase** | `docs/registry/ai-ecosystem.md` → "Hermes Orkestrasi (5 Fase)" — Fase 1-4 done, Fase 5 deferred |

---

## 🔌 Hermes MCP & Plugin Config (20 Jun 2026)

### MCP Servers Aktif

| Server | Status | Tools | Path |
|--------|--------|-------|------|
| **time** | ✅ Active | `get_current_time`, `convert_time` | `/Users/zaryu/.hermes-portable/venv/bin/mcp-server-time` |
| **github** | ✅ Active | GitHub API tools | `npx @modelcontextprotocol/server-github` |
| **filesystem** | ✅ Active | File read/write/search | scoped `/Users/zaryu` |
| **postgres** (Supabase) | ✅ Active | `query` — read-only | Wrapper bash + `.env` |
| **hermes-sqlite** | ✅ Active | `query_sqlite`, `get_schema`, `list_tables` | kanban.db (READ ONLY) |
| **uacc** 🆕 | ✅ Active | 68 tools — screen, mouse, keyboard, window, browser CDP, OCR, workflow | `services/uacc/` — Python MCP server |
| **context7** 🆕 | ✅ Active | `resolve-library-id`, `query-docs` — up-to-date library docs | `https://mcp.context7.com/mcp` — Streamable HTTP |

### Plugins

| Plugin | Status | Tools |
|--------|--------|-------|
| **spotify** | ✅ Enabled | 7 tools — playback, devices, queue, search, playlists, albums, library |
| **disk-cleanup** | ⬜ Disabled | Auto-clean ephemeral files |

---

## 🗃️ VAULT — Materi Strategis di `brain/projects/`

### `niumination-audit/`
- **INVENTORY.md** — 62 repositori (34 original + 28 fork), 4 TIER
- **L0-L10 Audit Framework** — metadata→arsitektur, 9 profile matrix

### `arena.ai untuk PemdiAcehTengah/`
- **PROMPT_DEEPSEEK.md** (416 baris) — 12 langkah perbaikan
- **Laporan audit eksternal** — hasilnya sudah ditindaklanjuti (rincian temuan disimpan di vault lokal, tidak untuk repo publik)

### 8 Kemampuan Tersimpan
1. L0-L10 Audit Framework
2. 9 Profile Matrix — klasifikasi proyek per stack
3. Tier Classification — T0 (flagship) → T3 (fork)
4. Supabase Integration for Pemda
5. Security Utilities
6. IKM Formula
7. "Jujur Pattern"
8. WCAG 2.2 AA + PWA

---

## Prioritas Aktivitas

| Timeline | Projek |
|----------|--------|
| 🔥 **Sekarang** | **Bank Skill Pusat** — Layer 1 scaffold siap, menunggu isian Hermes → Layer 2 sync script |
| 🟢 **1-2 minggu** | brain-capture cron fix, joy-connect-for-mac dev, spatial-vision prototyping |
| 🔄 **4-7 hari** | Niu-Flow maintenance, app management UI untuk niu-cast, latticesend spec review |
| ⚪ **Bulan ini** | Flame-ADE, niu-mission-control dev, didong-code polish, x-downloader |
| 🗄️ **No rush** | Maze-3D, SPBE tools, Startpages, Dotfiles, Forks, archive/labs cleanup |

---

## 🔧 Host & Toolchain — Mac Pemilik (Intel x86_64, macOS 26.5)

> **Diverifikasi 3 Okt 2026** saat pemasangan LibreOffice via `brew install --cask libreoffice`.

| Tool | Versi | Status |
|---|---|---|
| Homebrew | 7.0.7 | ✅ berfungsi |
| pandoc | 3.11 | ✅ |
| qpdf | 12.4.1 | ✅ |
| python-docx | — | ✅ |
| LibreOffice (`soffice`) | 26.8.0.3 | ✅ terpasang 3 Okt 2026; wrapper `soffice` di-link ke `/usr/local/bin` |
| tesseract | 5.5.3 | ✅ (bahasa: `eng`, `osd`, `snum` — **tidak ada `ind`**) |
| pymupdf / pypdf / pdfplumber | — | ❌ belum terpasang (dibutuhkan Jalur B) |

**⚠️ Homebrew Tier 3 ( Intel x86_64 ) — catatan ketahanan:**

```
We do not provide support for this platform (as-of September 2026, announced August 2025).
Apple have dropped Intel x86_64 support in macOS Golden Gate (27).
GitHub Actions are dropping macOS Intel x86_64 runners in 2027.
Homebrew no longer builds bottles for this configuration.
Existing bottles may still work, but updated formulae may build from source.
```

Konsekuensi untuk ekosistem:

1. `brew upgrade` pada formula/cask populer **mungkin build dari source** — lebih lama, dan bisa gagal bila dependensi toolchain (Xcode CLT versi tertentu) tidak terpenuhi.
2. **Bottle lama tetap valid**; mesin ini tidak akan tiba-tiba kehilangan paket yang sudah terpasang.
3. Paket yang sekarang install dari bottle **tidak ada jaminan dapat bottle pada update berikutnya**. Saat upgrade penting (mis. node, python, postgres), sediakan waktu ekstra dan uji setelahnya.
4. Jalur alternatif jangka panjang: Mac Apps / installer resmi upstream, atau `uv`/`pipx` untuk tool Python ( independen dari Homebrew ).

---

## Maintenance Rules

1. **Proyek baru ditambahkan** → 1 baris di Project Catalog + path di Directory Structure
2. **Proyek dihapus** → hapus dari catalog, pindah ke `archive/` jika perlu disimpan
3. **Stack berubah** → update kolom Stack di catalog
4. **Deployment berubah** → update kolom Deploy (+ URL)
5. **Status berubah** → update kolom Status (✅/🔄/⚪)
6. **DOX anak diupdate** → parent tidak perlu diubah (cuma index)
7. **Backlog diupdate** → cukup update `BACKLOG.md`, referensi di parent DOX sudah cukup

---


























































































---

### 2026-12-10 — zb-vela migrasi (pra-dekomisi)

- **Metode probe:** dari VPS sumber (curl localhost per port) + status `systemctl` langsung; domain eksternal belum diprobe dari Mac (tunnel Mac = Fase 4).
- **Status layanan sumber saat snapshot (9–10 Des 2026):** ombnew :8799 OK · omb-relay-bridge :8801 OK · 9router OK (localhost-bind) · niudrive-backend :4000 / frontend :5173 OK · zb-humanoid :3001 OK (publik by design) · deepseek-harness :3080 OK · hermes-gateway OK · cloudflared OK (tunnel `zb-humanoid-quick`, 12 hostname zona `abstract.biz.id`) · mariadb OK · **ytoauth FAILED** (sudah begitu sejak inventaris; re-auth manual diperlukan di Mac karena 8 refresh token invalid_grant per 2 Des).
- **Dekomisi:** VPS hidup sampai 17 Des 2026; cron final-backup 15 Des 02:00 tetap berjalan.
- **Rujukan:** `docs/reports/MIGRATION-ZB-VELA-2026-12-10.md`, keputusan `D-2026-1210-01`.

> **Dibuat:** 11 Juni 2026
> **Diperbarui:** 8 Okt 2026 — v4.9 — Update deployment status: DNS issues (abstract.biz.id REFUSED, kune-ya.com NXDOMAIN), SSL expiry warning (niumination.web.id ~72 hari), Vercel 3 live/8 paused/2 never-deployed, niu-dash GH Pages 404, Mission Control :3000 down. Kolom "Last Verified" ditambahkan ke semua tabel.
> **Oleh:** Niumination (Afrizal Munthe) — Aceh Tengah
