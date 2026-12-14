# Laporan Ekosistem — zb-vela (2026-12-14)

Untuk: zb-vela (100.77.18.39) dan pemilik.
Sumber: repo `Niumination/ecosystem-config`, Mac `zhalls-macbook-pro`, dan hasil pull/verifikasi zb-vela.

## Update malam 2026-12-14 — pasca-eksekusi

- Repo: VPS pull ke `04813b2` per laporan; independent probe masih perlu.
- Disk: 84% (40G used, 7.7G free); tidak ada unit FAILED; `niudrive-backup` dinonaktifkan resmi.
- Backup: `zb-backup-full`/`zb-backup` diperbaiki dan sukses (70 MB tar.gz ke Drive); timer full backup 20 Des 02:30 tetap terjadwal.
- Services: 19 pada `6740b2b`; 20 setelah entry `hermes-gateway-zb-vela` ditambahkan di handoff ini.
- Z4: laporan final ini sudah masuk SSOT.
- Sisa: Z3 NodeManifest `mac/dsh/cloudbaik`, keputusan S1 cakupan backup, R1 upgrade cloudflared, qwen36, ombrelay A/B.

## Ringkasan

- Peran final: **zb-vela = hub SSOT/config/agents**, bukan host produksi utama dan bukan decommission. Lightvela = host produksi 24/7.
- D-2026-1214-11 sudah dicatat; D-01 vs D-09 resmi tuntas.
- T2 Lightvela selesai: 6 file service + `config/ecosystem.yaml`, validator `OK: 5 devices, 18 services, 9 domains, 1 backups`.
- NodeManifest Lightvela ditambahkan (`5a1f15f`), valid `ecosystem-node/v1`.
- Drift report zb-vela ada: listeners/timers/failed units/uptime 58 dicatat append-only.
- VPS terakhir pull: `5a1f15f`. Commit terbaru: `56b898b` (cleanup cloudflared Lightvela), `5a1f15f` (NodeManifest Lightvela), `191d2fc` (drift report Lightvela). VPS perlu pull `56b898b` bila ingin dokumen cleanup terbaru.
- File live zb-vela tidak disentuh untuk langkah ini.
- Cleanup cloudflared duplikat **selesai di Lightvela** commit `56b898b`; zb-vela tidak punya duplikat dan bukan tugasnya.

## Status zb-vela

| Area | Status | Catatan |
|---|---|---|
| Peran | hub SSOT/config/agents | D-11 |
| Repo sync | terakhir `5a1f15f`, bersih | perlu pull `56b898b` untuk dokumen cleanup |
| NodeManifest | `config/nodes/zb-vela.yaml` ada, schema v1 | OKE |
| Drift | listeners/timers/failed units/uptime 58 | append-only di device manifest |
| T2 | 18 services | validator OKE |
| File live | tidak disentuh | sesuai klaim |
| Qwen36 v4 | QUEUED | tanpa aksi; cancel+re-push sekali sore, lalu dashboard |

## Drift zb-vela (ringkas)

- Listeners belum tercatat: `100.77.18.39:9900` A2A, MySQL `:3306`, `:3080`, metrics/ephemeral — dicatat di `config/devices/zb-vela.yaml` (`listeners_full`).
- 4 timers: `launchpadlib-cache-clean`, `niudrive-backup`, `zb-backup-full`, `zb-backup` — dicatat.
- 3 unit user FAILED backup: `niudrive-backup`, `zb-backup-full`, `zb-backup` — aman karena final backup sudah di niudrive; dicatat sebagai failed units.
- Uptime 56 → 58 hari — diperbarui.

## Tugas terbuka zb-vela

1. Pull `56b898b` kalau perlu dokumen cleanup cloudflared terbaru; tidak ada tugas drift baru untuk langkah ini.
2. Qwen36 v4 tetap QUEUED; rencana cancel+re-push sekali sore lalu dashboard tanpa loop.
3. Cleanup cloudflared duplikat selesai di Lightvela (`56b898b`); zb-vela tidak punya duplikat dan bukan tugasnya.

## Bukti

- `docs/DECISIONS.md` D-2026-1214-11.
- `docs/registry/hermes-agents.md` baris zb-vela = `hub SSOT/config/agents`.
- `docs/reports/ECOSYSTEM-DRIFT-2026-12-14-zb-vela.md`.
- `config/nodes/zb-vela.yaml`.
- `config/services/` 18 services; validator OKE.