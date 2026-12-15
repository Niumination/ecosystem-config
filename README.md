# 🌐 Niumination Ecosystem Config — SSOT

> **Status:** SSOT aktif sejak 14 Des 2026 (D-2026-1214-09/11) | **Updated:** 15 Des 2026
> **Validator:** `OK: 5 devices, 20 services, 9 domains, 1 backups` | NodeManifest valid: mac, zb-vela, lightvela, cloudbaik

Satu sumber kebenaran untuk seluruh ekosistem **Niumination** milik Afrizal Munthe: semua
perangkat, layanan, domain, backup, dan aturan orkestrasi Hermes agent didokumentasikan dan
divalidasi di repo ini. Perangkat lain **pull** dari repo ini; perubahan dicatat append-only
di `docs/DECISIONS.md`.

---

## 🖥️ Device & Peran Final (D-2026-1214-11)

| Device | Address (tailscale) | Peran | Status |
|---|---|---|---|
| **Lightvela** (`lightvela`) | `100.65.20.34` | **Host produksi 24/7** — agroclimate, OMB, 9router, MATA, SatuData DB, dash, A2A | 🟢 active |
| **zb-vela** | `100.77.18.39` | **Hub SSOT/config/agents** — bukan peran produksi | 🟢 active |
| **Mac zhalls** (`zhalls-macbook-pro`) | `100.120.57.37` | Wilayah kerja repo + mitigasi/staging | 🟢 active |
| **Cloudbaik** | `100.107.73.10` | Client-workstation (OpenCode, anim3d, ascii-studio, sahabatskp-api) — tanpa Hermes | 🟢 active |
| **DSH** | unverified | Menunggu alamat/akses (D-2026-1213-08) | ⚪ unverified |

---

## 🗂️ Struktur

```
├── AGENTS.md                    ← Aturan besi orkestrasi agent (baca tiap sesi)
├── BACKLOG.md                   ← Portofolio proyek master
├── config/
│   ├── ecosystem.yaml           ← Index desired-state (5 device, 20 service, 9 domain)
│   ├── devices/                 ← Manifest per device (role, inventory, probe)
│   ├── services/                ← Definisi 20 layanan (unit, port, domain)
│   ├── domains/                 ← Domain Cloudflare + tunnel mapping
│   ├── nodes/                   ← NodeManifest per device (schema ecosystem-node/v1)
│   ├── backups/                 ← Bukti backup & restore (per ID)
│   └── schema/                  ← JSON Schema validasi
├── docs/
│   ├── DECISIONS.md             ← Ledger keputusan (append-only; D-2026-1214-*)
│   ├── registry/                ← hermes-agents, deployment-status, dll
│   ├── architecture/            ← ADR + sync contract SSOT
│   └── reports/                 ← Laporan probe/drift/audit/handoff (bukti timestamp)
└── scripts/
    ├── validate-ecosystem.py    ← Validator index (butuh yq gaya mikefarah)
    └── dr-restore/              ← Disaster-recovery build & drill
```

---

## 🗂️ Projek (index ringkas)

Ini index pembaca cepat, bukan detail lengkap. Sumber utama: `docs/registry/project-catalog.md` dan `BACKLOG.md`. Proyek halted/archived/dipindah ditandai; jangan dianggap aktif.

### 🏭 Apps — Production

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **PemdiAcehTengah** | `apps/PemdiAcehTengah/` | Next.js/Prisma | 🟢 Live |
| **niu-dash** | `apps/niu-dash/` | HTML/CSS/JS | 🟢 Live |
| **kune-ya.com** | `apps/kune-ya.com/` | Next.js/TS | 🟢 Live |
| **niu-vermilion** | `apps/niu-vermilion/` | Next.js/Supabase | 🟢 Live |
| **niu-lkh** | `apps/niu-lkh/` | React/Vite | ✅ Done |
| **mac-dashboard** | `apps/mac-web-dashboard/` | Next.js | ✅ Done |
| **arch-web-dashboard** | `apps/arch-web-dashboard/` | Next.js | ✅ Done |
| **ai-file-manager-android** | `apps/ai-file-manager-android/` | Android/Kotlin | 🟢 Live |
| **cc-switch** | `apps/cc-switch/` | Tauri 2/Rust | 🟢 Active |
| **pabrik-aplikasi-gas** | remote/GAS | Google Apps Script | 🟢 Active |
| **jhermusb** | remote | Python/Portable | 💤 Dipensiunkan |
| **ai-first-os** | remote | Arch ISO | ⚪ Minor |

