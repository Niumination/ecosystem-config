# Video 30 Detik — Cuaca: "Cek sebelum hari H"

**Asset ID:** `ks26_cuaca_30s_niumination`
**Status:** DRAFT v01 untuk brief produksi — bukan file video.
**Format:** 9:16, 1080×1920, 30 fps, 30 detik (kompatibel 1:1 untuk feed).
**Sumber:** `docs/content/kitab-surgawi/02-video-30-detik.md`, bagian 2.

**Prinsip:** satu hook, satu masalah, satu demo, satu batas, satu CTA. Label sponsor di awal dan
akhir, plus di caption. Harga selalu `[HARGA — PLACEHOLDER]` sampai owner approve.

---

## 1. Hook & tujuan

- **Hook (0–4s):** "Hujan tidak akan menunggu Anda siap."
- **Tujuan:** menunjukkan peta cuaca dan peringatan dini, plus nilai untuk lahan/kebun.
- **Audiens:** petani, pengelola lahan, mitra pertanian, komunitas Gayo.
- **Batas:** alat pemantauan dan peringatan dini; bukan janji cuaca, bukan jaminan hasil panen.
  Cuaca bisa berubah.

---

## 2. Shot list 30 detik

| Waktu | Durasi | Visual | Teks layar | VO/audio |
|---|---|---|---|---|
| 0:00–0:04 | 4s | Langit/awan cepat, lalu potong ke peta cuaca | `CEK SEBELUM HARI H` | VO: "Hujan tidak akan menunggu Anda siap." |
| 0:04–0:12 | 8s | Peta cuaca area Gayo; zoom Bebesan–Kemili; tampak suhu/akumulasi sesuai UI | `PETA CUACA HIDUP` | VO: "Cuaca menampilkan peta cuaca dan peringatan dini untuk tanah Gayo." |
| 0:12–0:18 | 6s | Kartu peringatan + ilustrasi kebun kopi (stock/own, ada izin) | `PERINGATAN DINI` | VO: "Untuk petani dan pengelola lahan, ini bantu menimbang kapan perlu waspada." |
| 0:18–0:24 | 6s | Teks batas: sumber, tanggal, cache; jangan klaim akurasi sempurna | `SUMBER & TANGGAL` | VO: "Data dan batasnya selalu tertera; cuaca bisa berubah." |
| 0:24–0:30 | 6s | End card + CTA | `LIHAT PETA` | VO: "Lihat peta cuacanya sebelum keputusan." |

**Total:** 30s. Tidak ada tambahan adegan di luar tabel.

**Transisi:** cut on beat; satu cut per bagian. Jangan memakai gambaran badai dramatis yang
memediasi berlebihan.

**Safe zone 9:16 (1080×1920):** margin 108px samping, 288px atas/bawah. Teks dan tombol di
x 108–972, y 288–1632. End card CTA di y 1200–1500.

**Subtitle:** baked-in; maksimal 2 baris, ~42 karakter/baris; jangan menutupi kartu peringatan.

**Catatan produksi (wajib):** jangan merekam peta yang sudah kedaluwarsa; ambil state saat
produksi dan catat tanggal. Ketersediaan sumber data (mis. IMERG/Earthdata) perlu dicek sebelum
klaim "live". Jika belum dicek, tulis "pembaruan sesuai ketersediaan sumber", bukan "data live
24/7".

---

## 3. VO penuh

> Hujan tidak akan menunggu Anda siap. Cuaca menampilkan peta cuaca dan peringatan dini untuk
> tanah Gayo. Untuk petani dan pengelola lahan, ini bantu menimbang kapan perlu waspada.
> Data dan batasnya selalu tertera; cuaca bisa berubah. Lihat peta cuacanya sebelum keputusan.

**Tempo:** ±48 kata → ±20–22 detik pada 140–160 wpm; sisa waktu untuk visual dan jeda.

---

## 4. Teks layar ringkas

`CEK SEBELUM HARI H` · `PETA CUACA HIDUP` · `PERINGATAN DINI` · `SUMBER & TANGGAL` · `LIHAT PETA`

---

## 5. Caption

> SPONSOR: Niumination. Cuaca adalah alat pemantauan cuaca dan peringatan dini; bukan janji
> cuaca atau jaminan hasil panen. Sebutkan sumber dan waktu data. Coba demo:
> [CTA_LINK — UTM]. #Niumination #Cuaca #Gayo

Label sponsor di baris pertama. Jangan hashtag yang menyiratkan dukungan keagamaan.

---

## 6. Thumbnail & varian

- **Thumbnail:** peta + ikon hujan/peringatan; teks `CEK SEBELUM HARI H`. Hindari gambar badai
  yang memediasi berlebihan. File: `thumb-cuaca-30s.svg` (1280×720).
- **Varian 1:1:** crop tengah yang memuat judul dan peta; jangan potong label sumber.
- **Platform:** YouTube Short, FB Reels, IG Reels, TikTok. Untuk feed, gunakan still + caption.
- **Produksi:** state peta diambil saat produksi; tanggal tercantum di layar atau deskripsi;
  sumber data disebut; screenshot tidak dipakai lebih dari satu masa tanpa keterangan.

---

## 7. Aksesibilitas & QC

- Kontras: white on `#0F6B63` = 6.36:1; ink `#12161A` on paper `#F6F3EC` = 16.4:1.
- Subtitle dibaca di HP 360px; tanpa animasi berkedip; warna peringatan tidak menjadi satu-satunya penanda (pakai ikon + teks).
- **QC:**
  - [ ] Label sponsor di awal/tengah/akhir + caption.
  - [ ] Tidak ada klaim "jaminan panen", "akurasi 100%", "prediksi pasti".
  - [ ] Sumber dan tanggal data tercantum.
  - [ ] Tidak ada PII/log pengunjung.
  - [ ] Subtitle terbaca dan tidak menutupi CTA.
  - [ ] Thumbnail terbaca di 168px.
  - [ ] UTM final diuji; halaman tujuan hidup.
  - [ ] Keputusan owner soal lane sponsor dan nama sponsor ada.

---

## 8. Placeholder & keputusan owner

- `[CTA_LINK — UTM]` — pemasaran/teknis; struktur: `/demo?utm_source=...&utm_medium=shorts&utm_campaign=kitab-surgawi-demo-2026q1&utm_content=cuaca-30s`.
- `[HARGA — PLACEHOLDER]` — tidak dipakai di naskah ini; bila ditambahkan, owner wajib approve.
- `[BUKTI: SUMBER & TANGGAL]` — wajib untuk peta/peringatan: sumber data, tanggal, interval pembaruan.
- `[STATUS_DEMO]` — status produk (demo/produk/eksperimen) sebelum klaim "lihat peta".
- `[TANGGAL]` — tanggal produksi/publikasi untuk keterangan data.
