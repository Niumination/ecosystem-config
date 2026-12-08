# SSH via Tailscale to VPS zb-vela — 2026-12-06

- **Status:** AKTIF & terverifikasi — Mac → VPS `zb-vela`, user `agentuser`.
- **Sumber verifikasi:** (a) uji terminal langsung oleh pemilik, berhasil masuk; (b) retest agent dari Mac pada sesi yang sama.
- **Konfigurasi di VPS zb-vela:**
  - `tailscale set --ssh=true` — Tailscale SSH enabled, RunSSH terverifikasi `true`.
  - `sshd` berjalan di port 22; `PubkeyAuthentication` dan `PasswordAuthentication` keduanya `yes`.
  - User `agentuser`, shell bash normal.
- **Cara akses dari Mac (`zhalls-macbook-pro`, `100.120.57.37`):**
  - `ssh agentuser@zb-vela`
  - `ssh agentuser@100.77.18.39`
  - `tailscale ssh agentuser@zb-vela` — auth otomatis via identity Tailscale tanpa password, selama ACL tailnet mengizinkan `zhalls-macbook-pro` → `zb-vela` port 22 (ACL default allow-all langsung masuk).
- **Hasil retest agent:**
  - SSH normal (`ssh ... agentuser@100.77.18.39 'hostname; whoami; id -un'`): `VM-11-184-ubuntu` / `agentuser` / `agentuser`, exit 0.
  - Tailscale SSH (`tailscale ssh agentuser@zb-vela 'hostname; whoami'`): `VM-11-184-ubuntu` / `agentuser`, exit 0.
- **Taildrop:**
  - Kirim dari Mac: `tailscale file cp ~/file.txt zb-vela:`
  - Terima di VPS: `tailscale file get ~/zb`
- **Registry hidup:** `docs/registry/infrastructure-topology.md` §4.1 + baris Cara-Akses §7 diperbarui pada tanggal yang sama.

## Bukti

- Retest SSH normal: output `VM-11-184-ubuntu` / `agentuser` / `agentuser`, exit `0`.
- Retest Tailscale SSH: output `VM-11-184-ubuntu` / `agentuser`, exit `0`.
- Uji pemilik dari terminal langsung: reported success (aklamologi input pemilik; tidak diklaim sebagai hasil probe agent).
