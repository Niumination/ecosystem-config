# Infrastructure Topology — Niumination

> **Diverifikasi:** 2026-11-18 10:45–11:05 WIB (asal) · **auditus ulang 2026-12-29:** probe DNS/HTTP, `nc` port, SSH read-only (`agentuser@100.77.18.39`, `agentuser@100.107.73.10`), `systemctl`/`docker`/`ss` di VPS
> **Pembaruan SSH 2026-12-06:** akses SSH Mac → VPS zb-vela via Tailscale aktif & terverifikasi (SSH normal + Tailscale SSH, user `agentuser`); diulang 2026-12-29 (`VM-11-184-ubuntu`, exit 0). Lihat §4.1 dan `docs/reports/ssh-tailscale-zb-vela-2026-12-06.md`.
> **Aturan:** dokumen ini tidak memuat kredensial — hanya nama host, IP, dan port.

## 1. Empat Lokasi

| # | Lokasi | Akses | Isi (per 29 Des 2026) |
|---|---|---|---|
| 1 | **Mac** (lokal) `100.100.97.63` | — | Hermes Agent (gateway), OpenCode, MIRAI :8800 (`127.0.0.1`, 200), 9router :20128 (`127.0.0.1`, 307), A2A :9900 (listening `100.100.97.63`, card 200), Camofox :9377 (200) |
| 2 | **VPS LightVela** | tailnet `100.65.20.34` · publik `161.120.186.93` · CF Tunnel | Hermes Agent, 9Router (docker), A2A :9900 (listening `100.65.20.34`); OMB `maus.abstract.biz.id` retired 29 Des 2026 (tidak dipakai); `zbmaus`/OMB canonical di zb-vela |
| 3 | **VPS zb-vela** | tailnet `100.77.18.39` · CF Tunnel | Hermes Agent, OMB (`zbmaus` 200), DSH (`dsh` 401), docker `tedeo-backend`/`tedeo-postgres`/`openmausbot-computer`/`gateway-gateway-1` |
| 4 | **VPS Cloudbaik** | SSH `vps-baik` → `103.30.146.23` (publik 22/80/443) · tailnet `100.107.73.10` | OpenCode (`oc.niumination.id` 200 → `localhost:49374`), cloudflared; DSH **tidak ada** di host ini |

Tailnet: `tailec8707` · peer: Mac `100.100.97.63` (MacBook Pro Zhall), lightvela `100.65.20.34`, aperture `100.78.217.67`, zb-vela `100.77.18.39`, Cloudbaik `100.107.73.10`, Infinix `100.92.166.63`. Catatan: `100.120.57.37` (zhalls-macbook-pro) **offline 7 hari** — bukan host Mac ini.

## 2. Node 1 — Mac

| Layanan | Port | Status |
|---|---|---|
| Hermes gateway (`ai.hermes.gateway`) | — | running (LaunchAgent) |
| OpenCode | — | running (`opencode serve --service`) |
| MIRAI Mission Control | 8800 | `200` |
| 9router | 20128 | `307` (redirect; port listening) |
| A2A | 9900 | listening di `100.100.97.63:9900` — agent card 200 |
| Camofox | 9377 | running |

## 3. Node 4 — Cloudbaik (terverifikasi via SSH read-only)

- **Host:** `arch-kali-baik2641-client-cloudbaik-id` · uptime **4 hari 16 jam** · load 0.08 (1 user)
- **SSH:** `vps-baik` → `103.30.146.23` (port 22 publik terbuka; login root terblokir/timeout banner). Akses kerja: `agentuser@100.107.73.10` (tailnet) — host sama, `up 4 days, 16 hours`
- **Docker:** tidak terpasang
- **Systemd running:** `cloudflared` (active), `cron`, `ssh` — **`dsh-web` dan `dsh-auth-proxy` INACTIVE / tidak ada unit** (DSH tidak berjalan di host ini)
- **Cloudflared tunnel** `4f016243-4f23-4ee3-bb00-e15f3dea3257`:
  - `oc.niumination.id` → `localhost:49374` (listening; publik 200)
  - `dsh.niumination.id` → `localhost:8000` (**tidak listening**; DSH ada di host lain)
- **Hermes:** **tidak ada** (`which hermes` kosong, `~/.hermes` tidak ada) — konsisten dengan deskripsi pemilik
- **Port publik:** 22, 80, 443 · sisanya localhost (8001/19988 tidak terbuka)

## 4. Node 3 — zb-vela (via Cloudflare Tunnel)

