# Mac Post-Reinstall Check — 2026-12-23

Status: **CHECK / REVIEW**. Tidak ada perubahan dari laporan ini.
Tanggal: 2026-12-23 WIB
Sumber: `up-eco --devices-only`, `ssh agentuser@...`, `launchctl`, `lsof`, `tailscale`, `rg`, `sqlite3`, dan file konfigurasi lokal.

## 1. Hasil cepat

- Mac baru: macOS 26.7.5, uptime pendek, disk `/` sekitar 167GB bebas (7% used).
- Repo Niumination ada di `~/Desktop/Niumination`, HEAD `bd29da6`, `git rev-list origin/main...HEAD` menunjukkan 0/0.
- Repo `zv-rea-uncen` ada dan clean, HEAD `51ad398` (merge 23 Des).
- Hermes, OpenCode, Tailscale, Cloudflared, launchd, cron, dan config opencode sudah pulih secara umum.
- Ada mismatch konfigurasi Tailnet lama → IP baru: `100.120.57.37` menjadi `100.100.97.63`.
- A2A `:9900` tidak listening. Ini terkait `A2A_HOST` yang masih menunjuk IP lama.
- OMB legacy di Mac gagal crash-loop karena `DataDirLeaseError`; canonical OMB ada di zb-vela.
- Sesi OpenCode tersedia di dua database SQLite (`rune-opencode` dan `rune-opencode.stable`).

## 2. Tailscale / IP

| Item | Sebelum / ekspektasi | Sekarang | Dampak |
|---|---|---|---|
| IP Mac | `100.120.57.37` | `100.100.97.63` | A2A, config, docs masih memakai IP lama |
| Device | `zhalls-macbook-pro` | `macbook-pro-zhall` | Nama device berubah; peer lama offline di tailnet |
| A2A port | `100.120.57.37:9900` | tidak listening | `A2A_HOST` masih lama; perlu update env + restart Hermes |
| Tailscale SSH | peer lama | Mac baru online | Akses dari remote mungkin perlu update address |

Perintah:
- `tailscale ip -4` → `100.100.97.63`
- `tailscale status` → `macbook-pro-zhall` aktif; `zhalls-macbook-pro` offline
- `rg -n '100\.120\.57\.37' config docs` → banyak hit: `config/devices/mac.yaml`, `config/nodes/mac.yaml`, `README`, `docs/registry/*`, `docs/reports/*`.

## 3. Repo & konfigurasi Niumination

- `~/Desktop/Niumination` repo utama: `bd29da6` (in sync origin/main).
- `git status --short`: 7 file dirty/staged, antara lain `docs/registry/*`, `docs/reports/*`, `skills/INDEX.md`, `skills/software-development/superagent/SKILL.md`.
- `config/nodes/mac.yaml` masih `address: 100.120.57.37`, A2A endpoint lama, dan `lastAppliedCommit: 56b898b` (stale).
- `up-eco --devices-only`: Mac `dirty=7`, `behind=0`; lightvela `5/6` publik karena `maus.abstract.biz.id` NXDOMAIN; zb-vela HEAD lebih baru dari lastApplied.
- `~/Desktop/zv-rea-uncen`: HEAD `51ad398`, clean, script `opencode/sync.sh` ada.

## 4. Hermes

| Item | Sekarang | Catatan |
|---|---|---|
| Bin | `/Users/zaryu/src/hermes-agent/.hermes/bin/hermes` | install method git |
| Versi | `Hermes Agent v0.20.5+43867.gc9f1269` | sebelumnya di log 21 Des disebut v0.23.1; periksa apakah downgrade sengaja atau hasil restore |
| Gateway | PID 553 `ai.hermes.gateway` aktif | `hermes serve --port 9119` listening |
| A2A | port 9900 tidak listening | `A2A_HOST=100.120.57.37` masih lama |
| State | `~/.hermes/state.db` 678MB | ada |
| Config | `~/.hermes/config.yaml` ada, 1244 baris | provider/model/gateway/telegram/a2a/9router ada |
| Env | `~/.hermes/.env` ada | 43 key; token tidak dicetak |
| Cron | 27 job di `~/.hermes/cron/jobs.json` | `up-eco` report snapshot 23 Des: `cron_active=0`, mungkin semua disabled atau scheduler belum aktif. **Pembaruan 29 Des:** runtime 1 aktif (`034116abd040`) / 26 paused — snapshot 23 Des sudah kedaluwarsa |

Perintah:
- `hermes --version`
- `launchctl list`
- `lsof -nP -iTCP:9119`
- `python3 -c ...` membaca key `.env` tanpa value secret

## 5. Launchd & layanan lokal

### Aktif / listening

| Label / layanan | Status | Bukti |
|---|---|---|
| `ai.hermes.gateway` | PID 553 | `launchctl list`, port 9119 |
| `ai.hermes.camofox` | PID 537 | port 9377 listening |
| `com.mirai.mission-control` | PID 529 | port 8800 listening |
| `com.zbvela.9router` | PID 542 | port 20128 listening |
| `com.zbvela.9router-scrub-proxy` | PID 552 | ada PID |
| `com.zbvela.yt-oauth` | PID 548 | ada PID |
| `application.ai.opencode.desktop` | PID 9038 | OpenCode desktop connect ke 49374 |
| `com.niumination.opencode-tunnel` | PID 1353 | cloudflared log aktif |
| `com.zbvela.zb-mac` | PID 1321 | cloudflared/zb-mac tunnel |
| `com.zbvela.niudrive-backend/frontend` | ada PID | port 4000/5173 tidak terlihat di probe; perlu verifikasi |

### Bermasalah / legacy

