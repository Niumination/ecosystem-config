# Audit Handoff zb-vela → Mac (Taildrop) — 10 Des 2026

**Sumber:** HANDOFF-MAC-2026-12-10.md + paket yang diterima di `~/Downloads` + sisi VPS `zb-vela` (100.77.18.39, user `ubuntu`, sudo tersedia).
**Cara kerja:** verifikasi hash paket & fase2, dekripsi bundle ke scratch lalu bandingkan SHA-256 tiap entri manifest, dan **listing saja** (tanpa ekstraksi) untuk artefak di `/tmp` VPS. Tidak ada file yang dihapus dalam sesi ini.

## 1. Ledger handoff (semua file via taildrop)

| # | File | Dari | Ukuran | Hash / catatan | Status |
|---|------|------|--------|----------------|--------|
| 1 | `cred-export-20261207-0118.tar.gz.gpg` | zb-vela (7 Des) | 659.644 B | `18276eba…ae6584` — cocok catatan & rekonsiliasi | ✅ vault, terenkripsi, dicek 43/43 |
| 2 | `PASSPHRASE.txt` + `README.md` | (dikeluarkan bersama bundle) | 24 B / 1.550 B | dir 700, file 600 | ✅ |
| 3 | `migration-pack-20261210.tar.gz.gpg` | zb-vela (9 Des 23:41) | 198.467.923 B | `d41abbe67d70a3be28c3eb505b9fde05c7bca93efac0763b63e8c90c29cefdab` = catatan HANDOFF = file `.sha256` | ✅ salinan Mac identik |
| 4 | `migration-pack-20261210.sha256` | zb-vela | 106 B | berisi hash + path absolut `/tmp/…` (lihat temuan A) | ✅ hash benar, path tidak cocok di Mac |
| 5 | `fase2-pack.tar.gz` | zb-vela (10 Des) | 5.586 B | `61abe35f1d145ba29edcedfcf34fc4b2b363d6400671fcb0db79d08d7f57c3ef` = Mac = VPS | ✅ identik |
| 6 | `fase3-runbook.md` | zb-vela | 2.901 B | dibaca (Fase 3 runbook restore runtime) | ✅ ada |
| 7 | `HANDOFF-MAC-2026-12-10.md` | zb-vela | 6.292 B | dokumen handoff utama (77 baris) | ✅ ada |

Dua kit sebelumnya (sudah diverifikasi pada sesinya): lightvela restore kit 104 MB (9 file, GPG fingerprint `CC962314…DD3E`) dan duplikat Taildrop dihapus setelah SHA-256 match.

## 2. Verifikasi bundle kredensial (7 Des)

- Dekripsi dengan `PASSPHRASE.txt` (24 B, 1 baris tanpa newline, mode 600) → **rc=0**
- Tar: **72 member = 44 file + 28 direktori**, 0 symlink
- `MANIFEST.txt`: **43 entri**; verifikasi: **43 cocok, 0 mismatch, 0 hilang, 0 file tanpa entri** (MANIFEST sendiri bukan entri — konsisten)
- 14 file ber-mode world-readable di dalam tar = mode asli pemilik VPS (sqlite, config cloudflared/opencode) — bukan penambahan kita; bundle terenkripsi, jadi aman di sela
- Bundle tetap terenkripsi; plaintext verifikasi lama sudah dihapus; tidak ada duplikat di `~/Downloads`/`_archive`
- Passphrase unik (hash berbeda) dari kit lightvela — tidak dipakai bersama

## 3. Sisa artefak di sisi VPS (read-only, periksa saja)

| Lokasi | File | Tindak lanjut |
|--------|------|---------------|
| `/tmp` | `migration-pack-20261210.tar.gz.gpg` (198 MB) | Duplikat terenkripsi dari yang sudah ada di Mac — aman dihapus setelah F3 dipakai |
| `/tmp` | `fase2-pack.tar.gz` (5.586 B) | Identik dengan yang di Mac — boleh dihapus |
| `/tmp` | `migration-pack-20261210.sha256` (106 B) | Sumber checksum — boleh dihapus setelah catatan dicatat |
| `/tmp` | `zb-backup-20261207-005412.tar.gz` (50.578.999 B) | ⚠️ **plaintext**: hermes `state.db`, `messages.db`, `runtime.db`, `config.json` + systemd units. Tanpa MANIFEST. Bukan bundle kredensial, tapi berisi DB sesi → sisa data terenkripsi tidak ada, bersihkan |
| `/tmp` | `zb-final-vault-20261209-233644.tar.gz` (299.890 B) + `zb-final-var-…846 B` | Artefak F0 (vault/var) — periksa apakah masih dibutuhkan F3; jika tidak, bersihkan |
| `/root` | — | Bersih dari paket (hanya `.9router/.cloudflared/.gnupg` live, normal) |

`/tmp` total 1,8 GB (termasuk venv lain).

