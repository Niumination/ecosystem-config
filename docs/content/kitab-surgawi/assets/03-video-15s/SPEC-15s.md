# Spesifikasi 15 Detik — format, hook bank, QC

**Status:** DRAFT v01. Bukan file video.
**Format:** 9:16, 1080×1920, 30 fps, 15 detik. Kompatibel 1:1 untuk feed.
**Sumber:** `docs/content/kitab-surgawi/03-video-15-detik.md`.

Lima script pendek ini masing-masing satu ide dan satu CTA:

| # | File | Demo | Hook |
|---|---|---|---|
| 1 | `hook-01-mata.md` | MATA | Angka di laporan bisa berulang. Apakah itu wajar? |
| 2 | `hook-02-cuaca.md` | Cuaca | Hujan nanti? Cek dulu, jangan menebak. |
| 3 | `hook-03-kelas-agent.md` | Kelas | Chatbot menjawab. Agent bertindak. |
| 4 | `hook-04-kelas-gratis.md` | Kelas | Mau mulai? Cek isi dan batasnya dulu. |
| 5 | `hook-05-cross.md` | Tiga demo | Tiga demo. Satu prinsip: coba dulu. |

---

**Aturan:** 15 detik hanya untuk satu ide. Tidak ada dua produk dalam satu video. Label sponsor
di awal (atau di frame pertama) dan di caption. Harga/offer/syarat tidak dipakai (OD-4).

**Audio:** VO singkat atau teks + musik berlisensi. Bila tanpa VO, pastikan teks menyampaikan
label sponsor dan batas klaim.

## Spesifikasi umum

- **Hook 0–3s:** satu kalimat tajam, maksimal 8 kata, tanpa janji.
- **Demo 3–10s:** satu tindakan jelas; screen capture boleh, tetapi subtel.
- **Batas 10–13s:** satu kalimat jujur tentang keterbatasan.
- **CTA 13–15s:** satu tindakan; teks tombol di akhir.
- **Teks layar:** maksimal 3 kartu; maksimal 7 kata per kartu; font besar; kontras tinggi.
- **Subtitle:** baked-in; hindari kata yang sulit dibaca di HP.
- **Safe zone 9:16 (1080×1920):** margin 108px samping, 288px atas/bawah. Teks di
  x 108–972, y 288–1632. CTA di y 1200–1500.
- **Aksesibilitas:** kontras ≥ 4.5:1; tanpa berkedip; label sponsor juga ditulis, bukan hanya diucapkan.
- **CTA:** satu per video. Urutan `Coba demo` / `Lihat kelas` / `Minta pilot` / `Baca FAQ` konsisten.
- **QC 15s:** satu ide saja; label sponsor di frame pertama/caption; tidak ada harga/klaim/angka
  tanpa sumber; teks terbaca pada 15 detik; CTA satu dan link UTM valid; subtitle tidak menutupi UI/aksi.

---

## Hook bank (ganti tanpa mengubah struktur)

1. "Kalau Anda mengelola data, ini mungkin relevan."
2. "Jangan jadikan satu angka sebagai kesimpulan."
3. "Cara termudah memulai sering yang paling sederhana."
4. "Alat bantu bukan pengganti pemeriksaan."
5. "Lihat dulu, lalu putuskan."

**Aturan hook:** maksimal 8 kata, satu ide, tanpa janji. Uji 2 hook per aset; jangan mengganti
hook setelah produksi tanpa re-cut.

---

## Urutan rilis (saran)

- **Pejutan organic:** 2× Kelas (kelas dasar + agent), 2× Cuaca/MATA (topik publik), 1× cross.
- **Iklan berbayar:** mulai dari 1 hero potongan + 1 per produk; ukur 3 detik dan klik, bukan hanya reach.
- **Pengulangan:** jangan tayang identik di semua platform dalam jam yang sama; geser jam dan format sesuai kapasitas tim.

---

## Checklist QC 15 detik

- [ ] Satu ide saja; tidak ada informasi yang terpotong.
- [ ] Label sponsor di frame pertama/caption.
- [ ] Tidak ada harga, klaim, atau angka tanpa sumber.
- [ ] Teks layar terbaca pada 15 detik (maks 3 kartu).
- [ ] CTA satu; link UTM valid.
- [ ] Subtitle tidak menutupi UI/aksi.
- [ ] Batas klaim sesuai tabel per produk (`08`).
- [ ] Keputusan owner soal lane sponsor dan nama sponsor ada.

---

## Placeholder & keputusan owner

| Placeholder | Muncul di | Siap isi oleh |
|---|---|---|
| `[CTA_LINK — UTM]` | semua caption | pemasaran/teknis |
| `[STATUS SERTIFIKAT — VERIFIKASI]` | 15s #3 catatan | owner/teknis |
| `[BUKTI: SUMBER & TANGGAL]` | 15s #2 (data cuaca) | owner/teknis |
| `[NAMA_PENGUCARA]` | bila VO ada pembicara | owner |
| `[TANGGAL]` | keterangan data/evaluasi | operasional |

OD-4 menghapus harga/offer/syarat; tidak ada token harga/offer/syarat di 15s. Status kelas: demo
(OD-3); jangan ubah menjadi "produk".

Campaign UTM tetap `kitab-surgawi-demo-2026q1` sesuai `07-cta-utm.md`; bila publikasi jatuh
ke kuartal berikutnya, owner/teknis memilih label kampanye baru dan mencatatnya di manifest.
