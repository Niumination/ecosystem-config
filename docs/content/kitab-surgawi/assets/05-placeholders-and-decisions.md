# Placeholder & Owner Decisions — Kitab Surgawi asset pack v01

**Status:** DRAFT — review internal. 4 dari 18 butir keputusan tertutup (OD-1…OD-4); OD-5/6/7,
TC-1…TC-6, dan RD-1…RD-5 masih terbuka. Tidak ada harga/offer yang diinisiasi.
**Tanggal:** 2026-12-17 (diperbarui 2026-12-18)

> Aturan: placeholder tidak boleh muncul di materi final. Jika masih ada, materi belum lolos QC.
> Isi hanya setelah owner approve; simpan bukti keputusan di file keputusan, bukan di catatan chat.
> URL CTA tetap `[CTA_LINK — UTM]` sampai URL final diberikan. Nama/jabatan pembicara spesifik
> tetap placeholder (OD-2).

---

## 1. Inventaris placeholder (setelah OD-2/3/4, 2026-12-18)

Total: **8 token spesifik**. Tidak ada token generik atau varian gabungan yang tersisa.

| Placeholder | Arti | Muncul di | Isi oleh | Wajib sebelum publish? |
|---|---|---|---|---|
| `[CTA_LINK — UTM]` | URL final + parameter | semua aset CTA | pemasaran/teknis | Ya, wajib — materi final tidak boleh berupa placeholder |
| `[NAMA_PENGUCARA]` | nama pembawa acara yang berhak | 00, storyboard hero, storyboard MATA 30s, SPEC-15s | owner | Ya, bila VO/end card memakai nama |
| `[TANGGAL]` | tanggal publikasi/evaluasi/keterangan data | 00, storyboard hero, storyboard Cuaca 30s, SPEC-15s | operasional | Ya, untuk keterangan data |
| `[BUKTI: SUMBER & TANGGAL]` | data/statistik yang perlu sumber | 00, storyboard hero, MATA/Cuaca 30s, SPEC-15s, carousel Cuaca | owner/teknis | Ya, bila angka/pola ditampilkan; jika tidak, hapus angka |
| `[STATUS SERTIFIKAT — VERIFIKASI]` | status sertifikat program | Kelas 30s, SPEC-15s, hook #3, carousel Kelas | owner/teknis | Ya, bila sertifikat disebut; jika tidak, jangan sebut |
| `[HALAMAN_PRIVASI]` | URL halaman privasi | landing FAQ | owner/teknis | Ya, bila FAQ menyebut kebijakan data |
| `[TARGET — SET BY OWNER]` | target metrik setelah baseline | 09 | owner | Bukan untuk publikasi; untuk perencanaan ukur |
| `[AMBANG — SET BY OWNER]` | ambang lanjutan/stop | 09 | owner | Bukan untuk publikasi; untuk keputusan fase |

**Token yang dikeluarkan (OD-4, 2026-12-17):** `[HARGA — PLACEHOLDER]`, `[OFFER — PLACEHOLDER]`,
`[SYARAT — PLACEHOLDER]`, `[BIAYA — PLACEHOLDER]`, `[HARGA/OFFER — PLACEHOLDER]`, dan
`[PLACEHOLDER]` generik untuk harga/offer. Semuanya dihapus dari materi dan tidak boleh lagi
muncul di file materi final; hanya boleh ada di daftar dokumentasi ini. Jika muncul di materi,
QC gagal. Tidak ada angka, penawaran berharga, atau klaim gratis/premium dalam materi.

**Token status (OD-3):** `[STATUS_DEMO]` diganti pernyataan "demo" (tiga demo; bukan "produk").
`[NAMA_PENGUCARA]` tetap placeholder karena OD-2 hanya menetapkan sponsor, bukan nama/jabatan
pembicara.

Catatan: `manifest.yaml` adalah indeks QC (RD-4), bukan salinan naskah. Daftar placeholder per aset
sesuai token yang benar-benar muncul di file asetnya. Inventaris folder `assets/`: 42 file
(19 MD, 22 SVG, 1 YAML); termasuk 10 MD di `docs/content/kitab-surgawi/` root = 52 file total.

---

## 2. Keputusan owner (dari `00-baca-dulu-kerangka.md`, bagian 6)

