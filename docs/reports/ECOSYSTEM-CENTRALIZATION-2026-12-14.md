# ECOSYSTEM-CENTRALIZATION-2026-12-14

- **Status:** Registry consolidation (read-only terhadap infrastruktur). Tidak ada perubahan layanan, DNS, tunnel, atau data.
- **Waktu:** 2026-12-14 ~13:30–14:00 WIB.
- **Pemicu:** Keputusan pemilik via chat Hermes Lightvela: "VPS yang akan digunakan setelah ini tetap di sini (Lightvela), hanya pengaturan/konfigurasi ekosistem proyek yang akan terpusat ke repo ecosystem-config."
- **Keputusan:** D-2026-1214-01.

## 1. Hasil

### 1.1 Lightvela naik ke primary-host + inventaris penuh
Probe live read-only (14 Des):
- Host `VM-6-34-ubuntu` (`100.65.20.34` tailnet), uptime 51 hari, load rendah, disk **14G bebas / 73%** — paling sehat di ekosistem.
- User systemd (10): agroclimate-api, agroclimate, cloudflared, cloudflared-tunnel, hermes-gateway, lightvela-dash, mata-loop, mata-web, nine-router (+ dbus/gpg standard).
- System penting: lightvela-hermes-host-*, lightvela-loopback-*, vela-novnc/x11vnc/xvfb/desktop-wm, docker, tailscaled, opencraft-desktop-*.
- Listener terpetakan: 7444/7455 (agroclimate www/api), 8080 (lightvela-dash), 8787 (mata-web), 20128 (9router), 8799+8809 (OMB/webhook), 5433 (satudata-db), 6080/5900 (noVNC), 9900 (A2A Hermes tailnet), 9119 (hermes internal), 20241/20242 (cloudflared metrics).
- Docker (3, semua healthy): omb, satudata-db (5433), openmausbot-computer.
- Hermes: gateway aktif, 9 cron job (3 aktif: Backup Harian LightVela→GitHub, 9router Health-Check 6h, 9router Sync Meta 24h), tanpa profiles/.
- Publik: `maus.abstract.biz.id` 200, `cuaca.abstract.biz.id` 200.
- Agroclimate: Sprint C 2.3.4; paket A4 kontrak integritas banjir live sejak 14 Des (`/api/flood` aditif, `/api/freshness` baru; commit 61c74b9/4ad08f9/44c3992 di repo niu-gayo-agroclimate).

Status inventory internal: **dari PARTIAL → FULL** (menutup gap di ECOSYSTEM-SSOT-INVENTORY-2026-12-13 §4).

### 1.2 Perubahan registry
- `config/devices/lightvela.yaml`: role → `primary-host`, inventaris 14 Des lengkap (services, listeners beranotasi, docker, hermes, public probes), notes baru D-2026-1214-01.
- `docs/DECISIONS.md`: entri D-2026-1214-01.
- Laporan ini.

### 1.3 Temuan tambahan (tidak diubah, catatan untuk Hermes Mac)
- **Gap pre-existing:** `config/ecosystem.yaml` mengindeks 15 file `services/*.yaml`, tetap direktori `config/services/` **tidak pernah ada di git** (tidak di commit bb814ef maupun mana pun; diverifikasi `git log --all`). Akibatnya `scripts/validate-ecosystem.py` gagal: `FAIL: services omb-mac: missing file`. Validator butuh `yq` (mikefarah-style) — di Lightvela dipasang shim Python minimal di `~/.local/bin/yq`. **Hermes Mac disarankan membuat 15 file services/*.yaml dari inventaris 14 Des ini** (lihat §2).
- Lightvela tidak punya `yq` bawaan; shim di `~/.local/bin/yq` (yaml→json, hanya mendukung bentuk `yq -o=json . file`).

## 2. Saran langkah Hermes Mac (wilayah kerja repo)

1. `git pull` → ambil commit konsolidasi ini.
2. **Buat `config/services/*.yaml` (15 file)** sesuai indeks `ecosystem.yaml`, sumber data: `config/devices/*.yaml` + laporan inventory 13 Des + §1.1 di atas. Setelah lengkap, `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml` harus `OK`. Schema node ada di `config/schema/ecosystem-node.schema.json`.
3. **Konsolidasi konfigurasi proyek Lightvela** ke `config/` (Fase 4): ringkasan stack agroclimate (CF tunnel abstract.biz.id: dash :7333/www :8080/cuaca :7444/api :7455, UFW deny-in), OMB (host network, docker.sock group_add 988, 27 instance config), SatuData (postgres :5433, repo satudata-acehtengah), 9router combo (cron 6h, DB sqlite SSOT). Simpan sebagai referensi registry, **bukan** menimpa file live — `~/.hermes/config.yaml` dll tetap satu-penulis (AGENTS.md §2).
4. **zb-vela:** lanjutkan rencana rebuild D-2026-1213-07/08; Lightvela kini resmi menutup peran "host tetap" sehingga dekomisi 17 Des tinggal soal backup sehat + gas pemilik.
5. Pembaruan status lain (Mac, Cloudbaik, DSH) tinggal edit file device masing-masing — Lightvela tidak lagi menghalangi.

## 3. Bukti
- Perintah probe: `hostname`, `uptime`, `df -h /`, `systemctl --user/system list-units`, `ss -lntp`, `docker ps`, `hermes status`, `curl` publik, baca `~/.hermes/cron/jobs.json`.
- Tidak ada nilai secret dibaca; hanya metadata/ struktur.
