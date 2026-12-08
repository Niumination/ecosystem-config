# Aktivitas Ekosistem — 8 Desember 2026

Hari penuh pemeliharaan: sweep storage ekosistem, portal ASN live, pembersihan
backup & home, insiden 9router, dan pengamanan kredensial Cloudflare.
Ruang bebas volume Data bergerak **7,5 GiB (94%) → 31 GiB (73%)**.

## 1. Sweep storage ekosistem (eksekusi)

Gerbang per repo: fetch terbaru, HEAD = upstream, nol commit belum push di
semua branch, nol stash, working tree bersih, nol berkas gitignored
non-standar. Gagal syarat = dipindah, bukan dihapus.

- **Dihapus lokal: 18 repo (±2,7 GB)** — remotion-studio, niuterm,
  niumination-restore, eKinerja-AfrizalMunthe, spatial-vision, uacc,
  x-downloader, latticesend, didong-code, maze-3d, ai-first-os,
  pdf-inspector, hermes-showreel-engine, deepweb-ops, chain-forge-kit,
  strata-kaggle, landing-web-id, kopi-aceh-app-android. Uji clone-balik
  latticesend dari GitHub lolos utuh.
- **Dipindah ke staging `~/Backups/ecosystem-evakuasi-2026-12-08` (3,7 GB):**
  19 repo + submodule niu-mission-control + 5 folder polos. Penahan utama:
  berkas `.env` asli (5 repo), commit lokal belum push
  (pabrik-aplikasi-gas, kune-ya.com), database SQLite mission-control,
  backup audio abstract-studio.
- **`.gitmodules` dibersihkan:** 6 blok basi dicabut (5× inactive-2026-09 +
  niu-mission-control); tersisa hanya `mirai`.
- Detail: `docs/reports/ECOSYSTEM-STORAGE-AUDIT-2026-12-08.md` (+ addendum
  eksekusi). Keputusan: `D-2026-1208-01`.

## 2. Portal ASN live — asn.abstract.biz.id

Portal pekerjaan ASN di `sites/asn-portal/` ter-deploy ke Vercel dan live di
**https://asn.abstract.biz.id** (domain terverifikasi, sertifikat Let's
Encrypt). Auto-sync: commit di repo `dinas/asn-admin` memicu post-commit hook
→ `scripts/asn-portal-sync.py` menyusun `data.json` (guard anti-NIP/token) →
deploy Vercel. Seksi **Bahan & Dokumen** menerbitkan materi dari allowlist
`data/portal-bahan.csv`: Bahan Diskusi AKD, Analisis PEMDI, PDF undangan —
terbuka langsung dari portal. Dokumentasi mekanisme:
`dinas/asn-admin/docs/PORTAL-ASN.md`. Deploy via CLI dari folder lokal
(tidak ada repo GitHub baru — freeze D-1013-05 utuh); sumber data kanonis
tetap repo asn-admin.

## 3. Persiapan AKD Kemkomdigi (acara 9 Des 2026)

- Analisis nilai sementara PEMDI Aceh Tengah: INDEKS PM mandiri **2,20** vs
  dashboard berjalan **1,53** (target 1,7) — diskrepansi belum terjelaskan;
  Aspek 7 Kepuasan Pengguna terendah (1,22, bobot 25%); bukti upload
  terendah: Interoperabilitas 0/7, Pelindungan Data Pribadi 1/35
- `docs/BAHAN-DISKUSI-AKD-2026-12-09.md` (profil kesiapan, pertanyaan kunci,
  checklist Zoom, template notulen) + agenda & aktivitas tercatat
- Tersimpan di repo ASN terkait (`dinas/asn-admin`, privat) — bukan repo induk

## 4. Pembersihan ~/Backups (12 GB → 4,6 GB)

- **Mirror hibernasi Tier 1 (897 MB) dihapus** — 8/8 HEAD terbukti identik
  dengan GitHub sesaat sebelum penghapusan; repo GitHub archived tetap utuh
- **Zip Hermes lama 16 berkas (±5,6 GB) dihapus** — disisakan 29 Nov + 8 Des.
  Backup baru 8 Des dibuat & terverifikasi: `unzip -t` OK, `state.db`
  lulus `PRAGMA integrity_check`
- Snapshot usang Agustus (config-clean 1,2 GB, usb-data, venv, 9router lama)
  dihapus — isinya superseded oleh config aktif + zip di atas
