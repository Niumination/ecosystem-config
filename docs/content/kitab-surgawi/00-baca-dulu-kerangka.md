# Kitab Surgawi / ZBMaus — Kemenyan Iklan Komersil Produk Demo Niumination

**Status:** DRAFT PLAN — bukan materi terbit, bukan iklan live, bukan edit situs. OD-1–OD-4
tertutup (wawancara owner 2026-12-17); OD-5/6/7, TC-1…TC-6, dan RD-1…RD-5 masih terbuka.
**Tanggal:** 2026-12-17 (diperbarui 2026-12-18)
**Lokasi:** `docs/content/kitab-surgawi/`
**Channel:** Kitab Surgawi (YouTube, verifikasi) · **Landasan brand:** ZBMaus / OMB (`zbmaus.abstract.biz.id`)
**Pusat produk:** `niumination.web.id` (proposal; belum diubah)
**Tiga demo yang dipromosikan:** MATA (`mata.abstract.biz.id`), Cuaca (`cuaca.abstract.biz.id`), Kelas (`kelas.niumination.web.id`)

> Batas kerja: dokumen ini hanya naskah, spesifikasi aset, copy, dan rencana ukur.
> Tidak ada file video/audio, tidak ada upload, tidak ada deploy, tidak ada iklan live.
> Tidak ada edit situs live, DNS/tunnel, vault, SOUL.md, AGENTS.md, bank skill, atau remote.
> Tidak ada komitmen/push git. Tidak ada secret/token di dokumen ini.

---

## 1. Kenapa kit ini ada

Kanal Kitab Surgawi adalah konten agama/edukasi. Kebutuhan komersil ada di produk demo Niumination
(alat kerja untuk publik, pendidikan, dan operasional). Keduanya tidak boleh tercampur diam-diam.

Kit ini menyediakan dua "lane" yang tegas:

| Lane | Isi | Aturan |
|---|---|---|
| **Lane A — Edukasi/Keagamaan** | Penyuluhan, wawasan, refleksi, penjelasan konsep | Tanpa CTA produk, tanpa nama merek, tanpa harga |
| **Lane B — Promosi/Komersial** | Demo produk, cara pakai, CTA | Wajib label sponsor/promosi di awal, di tengah, dan di caption/landing |

Aturan lintas lane: peralihan harus terlihat (jeda, transisi, kalimat pembuka), dan tidak boleh
menyelinap ke bagian materi keagamaan. Iklan tidak boleh memakai ayat, doa, atau suasana sakral
sebagai alat jual.

---

## 2. Posisi & audiens

**Posisi:** "alat kerja Niumination untuk kebutuhan publik, pendidikan, dan operasional" — bukan
klaim agama, bukan jasa keuangan, bukan jasa medis.

**Audiens primer:**
- Admin sekolah, guru, dan pengelola pembelajaran (Kelas).
- Pengelola pengadaan/pemeriksa publik, staf tata usaha, komunitas transparansi (MATA).
- Pemilik lahan/kebun, petani kopi Gayo, penyedia jasa pertanian (Cuaca).
- Organisasi dan komunitas yang butuh alat baca data sederhana.

**Audiens sekunder:** publik umum Kitab Surgawi, relawan, mitra, dan audiens ZBMaus/OMB.

**Promise (aman diuji):** "lihat dulu", "coba demo", "minta pilot" — bukan janji hasil, pendapatan,
atau keberhasilan yang belum terverifikasi.

---

## 3. Produk: yang boleh dan tidak boleh diklaim

### MATA — watchdog akuntabilitas pengadaan
- **Fakta terverifikasi:** memindai pengumuman pengadaan publik (INAPROC/SPSE/SPLP) dan menandai
  pola dengan aturan D1–D6; angka bisa diklik kembali ke sumber; "indikasi, bukan vonis".
- **Boleh:** membantu menemukan pola yang perlu diperiksa; mempermudah penelusuran ke sumber.
- **Jangan:** "MATA membuktikan korupsi", "menangkap penyelenggara", "hasil pasti benar".
- **Catatan:** data public procurement; tetap perlu verifikasi di SPSE/e-kontrak. Jangan tampilkan
  data yang tidak publik, log pengunjung, atau data pribadi orang lain.

### Cuaca — cuaca & peringatan dini tanah Gayo
- **Fakta terverifikasi:** peta cuaca hidup, peringatan dini, logika agroclimate untuk kopi Gayo dan
  mitigasi bencana; pembaruan otomatis dengan cache.
- **Boleh:** membantu memantau kondisi cuaca/lahan sebelum mengambil keputusan operasional.
- **Jangan:** "jamin panen", "akurasi 100%", "prediksi pasti", klaim medis/pertanian berlebihan.
- **Catatan:** ketersediaan sumber data (mis. IMERG/Earthdata) perlu dicek sebelum mengklaim
  "data live 24/7". Sebut sumber dan tanggal saat mempublikasikan.

### Kelas — platform belajar agent AI self-host
- **Fakta terverifikasi:** program belajar membangun AI agent di mesin sendiri; docs-driven, tanpa
  video wajib; akses/pembaruan sesuai halaman public (OD-4: tanpa penawaran berharga).
