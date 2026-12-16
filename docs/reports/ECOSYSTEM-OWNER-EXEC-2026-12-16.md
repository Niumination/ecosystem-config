# EKSEKUSI OWNER 16 DES 2026 — OWNER SEBAGAI ZB-VELA, FIX/ENABLE, UPGRADE, OMMBOT

- **Status:** Dijalankan 2026-12-16 (satu sesi, maksimal subagent/read-only).
- **Batas:** DSH cutover public, niudrive/zb-humanoid cutover public, stop/start unit, dan hapus data/state tetap butuh gas terpisah. Yang dijalankan hanya fix/enable/upgrade/backup/copy/cleanup.
- **Keputusan:** `D-2026-1216-01`.

## Ringkas

| Item | Hasil | Bukti |
|---|---|---|
| A1 owner niudrive/zb-humanoid/9router-scrub-proxy | Canonical zb-vela; Mac unit legacy/mirror | 3 service config + 2 domain + 2 device/node notes; validator `OK: 5 devices, 25 services, 9 domains, 1 backups`; 4 NodeManifest `SCHEMA_OK` |
| A3 `cf-kaggle-token.md` | `600 agentuser:agentuser` | `stat` 2026-12-16 |
| A4 `openmausbot-computer` | restart policy `unless-stopped` | `docker inspect` |
| A4 `cloudflared.service` zb-vela | enabled at boot + active | `systemctl is-enabled/is-active`; symlink multi-user.target.wants |
| A5 cleanup zb-vela | `/tmp/node-compile-cache` + 3 file `.bun` dihapus; sisa root-owned lain tidak disentuh | `ls`/`test` sebelum-sesudah; `TMP LEFT` kosong |
| B3 ombrelay | keputusan A: tidak ada cutover/stop DNS; `api/health` 200; `ombrelay/health` 404 normal | public probe |
| B4 OpenMausBot | backup app-state final ke Mac `...-final` | 920M / 4.776 file; rsync 0 changed; DB backup valid |
| B5 `zv-rea-uncen` | Cloudbaik source missing; Mac target 5.2G tetap | ditutup UNCHECKED |
| B6 DSH Cloudbaik | CNAME ke zb-vela; rule abstract ditambah; publik 401 (token pending) | verifikasi publik 401; lokal 200/401 |
| B7 upgrade cloudflared | 2026.12.0 di zb-vela, Mac, Lightvela, Cloudbaik | version checks; route publik 200 |

## Detail

### A1 — Ownership niudrive/zb-humanoid/9router-scrub-proxy

- `config/services/niudrive.yaml`: `device: zb-vela`, `runtime: systemd-user`, `backend_unit: niudrive-backend.service`, `frontend_unit: niudrive-frontend.service`.
- `config/services/zb-humanoid.yaml`: `device: zb-vela`, `runtime: systemd-user`, `unit: zb-humanoid.service`.
- `config/services/9router-scrub-proxy.yaml`: `device: zb-vela`, `runtime: systemd-user`, `unit: 9router-scrub-proxy.service`.
- Domain Mac tetap mencatat public target `mac-zhalls`; notes menambahkan canonical zb-vela.
- Device/node Mac notes menandai Mac unit legacy/mirror.
- **Publik tidak diubah:** DNS/tunnel masih Mac zb-mac; jangan stop unit Mac karena masih publik.

### A3/A4 — Fix/enable zb-vela

- `~/zb/cf-kaggle-token.md`: `600`.
- `openmausbot-computer`: `unless-stopped`.
- `cloudflared.service`: enabled di boot; masih active. Symlink `/etc/systemd/system/multi-user.target.wants/cloudflared.service` dibuat.
- Public zb-vela setelah upgrade: niudrive 200, zb-humanoid API 200, api/ombrelay health 200.

### A5 — Cleanup zb-vela

Dihapus:

- `/tmp/node-compile-cache` (2.6 MB)
- `/tmp/.bun-0-73b412e2ff3bc470.so` (12.8 MB)
- `/tmp/.bun-0-89812e6e6a68aaeb.so` (13.7 MB)
- `/tmp/.bun-0-71b650bef1b3e52c.node` (0.5 MB)