| # | Keputusan | Status | Dampak jika belum |
|---|---|---|---|
| 1 | Apakah Kitab Surgawi boleh memuat sponsor/promosi | **TERTUTUP:** boleh dengan syarat (D-2026-1217-03) | Semua Lane B dibatalkan/dipindah channel |
| 2 | Nama pemasok/sponsor dan siapa berhak bicara | **TERTUTUP:** sponsor = Niumination (entitas sendiri); nama/jabatan pembicara tetap placeholder | Label sponsor final dan VO spesifik masih perlu data pembicara |
| 3 | Produk mana yang resmi "unggulan" dan status demo/produk | **TERTUTUP:** tiga demo; hapus "unggulan"; status demo tidak diubah menjadi "produk" | Klaim "unggulan" dihapus; status demo tetap |
| 4 | Harga/offer/term/pembayaran/refund/dukungan | **TERTUTUP:** dihapus; tidak ada penawaran berharga; "gratis" hanya bila benar | Semua placeholder harga/offer/syarat dihapus; jangan mengklaim gratis/sertifikat tanpa bukti |
| 5 | Izin pengambilan layar dan penampilan orang/klien | **TERBUKA** | Screen capture dan b-roll tidak boleh dipakai |
| 6 | Akun/penanggung jawab lead dan kebijakan data | **TERBUKA** | Form minat dan pilot tidak boleh live |
| 7 | Iklan berbayar atau organic dulu; label platform | **TERBUKA** | Rencana distribusi dan label "Paid promotion"/"Paid partnership" belum bisa dipakai |

Ringkasan: 4 dari 7 keputusan owner tertutup (OD-1…OD-4); OD-5/6/7 masih terbuka. Tanpa 5–7,
paket ini boleh untuk review internal, bukan publikasi.

### 2.1 Catatan OD-2/3/4 (setelah wawancara owner, 2026-12-17)

- **OD-2:** semua label sponsor memakai `SPONSOR: NIUMINATION`/`SPONSOR: Niumination`.
  `[NAMA_PENGUCARA]` tetap dipakai hanya bila VO/end card menyebut nama/jabatan spesifik.
- **OD-3:** frasa "produk unggulan"/"unggulan" dihapus dari materi; semua demo disebut "tiga
  demo". `[STATUS_DEMO]` tidak lagi dipakai; status tertulis "demo". `status: draft-internal-review`
  di manifest adalah status produksi, bukan status produk.
- **OD-4:** semua placeholder harga/offer/syarat/biaya dihapus; klaim tier gratis/premium
  diganti "program belajar docs-driven; detail dan syarat di kanal resmi; tidak ada
  penawaran berharga dalam materi ini". Tidak ada klaim gratis kecuali benar dan dibuktikan.

---

## 3. Konfirmasi teknis/kampanye (perlu konfirmasi) — TC-1…TC-6 semuanya TERBUKA

1. **Label kampanye UTM:** `07-cta-utm.md` memakai `kitab-surgawi-demo-2026q1`. Bila publikasi
   jatuh ke kuartal berikutnya, pemasaran/teknis memilih label baru dan mencatatnya di
   `manifest.yaml` sebelum distribusi. Jangan mengubah kampanye di tengah jalan.
2. **URL final:** `niumination.web.id` dan sub-halaman (`/produk`, `/demo`, `/kelas`, `/faq`,
   `/kontak`) adalah usulan struktur, bukan halaman live yang diuji. Teknis mengonfirmasi ketersediaan
   dan uji UTM di HP + desktop.
3. **Data Cuaca:** ketersediaan sumber data (mis. IMERG/Earthdata) dan interval pembaruan perlu
   dicek sebelum klaim "live 24/7". Jika belum dicek, gunakan "pembaruan sesuai ketersediaan sumber".
4. **Data MATA:** contoh pola harus anonim/general; jangan memakai nama vendor atau data riil yang
   bisa menuduh pihak. Cakupan dan tanggal wajib jika angka ditampilkan.
5. **Sertifikat Kelas:** status dan ketentuan belum terverifikasi (`[STATUS SERTIFIKAT — VERIFIKASI]`).
6. **Musik/aset:** lisensi komersial, stock, font, dan ikon dicatat di daftar aset sebelum produksi.
   Paket ini tidak memasukkan file audio/gambar berlisensi.

---

## 4. Keputusan tambahan dari review (RD-1…RD-5 semuanya TERBUKA)

