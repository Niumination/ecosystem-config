# CLEANUP-CLOUDFLARED-DUPLIKAT-2026-12-14

- **Gas pemilik:** "Gas" (16:57 WIB, chat Hermes Lightvela).
- **Aksi:** `systemctl --user disable --now cloudflared-tunnel.service`.
- **Hasil:**
  - `cloudflared.service` tetap **active** (unit tunggal yang dipertahankan).
  - `cloudflared-tunnel.service` → disabled (exit 0, symlink wants dihapus), tidak lagi berjalan.
  - Metrics port kini hanya :20242 (sebelumnya 20241 + 20242).
- **Verifikasi publik pasca-cleanup (semua via tunnel `lightvela`):**
  - maus.abstract.biz.id → 200
  - cuaca.abstract.biz.id → 200
  - www.abstract.biz.id → 200
  - mata.abstract.biz.id → 200
  - lightvela.ai → 200
  - cuaca-api.abstract.biz.id/healthz → 200 (origin 7455 juga 200)
- **Rollback (jika suatu saat diperlukan):** `systemctl --user enable --now cloudflared-tunnel.service`.
- **Catatan:** journal cloudflared mengingatkan versi 2026.10.0 usang (2026.12.0 tersedia) — upgrade lain waktu, bukan hari ini.

Status: cleanup selesai tanpa insiden.