| Item | Bukti | Dampak / aksi |
|---|---|---|
| `com.zbvela.omb` | log `/tmp/zb-omb.err` crash-loop: `DataDirLeaseError: ... owned by a process on another machine` | OMB Mac legacy gagal; canonical OMB di zb-vela; perlu disable unit atau hapus lease setelah konfirmasi |
| `com.zbvela.zb-humanoid` | tidak ada PID, last exit 256 | legacy mirror; port 3001 tidak listening |
| `com.zbvela.niudrive-*` | PID ada tapi port 4000/5173 tidak terlihat | periksa log atau matikan jika canonical ada di zb-vela |
| `ai.hermes.camofox` / `MIRAI` | port listening | sehat dari sisi port |

## 6. Cloudflared & tunnel

- `~/.cloudflared/` ada: `api-token`, `config-oc-mac.yml`, `config-zb-mac.yml`, `oc-pair.txt`, `zb-mac.token`.
- `com.niumination.opencode-tunnel` active. Log terakhir: environment ready, degraded transport, QUIC UDP ke region2 gagal, fallback HTTP/2.
- Peringatan log: “Allow outbound QUIC traffic on port 7844 or use HTTP2”. Ini tidak fatal, tetapi bisa mengurangi reliabilitas tunnel.

## 7. OpenCode

| Item | Status | Bukti |
|---|---|---|
| Binary | `/usr/local/bin/opencode` → Cellar `opencode-v2/2.6.7` | `command -v`, `ls -l` |
| Service | `opencode serve` PID 9084 | port 49374 listening |
| Service JSON | `~/.local/state/opencode/service.json`: version 2.6.7, pid 9084, url loopback | password ada, tidak dicetak |
| Config | `~/.config/opencode/` lengkap: `AGENTS.md`, `agents`, `commands`, `persona`, `plugins`, `skills`, `opencode.json`, `superagent` | `ls` |
| Config sync | `~/Desktop/zv-rea-uncen/opencode/sync.sh` ada; log terakhir “identik; tidak ada aksi” | `launchd.out.log` |
| Sesi | 11 preview di `rune-opencode/opencode.sqlite`; 5 preview di `rune-opencode.stable/opencode.sqlite` | `sqlite3` |
| Prompt history | 14KB, updated 23 Des 17:05 | `ls -lT` |
| Desktop | OpenCode Desktop PID 9038 connect ke 49374 | `lsof` |

Catatan sesi: database stable punya preview lebih mutakhir (23 Des), dev DB masih berisi sesi lama (2-9 Des). Ini wajar karena OpenCode punya channel stable/dev; tidak ada tanda sesi hilang.

## 8. Yang perlu disesuaikan dengan Mac baru

Prioritas:

1. **Ganti `A2A_HOST`** dari `100.120.57.37` ke `100.100.97.63` di `~/.hermes/.env`, lalu restart Hermes (butuh approval; jangan jalankan `hermes doctor --fix` saat gateway hidup).
2. **Update config/docs SSOT** yang masih memakai IP lama:
   - `config/devices/mac.yaml`
   - `config/nodes/mac.yaml`
   - `docs/registry/infrastructure-topology.md`
   - `docs/registry/hermes-agents.md`
   - `README.md`
   - report lama boleh dibiarkan sebagai catatan historis.
3. **Keputusan OMB/niudrive/zb-humanoid di Mac**: canonical service pindah ke zb-vela; Mac unit legacy masih ada. Usulan: disable `com.zbvela.omb`, `com.zbvela.zb-humanoid`, dan `com.zbvela.niudrive-*` jika memang tidak lagi dibutuhkan di Mac, lalu hapus lease OMB stale.
4. **Cek `com.zbvela.niudrive-*`** kenapa ada PID tapi port 4000/5173 tidak terdeteksi; mungkin bound ke interface lain atau crash loop setelah probe.
5. **Commit/push 7 file dirty** di repo Niumination agar `up-eco` bersih; file ini bukan perubahan pasca-reinstall, melainkan sisa kerja sebelumnya.
6. **Periksa versi Hermes** apakah downgrade dari 0.23.1 ke 0.20.5 adalah hasil restore yang sengaja atau perlu upgrade ulang.

## 9. Bukti

Perintah penting:
- `up-eco --devices-only` → 2 device DRIFT: lightvela publik 5/6 (maus NXDOMAIN), Mac dirty 7.
- `tailscale ip -4` → `100.100.97.63`
- `tailscale status` → `macbook-pro-zhall` aktif; `zhalls-macbook-pro` offline.
- `launchctl list` → PID untuk gateway, camofox, mirai, 9router, opencode desktop, opencode-tunnel, zb-mac.
- `lsof -nP -iTCP:9119 -iTCP:9377 -iTCP:8800 -iTCP:20128` → listening.
- `lsof -nP -iTCP:9900` → kosong.
- `python3` baca key `~/.hermes/.env` → `A2A_HOST=100.120.57.37` (non-secret).
- `tail -n 20 ~/.cloudflared/oc-mac-launchd.log` → HTTP/2 fallback, QUIC region2 gagal.
- `tail -n 40 /tmp/zb-omb.err` → `DataDirLeaseError` berulang.
- `sqlite3` pada `rune-opencode` dan `rune-opencode.stable` → session previews ada.
- `git rev-parse HEAD` di `Niumination` → `bd29da6`; `zv-rea-uncen` → `51ad398`.

UNCHECKED:
- Isi log Hermes gateway untuk A2A bind error belum diambil.
- Port niudrive 4000/5173 belum dipastikan crash loop atau bound ke interface lain.
- Versi Hermes 0.20.5 vs 0.23.1 belum diverifikasi terhadap keputusan upgrade/downgrade.
