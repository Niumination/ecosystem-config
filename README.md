# 🏔️ Niumination Ecosystem

> **Version:** 4.2 | **Updated:** 15 Dec 2026
> **SSOT:** repo ini; peran final `D-2026-1214-11`; kontinuitas `D-2026-1215-02` | **Validator:** `OK: 5 devices, 20 services, 9 domains, 1 backups`
> **Index:** tabel proyek di bawah dikembalikan dari versi sebelumnya; detail/riwayat: [Project Catalog](docs/registry/project-catalog.md) · [BACKLOG](BACKLOG.md)

---

## ⚙️ SSOT Operasional (D-2026-1214-11)

### 🖥️ Device & Peran Final

| Device | Tailscale | Peran | Status |
|---|---|---|---|
| **Lightvela** (`lightvela`) | `100.65.20.34` | Host produksi 24/7 — agroclimate, OMB, 9router, MATA, SatuData DB, dash, A2A | 🟢 active |
| **zb-vela** | `100.77.18.39` | Hub SSOT/config/agents + DB + OpenMausBot canonical + DSH (sementara sampai 17 Jan 2027) | 🟢 active |
| **Mac zhalls** (`zhalls-macbook-pro`) | `100.120.57.37` | Wilayah kerja repo + mitigasi/staging; target `zv-rea-uncen` dan restore point non-24/7 | 🟢 active |
| **Cloudbaik** | `100.107.73.10` | Client-workstation; OpenCode pemilik + operator `zv-rea-uncen` sampai 10 Feb 2027; DSH dihapus setelah cutover | 🟢 active |
| **DSH** | zb-vela `100.77.18.39` | Canonical di zb-vela; tujuan `dsh.niumination.id`; hapus `dsh.abstract.biz.id` setelah cutover | 🟡 pending cutover |

`D-2026-1215-02`: tidak ada perpanjangan dan tidak ada VPS baru. Lightvela sampai 2027-01-03, zb-vela sampai 2027-01-17, Cloudbaik sampai 2027-02-10; setelah 17 Jan 2027 tidak ada target 24/7. Mac adalah device yang diandalkan untuk non-24/7 dan target `zv-rea-uncen`. Freeze/export T-14: 20 Des / 3 Jan / 27 Jan; final backup/restore proof T-7: 27 Des / 10 Jan / 3 Feb.

### 🌐 Domain Publik (Cloudflare Tunnel)

| Domain | Node | Arah |
|---|---|---|
| `maus.abstract.biz.id` | Lightvela | OMB `:8799` |
| `cuaca.abstract.biz.id` + `cuaca-api` | Lightvela | agroclimate `:7444`/`:7455` |
| `www.abstract.biz.id` + root | Lightvela | lightvela-dash `:8080` |
| `mata.abstract.biz.id` | Lightvela | mata-web `:8787` |
| `lightvela.ai` (+ wildcard) | Lightvela | web/A2A `:9900` |
| `niudrive` / `zb-humanoid` / `zbmaus` / `yt` / `opencraft` / `pipatung` | zb-vela / Mac | lihat `config/domains/` |

### ⚙️ Automasi Hidup (Lightvela)

- `agroclimate-alerts.timer` — peringatan multi-bahaya tiap 30 menit → Telegram topik 55
- `agroclimate-alerts-fast.timer` — gempa/vulkanik tiap 5 menit
- `satudata-pgdump.timer` — dump DB SatuData harian 07:30 (retensi 14; tidak masuk repo publik)
- Hermes cron: Backup Harian → GitHub (06:00), 9router Health-Check (6h), 9router Sync Meta (24h)

### 🔑 Aturan Kunci

1. **Satu penulis per resource** — device lain pull-only; laporan ≠ config push.
2. **Tanpa secret di repo** — hanya referensi `vault:<path>`; dump DB mentah dilarang.
3. **Setiap status punya bukti probe + timestamp** — tanpa bukti = `unverified`, bukan `active`.
4. **Satu perubahan per sesi** — validate → dry-run → apply → verifikasi → catat.
5. **Ledger append-only** — rollback = catatan baru, bukan edit riwayat.

---

## 🗺️ Ecosystem Map

```
Niumination/
├── AGENTS.md          ← DOX master — AI orchestration rules
├── BACKLOG.md         ← Master project portfolio
├── README.md          ← This file — ecosystem index
│
├── apps/              🏭 13 PRODUCTION — deployed & battle-tested
├── services/          🔧 6 BACKEND — servers & engines
├── sites/             🌐 5 FRONTEND — web applications
├── desktop/           🖥️ 4 NATIVE — desktop & mobile
├── agents/            🤖 4 AI — agents & automation
├── labs/              🔬 5 EXPERIMENTS — active research
├── sandbox/           🧪 7 DORMANT — experiments (ex-incubator)
│
├── docs/              📚 DOKUMENTASI TERPADU
│   ├── reference/     ← Panduan, migration docs
│   ├── reports/       ← Status & audit reports
│   ├── notebooklm/    ← NotebookLM integration
│   └── dox/           ← Project-specific DOX
│
├── scripts/           ⚙️ 21 Automation — ecosystem health
├── tools/             🛠️ Dev tools (ponytail MCP)
├── vault/             🔐 Secrets (gitignored)
├── brain/             🧠 Obsidian vault (gitignored, repo terpisah)
├── dotfiles/             🐚 Terminal dotfiles (gitignored)
├── archive/           📦 Cold storage
│   ├── projects/      ← Archived repos (niuterm, terax-ai)
│   ├── resources/     ← ZIP downloads, assets
│   ├── backup/        ← Config backups
│   └── logs/          ← Historical logs
│
└── .github/           CI/CD workflows
```

