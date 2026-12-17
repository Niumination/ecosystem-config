# Creative Asset Pack — Kitab Surgawi (v01 DRAFT)

**Status:** DRAFT untuk review produksi. Bukan materi terbit, bukan iklan live, bukan edit situs.
**Tanggal:** 2026-12-17
**Lokasi:** `docs/content/kitab-surgawi/assets/`
**Sumber:** `docs/content/kitab-surgawi/00–10` (naskah, platform, CTA/UTM, disclosure, checklist)

> Paket ini berisi naskah, spesifikasi desain, dan draf SVG. Tidak ada video/audio yang di-encode,
> tidak ada upload/publikasi, tidak ada edit situs live, tidak ada komit/push git, dan tidak ada
> akses ke vault/SOUL/AGENTS/bank skill.

---

## 1. Isi paket (counts)

| Kelas | Jumlah | File |
|---|---|---|
| Storyboard hero 90s | 1 | `01-hero/storyboard-hero-90s.md` |
| Storyboard 30s | 3 | `02-video-30s/storyboard-{mata,cuaca,kelas}-30s.md` |
| Spesifikasi 15s | 1 | `03-video-15s/SPEC-15s.md` |
| Script 15s | 5 | `03-video-15s/hook-{01-mata,02-cuaca,03-kelas-agent,04-kelas-gratis,05-cross}.md` |
| Set carousel (slide per slide) | 5 | `04-carousel/carousel-{mata,cuaca,kelas,steps,faq}.md` |
| Draf SVG thumbnail video | 11 | `01-hero/thumb-hero-{a,b,c}.svg`, `02-video-30s/thumb-{mata,cuaca,kelas}-30s.svg`, `03-video-15s/thumb-15s-0{1..5}-*.svg` |
| Draf SVG carousel | 10 | `04-carousel/carousel-N-slide{1,6/7}.svg` |
| Manifest | 1 | `manifest.yaml` |
| Token & aturan produksi | 1 | `design-tokens.md` |
| Placeholder & keputusan owner | 1 | `05-placeholders-and-decisions.md` |

**Total SVG:** 21 (11 thumbnail 1280×720 + 10 slide 1080×1350).
**Total naskah/spesifikasi kreatif:** 15 markdown (1 hero, 3 × 30s, 1 spec + 5 × 15s, 5 carousel).
Tambahan: `README.md`, `design-tokens.md`, `05-placeholders-and-decisions.md`, dan `manifest.yaml`.

---

## 2. Peta folder

```
assets/
├── 01-hero/
│   ├── storyboard-hero-90s.md
│   └── thumb-hero-{a,b,c}.svg
├── 02-video-30s/
│   ├── storyboard-mata-30s.md
│   ├── storyboard-cuaca-30s.md
│   ├── storyboard-kelas-30s.md
│   └── thumb-{mata,cuaca,kelas}-30s.svg
├── 03-video-15s/
│   ├── SPEC-15s.md
│   ├── hook-01-mata.md … hook-05-cross.md
│   └── thumb-15s-0{1..5}-*.svg
├── 04-carousel/
│   ├── carousel-{mata,cuaca,kelas,steps,faq}.md
│   └── carousel-N-slide{1,6/7}.svg
├── manifest.yaml
├── design-tokens.md
└── 05-placeholders-and-decisions.md
```

---

## 3. Cara memakai

1. Baca `05-placeholders-and-decisions.md` dulu — daftar keputusan owner yang masih membuka.
2. Pilih satu lane (B = promosi). Semua aset di paket ini Lane B.
3. Isi placeholder hanya setelah owner approve; simpan bukti keputusan di file keputusan.
4. Produksi sesuai `design-tokens.md` dan `10-checklist-produksi.md` (asli di kit).
5. QC klaim, label sponsor, kontras, subtitle, dan UTM final sebelum upload.
6. Ukur sesuai `09-pengukuran-30-60-90.md`; jangan menilai dari likes saja.

`manifest.yaml` memetakan setiap aset ke naskah, platform/placement, CTA, dan UTM.

---

## 4. Placeholder & klaim

Semua angka komersial dan klaim belum disetujui memakai placeholder yang jelas:
`[HARGA — PLACEHOLDER]`, `[OFFER — PLACEHOLDER]`, `[SYARAT — PLACEHOLDER]`, `[CTA_LINK — UTM]`,
`[NAMA_PENGUCARA]`, `[TANGGAL]`, `[BUKTI: SUMBER & TANGGAL]`, `[STATUS_DEMO]`,
`[STATUS SERTIFIKAT — VERIFIKASI]`, `[BIAYA — PLACEHOLDER]`, `[HALAMAN_PRIVASI]`,
`[TARGET — SET BY OWNER]`, `[AMBANG — SET BY OWNER]`, dan `[PLACEHOLDER]` generik.
Varian gabungan: `[HARGA/OFFER — PLACEHOLDER]`.

