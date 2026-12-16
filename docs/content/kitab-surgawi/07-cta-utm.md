# CTA & Rencana UTM

**Status:** DRAFT. Semua URL final memakai placeholder sampai landing/teknis selesai.
**Aturan:** tanpa PII/email/token di URL; tanpa tautan pendek yang menghilangkan parameter;
satu tujuan per kampanye.

---

## 1. Hierarki CTA

1. **Utama:** coba demo / lihat kelas (aksi ringan).
2. **Sekunder:** minta pilot (butuh lebih banyak konteks).
3. **Pendukung:** baca FAQ / lihat batas (mengurangi ragu).
4. **Retensi:** lihat modul/lanjutkan belajar (bila sudah daftar).

Jangan menaruh tiga CTA utama dalam satu video. Satu kalimat CTA + satu tombol teks.

---

## 2. Matriks CTA per asset & audiens

| Asset | Audiens | CTA utama | CTA sekunder | Teks layar/caption |
|---|---|---|---|---|
| Hero 90s | Publik umum | Coba demo | Lihat kelas | `COBA DULU` / `LIHAT KELAS` |
| MATA 30s | Pengadaan/transparansi | Coba MATA | Lihat batas/FAQ | `COBA MATA` |
| Cuaca 30s | Petani/pengelola lahan | Lihat peta cuaca | Minta pilot | `LIHAT PETA` |
| Kelas 30s | Pembelajar AI | Lihat kelas | Mulai gratis | `LIHAT KELAS` |
| 15s #4 | Pembelajar baru | Lihat detail kelas | Mulai gratis | `LIHAT KELAS` |
| Carousel 4 | Umum | Lihat demo | Minta pilot | `COBA DULU` |
| Carousel 5 | Ragu | Baca FAQ | Minta pilot | `BACA FAQ` |

**Catatan:** gunakan label konsisten: `Coba demo`, `Lihat kelas`, `Minta pilot`, `Baca FAQ`.
Jangan variasi terlalu banyak; konsistensi membantu ukur.

---

## 3. CTA per platform

- **YouTube:** deskripsi + komentar tersemat. Kalimat: "Link di deskripsi." Label sponsor di deskripsi.
- **Facebook:** link di post atau komentar tersemat. "Tap link di sini."
- **Instagram:** bio/link sticker. "Link di bio."
- **TikTok:** bio. "Link di bio."
- **Landing:** tombol jelas, pesan konfirmasi setelah submit.

**Hindari:** "Klik tautan di profil" tanpa menegaskan platform; "DM saja" tanpa consent/data policy.

---

## 4. Konvensi UTM

Parameter:
- `utm_source` — platform/kanal: `youtube`, `facebook`, `instagram`, `tiktok`, `email`, `organic`.
- `utm_medium` — format: `shorts`, `video`, `reels`, `feed`, `carousel`, `story`, `banner`.
- `utm_campaign` — kampanye: `kitab-surgawi-demo-2026q1`.
- `utm_content` — aset/spesifikasi: `hero-90s`, `mata-30s`, `cuaca-30s`, `kelas-30s`,
  `video-15-mata`, `carousel-1-mata`.
- `utm_term` — opsional untuk iklan/pesan: `demo`, `pilot`, `gratis`.

**Aturan:** huruf kecil, tanda hubung, tanpa spasi/minus lain, tanpa PII, tanpa token.
Jangan mengubah campagne di tengah jalan; buat kampanye baru bila perlu.

**Contoh (struktur):**
```
https://niumination.web.id/demo?utm_source=youtube&utm_medium=shorts&utm_campaign=kitab-surgawi-demo-2026q1&utm_content=hero-90s
https://niumination.web.id/kelas?utm_source=instagram&utm_medium=reels&utm_campaign=kitab-surgawi-demo-2026q1&utm_content=kelas-30s
https://niumination.web.id/kontak?utm_source=tiktok&utm_medium=video&utm_campaign=kitab-surgawi-demo-2026q1&utm_content=video-15-cuaca
```

**Link akhir:** `[CTA_LINK — UTM]` di naskah diganti dengan URL final + parameter. Uji di HP dan desktop.

---

## 5. Peta tujuan

| Halaman | Tujuan | CTA masuk | CTA keluar |
|---|---|---|---|
| `/produk` | Tiga produk | Hero/carousel | Lihat demo/FAQ |
| `/demo` | Coba langsung | Semua video | Minta pilot/kontak |
| `/kelas` | Belajar | Kelas 30s/15s | Mulai gratis/lihat premium |
| `/faq` | Menyinggung ragu | Semua | Demo/kontak |
| `/kontak` | Lead | Pilot/kerjasama | Konfirmasi |

**Form minat:** nama, organisasi/peran (opsional), kebutuhan, consent. Jangan minta data sensitif
atau kredensial. Beri ringkasan kebijakan privasi dan tombol kirim.

---

## 6. Event pengukuran (minimum)

- `view_content`: `asset`, `product`, `platform`, `placement`.
- `video_progress`: `3s`, `25`, `50`, `75` (bila platform menyediakan).
- `click_outbound`: `link_position` (deskripsi/bio/comment), `asset`, `platform`.
- `landing_view`: `page`, `utm_*`.
- `demo_start` / `demo_complete`: `product`, `account`.
- `signup_start` / `signup_complete`: `product`, `offer`.
- `pilot_request`: `need`, `org`, `consent`.
- `form_submit`: `type`, `consent`.

**Parameter:** gunakan nilai tetap dan lowercase; cantumkan definisi di dokumen analitik agar
tidak berbeda antar tools. Jangan ukur "like" sebagai konversi utama.

---

## 7. QA link

- [ ] Semua URL final dibuka di HP (iOS/Android) dan desktop.
- [ ] UTM terbaca di analytics (bukan di-strip).
- [ ] Tidak ada redirect rantai yang menghilangkan parameter.
- [ ] Halaman tujuan tidak login/404.
- [ ] Form submit berfungsi dan consent tercatat.
- [ ] Tidak ada email/telefon/token di URL.
- [ ] Satu link per aksi; jangan dua CTA bertabrakan.

---

## 8. Aturan lead & komersial

- Simpan lead di sistem resmi; jangan buat spreadsheet pribadi tanpa kebijakan.
- Konfirmasi otomatis boleh, tanpa komersial berlebihan; patuhi consent.
- Jangan kirim pesan massal tanpa dasar hukum/consent.
- Catat sumber lead dan aset untuk atribusi; jangan menebak.
- Untuk pilot, minta lingkup, data, dan keluar secara tertulis sebelum mulai.
