# Laporan Drift Ekosistem — 2026-12-14 (zb-vela)

> **Read-only.** Tidak ada live service yang diubah. Validasi NodeManifest: **OK** (schema `ecosystem-node/v1`).

## Ringkasan

| Area | SSOT | Live | Status |
|---|---|---|---|
| Repo sync (VPS) | origin/main `56b898b` | `git status` bersih, ff-only | ✅ sinkron |
| NodeManifest schema | `config/nodes/zb-vela.yaml` | jsonschema v1 | ✅ LULUS |
| Disk | 4,5G bebas (91%) | 4,6G bebas (91%) | ✅ match |
| Cloudflared | active (zb-humanoid-quick) | active; unit disabled di boot | ⚠️ aktif tapi belum `enabled` |
| Hermes profiles | default, developer, researcher, writer | sama | ✅ match |
| Services berjalan | 10 unit tercatat | 10 unit sama, semua running | ✅ match |
| Uptime | 56+ hari | 58 hari | ✅ diperbarui |

## Temuan drift

1. **Listeners** — sudah dicatat append-only di `config/devices/zb-vela.yaml` (`listeners_full`) pada `7bbb04a`: `:9900`, `:3306`, `:3080`, metrics/ephemeral. Masih perlu review permanen vs dinamis.
2. **3 unit user FAILED** — `niudrive-backup`, `zb-backup-full`, `zb-backup` — sudah dicatat sebagai failed units; aman karena final backup sudah di niudrive. Pertimbangan: nonaktifkan atau biarkan; butuh keputusan.
3. **Timers** — `launchpadlib-cache-clean`, `niudrive-backup`, `zb-backup-full`, `zb-backup` — sudah dicatat.
4. **Uptime** — 56 → 58 hari sudah diperbarui.
5. **Cloudflared boot resilience** — unit aktif tetapi `is-enabled` = disabled. Untuk otomatis hidup setelah reboot, perlu `systemctl enable cloudflared` (gas/otoritas).

## Langkah lanjutan

- Pull `56b898b` sudah diterima di Mac; VPS perlu pull bila ingin dokumen ini.
- Keputusan: nonaktifkan/tetapkan 3 unit backup FAILED.
- Gas: `systemctl enable cloudflared` di zb-vela supaya otomatis setelah reboot.
