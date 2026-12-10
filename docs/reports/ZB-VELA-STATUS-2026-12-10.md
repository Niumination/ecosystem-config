# Status zb-vela & Mac — 10 Des 2026

**Batas:** status read-only. Tidak ada perubahan pada VPS; perubahan Mac hanya dokumen/skill.
**Tujuan:** dasar verifikasi sebelum step 5 (systemd→launchd) dan sebelum keputusan penghapusan wave 2.

## 1. Ringkas

- **zb-vela masih hidup:** layanan utama running, disk 91% (4,3 GB free), tarball OMB sahih (sha cocok).
- **Mac:** 9Router 34 koneksi (22 aktif), `/v1/models` 200, 116 model; secrets/OMB staging siap; **aplikasi OMB belum terpasang**.
- **Temuan:** jumlah koneksi aktif 22 (bukan 33); VPS 6,1 GB vs `p3-omb` Mac 275 MB (core vs cache); A2A Mac `:9900` tidak listen; `pipatung` 502 dan `arbitrage-model` 530 (sudah dikenal); backup cron tidak ditemukan di crontab.

## 2. Mac (sumber baru)

| Item | Status | Bukti |
|---|---|---|
| 9Router | 34 koneksi, **22 aktif**, 116 model | `sqlite3 count/sum(isActive)`; `/v1/models` 200, 116 data |
| 9Router binding | 127.0.0.1:20128 (root 307) | proses `cli.js --host 127.0.0.1` |
| Backup DB | `.bak-20261210-step3` 10.772.480 B | `ls -l` |
| Data OMB staging | `p3-omb` 275 MB | `du -sh` |
| Secrets OMB | `~/.openmausbot-ombnew` 18 file, 600/700 | `find`/mode |
| Secrets p6 | `~/zbmaus-vela-secrets` 34 file, 600 | `find`/mode |
| `NINEROUTER_API_KEY` | 1 baris di `~/.hermes/.env`, 600 | `grep -c` (nilai disensor) + backup `.bak-20261210-step4` |
| Layanan | MIRAI :8800 200; Camofox :9377 200; OpenCode aktif; A2A :9900 **000** | curl |
| Disk | 84% (18 GiB free) | `df -h` |
| Git | `4e52d8c` | `git log` |

Catatan: 12 dari 34 koneksi 9Router tidak aktif; ini kondisi saat ini, bukan error. `/v1/models` tetap 200.

## 3. zb-vela (sumber, masih hidup)

- Host `VM-11-184-ubuntu`; uptime 54 hari; load 0,01; disk `/dev/vda2` 43/50 GB (**91%**, 4,3 GB free); RAM 7,4 GiB (available 3,9 GiB).
- Layanan systemd user: `9router`, `9router-scrub-proxy`, `novnc-gate`, `omb-relay-bridge`, `ombnew`, `zb-humanoid` — semua running.
- Docker: `openmausbot-computer` (healthy, 38 jam), `gateway-gateway-1` (2 minggu).
- Port listen: 8799, 8801, 3001, 5173, 20128, 3080, 4000, 49374 (plus 172.18.0.1:8801).
- Domain: `zbmaus` 200; `niudrive` 200; `dsh`/`opencraft` 401 (expected); `ombrelay`/`api` root 404 tapi `/health` 200; `zb-humanoid` root/health 404; `pipatung` 502 (known); `arbitrage-model` 530 (Kaggle tunnel down).
- Data `~/.openmausbot-ombnew` 6,1 GB: core ≈ 924 MB (bots 191M, messages.db 62M, runtime.db 8,5M, memory-journal 40M, usage 12M, events 113M, attachments 114M, providers 157M, native 195M, duckdb 76M) + cache 5,2 GB (task-workspaces 2,6G, workspaces 1,4G, tools 1,2G).
- Tarball: 189.095.311 B, sha256 `2312dac4…067a1c` — cocok dengan Mac.
- Cron: hanya `secu-tcs-agent` dan `stargate`; **tidak ada cron backup OMB/9router** yang ditemukan. Timer: hanya `dpkg-db-backup`.

## 4. Matriks verifikasi

| Item | zb-vela | Mac | Status |
|---|---|---|---|
| Tarball OMB | 189.095.311 B / sha `2312dac4…` | sama | ✅ cocok |
| Inti OMB | core ≈ 924 MB + cache 5,2 GB | `p3-omb` 275 MB (curated core) | ⚠️ beda scope, bukan hilang — cocokkan daftar file tarball |
| 9Router | 60 MB, p5 8 koneksi | DB 10,7 MB, 34 koneksi/22 aktif | ✅ Mac dipakai; 4 unik p5 dilampirkan |
| Kredensial | p6 + vault | `~/zbmaus-vela-secrets` 34, `~/.openmausbot-ombnew` 18, `.env` 1 kunci | ✅ vault 43/43 hash OK |
| Domain | status di §3 | — | ✅ sesuai ekspektasi (kecuali known-down) |
| A2A | lightvela public terjangkau | Mac :9900 000 | ⚠️ Mac butuh tailscale/A2A hidup |

## 5. Catatan sebelum lanjut

1. **Backup cron belum terverifikasi** — sebelum menghapus apa pun di VPS, konfirmasi jadwal backup cadangan (15 Des) dan lakukan restore-test.
2. **Aplikasi OMB belum ada di Mac** — `p3-omb` tetap staging; `~/.openmausbot-ombnew` berisi secrets/souls + bots/config, belum DB live.
3. **A2A Mac** tidak listen; cocokkan dengan kebutuhan routing step 5.
4. **Arbitrage/pipatung** memang down/shell terbatas; jangan dihitung sebagai layanan yang hilang secara mendadak.
5. Wave 2 (tarball + 2 F0 + `kgl-tpu-push`) belum dieksekusi; butuh "gas" dan verifikasi restore dulu.

## 6. Perintah/bukti

- Mac: `curl /v1/models`, `sqlite3 ... count/sum(isActive)`, `du`, `find`/mode, `git log`.
- VPS (read-only): `hostname; uptime; df -h /; free -h`, `systemctl --user list-units`, `docker ps`, `ss -ltnp`, `du -sh`, `sha256sum`, `curl` domain.
- Vault: decrypt + `sha256sum -c` terhadap MANIFEST (43/43 OK), lalu hapus temp plaintext.
