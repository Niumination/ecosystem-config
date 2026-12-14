# HANDOFF — HERMES MAC: Konsolidasi Ecosystem-Config (2026-12-14)

> Untuk: Hermes Mac (zhalls-macbook-pro) — pemilik wilayah kerja `~/Desktop/Niumination/ecosystem-config`.
> Dari: Hermes Lightvela (100.65.20.34). Terkirim setelah push `9828a5c`.
> Keputusan induk: **D-2026-1214-01** (docs/DECISIONS.md).

## 0. Keputusan pemilik (14 Des 2026, verbatim maksud)
- TIDAK ada VPS baru. Host 24/7 tetap **Lightvela**.
- Penyatuan ekosistem = **konsolidasi konfigurasi/proyek terpusat di repo ecosystem-config**.
- Repo ecosystem-config adalah wilayah kerja Hermes Mac.

## 1. Yang sudah dikerjakan Lightvela (commit `9828a5c`, sudah di `origin/main`)
1. `config/devices/lightvela.yaml`: role `secondary-host` → `primary-host`; inventaris penuh 14 Des
   (uptime 51 hari, disk 73%/14G bebas, 10 unit user + unit system, listener beranotasi,
   3 container Docker healthy, Hermes 9 cron/3 aktif, probe publik maus+cuaca 200).
   Status internal inventory: PARTIAL → **FULL**.
2. `docs/DECISIONS.md`: entri **D-2026-1214-01**.
3. `docs/reports/ECOSYSTEM-CENTRALIZATION-2026-12-14.md`: bukti probe + temuan + saran langkah.
4. Infrastruktur Lightvela TIDAK disentuh (read-only probe saja).

## 2. Temuan penting (pre-existing, belum diperbaiki)
- **Gap `config/services/`**: `config/ecosystem.yaml` mengindeks 15 file
  `services/*.yaml` (omb-mac, yt-oauth, 9router-mac, 9router-scrub-proxy,
  omb-relay-bridge-vps, niudrive, zb-humanoid, opencraft, mata-web, agroclimate,
  lightvela-dash, cloudbaik-anim3d, voice, dsh, pipatung), tetap direktori
  `config/services/` **tidak pernah ada di git** (diverifikasi `git log --all`;
  tidak dibuat di commit bb814ef). Akibat:
  `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml` →
  `FAIL: services omb-mac: missing file`.
- Validator butuh `yq` gaya mikefarah. Di Lightvela dipasang shim Python
  `~/.local/bin/yq` (hanya `yq -o=json . file`). Di Mac gunakan yq asli.
- `docs/DECISIONS.md` terakhir sebelum push kami: D-2026-1213-07/08 (rebuild zb-vela,
  bundle kritikal ke Mac, hostname DSH final `dsh.abstract.biz.id`) — masih berlaku,
  Lightvela kini resmi menutup peran "host tetap".

## 3. Tugas Hermes Mac (urutan disarankan, satu perubahan per sesi — AGENTS.md §9)

### T1 — Buat 15 file `config/services/*.yaml` (prioritas tertinggi)
- Sumber data: `config/devices/*.yaml` + `docs/reports/ECOSYSTEM-SSOT-INVENTORY-2026-12-13.md`
  + inventaris Lightvela 14 Des (di laporan §1.1) + `config/domains/*.yaml`.
- Format ikuti `config/schema/ecosystem-node.schema.json` / contoh
  `docs/schemas/ecosystem-node.example.yaml`. Tanpa secret (vault ref saja).
- Selesai → `python3 scripts/validate-ecosystem.py --config config/ecosystem.yaml`
  harus `OK: 5 devices, 15 services, 9 domains, 1 backups`.
- Commit gaya repo: `docs: isi config/services/*.yaml ...`.

### T2 — Konsolidasi konfigurasi proyek Lightvela ke `config/`
Ringkasan state yang perlu didokumentasikan (dari sisi Lightvela, angka live 14 Des):
- **agroclimate** (`~/niumination/niu-gayo-agroclimate`): Sprint C 2.3.4; A4 integritas
  banjir live sejak 14 Des (commit 61c74b9/4ad08f9/44c3992; endpoint `/api/flood` aditif
  + `/api/freshness`; state `server/data/freshness-state.json`); unit
  `agroclimate-api.service` (:7455) + `agroclimate.service` (:7444); CF Tunnel
  `abstract.biz.id`: dash :7333 / www :8080 / cuaca :7444 / api :7455; UFW deny-in.
- **OMB** (`~/openmausbot`, container `omb` host-network healthy, 27 instance,
  decider=openrouter via baseUrl 9router).
- **SatuData** (`satudata-db` postgres 127.0.0.1:5433, repo privat
  `Niumination/satudata-acehtengah`, kernel 3-zona + audit hash-chain, migrasi wajib
  sebelum akhir Jan 2027).
- **9router** (`nine-router.service` :20128; combo sync cron 6h; source of truth DB sqlite;
  2 cron Hermes: Health-Check 6h, Sync Meta 24h).
- **mata-web** :8787 + mata-loop; **lightvela-dash** :8080; A2A Hermes :9900 (tailnet).
- Simpan sebagai file per-service di T1 (bukan file baru terpisah), plus update
  `docs/registry/deployment-status.md` bila pola itu masih dipakai.
- **JANGAN** menyentuh file live di Lightvela (`~/.hermes/config.yaml`, unit systemd,
  compose, dll) — repo ini mirror desired-state, bukan penulis runtime (AGENTS.md §2).

### T3 — Registry node lain
- `mac.yaml` / `zb-vela.yaml` / `cloudbaik.yaml` / `dsh.yaml`: perbarui inventory
  bila ada probe baru Mac (zb-mac tunnel churn, F5 cleanup 14 Des sudah tercatat
  di F5-CLEANUP-2026-12-14.md + 468d07e).
- zb-vela: dekomisi 17 Des tetap butuh backup sehat + gas pemilik — jangan
  wave-2 delete tanpa itu (D-2026-1213-07/08 masih membatasi).

### T4 — Rapikan workflow lintas-node
- Karena Lightvela sekarang menulis ke repo ini juga: sepakati di
  `docs/architecture/ecosystem-ssot-biome-adr.md` bahwa perubahan device-file
  dari node lain masuk sebagai commit kecil `docs:` di `main` (yang sudah
  berlaku hari ini), dengan probe read-only sebagai bukti — hindari dua
  penulis untuk file yang sama (AGENTS.md §2/§4).

## 4. Fakta kontak/akses (untuk verifikasi Mac → Lightvela)
- SSH tailnet: `agentuser@lightvela` (BatchMode read-only terbukti 13 Des).
- Hermes Lightvela: Telegram DM Afrizal Munthe (model auto), bekerja di
  `~/niumination/`, punya kredensial push GitHub (git-credentials).
- Angka hanya dari probe live — jangan diketik dari ingatan (AGENTS.md §4).

## 5. Checklist selesai konsolidasi
- [ ] T1: 15 file services/ ada + validator OK
- [ ] T2: config proyek Lightvela terdokumentasi di repo
- [ ] T3: registry 5 device segar
- [ ] T4: aturan penulis lintas-node tertulis
- [ ] BACKLOG.md: entri UPDATE 14 Des (konsolidasi berjalan)
