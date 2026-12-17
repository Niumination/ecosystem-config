# Design Tokens & Production Rules — Kitab Surgawi v01

**Status:** DRAFT. Token untuk semua aset dalam `assets/`; tidak ada file raster/video di sini.
**Sumber:** `01-hero-90-detik.md`, `02-video-30-detik.md`, `04-carousel-5-set.md`, `08-disclosure-kompliance.md`.

Semua kontras di bawah dihitung dengan formula WCAG 2.x (sRGB), bukan perkiraan.

---

## 1. Warna

| Token | Hex | Peran | Kontras terukur |
|---|---|---|---|
| `ink` | `#12161A` | Teks utama, ikon | 16.40:1 on paper `#F6F3EC` |
| `paper` | `#F6F3EC` | Fondo netral | 1.11:1 on white (dipakai sebagai latar, bukan teks) |
| `white` | `#FFFFFF` | Teks di atas warna tematik | — |
| `mata` | `#B91C1C` | Aksen MATA | white on = 6.47:1 |
| `cuaca` | `#0F6B63` | Aksen Cuaca | white on = 6.36:1 |
| `kelas` | `#4C3FA8` | Aksen Kelas | white on = 8.13:1 |
| `blue` | `#0B5D8A` | Aksen netral (FAQ/langkah) | white on = 7.13:1 |
| `amber` | `#B45309` | Perhatian/placeholder/tag | white on = 5.02:1 |

**Aturan:**
- Teks primernya `ink` on `paper` (16.40:1). Jangan pakai warna tematik sebagai warna teks kecil
  di fondo terang kecuali sudah diuji; white on warna tematik sudah ≥ 6.36:1, aman untuk teks besar dan label.
- `amber` untuk tag placeholder/perhatian, bukan untuk body text panjang. White on amber 5.02:1 lolos
  WCAG AA untuk teks normal, tapi tetap batasi pemakaiannya.
- Jangan gunakan warna satu-satunya penanda: pasangkan dengan ikon atau teks (mis. peringatan =
  ikon + teks "PERINGATAN DINI").
- Fondo foto: lapisan gelap/terang minimal 40% di area teks; jangan teks di atas foto ramai.

---

## 2. Tipografi

- **Sistem:** `Verdana, DejaVu Sans, Arial, Helvetica, sans-serif`. Verdana dipakai di draf SVG
  agar ukuran teks konsisten dengan metric yang diuji.
- **Judul:** bold (700), huruf besar/kapital untuk kartu video, sentence case untuk slide carousel.
- **Isi:** regular (400), menghindari huruf kapital panjang.
- **Ukuran minimum (pada kanvas asli):**
  - Video 1280×720: judul 80–108, kicker 26, chip 34, catatan DRAFT 20.
  - Carousel 1080×1350: judul 108–112, sub 44, label 30–34, nomor slide 34, DRAFT 24.
  - Video 1080×1920: teks layar minimal 40px; subtitel 42–48px, maksimal 2 baris.
- **Jarak baris:** 1.05–1.15 untuk judul; 1.4 untuk isi.
- **Sebelum ekspor final:** convert text to outline. Draf SVG memakai font sistem; mesin lain
  bisa menyesuaikan ukuran. Outline mengunci layout (dan menghindari lisensi font tersembunyi).
- Jangan gunakan font berdekorasi untuk teks kecil; prioritaskan keterbacaan di HP.

---

## 3. Grid, spasi, safe area

| Format | Kanvas | Margin | Area aman | Catatan |
|---|---|---|---|---|
| Video 9:16 | 1080×1920 | 108px samping, 288px atas/bawah | x 108–972, y 288–1632 | CTA/URL di y 1200–1500 |
| Video 1:1 | 1080×1080 | 80px | x 80–1000, y 80–1000 | Crop dari 9:16: jaga judul di tengah |
| Video 16:9 | 1920×1080 | 96px | x 96–1824, y 96–984 | Hanya bila dipakai long-form |
| Thumbnail YouTube | 1280×720 | 64px | x 64–1216, y 64–656 | Hindari 260×70 pojok kanan bawah (badge durasi) |
| Carousel 4:5 | 1080×1350 | 80px | x 80–1000, y 80–1270 | Crop 1:1 grid: lindungi 135px atas/bawah |
| Carousel 1:1 | 1080×1080 | 80px | x 80–1000, y 80–1000 | Versi untuk YouTube community/feed lain |
| Story/Reels | 1080×1920 | +250px atas, +340px bawah | y 250–1580 | Profil/kotak balasan platform |

