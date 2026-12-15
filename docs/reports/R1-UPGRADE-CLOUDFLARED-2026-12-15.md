# R1-UPGRADE-CLOUDFLARED-2026-12-15 (Lightvela)

- **Gas:** pemilik "lanjutkan" (15 Des, chat Hermes Lightvela). Sesi tunggal: upgrade cloudflared.
- **Sebelum:** cloudflared 2026.10.0 (apt, repo tanpa 2026.12.0).
- **Aksi:**
  1. Backup config: `~/.cloudflared/config.yml.bak-20261215`.
  2. Unduh `.deb` resmi dari GitHub release `2026.12.0` (19.9 MB, Debian binary package terverifikasi `file`).
  3. `sudo dpkg -i` → 2026.10.0 → **2026.12.0** (built 2026-12-03).
  4. `systemctl --user restart cloudflared.service` → exit 0.
- **Verifikasi pasca-upgrade:**
  - Unit active; 4 koneksi tunnel terdaftar (QUIC, sin19/sin07, X25519MLKEM768).
  - Publik semua 200: maus, cuaca, www, mata, lightvela.ai, cuaca-api/healthz.
  - `cloudflared-tunnel.service` tetap disabled (tidak bangkit kembali).
- **Rollback:** `sudo dpkg -i` paket 2026.10.0 lama / `apt-get install cloudflared=2026.10.0`; config backup tersedia.
- **R1 SELESAI.**