- ⚠️ Job backup harian mati sejak 29 Nov (semua cron paused) — celah 9 hari
  baru saja ditutup backup manual 8 Des. Rekomendasi: hidupkan lagi dengan
  retensi terbatas

## 5. Pembersihan home — AMAN HAPUS (±12,2 GB)

Hanya item terverifikasi regenerabel/duplikat yang dihapus: gradle caches +
wrapper (4,6 GB), uv cache (1,5 GB), Playwright browsers (1,4 GB), nvim
mason+lazy (1,9 GB — 12 clone "kotor" terbukti hanya `doc/tags`), 
node_modules hermes-agent (1,2 GB, pnpm-lock ada tanpa patches), pub-cache
(host murni pub.dev), npm caches, `.hermes/cache`, Trash, dan 5 berkas
kandidat-hapus terpilih (APK kembar identik byte + sumber presensi-rekon
ter-push; berkas kotor source bertanggal 30 Nov = sesudah APK). Sisa
kandidat-hapus dipertahankan: 2 MD laporan salinan-tunggal, folder aset
Gagasan, super_app.apk.

## 6. Insiden 9router (dyld)

- **Gejala:** dashboard menunjukkan 9router mati; port 20128 tak ter-listen
- **Sebab:** plist autostart menunjuk node keg lama
  `/usr/local/Cellar/node/26.7.0/bin/node` yang bergantung
  `libada.4.dylib` (formula ada-url) — berkas itu sudah hilang dari Cellar.
  Launchd KeepAlive mengulang crash 686× (OS_REASON_DYLD)
- **Waktu:** Mac reboot 8 Des 15:15:52; autostart pertama 15:16 langsung
  gagal. Terakhir terbukti hidup: up-eco 6 Des 22:06 (96 model). Tanggal
  persis keg ada-url lenyap tak terlacak (log brew tidak tersimpan);
  proses lama tetap hidup karena library sudah termuat sampai reboot
- **Perbaikan:** plist diarahkan ke `/usr/local/bin/node` v24.21.0
  (backup `.bak-20261208`); instance manual dijalankan (96 model terlayani)
  karena reload launchd dari dalam gateway diblokir. **Selesai 8 Des sore:** bootout dikerjakan pemilik — loop berhenti (ukuran
  error log beku 518.885 B), instance manual tetap melayani (PID 30046,
  HTTP 307); autostart plist baru aktif otomatis pada reboot berikutnya.

## 7. Akses Cloudflare & vault (8 Des sore)

- Token penuh-bukti ditemukan di `~/.cloudflared/api-token` (DNS Write semua
  zona, Workers/Pages/Tunnel Write): live-read `asn.abstract.biz.id` OK.
  Token vault lama (.md) tidak berguna: satu mati 401, satu scoped sempit
- Salinan token utama disimpan ke
  `vault/_backup-credentials/cloudflare-api-token-main.txt` (600, identik
  byte); token mati dihapus; `INVENTARIS-KUNCI.md` item #6 ditambahkan

## 8. Rencana Mac Win — disimpan, DITAHAN

Pemeriksaan menyeluruh seluruh Mac + 20 iterasi verifikasi: **±6,6 GB bisa
dipindah** ke Mac Win (exFAT, 51 GB bebas) dengan metode tar (+AES untuk
staging/snapshot/_archive yang berisi kredensial asli). Rencana lengkap:
`docs/reports/MACWIN-MOVE-PLAN-2026-12-08.md`, keputusan `D-2026-1208-02`.
**Eksekusi ditahan atas perintah pemilik** — menunggu gas terpisah.

## 9. Temuan sampingan tercatat

- `zv-rea-uncen/projects/presensi-rekon`: WIP belum commit sejak 30 Nov
  (sso_service.dart, device_info.dart, login_screen.dart) — jangan dibersihkan
- Streaming tidak berubah: staging evakuasi masih di `~/Backups` disk internal
  (partisi NTFS read-only di macOS); tunggu keputusan transfer Mac Win
- `ENV_KEYS.env` di `_archive/tools/hermes-free-stack` — kandidat masuk vault

## Bukti

- Sweep: log `eco-sweep-2026-12-08.log` (18 DELETE, 19+5 MOVE, 1 SKIP tracked)
- Portal: `asn.abstract.biz.id` HTTP 200; data.json generated_at bergerak
  05:14Z → 05:17Z → 05:18Z (hook otomatis)
- Backup: zip 8 Des `unzip -t` OK + `integrity_check: ok`
- Disk: 7,5 GiB (94%) → 31 GiB (73%) bebas