**Spasi:** basis 8px. Jarak antar blok 32/48/64px. Jangan menempelkan teks ke tepi.

**Footer DRAFT:** baseline teks `DRAFT v01` harus di dalam area aman — thumbnail ≤ y 656,
carousel ≤ y 1270, dan untuk varian 1:1 carousel ≤ y 1215 (garis crop). Jangan menaruh
teks penting di zona crop/bleed. Draf v01 memakai baseline 646 (thumbnail) dan 1196 (carousel).

---

## 4. Aturan teks

- Video: maksimal 7 kata per kartu; maksimal 3 kartu di 15 detik; minimal 1,5–2 detik per kartu.
- Carousel: maksimal 25 kata isian per slide; satu ide per slide; nomor slide wajib.
- Label sponsor `SPONSOR: NIUMINATION` di slide 1 dan slide terakhir carousel; di video di awal,
  tengah (bagian produk), dan akhir.
- CTA konsisten: `Coba demo`, `Lihat kelas`, `Minta pilot`, `Baca FAQ`. Satu CTA utama per aset.
- Placeholder ditulis dalam backtick dan ditandai warna `amber` di draf; tidak boleh ada di materi final.
- Jangan menaruh URL pendek yang menghilangkan parameter UTM; URL penuh dengan parameter.

---

## 5. Aksesibilitas

- Kontras teks ≥ 4.5:1 (normal), ≥ 3:1 (teks besar ≥ 24px / 18.66px bold).
- Subtitle burned-in untuk Reels/TikTok; SRT terpisah untuk YouTube/Facebook bila tersedia.
- Alt text untuk setiap gambar/carousel; deskripsi selengkap mungkin, tanpa "image of".
- Setiap SVG wajib punya tepat satu `<title>` dan satu `<desc>` yang deskriptif; metadata
  itu adalah alt text resmi untuk aset vektor. Jangan menyimpan alt text hanya di dokumen.
- Tanpa kedipan/flash > 3 Hz; transisi maksimum 8-frame crossfade atau hard cut on beat.
- Informasi tidak hanya melalui audio; teks menyampaikan label sponsor dan batas klaim.
- Uji di HP 360px wide dan jaringan lambat; cek subtitel tidak menutupi CTA/aksi.
- Hindari warna merah/hijau tunggal sebagai satu-satunya indikator positif/negatif.

---

## 6. Format & ekspor (untuk brief produksi, bukan ekspor di sini)

| Aset | Format | Catatan |
|---|---|---|
| Video | MP4/H.264, 1080×1920, 30 fps, AAC | Master 9:16; varian 1:1 dan 16:9 bila perlu |
| Subtitle | SRT (+ burned-in) | Indonesia, ejaan konsisten |
| Thumbnail | PNG/JPG 1280×720 | Dari SVG setelah di-outline dan di-render |
| Carousel | PNG/JPG 1080×1350 dan 1080×1080 | Satu ide per slide, tanpa animasi berkedip |
| SVG draf | v01 vector | Proof of concept; bukan file akhir |

Encoding video/audio, render, dan upload **tidak** dilakukan dalam pack ini. SVG adalah draf vektor.

---

## 7. Nama file & artefak

Format: `ks26_[asset]_[product]_[platform]_v01` (lihat `10-checklist-produksi.md`).
Contoh: `ks26_hero_90s_niumination_yt_v01`, `ks26_carousel1_mata_ig_v01`.

File ini sendiri memakai nama folder/deskriptif agar mudah dibaca; nama ekspor final mengikuti
format tersebut saat produksi.

---

## 8. Do / don't

**Do:** satu ide per kartu; batas klaim sebagai teks; label sponsor di awal; sumber & tanggal;
teks di dalam safe area; kontras diuji; placeholder jelas.

**Don't:** harga/offer tanpa placeholder+approval; klaim "pasti/jaminan/ampuh"; ayat/doa sebagai
alat jual; PII/kredensial/log pengunjung; teks di atas foto ramai tanpa scrim; musik tanpa lisensi;
mengganti nama produk atau rebrand visual tanpa owner.
