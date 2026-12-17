# OWNER-DECISIONS-2026-12-17 — Kitab Surgawi: daftar keputusan yang perlu ditutup

**Status:** DRAFT untuk owner. **Ini daftar pertanyaan, bukan keputusan.** Satu butir hanya
berstatus tertutup setelah ditulis di §7 dengan bukti.
**Tanggal:** 17 Des 2026
**Ruang kerja:** `/Users/zaryu/Desktop/Niumination`
**Sumber:** `docs/content/kitab-surgawi/00` §6, `05` §2–§3, `manifest.yaml` `open_decisions`,
dan `AD-REVIEW-2026-12-17.md` (temuan F-07…F-13).
**Keputusan yang sudah ada:** `D-2026-1217-03` (sponsorship/promosi boleh dengan syarat).

> **Aturan utama:** placeholder tidak boleh muncul di materi final. Jika masih ada, materi belum
> lolos QC (`05` aturan, `00` §4). Isi hanya setelah owner approve; simpan bukti keputusan di file
> ini, bukan di catatan chat. Tidak ada harga/offer yang diinisiasi dalam dokumen ini.

---

## 0. Ringkasan status

| Kelas | Jumlah | Tertutup | Terbuka | Keterangan |
|---|---:|---:|---:|---|
| Keputusan owner (`OD`) | 7 | 1 | 6 | OD-1 = D-2026-1217-03; OD-2…OD-7 terbuka |
| Konfirmasi teknis/kampanye (`TC`) | 6 | 0 | 6 | Perlu konfirmasi pemasaran/teknis, bukan keputusan komersial |
| Keputusan tambahan dari review (`RD`) | 5 | 0 | 5 | Muncul dari temuan review (CTA, disclaimer, angka fiktif, manifest, URL) |
| **Total** | **18** | **1** | **17** | 17 butir masih harus ditutup |

**Konsekuensi:** tanpa OD-2…OD-7, paket ini boleh untuk review internal, bukan publikasi
(`05` §2 catatan). TC dan RD menutup gate teknis/konsistensi; tanpa itu, GO tetap tidak mungkin
meski OD tertutup.

### 0.1 Status setelah wawancara owner, 2026-12-17

- **OD-2 TERTUTUP:** sponsor = Niumination (entitas sendiri). Nama/jabatan pembicara spesifik tetap placeholder.
- **OD-3 TERTUTUP:** tiga demo; hapus frasa "produk unggulan"; status demo tidak diubah menjadi "produk".
- **OD-4 TERTUTUP:** hapus semua harga/offer/syarat/pembayaran/refund/dukungan dari materi; tidak ada penawaran berharga. Status "gratis" tidak boleh diklaim kecuali benar.
- **OD-5/OD-6/OD-7 masih TERBUKA:** izin layar, akun lead/privasi, dan organik/berbayar.
- **TC-1…TC-6 dan RD-1…RD-5 masih TERBUKA** kecuali RD-1/RD-2/RD-3/RD-4/RD-5 yang dicatat di §7 sebagai keputusan sementara/kerangka.
- **URL CTA:** owner menyebut "sesuaikan dengan tepat"; sampai URL eksplisit diberikan, tetap `[CTA_LINK — UTM]`.
- **DAO:** owner menunda pengiriman.

**Ringkasan:** 4 dari 18 butir tertutup (OD-1, OD-2, OD-3, OD-4); 14 masih terbuka.

---

## 1. Cara pakai

1. Pilih **satu** opsi per butir. Jawaban "lihat nanti" atau "mungkin oke" bukan keputusan
   (`10` §2, `05` §6).
2. Tulis: keputusan, alasan, ruang lingkup (asset/platform/kuartal), berlaku sampai/kapan direview,
   dan bukti (dokumen, tangga, hasil uji).
3. Isi placeholder **hanya** setelah opsi terpilih dan disetujui; simpan nilai final di file
   keputusan, lalu perbarui draf/manifest.