> **STATUS 2026-12-29 — node ini HANYA hub, bukan target migrasi ke Mac.** `D-2026-1215-02` (berlaku 15 Des 2026): zb-vela tetap hub SSOT/config/agents + DB + OpenMausBot canonical + DSH sampai **2027-01-17**; Mac non-24/7 dan bukan target 24/7. Rencana migrasi §11 `docs/ECOSYSTEM-STATUS.md` **tidak dijalankan**. Node masih hidup (up 10 minggu 3 hari) dan tabel di bawah adalah kondisi terkini 29 Dec 2026 — bukan riwayat.


| Domain | Endpoint | Status |
|---|---|---|
| `zbmaus.abstract.biz.id` | :8799 (OMB) | `200` |
| `dsh.abstract.biz.id` | :3080 | `401` (token — benar) |
| `zb-humanoid.abstract.biz.id` | :3001 | root `404` (app jalan; `/api/health` 200) |
| `ombrelay.abstract.biz.id` | :8801 | root `404` (normal), `/health` `200` |
| `opencraft.abstract.biz.id` | :6081 | `404` (gate tidak aktif; bukan 401) |
| `niudrive.abstract.biz.id` | :5173 | `200` |
| `api.abstract.biz.id` | :4000 | root `404`, `/health` `200` |
| `pipatung.abstract.biz.id` | :3100 | ⚠️ `502` — app belum jalan (terdocumentasi) |

Detail lengkap: `docs/ECOSYSTEM-STATUS.md`.

### 4.1 SSH via Tailscale — zb-vela (2026-12-06)

- **Status:** AKTIF & terverifikasi dari Mac (terminal pemilik + agent).
- **Konfigurasi (di VPS zb-vela):** `tailscale set --ssh=true` (RunSSH terverifikasi `true`); sshd di port 22 dengan `PubkeyAuthentication` dan `PasswordAuthentication` keduanya `yes`; user `agentuser` shell bash normal.
- **Akses dari Mac:**
  - `ssh agentuser@zb-vela` atau `ssh agentuser@100.77.18.39`
  - Tailscale SSH: `tailscale ssh agentuser@zb-vela` (auth via identity Tailscale; normal `ssh` juga tetap bekerja).
- **Hasil verifikasi 2026-12-06:** SSH normal keluar `VM-11-184-ubuntu` / `agentuser` (exit 0); Tailscale SSH juga `VM-11-184-ubuntu` / `agentuser` (exit 0).
- **Taildrop:** dari Mac `tailscale file cp ~/file.txt zb-vela:`; di VPS terima dengan `tailscale file get ~/zb` (sintaks persis bila file berada di jalur tersebut).
- **Catatan:** policy tailnet adalah prasyarat untuk port 22; bila ACL menolak, jalur hostkey/auth tetap tercatat terverifikasi pada pengujian ini. Laporan lengkap: `docs/reports/ssh-tailscale-zb-vela-2026-12-06.md`.

## 5. Node 2 — Lightvela

- **OMB `maus.abstract.biz.id` — RETIRED 29 Des 2026:** tidak dipakai lagi; DNS `NXDOMAIN`/port 8799 tidak listening. LightVela tetap menjalankan Hermes Agent, 9Router (docker), dan A2A :9900.
- **IP publik sebenarnya `161.120.186.93`** (bukan `103.30.146.232`): 22/80/443/8799/9900 terbuka di TCP; HTTP ke `:8799`/`:9900` timeout. Dok lama menyebut IP publik mati — tidak tepat: host hidup, layanan OMB tidak.
- **A2A (tailnet `100.65.20.34:9900`) TERJANGKAU** — agent card 200 (Tailscale aktif, bukan stopped).
- Domain `maus.abstract.web.id` **tidak ada** (NXDOMAIN) — catatan lama salah zona.

## 6. Temuan

