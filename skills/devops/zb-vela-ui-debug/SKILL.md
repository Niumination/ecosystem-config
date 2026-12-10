---
name: zb-vela-ui-debug
description: Use when users report stale or wrong UI colors.
---

# Debug "UI masih lama / masih biru" di frontend ekosistem zb-vela

Berlaku untuk 9Drive/niudrive dan frontend zb-vela lain (React + Vite + Tailwind v4).

## Aturan pertama: server-first, cache terakhir
Saat pengguna melaporkan masih melihat UI lama, jangan langsung menuduh cache/Service Worker — periksa data dan server dahulu. Di 9Drive, **warna & ikon folder disimpan per-baris di tabel `folders` (kolom `color`, `iconUrl`)**: brand remap di CSS tidak menyentuhnya. Langkah pertama:
```
sudo -n mysql 9drive -e "SELECT color, COUNT(*) FROM folders WHERE color IS NOT NULL GROUP BY color"
```
Folder lama umumnya masih `#3b82f6` (biru Tailwind legacy) → perbaiki di sumbernya:
```
sudo -n mysql 9drive -e "UPDATE folders SET color='#84cc16' WHERE color='#3b82f6'"
```
Plus tambahkan pemetaan hex legacy → brand di `normalizeFolderColor()` (`frontend/src/components/drive/FolderVisual.tsx`) sebagai pengaman untuk data lama yang masuk lagi. Fungsi itu harus melewati hex non-legacy apa adanya (bukan mengembalikan default) dan mencocokkan lowercase.

## Urutan bukti sebelum menyalahkan cache pengguna
1. **Bundle yang diserve**: `curl -s http://127.0.0.1:5173/ | grep -o 'assets/index-[A-Za-z0-9_-]*\.\(js\|css\)'` — hash harus sama dengan `dist/index.html`.
2. **Build tertinggal**: mtime `dist/index.html` vs semua file `src/**` — source yang lebih baru dari dist berarti ada perubahan setelah build terakhir.
3. **Library runtime di bundle minified**: grep atribut runtime, bukan nama komponen — nama React hilang setelah minify, string atribut tidak (`data-sonner-toast` utk Sonner, `cmdk-` utk cmdk, `data-vaul-drawer` utk Vaul).
4. **Bukti visual sendiri**: buat akun uji via `POST /auth/register` + `/auth/login` di localhost, inject token ke `localStorage`, screenshot halaman yang diadukan — computed color adalah bukti, bukan dugaan. Bandingkan elemen spesifik yang pengguna adukan ("tombol biru" → cek tombol, bukan keseluruhan halaman).
5. Baru setelah semua bersih, bicarakan cache/PWA. **Kalau pengguna melaporkan incognito juga sama, cache hampir pasti bukan penyebabnya** — itu sinyal data/per-server, langsung ke langkah 1.

## Persempit keluhan sebelum audit ulang
"Masih biru / masih lama" sering merujuk pada SATU elemen (mis. ikon folder), bukan keseluruhan tema. Minta detail elemen atau screenshot lebih dulu — satu pertanyaan menargetkan menghemat audit panjang. Setelah tampilan terbukti benar secara menyeluruh, langkah berikutnya adalah mengejar elemen yang tersisa, bukan mengulang verifikasi cache.

## Kebersihan akun uji
Hapus user & folder uji dari DB di akhir diagnosa; jangan cetak token akses ke chat (simpan sementara di `/tmp`, hapus setelah dipakai).

## Terkait
Prinsip desain & kurasi library: skill `zb-vela-ui`. Push & verifikasi GitHub: `github-composio-ops`.