### 🔧 Services — Backend & API

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **cc-acehtengah** | `services/cc-acehtengah/` (dihapus lokal) | Next.js/Prisma/GIS | 💤 Hiatus — pindah ke sapa-ai |
| **niu-cast** | `services/niu-cast/` | Python/ADB | 🟢 Active |
| **niu-flow** | remote | Python | 🟢 Active |
| **latticesend** | `services/latticesend/` | Rust/Flutter | 🟡 Spec/Blueprint |
| **sapa-ai** | `services/sapa-ai/` | Next.js/TypeScript/AI | 🟢 Live + dev |

### 🌐 Sites — Frontend

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **niu-dash-fullstack** | `sites/niu-dash-fullstack/` | Next.js/Prisma | 🟢 Active |
| **niu-oss-dashboard** | `sites/niu-oss-dashboard/` | Next.js/R3F | 🟢 Live — niumination.web.id |
| **niu-kanban-dash** | `sites/niu-kanban-dash/` | React/Vite | ✅ Pushed |
| **tedeo-kanban** | `sites/tedeo-kanban/` | Vite/React/Zustand | 🟡 Live |
| **audit-ti-at** | `sites/audit-ti-at/` | JS | 🟢 Live |
| **spatial-vision** | `sites/spatial-vision/` | Rust/WASM | 🟢 Active |

### 🖥️ Desktop — Native Apps

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **flame-ade** | `desktop/flame-ade/` | Tauri 2/Rust | ⏸️ Stale |
| **didong-code** | `desktop/didong-code/` | Electron/React | 🟢 Active |
| **joy-connect-for-mac** | `desktop/joy-connect-for-mac/` | Swift/ADB | 🟢 Active |
| **x-downloader** | `desktop/x-downloader/` | Tauri 2/Rust | ✅ v2.0.0 |