- **Boleh:** "baca dulu, jalankan, pahami"; belajar lewat tugas dan artefak yang bisa diperiksa.
- **Jangan:** "dapat kerja", "penghasilan pasti", "mengganti kursus formal", klaim sertifikasi
  yang tidak ada.
- **Catatan:** isi lanjutan tidak dibuka penuh di iklan. Jangan spoiler materi program.

---

## 4. Konvensi placeholder

Semua angka komersial dan klaim yang belum disetujui wajib ditandai. Jangan diisi oleh agensi atau
pembuat konten tanpa keputusan owner.

| Placeholder | Arti | Siap isi |
|---|---|---|
| `[CTA_LINK — UTM]` | URL final dengan parameter | pemasaran/teknis |
| `[NAMA_PENGUCARA]` | nama pembawa acara yang berhak | owner |
| `[TANGGAL]` | tanggal publikasi/evaluasi | operasional |
| `[BUKTI: SUMBER & TANGGAL]` | data/statistik yang perlu sumber | owner/teknis |

OD-3 menetapkan status = tiga demo (bukan "produk"); tidak ada token status. OD-4 menghapus
harga/offer/syarat/pembayaran/refund/dukungan; tidak ada token harga/offer/syarat dalam materi.

Aturan: placeholder tidak boleh muncul di materi final. Jika masih ada, materi belum lolos QC.

---

## 5. Isi kit (peta file)

| File | Isi |
|---|---|
| `01-hero-90-detik.md` | Naskah hero 90 detik + shot list, VO, on-screen text, caption, thumbnail, versi platform |
| `02-video-30-detik.md` | Tiga naskah 30 detik (MATA, Cuaca, Kelas) + spesifikasi |
| `03-video-15-detik.md` | Lima naskah 15 detik + hook bank |
| `04-carousel-5-set.md` | Lima set carousel, slide per slide, caption, desain |
| `05-landing-faq-offer.md` | Copy landing, FAQ, dan batas tanpa penawaran berharga |
| `06-platform-placement.md` | Peta platform: YouTube, Facebook, Instagram, TikTok |
| `07-cta-utm.md` | Matriks CTA, konvensi UTM, lead capture, event |
| `08-disclosure-kompliance.md` | Label sponsor, batas klaim, data/hak, checklist |
| `09-pengukuran-30-60-90.md` | Rencana ukur 30/60/90, KPI, keputusan, laporan |
| `10-checklist-produksi.md` | Checklist produksi, QC, dan go/no-go |

---

## 6. Keputusan owner yang harus ditutup sebelum produksi

1. **Apakah Kitab Surgawi boleh memuat sponsor/promosi?** **DISETUJUI: boleh**, dengan syarat label sponsor/promosi jelas, pemisahan dari materi religius/edukatif, tanpa klaim palsu, dan tanpa harga/offer tanpa keputusan. (D-2026-1217-03)
2. **Siapa nama pemasok/sponsor** yang tercantum dan siapa yang berhak bicara. **DISETUJUI: sponsor = Niumination** (entitas sendiri); nama/jabatan pembicara spesifik tetap placeholder.
3. **Produk mana yang resmi "unggulan"** dan statusnya: demo atau produk. **DISETUJUI: tiga demo; hapus frasa "unggulan"**; status tidak diubah menjadi "produk".
4. **Harga/offer** (placeholder lama; OD-4 menghapusnya, termasuk term, pembayaran, refund, dukungan). **DISETUJUI: hapus semua harga/offer; tidak ada penawaran berharga; "gratis" hanya bila benar.**
5. **Izin pengambilan layar** dan izin penampilan orang/klien (jika ada).
6. **Akun/penanggung jawab** untuk lead, dan kebijakan data.
7. **Keputusan iklan berbayar**: organic dulu atau iklan berbayar; jika berbayar, label platform.

Keputusan 1–4 sudah tertutup (OD-1 = D-2026-1217-03; OD-2/3/4 dari wawancara owner
2026-12-17). OD-5/6/7, TC-1…TC-6, dan RD-1…RD-5 masih terbuka. Ringkasan: 4 dari 18 butir
tertutup; 14 masih harus ditutup/final. Tanpa OD-5/6/7 dan TC/RD, kit ini boleh dipakai untuk
internal review, bukan publikasi.

---

## 7. Cara pakai

1. Baca `08-disclosure-kompliance.md` lebih dulu jika ini konten untuk audiens keagamaan.
2. Pilih satu lane. Untuk produksi, gunakan kerangka "edukasi → transisi → promosi berlabel".
3. Isi placeholder hanya setelah owner approve; simpan bukti keputusan di file keputusan.
4. Produksi sesuai `10-checklist-produksi.md`; QC klaim dan label sebelum upload.
5. Ukur sesuai `09-pengukuran-30-60-90.md`; jangan menilai dari likes saja.

---

## 8. Batas klaim global

- Hindari kata: "pasti", "jamin", "ampuh", "sempurna", "terbukti menyelamatkan" tanpa bukti.
- Gunakan: "membantu", "indikasi", "periksa sendiri", "tergantung kondisi", "data per [tanggal]".
- Setiap angka yang muncul wajib punya sumber dan tanggal; jika tidak, hapus atau ganti placeholder.
- Tidak ada klaim medis, keuangan, hukum, atau agama. Produk adalah alat bantu, bukan pengganti
  tenaga profesional, konselor, atau nilai keagamaan.