| ID | Butir | Lokasi | Opsi | Rekomendasi | Dampak jika tertunda | Bukti wajib | Status |
|---|---|---|---|---|---|---|---|
| RD-1 | CTA carousel 4: slide 5 atau slide 6? | `carousel-4-slide6.svg`; `carousel-steps.md:82`; `04-carousel-5-set:169-177` | A. Pindahkan CTA ke slide 5; slide 6 catatan penutup · B. Pertahankan CTA di slide 6 dan perbaiki dokumen | A: konsisten dengan "satu ide per slide" dan CTA di langkah 5; slide 6 murni catatan | Dua CTA dalam satu carousel; ukuran/CTR mengacau; ketidakkonsistenan dokumen | Keputusan tertulis + draf revisi | **TERBUKA** |
| RD-2 | Disclaimer carousel 5: di slide 7, slide 6, atau caption saja? | `carousel-5-slide7.svg`; `carousel-faq.md:63-69`; `08:48-60` | A. Tambahkan baris disclaimer di slide 7 + caption · B. Pindahkan ke slide 6, slide 7 CTA saja · C. Caption saja + print kecil (tidak disarankan) | A: `carousel-faq` menyebut slide 7 "CTA & disclaimer" dan "disclaimer wajib terlihat"; `08` mensyaratkan batas sebagai teks, bukan ikon | Celah kompliance; materi bisa terbaca sebagai jaminan | Keputusan + teks disclaimer final | **TERBUKA** |
| RD-3 | Angka `1.240` fiktif di dua thumbnail MATA | `thumb-mata-30s.svg`; `thumb-15s-01-mata.svg` | A. Pertahankan dengan label `fiktif` besar & jelas · B. Ganti ilustrasi non-angka (mis. dua kartu pola) · C. Hapus kartu kedua | B/C untuk thumbnail (ukuran kecil, angka bisa menyesatkan meski berlabel); A hanya jika label tidak dapat diabaikan | Risiko angka disalahpahami sebagai data nyata | Keputusan + desain revisi | **TERBUKA** |
| RD-4 | Rekonsiliasi `manifest.yaml` vs naskah | `manifest` `assets[].placeholders`; 19 md di folder `assets/` | A. Tambahkan field yang hilang ke draf · B. Hapus entri dari manifest · C. Manifest sebagai indeks QC (bukan salinan naskah) | C + catatan eksplisit di manifest; perbarui inventaris `05` (F-13). Jangan biarkan dua daftar berbeda | QC bisa lewat/terlewat placeholder; keputusan tidak konsisten | Keputusan + manifest revisi + inventaris terbaru | **TERBUKA** |
| RD-5 | URL hardcode `niumination.web.id` di 5 slide CTA | `carousel-1-slide6`, `-2-slide6`, `-3-slide6`, `-4-slide6`, `-5-slide7` | A. Konfirmasi URL live/disetujui, pertahankan teks · B. Ganti teks gambar menjadi `[CTA_LINK — UTM]`, URL final di caption/bio · C. Hapus URL, cukup teks CTA | B: gambar tidak membawa URL yang belum teruji; caption/bio memakai link yang diuji. A hanya setelah verifikasi hidup | Link materi mati/404; kebijakan platform; ukuran klik salah | Hasil uji URL/UTM + keputusan | **TERBUKA** |

### 4.1 Catatan RD-1 dan RD-2

- RD-1 bukan soal "CTA boleh atau tidak": `04-carousel-5-set` membolehkan slide 6/7 untuk CTA secara
  umum. Yang bertabrakan adalah dokumen per-set `carousel-steps.md` yang menulis "CTA ada di slide 5"
  dan `manifest` yang menyebut slide 6 "closing note; CTA on slide 5". Pilih satu konvensi dan perbarui
  semua pihak.
- RD-2: `carousel-5-slide7.svg` memuat CTA dan URL, tetapi tidak ada kalimat batas. Kalau disclaimer
  hanya di caption, itu masih bisa lewat untuk pembaca yang tidak membaca caption; `08` §3–4
  mensyaratkan batas sebagai teks, bukan hanya ikon/caption.

---

## 5. Yang belum ada (bukan pelanggaran, tapi batas paket)

- File video/audio, SRT, thumbnail raster final, dan template Figma/Canva.
- URL final yang sudah diuji dan bukti tes UTM.
- Lisensi musik/gambar/font dan daftar aset bernama.
- Keputusan owner OD-5/6/7 dan konfirmasi TC-1…TC-6 / RD-1…RD-5.
- Publikasi/iklan berbayar/edit situs — tidak dilakukan.

---

## 6. Urutan penutupan sebelum GO

1. Owner menutup OD-5/6/7; teknis menutup TC-1…TC-6; review menutup RD-1…RD-5 dan menandatangani/mencatat keputusan.
2. Teknisi memasukkan URL final + UTM dan menguji di HP/desktop.
3. Owner/pemasok mengisi atau menghapus sisa placeholder (8 token) dan menyepakati status sertifikat.
4. Verifikator QC klaim, label sponsor, kontras, subtitle, dan lisensi.
5. Produksi membuat master video/varian dan carousel final.
6. QC ulang (label di awal/tengah/akhir, batas klaim, tanpa PII) lalu baru publikasi.

Jika satu tahap belum: tunda, jangan "mungkin oke" (sesuai `10-checklist-produksi.md`).

---

## 7. Tanda tangan

| Peran | Nama | Tanggal | Catatan |
|---|---|---|---|
| Owner (lane/izin/kebijakan data) | | | |
| Pemasaran/teknis (UTM/link) | | | |
| Verifikator QC (klaim/lisensi) | | | |

---

## 8. Ringkasan satu baris

4 dari 18 butir tertutup (OD-1, OD-2, OD-3, OD-4 setelah wawancara 2026-12-17); 14 masih terbuka
(OD-5/6/7, TC-1…TC-6, RD-1…RD-5). OD-2 sponsor Niumination, OD-3 tiga demo tanpa "unggulan",
OD-4 tanpa harga/offer/syarat; URL CTA tetap `[CTA_LINK — UTM]` sampai URL final diberikan,
nama/jabatan pembicara tetap placeholder.