Aturan: placeholder tidak boleh muncul di materi final. Jika masih ada, materi belum lolos QC.
Tidak ada harga/offer yang diinisiasi dalam paket ini.

**Batas klaim:** MATA = indikasi berbasis data, bukan vonis; Cuaca = alat pemantauan, bukan janji
cuaca; Kelas = program belajar, bukan jaminan karier. Produk adalah alat bantu, bukan pengganti
tenaga profesional.

---

## 5. Status & batas

- **Belum ada:** file video/audio, thumbnail raster final, SRT, template Figma/Canva, dan URL final.
- **Belum terbit:** semuanya DRAFT. Tidak ada publish, tidak ada iklan berbayar, tidak ada edit situs.
- **Belum divalidasi:** URL final dan sub-halaman (`/demo`, `/kelas`, `/kontak`) masih
  placeholder `[CTA_LINK — UTM]` / `[Landing URL — PLACEHOLDER]`; struktur usulan, bukan
  halaman live yang sudah diuji.
- **Keputusan owner:** soal lane sponsor (DISETUJUI dengan syarat, D-2026-1217-03), nama pemasok,
  status produk, harga/offer, izin layar/penampilan, akun lead, dan iklan berbayar masih sebagian
  terbuka. Lihat `05-placeholders-and-decisions.md`.
- **Satu penulis per file:** jangan membuat skrip lain menulis file yang sama (larangan #4 AGENTS.md).

---

## 6. Verifikasi yang sudah dilakukan

- 21 SVG di-parse sebagai XML well-formed; dimensi sesuai spesifikasi (1280×720 / 1080×1350).
- 21/21 SVG punya tepat satu `<title>` dan satu `<desc>` deskriptif (alt text resmi vektor).
- Footer DRAFT pindah ke baseline 646 (thumbnail) dan 1196 (carousel); keduanya di dalam
  area aman, dan baseline 1196 masih di dalam batas crop 1:1 1215.
- Empat thumbnail dan satu slide carousel diperbaiki: teks tidak meluber dari batas aman/kartu
  (hero-b, MATA 30s, 15s #1, 15s #4; slide 1 carousel 4 dari 1 px ke jarak aman).
- CTA carousel 4 slide 6 kini catatan penutup (CTA ada di slide 5); carousel 5 slide 7 memuat
  disclaimer "alat bantu, bukan pengganti tenaga profesional"; kelima slide CTA memakai
  `[CTA_LINK — UTM]`, bukan URL hardcode.
- Manifest dan `05-placeholders-and-decisions.md` diselaraskan: 14 token (13 spesifik + 1
  generik) + 1 varian HARGA/OFFER; daftar placeholder per aset sama dengan token di file
  asetnya.
- Ukuran teks diukur dengan metric font asli (Verdana) dan dicek terhadap batas lebar/area aman;
  judul seragam per blok; tidak ada overflow ke area grafik.
- SVG awal sudah di-render ke PNG (1280×720 / 1080×1350) dan tidak kosong (catatan paket);
  revisi ini memverifikasi ulang struktur, dimensi, metadata, dan metrik teks — bukan render
  PNG baru.
- Kontras warna dihitung, bukan diestimasi (lihat `design-tokens.md`).

**Belum diverifikasi:** tampilan di browser/Quick Look per platform, ketersediaan font di mesin
kreator, dan kecakapan SVG di tool desain tertentu (SVG v01 sederhana, tanpa animasi/eksternal).

---

## 7. Keputusan yang dibutuhkan dari owner

1. Nama sponsor/pemasok dan siapa berhak bicara.
2. Status produk (demo/produk/eksperimen) dan bukti fungsional.
3. Harga/offer/syarat (semua placeholder).
4. Izin screenshot layar dan penampilan orang/klien (jika ada).
5. Akun/penanggung jawab lead + kebijakan data.
6. Iklan berbayar atau organic dulu; label platform bila berbayar.
7. Label kampanye UTM: pakai `kitab-surgawi-demo-2026q1` sesuai `07-cta-utm.md`, atau buat label
   baru bila publikasi jatuh ke kuartal berikutnya.
