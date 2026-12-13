# Pengiriman Handoff zb-vela: Taildrop "sent" tanpa file → SSH Fallback — 2026-12-13

**Status:** Delivery terverifikasi (read-only). Tidak ada apply, migration, DNS change, service restart, atau penghapusan file.
**Waktu:** 2026-12-13 (mtime remote `2026-12-13 01:20:28 +0800` = ~00:20 WIB).
**Sumber:** `/Users/zaryu/Migration/zb-vela-handoff-2026-12-13.md`
**Tujuan:** `/home/agentuser/zb-vela-handoff-2026-12-13.md` di `zb-vela` (`100.77.18.39`, user `agentuser`)
**Related:** `docs/DECISIONS.md` D-2026-1212-04; `docs/reports/ECOSYSTEM-SSOT-PILOT-2026-12-13.md`; `docs/reports/HANDOFF-ZB-VELA-AUDIT-2026-12-10.md`

## 1. Ringkasan

- `tailscale file cp` dari Mac `zhalls-macbook-pro` ke `zb-vela` melaporkan terkirim, tetapi **tidak ada berkas yang muncul** di path remote yang diperiksa.
- Pengiriman diulang lewat **SSH** (`agentuser@zb-vela`) ke `/home/agentuser/zb-vela-handoff-2026-12-13.md`.
- Berkas diterima: **6.127 byte**, SHA-256 `66572ffa20a5372a96061243046fa923bd437f3a41e13d3219197fef99ea2db2` — cocok dengan sumber lokal.
- Salinan scratch sumber **tetap ada dan tidak dihapus**.

## 2. Kronologi

1. **Taildrop:** `tailscale file cp` dari Mac → `zb-vela`; pemanggilan melaporkan berhasil (status "sent"/exit 0).
2. **Verifikasi sisi tujuan (SSH read-only):** tidak ada berkas handoff di `/home/agentuser` maupun path yang diperiksa saat itu. Daftar path yang dicek pada sesi awal **UNCHECKED** (tidak ada log/transkrip yang tersimpan di repo).
3. **Fallback:** pengiriman ulang melalui SSH (`ssh agentuser@zb-vela`) dengan input stdin ke `/home/agentuser/zb-vela-handoff-2026-12-13.md`.
4. **Verifikasi:** `ls -l`, `sha256sum`, `wc -c` di sisi remote → ukuran dan hash cocok; mtime `2026-12-13 01:20:28 +0800`.

## 3. Bukti (diulang saat dokumen ini ditulis)

| Item | Lokal (Mac) | Remote (`zb-vela`) |
|------|-------------|--------------------|
| Path | `/Users/zaryu/Migration/zb-vela-handoff-2026-12-13.md` | `/home/agentuser/zb-vela-handoff-2026-12-13.md` |
| Ukuran | 6.127 B | 6.127 B |
| SHA-256 | `66572ffa20a5372a96061243046fa923bd437f3a41e13d3219197fef99ea2db2` | `66572ffa20a5372a96061243046fa923bd437f3a41e13d3219197fef99ea2db2` |
| Owner/mode | `zaryu:staff`, `644` | `agentuser:agentuser`, `644` |
| mtime | 2026-12-13 00:16 | 2026-12-13 01:20:28 +0800 |

Perintah/eksekusi yang dipakai:

- `sha256sum /Users/zaryu/Migration/zb-vela-handoff-2026-12-13.md` → hash di atas.
- `ssh agentuser@zb-vela 'sha256sum /home/agentuser/zb-vela-handoff-2026-12-13.md; wc -c /home/agentuser/zb-vela-handoff-2026-12-13.md'` →
  `66572ffa20a5372a96061243046fa923bd437f3a41e13d3219197fef99ea2db2  /home/agentuser/zb-vela-handoff-2026-12-13.md` dan `6127`.
- `ssh agentuser@zb-vela 'ls -l /home/agentuser/zb-vela-handoff-2026-12-13.md'` → `-rw-r--r-- 1 agentuser agentuser 6127 Dec 13 01:20`.
- Pemeriksaan duplikat: di `/home/agentuser` hanya ada satu berkas ber-pola `zb-vela-handoff*` (yaitu file yang diterima via SSH); di Mac hanya satu berkas dengan nama itu (salinan scratch di `Migration/`).

## 4. Catatan teknis

- `tailscale file cp` melaporkan status dari **sistema pengirim**. "Sent"/exit 0 bukan konfirmasi bahwa berkas diterima atau terbaca di node tujuan.
- Kaidah: jangan gunakan status sender sebagai sinyal sukses untuk handoff data. Verifikasi di tujuan (`ls -l` + `sha256sum` + ukuran) sebelum dianggap terkirim.
- SSH + stdin tidak bergantung pada state Taildrop; untuk dokumen kecil (~6 KB) ini jalur yang deterministik.
- Kesalahan upload/truncation tidak terdeteksi dari sender; hash di tujuan adalah satu-satunya bukti isi sama.

## 5. Kepatuhan & dampak

- Tidak ada file/direktori dihapus; tidak ada service berubah; tidak ada DNS/config yang diubah; tidak ada secret yang disalin ke dokumen.
- Hanya verifikasi read-only di `zb-vela` plus satu berkas dokumen baru di repo ini.
- Salinan scratch `/Users/zaryu/Migration/zb-vela-handoff-2026-12-13.md` masih ada (6.127 B, hash sama) dan tidak dihapus.

## 6. UNCHECKED

- Daftar path remote yang diperiksa pada percobaan taildrop awal — **UNCHECKED** (tidak ada log sesi tersimpan).
- Penyebab teknis kegagalan Taildrop (versi/state daemon, ACL, jalur) — **UNCHECKED**; tidak diinvestigasi lebih dalam karena file kecil sudah berhasil lewat SSH dan lingkup read-only.