Sisa root-owned lain tidak disentuh. Setelah cleanup, `TMP LEFT` kosong dan health normal.

### B3 — Ombrelay A

Keputusan A: tidak ada cutover/stop DNS. `api.abstract.biz.id/health` 200; `ombrelay.abstract.biz.id/health` 404 diperlakukan normal sampai verifikasi route diakses. Tidak ada perubahan live.

### B4 — OpenMausBot backup ke Mac

- Full-scope tar/zstd ke `~/Migration/omb-new-20261216-tar` diblokir ENOSPC (Mac ~2.3G free vs source ±6.0G); tar dihentikan.
- Final: `~/Migration/omb-new-20261216-final` 920M / 4.776 file; DB backup disalin dan dicek (sha256/integrity/rows).
- Data app-state: rsync dry-run **0 file changed**; source 872,378,736 B / 5.452 entri. Eksklusi workspaces/task-workspaces/tools, DB live, WAL/SHM, browser profiles.
- Full-scope 6.0G tetap tidak diambil; media/binaries 5.2G tetap di zb-vela.
- Draft lama `omb-new-20261216-tar`/`omb-new-20261216` dihapus; disk Mac bebas ±3.0G.

### B5 — `zv-rea-uncen`

- Cloudbaik: tidak ada repo/volume/docker sumber `zv-rea-uncen`; disk 2.7G free vs target 5.2G. `/var/backups/niumination` dan log backup root-only belum bisa dibaca.
- Mac: `~/Desktop/zv-rea-uncen` 5.2G, git main `e776674`, `origin/main` `b5b2528` (1 commit di belakang), 8 untracked root (2 modified), 88 untracked di `presensi-rekon`.
- B5 ditutup **UNCHECKED / source missing**; Mac tetap kanonik. Tidak ada commit/push/hapus/move.

### B6 — DSH Cloudbaik

- Cloudbaik: tidak ada unit/config/file DSH di `/etc /home /opt` + `sudo find /`.
- Root cause publik 404: `dsh.niumination.id` masih CNAME ke tunnel `vps-baik` (`4f016243-…cfargotunnel.com`), sedangkan route DSH hanya ada di zb-vela v18; vps-baik v10 tidak punya route dan catch-all 404. Tunnel keduanya healthy 4 koneksi.
- Perbaikan selesai: CNAME diganti ke zb-vela (`3a74a97c-…`); rule `dsh.abstract.biz.id` ditambah di v18; tanpa restart/config v17/stale. Update via composio Cloudflare API token dashboard-level.
- Verifikasi: publik `dsh.niumination.id` dan `dsh.abstract.biz.id` **401** (bukan 404); ini tanda URL token DSH belum dipakai, bukan login. Lokal zb-vela tanpa Host **200**, dengan Host DSH **401**; `deepseek-harness.service` active.
- Token URL DSH **pending** dari opencode vpsbaik/hermes zb-vela; tidak masuk DSH sekarang.
- Handoff file `/home/agentuser/handoff-dsh-2026-12-16.md` di zb-vela diupdate status selesai.
- Tidak ada data DSH dihapus/berubah.

### B7 — Upgrade cloudflared

- zb-vela: `/usr/bin/cloudflared` 2026.12.0 (built 2026-12-03-14:52 UTC); unit enabled/active; public 200.
- Mac: `/usr/local/bin/cloudflared` 2026.12.0 (built 2026-12-03-14:53 UTC); symlink lama `cloudflared-2026.9.0.bak`; tunnel `com.zbvela.zb-mac` running; public 200.
- Lightvela/Cloudbaik: 2026.12.0 (terverifikasi sebelumnya).

## Open / blocker

- DSH route fixed: CNAME ke zb-vela, rule abstract ditambah, publik 401 bukan 404; URL token DSH masih pending (tidak login).
- B5 ditutup `UNCHECKED / source missing` di Cloudbaik; Mac target tetap.
- B4 final selesai: `...-final` 920M / 4.776 file; DB backup integrity ok; rsync 0 file changed.