1. **LightVela: OMB `maus` retired 29 Des 2026, bukan downtime.** Tidak ada publik `maus.abstract.biz.id`; `zbmaus`/OMB canonical di zb-vela. Host LightVela hidup (publik `161.120.186.93`, 22/80/443/8799/9900 TCP terbuka); IP lama `103.30.146.232` bukan IP LightVela — IP publik asli `161.120.186.93`.
2. **Tailscale AKTIF di Mac (`100.100.97.63`).** A2A listening di 3 node (`100.100.97.63:9900`, `100.65.20.34:9900`, `100.77.18.39:9900`), semua card 200. Temuan lama "tailscale stopped / 9900 tidak listening" sudah tidak berlaku. Catatan: `100.120.57.37` (zhalls-macbook-pro) offline 7 hari.
3. **Riwayat:** `maus.abstract.web.id` salah zona (NXDOMAIN); yang benar `maus.abstract.biz.id`, tetapi kanal itu sudah retired 29 Des 2026.
4. **A2A health check gagal terus — tapi BUKAN bukti downtime.** 43 run: OK terakhir 29 Okt 2026; penyebab kegagalan adalah model/provider (`HTTP 403 OpenCode free tier`, `HTTP 404 No active credentials for provider: openai`), bukan konektivitas. Jangan dijadikan indikator status peer.
5. **`pipatung.abstract.biz.id` 502** — app belum dijalanakan (sudah terdocumentasi di `ECOSYSTEM-STATUS.md`).
6. **`docs/registry/deployment-status.md`** masih menulis `abstract.biz.id` = "DNS REFUSED" (8 Okt 2026), tetapi barisnya sudah beri catatan **"USANG 24 Nov 2026"** — zona resolve normal lewat Cloudflare Tunnel. Klaim aktifnya tidak berlaku.
7. **`maus.abstract.biz.id` sebelumnya tak terdaftar** di registry mana pun; kini tercatat sebagai **retired 29 Des 2026** (tidak dipakai).

## 7. Cara Mengakses

| Target | Cara |
|---|---|
| Cloudbaik | `ssh vps-baik` (key `~/.ssh/vps_baik.pem`; publik 22) atau `agentuser@100.107.73.10` (tailnet — akses kerja) |
| zb-vela | `ssh agentuser@100.77.18.39` / `ssh agentuser@zb-vela` (SSH normal + Tailscale SSH, terverifikasi 2026-12-06 & 2026-12-29) · layanan via CF Tunnel |
| LightVela | tailnet `100.65.20.34` (A2A :9900 200) · publik `161.120.186.93` (OMB down) |
| Mac A2A | `100.100.97.63:9900` (bind tailnet; bukan `localhost:9900`) |

## 8. Repo GitHub per Node

Perkembangan Lightvela **tetap tidak** masuk `ecosystem-config` (punya repo sendiri). Untuk **zb-vela**: node ini **tidak** dipindahkan ke Mac — `D-2026-1215-02` menjadikannya hub SSOT/config/agents + DB + OpenMausBot canonical + DSH sampai 2027-01-17 (rencana `D-2026-1210-01` tidak dijalankan). Peran node #3 (tunnel `*.abstract.biz.id`, OMB, DSH, 9Router, niudrive) tetap di sini; voice gateway diarsipkan 10 Des 2026 (app `watch-fit-ai` tetap); repo-repo zb-vela di org `Niumination` tetap valid sebagai riwayat (zbmaus-vela, zbmaus-vela-secrets, dsb.).

### Lightvela
| Repo | Visibilitas | Isi |
|---|---|---|
| `omb-lightvela` | PUBLIC | retired 29 Des 2026 — tidak ada publik `maus.abstract.biz.id`; `zbmaus`/OMB canonical di zb-vela |
| `omb-lightvela-secrets` | PRIVATE | secrets & state live stack (pasangan repo publik) |
| `lightvela-hermes-backup` | PRIVATE | backup harian terenkripsi instance Hermes LightVela + runbook restore |
| `lightvela-dash` | PRIVATE | LightVela Dashboard — Telegram Mini App |

### zb-vela
| Repo | Visibilitas | Isi |
|---|---|---|
| `zbmaus-vela` | PUBLIC | paket setup & konfigurasi OMB untuk satu VPS (OMB UI, noVNC token gate, …) |
| `zbmaus-vela-secrets` | PRIVATE | secrets & state live stack zbmaus |
| `zbmaus-vela-eco` | PUBLIC | snapshot ekosistem OMB (bot, routine, memory, skills, koneksi) |
| `zbmaus-humanoid` · `zb-humanoid` | PUBLIC | interface humanoid yang terhubung OMB |
| `niudrive` | PRIVATE | Niudrive (9Drive) |

### Terkait OMB (lintas node)
| Repo | Visibilitas | Isi |
|---|---|---|
| `ecosystem-omb` | PUBLIC | registry ekosistem OpenMausBot — struktur tim/bot, routine, kebijakan |
| `contentvela` | PUBLIC | content creator workspace |

> Push terakhir tercatat **18 Nov 2026** (zbmaus-vela trio) — tidak diukur ulang 29 Des 2026 (GitHub API 401 tanpa auth); ini catatan historis, bukan status terkini.
