# Rencana Pindah ke Partisi Mac Win — DITAHAN

**Tanggal:** 8 Desember 2026 · **Status: DITAHAN atas perintah pemilik** —
disimpan sebagai rencana, eksekusi menunggu perintah eksplisit.
**Terkait:** `docs/reports/ECOSYSTEM-STORAGE-AUDIT-2026-12-08.md` (sweep ekosistem,
sudah dieksekusi), pembersihan regenerabel (sudah dieksekusi, ±12 GB).

## Ringkasan kapasitas

- Isi rumah (`/Users/zaryu`): **35 GB** total; 98% terukur & terklasifikasi
  (30 entri terbesar = 34,4 GB; 73 entri ekor = 150 MB)
- **Bisa dipindah ke Mac Win: ±6,6 GB inti** (+0,85 GB opsional)
- Tujuan: `/Volumes/Mac Win` (disk0s5, exFAT, bebas **51 GiB**, bisa ditulis
  dari macOS — terbukti uji tulis). Partisi NTFS lain (Windows X-Lite,
  Niumination) read-only di macOS, bukan tujuan yang layak

## Metode terverifikasi (20 iterasi, 8 Des 2026)

Rencana ini lolos 20 putaran pemeriksaan: hitungan berkas beku & stabil,
census symlink, census berkas kredensial, hitungan referensi config aktif,
dry-run tar (143.803 entri staging terbaca utuh), rehearsal pipeline penuh
(tar → Mac Win → sha256 identik → enkripsi → dekripsi identik), nama berkas
(175.940 entri: 0 >255 byte, 0 tabrakan kapital), dan checksum ulang berkas
kritis Hermes/OpenCode (identik baseline — pemeriksaan tidak menyentuh
pekerjaan aktif).

Koreksi penting dari iterasi: **keyring GPG mesin ini kosong**, jadi
enkripsi asimetris tidak tersedia. Jalur terverifikasi adalah **enkripsi
simetris AES-256 dengan passphrase-file dari vault** (dipakai pada rehearsal,
lolos roundtrip byte-identik; nilai passphrase tidak pernah dicetak).

## Tier A — Arsip tar + enkripsi AES ke Mac Win

| Target | Ukuran | Baseline paritas | Alasan enkripsi |
|---|---|---|---|
| `~/Backups/ecosystem-evakuasi-2026-12-08` | 3,7 GB | 129.904 berkas + 82 symlink | 9 berkas kredensial asli (.env/.env.local) |
| `~/.hermes/state-snapshots/20261111-…` | 441 MB | 13 berkas, 0 symlink | berisi `.env` + `auth.json` |
| `~/Downloads/_archive` | 1,8 GB | 15.233 berkas + 18 symlink | berisi `ENV_KEYS.env` |

Urutan wajib per target: buat tar → hitung entri (paritas baseline) →
sha256 → salin ke Mac Win → salinan sha256 cocok → enkripsi AES →
dekripsi uji → **baru** salinan internal dilengserkan (keputusan terpisah,
setelah semua verifikasi lolos).

## Tier B — Pindah biasa / tar polos ke Mac Win

- `~/outputs` (385 MB) — tar polos (ada 3 symlink venv; isinya kode tool +
  screenshot + venv anichin-dl)
- Sisa `~/Downloads/kandidat-hapus` (±235 MB): folder `Gagasan-ASN-repo-baru`
  (97 MB aset kreatif), zipnya (101 MB — terbukti identik per berkas dengan
  folder; hapus zip hanya setelah folder terverifikasi di Mac Win),
  `super_app_apk.apk` (36 MB), 2 MD laporan (salinan satu-satunya di mesin)
- `~/Downloads/comfyui` (35 MB) — media hasil generate

## Opsional (rekomendasi: tetap internal)

- Zip Hermes penahan (29 Nov + 8 Des, 850 MB) — berkas tunggal, bisa dipindah,
  tetapi titik pulih bencana harus lokal & cepat

## JANGAN DIPINDAH — pekerjaan aktif & terikat path

- `~/.hermes/` utuh (installs, tools, state.db 559 MB, config, cron, skills,
  sessions) dan `~/src/hermes-agent` (direferensikan config 2×)
- OpenCode: `~/.local/share/opencode` (DB hidup 1,0 GB),
  `~/.config/opencode`, `~/.opencode`, Application Support opencode ×3,
  OpenCode.app
- `~/.local/share/uv` + `~/.local/bin` (venv tool; symlink putus bila pindah)
- `.android` SDK, `jdk`, `/usr/local` Cellar (akar brew)
- `~/Desktop/Niumination`, zv-rea-uncen (WIP presensi-rekon), hermes-office
- Profil browser (Firefox 1,2 GB + Chrome 665 MB di Application Support)
- `~/Documents` (DATA_KEPEG_AFRIZAL + PDF KK/NIB — sensitif personal)
- `/Applications` (bundle terikat path; alat kerja harian)

## Batasan exFAT yang membentuk rencana ini

- Tanpa symlink & permission bit → folder hidup/venv tidak boleh dipindah
  mentah; tar adalah satu-satunya cara aman (rehearsal membuktikannya)
- Tanpa enkripsi bawaan → berkas kredensial wajib AES berlapis tar
- Case-insensitive → sudah diverifikasi nol tabrakan nama di semua target

## Urutan eksekusi (saat gas diberikan kelak)

1. Tier A satu per satu dengan verifikasi penuh tiap target
   (paritas hitungan → sha256 → dekripsi uji)
2. Tier B pindah biasa/tar polos + verifikasi daftar isi
3. Hapus zip Gagasan (setelah folder terverifikasi di Mac Win)
4. Salinan internal staging/snapshot/_archive dilengserkan hanya setelah
   langkah 1–3 terverifikasi — keputusan terpisah dari perintah "gas" awal

## Temuan sampingan tercatat

- `zv-rea-uncen/projects/presensi-rekon` punya WIP belum commit sejak
  30 Nov 2026 (3 berkas auth/device) — jangan dibersihkan sebelum commit
- `ENV_KEYS.env` di `_archive/tools/hermes-free-stack` — kandidat masuk vault
- 9router: plist autostart sudah diperbaiki 8 Des 2026 ke node standalone
  (`/usr/local/bin/node`); bootout manual oleh pemilik masih disarankan
  untuk menghentikan loop retry dyld dari definisi lama yang termuat

## Bukti

- `du -sh /Users/zaryu` → 35G (30 besar 34,4G + ekor 73 entri 150 MB)
- Rehearsal iterasi 14: tar → Mac Win sha256 `8693f8eff8b2…` identik →
  dekripsi AES `cmp` identik, artefak dibersihkan
- Iterasi 1 vs 17 hitungan berkas identik; iterasi 10 vs 20 checksum
  config Hermes/OpenCode identik (baseline tak tersentuh)
- `df` Mac Win: 51Gi bebas, exFAT, uji tulis OK