4. Jangan menambah harga, offer, bonus, atau klaim baru tanpa dasar tertulis.
5. Satu penulis per file; jangan membuat skrip lain menulis file yang sama (larangan #4 AGENTS.md).
6. Keputusan yang tidak terdokumentasi dianggap **belum ada**.

---

## 2. Indeks keputusan owner (`OD-1`…`OD-7`)

| ID | Butir | Field eksak | Lokasi utama | Opsi ringkas | Rekomendasi | Dampak jika tertunda | Bukti wajib | Status |
|---|---|---|---|---|---|---|---|---|
| OD-1 | Apakah Kitab Surgawi boleh memuat sponsor/promosi? | Kebijakan lane; label sponsor; pemisahan dari materi religius/edukatif | `00:119`; `08:20`; `05:37` | — (sudah ada) | Tetap: boleh dengan syarat | Semua Lane B dibatalkan/dipindah channel | `D-2026-1217-03` | **TERTUTUP** |
| OD-2 | Nama pemasok/sponsor & siapa berhak bicara | `SPONSOR: NIUMINATION` (21 SVG); baris pertama caption; `[NAMA_PENGUCARA]` | 21 SVG; 00:91; storyboard-hero:251; storyboard-mata:105; SPEC-15s:85; 05:20; README:78; manifest:21,46,65 | A. Sponsor = Niumination (entitas sendiri) · B. Sponsor = pihak ketiga · C. Tanpa sponsor (lane A) | A jika Niumination adalah sponsor; B hanya dengan persetujuan kedua pihak; C hanya bila pindah lane A | Label sponsor, VO, dan caption tidak boleh final; G2 OPEN | Keputusan tertulis, nama entitas, jabatan pembicara, cakupan penggunaan | **TERBUKA** |
| OD-3 | Produk mana "unggulan" & status demo/produk + bukti fungsional | `[STATUS_DEMO]`; `[STATUS SERTIFIKAT — VERIFIKASI]`; `status: draft-internal-review` di manifest; frasa "produk unggulan" | 00:17,121; 05-landing §3; 09:113; manifest semua aset; 18 md (lihat §5) | A. Tiga demo, tanpa "unggulan" resmi · B. Satu produk unggulan, status jelas · C. Satu produk "produk" (bukan demo) | A untuk peluncuran, atau B dengan satu nama & status; jangan pakai "unggulan" tanpa keputusan | Klaim "unggulan" dan status demo berisiko; G3 OPEN | Hasil uji fungsional, pernyataan status per produk, cakupan, bukti sertifikat bila ada | **TERBUKA** |
| OD-4 | Harga/offer/syarat/pembayaran/refund/dukungan | `[HARGA — PLACEHOLDER]`; `[OFFER — PLACEHOLDER]`; `[SYARAT — PLACEHOLDER]`; `[BIAYA — PLACEHOLDER]`; `[HARGA/OFFER — PLACEHOLDER]`; `[STATUS SERTIFIKAT]` bila berbiaya | 00:88-89; 01-hero:126; 02:107; 03:70,91; 04-carousel-5-set:139,200; 05-landing:5,111,133,136,139,152,157,158,163,164; storyboard-kelas:69,107,108; SPEC-15s:80-81; hook-03:23; hook-04:23; carousel-kelas:48,70,78; carousel-faq:32,85; carousel-steps:80; manifest per aset | A. Hapus semua harga/offer, sisakan "fondasi gratis" bila benar · B. Isi final + syarat lengkap · C. Pilot/gratis tanpa biaya, nyatakan jelas | A sampai syarat komersial final; bila ada offer, B tanpa urgensi palsu | Semua harga/offer tetap placeholder; materi yang menampilkannya tidak boleh terbit (G4) | Harga, cakupan/eksklusi, masa berlaku, metode bayar, refund, dukungan, auto-renewal/stop, mata uang, pajak, kecocokan halaman bayar | **TERBUKA** |
| OD-5 | Izin layar & penampilan orang/klien | Tidak ada token; gate di `00` §6.5, `05` §2.5, `10` §2, `08` §6 | 00:123; 05:42; 10:26; 08:96 | A. Izin luas untuk kampanye ini · B. Izin per aset · C. Tanpa izin (pakai ilustrasi/mock) | C untuk still ini (tidak ada screen capture); A sebelum screen capture; B bila hanya potongan tertentu | Screen capture/b-roll tidak boleh dipakai; rencana produksi berubah | Persetujuan tertulis: identitas, cakupan, durasi, pencabutan, aturan blur | **TERBUKA** |
| OD-6 | Akun lead & kebijakan data | `[HALAMAN_PRIVASI]`; form minat (nama, organisasi/peran opsional, kebutuhan, consent) | 05-landing:115, §8; 07:83-84; 08:90-98 | A. Lead di CRM resmi + kebijakan tertulis · B. Form manual/spreadsheet · C. Tanpa form/kontak | A; form minimal + consent + tautan privasi | Form minat/pilot tidak boleh live; penanganan lead tidak jelas (G6) | Pemilik akun/CRM, retensi, dasar hukum, wording consent, bukti catatan, URL privasi | **TERBUKA** |
| OD-7 | Organik dulu atau berbayar + label platform | Rencana rilis, label platform, matriks placement, biaya iklan | 06:60-77, §8; 08:20, §2, §8; 10:96; manifest placements; 07:37 | A. Organic dulu · B. Berbayar dari awal · C. Fase/hybrid | A untuk siklus pertama (sesuai 06 §3), lalu putuskan setelah baseline; bila berbayar, label per platform | Rencana distribusi & label tidak final; pelaporan iklan hilang (G7) | Anggaran, channel, tanggal, jenis label per platform, peran akun, persetujuan | **TERBUKA** |

### 2.1 Catatan OD-1

D-2026-1217-03 membolehkan sponsor/promosi dengan syarat: label sponsor/promosi jelas, pemisahan
dari materi religius/edukatif, tanpa klaim palsu, dan tanpa harga/offer tanpa keputusan. Ini
**bukan** izin untuk menempelkan nama pihak ketiga, menjanjikan harga, atau menghilangkan label.
OD-1 tetap tertutup, tetapi tidak menutup OD-2…OD-7.

### 2.2 Catatan OD-3 (paling sering disalahpahami)

- `[STATUS_DEMO]` bukan sekadar label label; ia menentukan apakah materi boleh mengatakan "demo",
  "produk", atau "eksperimen". Semua 11 aset di manifest berstatus `draft-internal-review`, bukan
  status produk.
- Frasa "produk unggulan" muncul di `00` §1/§3 dan `05-landing` §3 ("Tiga kartu unggulan"). Kalau
  tidak ada keputusan, pakai "tiga demo" atau "tiga alat" dan hapus "unggulan".
- `[STATUS SERTIFIKAT — VERIFIKASI]` terpisah dari status produk: sebuah program bisa "demo" tanpa
  sertifikat, atau "produk" dengan sertifikat yang belum terverifikasi. Jangan gabungkan keduanya.

### 2.3 Catatan OD-4 (field yang sering terlewat)

- `[BIAYA — PLACEHOLDER]` hanya di `05-landing:163` (opsi C pilot/konsultasi). Bila pilot gratis,
  ganti dengan pernyataan "gratis" yang disetujui, jangan biarkan token tinggal.
- `[HARGA/OFFER — PLACEHOLDER]` (varian gabungan) ada di `03-video-15:91`; ini bukan dua token
  terpisah, tetapi satu field yang perlu diisi/hapus.
- `[SYARAT — PLACEHOLDER]` mencakup pembayaran, refund, dukungan, lisensi tim, dan masa berlaku.
  Satu token untuk semua syarat bisa terlalu longgar; untuk final, pecah sesuai `08` §4.

---

## 3. Konfirmasi teknis/kampanye (`TC-1`…`TC-6`)

| ID | Butir | Field/lokasi | Opsi | Rekomendasi | Dampak jika tertunda | Bukti wajib | Status |
|---|---|---|---|---|---|---|---|
| TC-1 | Label kampanye UTM & kuartal | `07:54,69`; `manifest` `conventions.campaign`; `05:49-53`; `SPEC-15s:88-89` | A. Pertahankan `kitab-surgawi-demo-2026q1` · B. Label baru karena publikasi ke kuartal berikutnya | A hanya jika publikasi masih 2026 Q1; jika tidak, B dan catat di manifest sebelum distribusi. Jangan ganti di tengah kampanye | Data atribusi tercampur; laporan 30/60/90 tidak bisa dipisah | Label final + catatan di manifest | **TERBUKA** |
| TC-2 | URL final, subhalaman, uji UTM | `05:54-56`; `07:69,106-112`; `manifest` `link_map`; `README:94-95` | A. Konfirmasi halaman live & uji · B. Pakai staging/placeholder · C. Tunda distribusi | A dengan uji HP (iOS/Android) + desktop; pastikan UTM tidak ter-strip, tanpa 404, form submit + consent | Link materi final mati atau parameternya hilang; G9 OPEN | Hasil uji (URL, parameter, status halaman, submit form) | **TERBUKA** |
| TC-3 | Sumber data & interval Cuaca | `05:57-58`; `02:81-82`; `01:77`; `04-carousel-5-set:81-82`; `manifest` `claim_limits` | A. Verifikasi sumber (mis. IMERG/Earthdata) + interval · B. Ganti "live 24/7" dengan "pembaruan sesuai ketersediaan sumber" · C. Tunda klaim real-time | Verifikasi sebelum klaim real-time; jika tidak, B | Klaim akurasi/ketersediaan tidak terbukti; G10 OPEN | Dokumen sumber, interval pembaruan, keterangan cache/limit | **TERBUKA** |
| TC-4 | Anonim/generalisasi contoh MATA, cakupan, tanggal | `05:59-60`; `04-carousel-5-set:37,51`; `carousel-mata:51`; `storyboard-mata:106`; `manifest` | A. Contoh fiktif/general saja · B. Data agregat publik nyata + cakupan/tanggal · C. Hapus angka/contoh | A untuk mock; B bila memakai data nyata; jangan pernah nama vendor atau data yang bisa menuduh | Risiko klaim/penudahaan; G10 OPEN | Sumber, cakupan, tanggal, status fiktif/nyata | **TERBUKA** |
| TC-5 | Status sertifikat & ketentuan | `05:128-130`; `02:112-113`; `03:70,72`; `carousel-kelas:41,78`; `manifest` | A. Sertifikat terverifikasi (deskripsikan) · B. Tanpa sertifikat (hapus sebutan) · C. "Sesuai ketentuan program" tanpa detail | B sampai verifikasi; bila tetap, pakai rumusan netral + ketentuan | Klaim sertifikat palsu/ambigu; G10 OPEN | Bukti program/sertifikat, syarat, penerbit, kedaluwarsa | **TERBUKA** |
| TC-6 | Lisensi aset/musik/font/ikon + daftar aset bernama | `08:101-102`; `05:62-63`; `10:27`; `manifest` | A. Daftar lisensi lengkap sebelum produksi · B. Hanya aset native platform/berlisensi · C. Tambah aset tanpa lisensi (tidak disarankan) | A; tanpa daftar, tidak ada produksi musik/gambar | Risiko hak citra/lisensi; G13 OPEN | Tabel aset: nama, sumber, lisensi, tanggal, hak pakai | **TERBUKA** |

---

## 4. Keputusan tambahan dari review (`RD-1`…`RD-5`)

| ID | Butir | Lokasi | Opsi | Rekomendasi | Dampak jika tertunda | Bukti wajib | Status |
|---|---|---|---|---|---|---|---|
| RD-1 | CTA carousel 4: slide 5 atau slide 6? | `carousel-4-slide6.svg`; `carousel-steps.md:82`; `04-carousel-5-set:169-177` | A. Pindahkan CTA ke slide 5; slide 6 catatan penutup · B. Pertahankan CTA di slide 6 dan perbaiki dokumen | A: konsisten dengan "satu ide per slide" dan CTA di langkah 5; slide 6 murni catatan. B hanya jika dianggap slide akhir layak CTA, dan pastikan hanya satu CTA total | Dua CTA dalam satu carousel; ukuran/CTR mengacau; ketidakkonsistenan dokumen | Keputusan tertulis + draf revisi | **TERBUKA** |
| RD-2 | Disclaimer carousel 5: di slide 7, slide 6, atau caption saja? | `carousel-5-slide7.svg`; `carousel-faq.md:63-69`; `08:48-60` | A. Tambahkan baris disclaimer di slide 7 + caption · B. Pindahkan ke slide 6, slide 7 CTA saja · C. Caption saja + print kecil (tidak disarankan) | A: `carousel-faq` menyebut slide 7 "CTA & disclaimer" dan "disclaimer wajib terlihat"; `08` mensyaratkan batas sebagai teks, bukan ikon | Celah kompliance; materi bisa terbaca sebagai jaminan | Keputusan + teks disclaimer final | **TERBUKA** |
| RD-3 | Angka `1.240` fiktif di dua thumbnail MATA | `thumb-mata-30s.svg`; `thumb-15s-01-mata.svg` | A. Pertahankan dengan label `fiktif` besar & jelas · B. Ganti ilustrasi non-angka (mis. dua kartu pola) · C. Hapus kartu kedua | B/C untuk thumbnail (ukuran kecil, angka bisa menyesatkan meski berlabel); A hanya jika label tidak dapat diabaikan | Risiko angka disalahpahami sebagai data nyata; G10 OPEN | Keputusan + desain revisi | **TERBUKA** |
| RD-4 | Rekonsiliasi `manifest.yaml` vs naskah | `manifest` `assets[].placeholders`; 18 md | A. Tambahkan field yang hilang ke draf · B. Hapus entri dari manifest · C. Manifest sebagai indeks QC (bukan salinan naskah) | C + catatan eksplisit di manifest; perbarui inventaris `05` (F-13). Jangan biarkan dua daftar berbeda | QC bisa lewat/terlewat placeholder; keputusan tidak konsisten | Keputusan + manifest revisi + inventaris terbaru | **TERBUKA** |
| RD-5 | URL hardcode `niumination.web.id` di 5 slide CTA | `carousel-1-slide6`, `-2-slide6`, `-3-slide6`, `-4-slide6`, `-5-slide7` | A. Konfirmasi URL live/disetujui, pertahankan teks · B. Ganti teks gambar menjadi `[CTA_LINK — UTM]`, URL final di caption/bio · C. Hapus URL, cukup teks CTA | B: gambar tidak membawa URL yang belum teruji; caption/bio memakai link yang diuji. A hanya setelah verifikasi hidup | Link materi mati/404; kebijakan platform; ukuran klik salah | Hasil uji URL/UTM + keputusan | **TERBUKA** |

### 4.1 Catatan RD-1 dan RD-2

- RD-1 bukan soal "CTA boleh atau tidak": `04-carousel-5-set` membolehkan slide 6/7 untuk CTA secara
  umum. Yang bertabrakan adalah dokumen per-set `carousel-steps.md` yang menulis "CTA ada di slide 5"
  dan `manifest` yang menyebut slide 6 "closing note; CTA on slide 5". Pilih satu konvensi dan perbarui
  semua pihak.
- RD-2: `carousel-5-slide7.svg` memuat CTA dan URL, tetapi tidak ada kalimat batas. Kalau disclaimer
  hanya di caption, itu masih bisa lewat untuk pembaca yang tidak membaca caption; `08` §3–§4
          mensyaratkan batas sebagai teks, bukan hanya ikon/caption.

---

## 5. Penutupan placeholder: definisi "tertutup" dan tracker

**Definisi tertutup:** token diganti nilai final yang disetujui **atau** baris/frasanya dihapus;
tidak ada token yang tersisa di materi final; manifest dan inventaris diperbarui; hasil scan ulang
nol token; bukti (keputusan/nilai) disimpan di file ini.

| # | Token | Field yang harus diisi/dihapus | Lokasi | Pemilik | Bukti tertutup | Status |
|---:|---|---|---|---|---|---|
| 1 | `[HARGA — PLACEHOLDER]` | Harga/paket final, atau hapus baris harga | 18 md (29 kemunculan) + manifest | Owner | Nilai final + tanggal + cakupan, atau catatan "tidak ditampilkan" | **TERBUKA** |
| 2 | `[OFFER — PLACEHOLDER]` | Kondisi promo/masa berlaku/syarat, atau jangan pakai kata "offer" | 9 md (10) + manifest | Owner | Syarat offer + masa berlaku, atau hapus istilah offer | **TERBUKA** |
| 3 | `[SYARAT — PLACEHOLDER]` | Syarat pakai/refund/pembayaran/dukungan, atau hapus | 8 md (15) + manifest | Owner | Daftar syarat final, atau hapus | **TERBUKA** |
| 4 | `[CTA_LINK — UTM]` | URL final + parameter, atau hapus CTA | 23 md (42) + manifest | Pemasaran/teknis | Hasil uji HP/desktop + parameter terbaca | **TERBUKA** |
| 5 | `[NAMA_PENGUCARA]` | Nama pembawa acara yang berhak, atau hapus nama/VO | 7 md (9) + manifest | Owner | Nama/jabatan + izin bicara | **TERBUKA** |
| 6 | `[TANGGAL]` | Tanggal publikasi/evaluasi/keterangan data, atau hapus | 14 md (29) + manifest | Operasional | Tanggal final/sumber data | **TERBUKA** |
| 7 | `[BUKTI: SUMBER & TANGGAL]` | Sumber + tanggal, atau hapus angka | 9 md (9) + manifest | Owner/teknis | Sumber & tanggal terverifikasi | **TERBUKA** |
| 8 | `[STATUS_DEMO]` | Status demo/produk/eksperimen per produk, atau hapus label | 11 md (18) + manifest | Owner | Pernyataan status per produk | **TERBUKA** |
| 9 | `[STATUS SERTIFIKAT — VERIFIKASI]` | Status sertifikat, atau jangan sebut | 8 md (12) + manifest | Owner/teknis | Bukti sertifikat/ketentuan, atau hapus sebutan | **TERBUKA** |
| 10 | `[BIAYA — PLACEHOLDER]` | Biaya pilot/konsultasi, atau nyatakan gratis/hapus | `05-landing:163` | Owner | Nilai biaya + syarat, atau "gratis" disetujui | **TERBUKA** |
| 11 | `[HALAMAN_PRIVASI]` | URL halaman privasi, atau hapus rujukan | `05-landing:115` | Owner/teknis | URL hidup + isi kebijakan | **TERBUKA** |
| 12 | `[TARGET — SET BY OWNER]` | Target metrik setelah baseline, atau hapus baris target | `09:75` | Owner | Target + dasar penetapan (bukan tebakan) | **TERBUKA** (bukan blocker publikasi) |
| 13 | `[AMBANG — SET BY OWNER]` | Ambang lanjutan/stop, atau hapus baris ambang | `09:98` | Owner | Ambang + dasar penetapan | **TERBUKA** (bukan blocker publikasi) |
| 14 | `[PLACEHOLDER]` (generik) | Ganti token spesifik atau hapus | `04-carousel-5-set:228` | Pemasaran/teknis | Token spesifik atau frasa dihapus | **TERBUKA** |

**Catatan:** token `TARGET`/`AMBANG` bukan syarat publikasi; mereka untuk perencanaan ukur
(`09` §4–§5). Token `#10`–`#11` dan `#14` tetap harus tertutup sebelum materi terkait
dipublikasikan; `#12`–`#13` hanya perlu diputuskan saat perencanaan ukur.
`[HARGA/OFFER — PLACEHOLDER]` di `03-video-15:91` adalah varian gabungan dari #1/#2, bukan token ke-15.

---

## 6. Urutan penutupan dan gate

| Urut | Tindakan | Siapa | Keluaran | Gate yang berubah |
|---:|---|---|---|---|
| 1 | Owner memilih OD-2…OD-7; teknis memilih TC-1…TC-6; review menutup RD-1…RD-5 | Owner + pemasaran/teknis | 18 catatan keputusan (1 sudah ada) | G2–G14 sebagian |
| 2 | Isi/hapus placeholder sesuai keputusan; perbarui manifest + inventaris `05` | Owner/teknis | Draf final tanpa token; manifest selaras | G11 |
| 3 | Konfirmasi URL/subhalaman + uji UTM HP/desktop | Teknis | Laporan uji link | G9 |
| 4 | Klaim: sumber/tanggal per angka, atau hapus; verifikasi Cuaca/MATA/sertifikat | Owner/QC | Daftar klaim & sumber; angka yang dihapus | G10 |
| 5 | Aksesibilitas: `<title>`/`<desc>`, alt text, kontras, uji HP | Desainer/QC | Peta alt + hasil uji | G12 |
| 6 | QC menyetujui; tanda tangan; scan PII/kredensial | QC | Lembar QC ditandatangani | G14 |
| 7 | Keputusan akhir GO/NO-GO | Owner + QC | GO hanya bila 14/14 gate CLOSED | Semua |

Jika satu tahap belum: tunda, jangan "mungkin oke" (`05` §6, `10` §2).

---

## 7. Template catatan keputusan (salin per butir)

```
ID:                     OD-2 / OD-3 / OD-4
Tanggal:                 2026-12-17
Pemutus:                 Afrizal Munthe (owner)
Keputusan:               Sponsor = Niumination (entitas sendiri). Status = tiga demo; hapus frasa
                         "produk unggulan". Harga/offer/syarat/pembayaran/refund/dukungan = dihapus;
                         tidak ada penawaran berharga dalam materi ini.
Opsi yang ditolak:       OD-2 B/C; OD-3 B/C; OD-4 B/C.
Ruang lingkup:           Semua 11 aset manifest, 18 MD content kit, dan materi naskah yang relevan.
Berlaku sampai / review: Sampai ada perubahan produk/offer atau akhir 2026Q1.
Bukti:                   Wawancara Telegram owner, 2026-12-17; jawaban atas OD-2/OD-3/OD-4.
Dampak:                  Ganti "tiga demo unggulan" -> "tiga demo"; ganti placeholder harga/offer
                         menjadi pernyataan tanpa angka; URL CTA tetap `[CTA_LINK — UTM]` sampai
                         URL final diberikan; nama pembicara spesifik tetap placeholder.
Yang TIDAK boleh dianggap: URL final, nama/jabatan pembicara, status gratis/sertifikat,
                         sumber data Cuaca, lisensi aset, izin layar.
Tanda tangan:             Afrizal Munthe, 2026-12-17 (catatan wawancara; belum tanda tangan formal)
```

ID:                     TC-1 / TC-2 / TC-3 / TC-4 / TC-5 / TC-6
Tanggal:                 2026-12-17
Pemutus:                 Afrizal Munthe (owner) untuk keputusan; teknis masih terbuka
Keputusan:               TC-1 label UTM/kuartal tetap terbuka; TC-2 URL final "sesuaikan dengan
                         tepat" = placeholder sampai URL eksplisit diberikan; TC-3/TC-4/TC-5/TC-6
                         masih terbuka.
Opsi yang ditolak:       —
Ruang lingkup:           `07`, manifest, `05`, `02`, `03`, `04`, `09`.
Berlaku sampai / review: Sampai distribusi.
Bukti:                   Jawaban owner 2026-12-17; URL belum eksplisit.
Dampak:                  Tidak ada URL/CTA final; label UTM tidak diganti.
Yang TIDAK boleh dianggap: URL live, status sertifikat, sumber data Cuaca, lisensi aset.
Tanda tangan:             Belum

ID:                     RD-1 / RD-2 / RD-3 / RD-4 / RD-5
Tanggal:                 2026-12-17
Pemutus:                 Afrizal Munthe (owner)
Keputusan:               RD-1: CTA carousel 4 tetap di slide 5; slide 6 catatan penutup.
                         RD-2: disclaimer carousel 5 di slide 7 + caption.
                         RD-3: angka `1.240` tetap sementara; wajib label fiktif dan review ulang.
                         RD-4: manifest = indeks QC, bukan salinan naskah; perbarui inventaris.
                         RD-5: URL hardcode diganti placeholder sampai URL final diverifikasi.
Opsi yang ditolak:       RD-1 B; RD-2 B/C; RD-3 A/B (sementara); RD-4 A/B; RD-5 A.
Ruang lingkup:           `carousel-4-slide6.svg`, `carousel-steps.md`, `carousel-5-slide7.svg`,
                         `carousel-faq.md`, `manifest.yaml`, `05-placeholders-and-decisions.md`.
Berlaku sampai / review: Sampai distribusi / akhir 2026Q1.
Bukti:                   Jawaban owner 2026-12-17; catatan wawancara.
Dampak:                  Konsistensi CTA/disclaimer; angka fiktif tetap; manifest/05 diperbarui.
Yang TIDAK boleh dianggap: validitas angka `1.240`, URL final, lisensi, klaim.
Tanda tangan:             Afrizal Munthe, 2026-12-17 (catatan wawancara; belum tanda tangan formal)
```

Larangan: jangan menaruh secret/token di dokumen ini; nama variabel cukup (`AGENTS.md` §7).
Jangan mengubah keputusan lain dalam satu catatan; satu perubahan, satu verifikasi, satu catatan.

---

## 8. Tanda tangan & penutupan

| Peran | Nama | Tanggal | Butir yang disetujui | Catatan |
|---|---|---|---|---|
| Owner (lane/harga/izin) |  |  |  |  |
| Pemasaran/teknis (UTM/link) |  |  |  |  |
| Verifikator QC (klaim/lisensi) |  |  |  |  |

Keputusan hanya sah bila tercantum di §7 dengan bukti. Tanda tangan di atas tanpa catatan
keputusan tidak menutup butir apa pun.

---

## 9. Batas dan larangan

- Tidak ada publish, iklan berbayar, edit situs live, DNS/tunnel, atau deploy dari dokumen ini.
- Tidak ada komit/push git; tidak ada akses vault/SOUL/AGENTS/bank skill.
- Tidak ada harga/offer/bonus/klaim baru yang diinisiasi; semua angka commercial memakai placeholder
  sampai owner approve.
- Placeholder hanya diisi setelah approve; bukti disimpan di file ini, bukan chat (`05` aturan).
- Satu penulis per file; jangan membuat skrip lain menulis file yang sama (larangan #4 AGENTS.md).
- Angka dalam dokumen ini berasal dari parse/pemakaian file atau hitungan direktori; bila berbeda
  dengan file, file yang lebih spesifik/more baru menang.

---

**Ringkasan satu baris:** 4 dari 18 butir tertutup (OD-1, OD-2, OD-3, OD-4 setelah wawancara
2026-12-17); 14 masih terbuka. OD-2 sponsor Niumination, OD-3 tiga demo tanpa "unggulan",
OD-4 tanpa harga/offer; OD-5/6/7, TC-1…TC-6, dan RD-1…RD-5 masih perlu ditutup/final.