**Status 10 Des (gelombang 1):** 4 dari 6 target terhapus dan terverifikasi hilang; dua paket F0 (`zb-final-vault`/`zb-final-var`) **masih ada** — lihat §6.

## 4. Temuan

- **A — `.sha256` berpath absolut:** file di Mac berisi path `/tmp/migration-pack-20261210.tar.gz.gpg`, jadi `sha256sum -c` akan gagal di Mac. Hash-nya sendiri benar; perbaikannya kosmetik (simpan baris checksum tanpa path).
- **B — DB hermes plaintext di `/tmp`:** `zb-backup-20261207-005412.tar.gz` membawa `state.db`/`messages.db`/`runtime.db` tanpa enkripsi. Risiko: data sesi & isi DB terbaca siapa pun yang punya akses `/tmp`/host. Saran: hapus setelah F3 selesai dan tidak diperlukan lagi.
- **C — Passphrase bundle pernah tercatat di riwayat chat/riwayat VPS:** bila benar, enkripsi bundle kehilangan sebagian perlindungan. Saran: buat ulang bundle dengan passphrase baru yang hanya ada di vault (600), lalu buang yang lama.
- **D — Paket duplikat di `/tmp`:** `.gpg` 198 MB + `fase2-pack` + `.sha256` masih ada di VPS padahal versi utuh sudah di Mac dan sudah di-hash. Tidak berbahaya (terenkripsi / kecil), tapi memakan `/tmp` 1,8 GB.

## 5. Rekomendasi eksekusi (menunggu persetujuan pemilik — tidak dieksekusi)

1. `sudo rm -f /tmp/zb-backup-20261207-005412.tar.gz /tmp/zb-final-vault-20261209-233644.tar.gz /tmp/zb-final-var-20261209-233644.tar.gz`
2. `rm -f /tmp/migration-pack-20261210.tar.gz.gpg /tmp/fase2-pack.tar.gz /tmp/migration-pack-20261210.sha256` (setelah F3 selesai)
3. Ganti `migration-pack-20261210.sha256` di Downloads dengan baris checksum tanpa path (opsional)
4. Re-encrypt bundle zb-vela dengan passphrase baru bila temuan C terbukti terjadi (jalur: buang PASSPHRASE lama, buat baru, tar ulang dari sumber VPS, verifikasi ulang 43/43)

Semua langkah di atas aksi destruktif/sisi VPS → menunggu "gas" eksplisit.

## 6. Gelombang 1 — eksekusi pemilik (10 Des 2026)

Eksekusi oleh pemilik VPS, diverifikasi ulang dari Mac via SSH read-only.

| Target (§5) | Hasil verifikasi |
|-------------|------------------|
| `zb-backup-20261207-005412.tar.gz` | ✅ terhapus (hilang) |
| `migration-pack-20261210.tar.gz.gpg` | ✅ terhapus (hilang) |
| `fase2-pack.tar.gz` | ✅ terhapus (hilang) |
| `migration-pack-20261210.sha256` | ✅ terhapus (hilang) |
| `zb-final-vault-20261209-233644.tar.gz` | ⚠️ **masih ada** (299.890 B) |
| `zb-final-var-20261209-233644.tar.gz` | ⚠️ **masih ada** (846 B) |

- Disk `/` VPS: **4,9 GB bebas (90%)** — cocok laporan pemilik (3,9 → 4,9 GB)
- `/tmp` sisa relevan: `kgl-tpu-push/` (1 ipynb + kernel-metadata, TPU) dan `kgl-tpu-out/` (kosong) — keduanya **bukan** target gelombang 1; `kgl-tpu-push` dijadwalkan dihapus setelah F3 dipakai
- `/tmp` juga memuat artefak lain yang bukan bagian handoff: `9drive-predeploy-*.sql.gz` (2,2 MB + 3,3 MB) dan file Bun/clip — di luar lingkup audit ini, dilaporkan agar sadar
- Dua paket F0 dipertahankan kemungkinan untuk proses restore F3; keputusan final menunggu F3 (bukan dihapus oleh asisten)

## Bukti

- Hash: Mac `d41abbe6…fdab` = `.sha256` = catatan HANDOFF; `fase2-pack` Mac = VPS `61abe35f…57c3ef`
- Bundle: 72 member / 44 file + 28 dir; manifest 43 entri; `sha cocok: 43 · mismatch: 0 · hilang: 0`; passphrase 24 B; unik vs lightvela
- VPS: `/root` tanpa paket; `/tmp` 1,8 GB dengan 7 artefak (tabel §3); `zb-backup-…tar.gz` = 19 entri, tanpa MANIFEST, berisi `state.db`/`messages.db`/`runtime.db`
- Gelombang 1 (SSH read-only ulang): 4 target hilang terverifikasi; 2 paket F0 masih ada; disk 4,9 G/90%; `kgl-tpu-out/` kosong
- Takedown: tidak ada file dihapus oleh asisten dalam sesi audit ini