### 🤖 Agents — AI & Automation

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **profile** | `agents/profile/` | GitHub README | 🟢 Live |
| **orchestrator** | `inactive-2026-10/orchestrator/` | Python | 🗄️ Diarsipkan |
| **ultra** | `agents/Ultra/` | Node/Puppeteer | ✅ Pushed |
| **characters/** | `agents/characters/` | herdr agents | 🟢 Active |
| **MIRAI** | `mirai/` | Python/launchd/SQLite | 🟢 Active — mission control |

### 🔬 Labs — Riset & Produksi

| Projek | Path/Repo | Stack | Status |
|---|---|---|---|
| **maze-3d** | `labs/maze-3d/` | HTML/JS | 🟢 Live |
| **mata-aihackfest-2026** | `labs/mata-aihackfest-2026/` | Python/SQLite | 🟢 Active |
| **edu-content** | `labs/edu-content/` | PDF→web pipeline | 🟢 Active |
| **eKinerja-AfrizalMunthe** | `labs/eKinerja-AfrizalMunthe/` | Dokumen | 🔒 Private |
| **hypr-rust** | `labs/hypr-rust/` | Rust | 🆕 Registered |
| **hermes-showreel-engine** | `labs/hermes-showreel-engine/` | Python/Playwright | 🔒 Private |
| **chain-forge-kit** | `labs/chain-forge-kit/` | TypeScript/OpenCode | 🔒 Private |
| **strata-kaggle** | `labs/strata-kaggle/` | Python/Jupyter | 🟢 Launcher |

### 📦 Archive / Halted / Pindah

| Projek | Status | Catatan |
|---|---|---|
| **niu-gayo-agroclimate** | 📦 Dipindah/halted | ke zb-vela; repo di-halt |
| **niu-mission-control** | 🗄️ Diarsipkan | digantikan MIRAI |
| **zb-vela ecosystem lama** | 📦 Dimigrasikan | restore di Mac; runtime zb-vela akhir 17 Des |
| **presensi-rekon** | 🟢 Aktif | di `~/Desktop/zv-rea-uncen` (ekosistem eksperimental), repo private |
| **asn-admin** | 🟢 Active | `dinas/asn-admin/`, repo private, output ASN tidak ke repo publik |
| **govtechlab-aceh-tengah** | 🆕 Aktif | `dinas/govtechlab-aceh-tengah/`, repo private |
| **Sandbox/ (root)** | 🧪 Kosong | Arsip lama di `archive/projects/`; detail di catalog |

### 🔒 Private / Remote-only

| Projek | Repo | Status |
|---|---|---|
| **DiskominfoAT**, **Diskominfo-Web**, **SPBE-DevOps-Academy**, **Rekapitulasi-SPBE**, **Database-DiskominfoAT**, **Automata**, **Prakom-Surgawi** | GitHub | Live/Stale/Not deployed — lihat catalog |
| **presensi-rekon** | private | Aktif |
| **asn-admin** | private | Aktif |
| **govtechlab-aceh-tengah** | private | Aktif |
| **chain-forge-kit** | private | Aktif |
| **hermes-showreel-engine** | private | Aktif |
| **eKinerja-AfrizalMunthe** | private | Aktif |

Detail per proyek, last push, dan riwayat: [Project Catalog](docs/registry/project-catalog.md) · [BACKLOG](BACKLOG.md).

---

## 🌐 Domain Publik (Cloudflare Tunnel)

| Domain | Node | Arah |
|---|---|---|
| `maus.abstract.biz.id` | Lightvela | OMB `:8799` |
| `cuaca.abstract.biz.id` + `cuaca-api` | Lightvela | agroclimate `:7444`/`:7455` |
| `www.abstract.biz.id` + root | Lightvela | lightvela-dash `:8080` |
| `mata.abstract.biz.id` | Lightvela | mata-web `:8787` |
| `lightvela.ai` (+ wildcard) | Lightvela | A2A Hermes `:9900` |
| `niudrive` / `zb-humanoid` / `zbmaus` / `yt` / `opencraft` / `pipatung` | zb-vela / Mac | lihat `config/domains/` |

---

## ⚙️ Automasi Hidup (Lightvela)

- `agroclimate-alerts.timer` — peringatan multi-bahaya tiap 30 menit → Telegram topik 55
- `agroclimate-alerts-fast.timer` — gempa/vulkanik tiap 5 menit
- `satudata-pgdump.timer` — dump DB SatuData harian 07:30 (retensi 14; **tidak pernah** masuk repo publik)
- Hermes cron: Backup Harian → GitHub (06:00), 9router Health-Check (6h), 9router Sync Meta (24h)

---

## 🔑 Aturan Kunci (ringkas — detail di [AGENTS.md](AGENTS.md))

1. **Satu penulis per resource** — device lain pull-only; laporan ≠ config push.
2. **Tanpa secret di repo** — hanya referensi `vault:<path>`; dump DB mentah dilarang.
3. **Setiap status punya bukti probe + timestamp** — tanpa bukti = `unverified`, bukan `active`.
4. **Satu perubahan per sesi** — validate → dry-run → apply → verifikasi → catat.
5. **Ledger append-only** — rollback = catatan baru, bukan edit riwayat.

## 🔗 Quick Links

- [BACKLOG.md](BACKLOG.md) — portofolio master
- [Project Catalog](docs/registry/project-catalog.md) — detail/riwayat per proyek
- [DECISIONS.md](docs/DECISIONS.md) — semua keputusan arsitektur
- [hermes-agents.md](docs/registry/hermes-agents.md) — registry Hermes + matriks A2A
- [handoff konsolidasi](docs/reports/HANDOFF-HERMES-MAC-KONSOLIDASI-2026-12-14.md)
- [audit pasca-penyatuan](docs/reports/AUDIT-PASCA-PENYATUAN-2026-12-14.md)
- [Validator](scripts/validate-ecosystem.py) — `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml`
