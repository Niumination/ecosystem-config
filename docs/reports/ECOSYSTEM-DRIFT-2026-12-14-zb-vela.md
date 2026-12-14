# Laporan Drift Ekosistem — 2026-12-14 (zb-vela)

> **Read-only.** Tidak ada live service yang diubah. Validasi NodeManifest: **OK** (schema `ecosystem-node/v1`).

## Ringkasan

| Area | SSOT | Live | Status |
|---|---|---|---|
| Repo sync (VPS) | origin/main `535c5db` | `git status` bersih, ff-only | ✅ sinkron |
| NodeManifest schema | `config/nodes/zb-vela.yaml` | jsonschema v1 | ✅ LULUS |
| Disk | 4,5G bebas (91%) | 4,6G bebas (91%) | ✅ match |
| Cloudflared | active (zb-humanoid-quick) | active | ✅ match |
| Hermes profiles | default, developer, researcher, writer | sama | ✅ match |
| Services berjalan | 10 unit tercatat | 10 unit sama, semua running | ✅ match |
| Uptime | 56+ hari | 58 hari | ⚠️ stale kecil, tidak material |

## Temuan drift (perlu commit kecil berikutnya)

1. **Listeners tidak tercatat di SSOT** (live `ss -tlnp`):
   - `100.77.18.39:9900` — A2A zb-up endpoint via Tailscale (KEPUTUSAN lama zb-up.sh)
   - `127.0.0.1:3306` — MySQL
   - `127.0.0.1:3080`, `127.0.0.1:20241`, `127.0.0.1:19120/19121`, port ephemeral 4xxxx — perlu review mana permanen vs dinamis
2. **3 unit user FAILED** (tidak tercatat): `niudrive-backup`, `zb-backup-full`, `zb-backup` — aman (backup final sudah di niudrive, run 133816), tapi status harus dicatat atau unit dinonaktifkan.
3. **Timers** tidak tercatat: `launchpadlib-cache-clean`, `niudrive-backup`, `zb-backup-full`, `zb-backup`.
4. Uptime `56+` → update ke `58` saat commit berikutnya.

## Langkah lanjutan (usulan, butuh persetujuan)

- Commit kecil: tambahkan listeners/timers/failed-units ke `config/devices/zb-vela.yaml` (append-only notes, tanpa sentuh live service).
- Lightvela: pull repo dulu di device itu, baru drift report-nya sah (disarankan Hermes Mac; Mac & VPS sudah sinkron `535c5db`).
