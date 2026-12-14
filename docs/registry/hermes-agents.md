# Registry Hermes Agent — SSOT (D-2026-1214-09)

> **Sumber kebenaran tunggal** untuk semua Hermes agent di seluruh device.
> Device lain **pull** dari repo ini; perubahan dicatat di `docs/DECISIONS.md`.
> Tanpa secret — hanya nama host, IP tailscale, port, dan referensi vault.

## Konvensi

- `host utama` = device yang menjalankan gateway + layanan produksi.
- `hub SSOT` = device tempat repo ini dikelola aktif (clone kerja).
- Status device mengikuti `config/devices/*.yaml` (bukti probe + timestamp wajib).

## Daftar Hermes Agent

| # | Device | Address (tailscale) | Role | Profile Hermes | Status |
|---|---|---|---|---|---|
| 1 | **zb-vela** | `100.77.18.39` | hub SSOT/config/agents | default, developer, researcher, writer | 🟢 active |
| 2 | **Mac zhalls** (`zhalls-macbook-pro`) | `100.120.57.37` | mitigasi/staging (bukan target 24/7, D-2026-1212-03) | default (local) | 🟢 active |
| 3 | **lightvela** | `100.65.20.34` | host produksi 24/7 (D-2026-1214-01; inventaris penuh 14 Des) | default (hermes-gateway.service) | 🟢 active |
| 4 | **cloudbaik** | `100.107.73.10` | client-workstation — **tanpa Hermes** | — | ⚪ no-hermes |

## Aturan perubahan

1. Manifest device: `config/devices/<device>.yaml` — satu sumber status device.
2. Keputusan arsitektur/kebijakan: `docs/DECISIONS.md` (append-only).
3. Registry ini hanya mengindex; detail teknis tetap di manifest + registry lain.
4. Device baru: tambahkan device yaml + baris di tabel + keputusan di DECISIONS.
5. Perubahan tanpa bukti probe = status `unverified`, bukan `active`.

## Riwayat sinkron

| Tanggal | Peristiwa |
|---|---|
| 2026-12-14 | SSOT diresmikan (D-2026-1214-09); zb-vela ditetapkan host utama + hub; repo lokal non-SSOT dihapus (D-2026-1214-10) |
| 2026-12-14 | D-2026-1214-11: peran final — Lightvela host produksi 24/7; zb-vela hub SSOT/config/agents |