---

## 🏭 Apps — Production (13)

| Project | Stack | Deploy | Status |
|---------|-------|--------|:------:|
| **PemdiAcehTengah** | Next.js/Prisma | [Vercel](https://pemdi-aceh-tengah.vercel.app) | 🟢 Live |
| **niu-dash** | Next.js | [GH Pages](https://niumination.github.io/niu-dash) | 🟢 Live |
| **kune-ya** | Next.js/Postgres | [Vercel](https://kune-ya.com) | 🟢 Live |
| **niu-vermilion** | Next.js | Vercel | 🟢 Live |
| **niu-lkh** | Next.js | GH Pages | ✅ Done |
| **mac-dashboard** | HTML/CSS | GitHub | ✅ Done |
| **arch-dashboard** | HTML/CSS | GitHub | ✅ Done |
| **ai-file-manager** | Android/Kotlin | GitHub | 🟢 Live |
| **cc-switch** | Tauri 2/Rust | GitHub | 🟢 Active |
| **pabrik-aplikasi-gas** | Google Apps Script | GAS Web App | 🟢 Active |
| **jhermusb** | Python/Portable | GitHub | 💤 Dipensiunkan 18 Sep 2026 |
| **ai-first-os** | Arch ISO | GitHub | ⚪ Minor |

---

## 🔧 Services — Backend & API (6)

| Project | Stack | Priority | Status |
|---------|-------|:--------:|:------:|
| **cc-acehtengah** | Next.js/Prisma/GIS | **P2 ⬆** | 🟢 Active |
| **niu-mission-control** | FastAPI/WebSocket | **P2 ⬆** | 🟢 Active |
| **niu-cast** | PyQt5/ADB | P2 | 🟢 Active |
| **niu-flow** | Python/Pipeline | P2 | 🟢 Remote |
| **latticesend** | Rust/Flutter | P3 | 🟢 Active |

---

## 🌐 Sites — Frontend (5)

| Project | Stack | Priority | Status |
|---------|-------|:--------:|:------:|
| **niu-dash-fullstack** | Next.js 16 | P3 | ⏸️ Stale |
| **niu-kanban-dash** | React/Vite | P3 | ⏸️ |
| **tedeo-kanban** | Vite/React/Zustand | P2 | 🟡 95% |
| **audit-ti-at** | GH Pages | P3 | ✅ Live |
| **spatial-vision** | Rust/WASM | P3 | 🟢 Active |

---

## 🖥️ Desktop — Native Apps (4)

| Project | Stack | Status |
|---------|-------|:------:|
| **flame-ade** | Tauri 2/Rust | ⏸️ Stale |
| **didong-code** | Electron | 🟢 Active |
| **joy-connect** | Swift/ADB | 🟢 Active |
| **x-downloader** | Tauri 2/yt-dlp | ✅ Phase 3 |

---

## 🤖 Agents — AI & Automation (4)

| Project | Stack | Status |
|---------|-------|:------:|
| **profile** (`gh:Niumination/Niumination`) | GitHub README | 🟢 Live |
| **orchestrator** | Python/Multi-agent | ⏸️ Stale |
| **ultra** | Puppeteer/Node | ⏸️ Stale |
| **characters/** | herdr agents (6) | 🟢 Active |

---

## 🔬 Labs — Experiments (5)

| Project | Stack | Status |
|---------|-------|:------:|
| **maze-3d** | HTML/JS | 🟢 Live (GH Pages) |
| **mata-aihackfest-2026** | Python/SQLite | 🟢 Active |
| **edu-content** | PDF→web pipeline | 🟢 Active |
| **eKinerja-AfrizalMunthe** | Documents | 🔒 Private |
| **hypr-rust** | Rust (layout-core) | 🆕 Registered 17 Okt 2026 — [github.com/Niumination/hypr-rust](https://github.com/Niumination/hypr-rust) |

---

## 📊 Ekosistem Stats (July 29, 2026)

| Kategori | Count | Size | Maturity |
|----------|:-----:|:----:|:--------:|
| 🏭 **apps/** | 13 | 10 GB | Production |
| 🔧 **services/** | 6 | 2.1 GB | Active |
| 🌐 **sites/** | 5 | 1.3 GB | Active |
| 🖥️ **desktop/** | 4 | 949 MB | Active |
| 🤖 **agents/** | 4 (incl profile) | 33 MB | Active |
| 🔬 **labs/** | 2 | 1.2 GB | Research |
| 🧪 **sandbox/** | 7 | 600 MB | Dormant |
| 📚 **docs/** | ~24 files | 240 KB | Maintained |
| ⚙️ **scripts/** | 21 files | 128 KB | Maintained |
| **Total** | **~40 git repos** | **~18 GB** | |

---

## 🔗 Quick Links

- [GitHub Organization](https://github.com/Niumination)
- [Ecosystem Config](https://github.com/Niumination/ecosystem-config) — Repo ini
- [Profile README](https://github.com/Niumination/Niumination) — `agents/profile/`
- [BACKLOG.md](BACKLOG.md) — Portfolio detail
- [AGENTS.md](AGENTS.md) — AI orchestration rules
- [kune-ya.com](https://kune-ya.com) — AI Chat RAG
- [PemdiAcehTengah](https://pemdi-acehtengah.vercel.app) — Portal Pemda
