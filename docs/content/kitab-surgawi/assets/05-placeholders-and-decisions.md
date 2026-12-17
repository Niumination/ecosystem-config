# Placeholder & Owner Decisions — Kitab Surgawi asset pack v01

**Status:** DRAFT. Tidak ada harga/offer yang diinisiasi. Semua angka komersial dan klaim
belum disetujui memakai placeholder.
**Tanggal:** 2026-12-17

> Aturan: placeholder tidak boleh muncul di materi final. Jika masih ada, materi belum lolos QC.
> Isi hanya setelah owner approve; simpan bukti keputusan di file keputusan, bukan di catatan chat.

---

## 1. Inventaris placeholder

Total: **14 token** — 13 spesifik + 1 generik — plus 1 varian gabungan (`HARGA/OFFER`).
Spesifik: HARGA, OFFER, SYARAT, CTA_LINK, NAMA_PENGUCARA, TANGGAL, BUKTI, STATUS_DEMO,
STATUS SERTIFIKAT, BIAYA, HALAMAN_PRIVASI, TARGET, AMBANG. Generik: PLACEHOLDER.
Varian gabungan: HARGA/OFFER (harga dan offer disebut sekaligus).

| Placeholder | Arti | Muncul di (konten) | Isi oleh | Wajib sebelum publish? |
|---|---|---|---|---|
| `[HARGA — PLACEHOLDER]` | harga/paket | 00, hero, 30s (ketiga), 15s #3, carousel 3/5, landing | owner | Ya, bila harga ditampilkan; jika tidak, hapus barisnya |
| `[OFFER — PLACEHOLDER]` | kondisi promo, masa berlaku, syarat | 00, landing, 15s #4 & carousel 5 (via HARGA/OFFER) | owner | Ya, bila ada offer; jika tidak, jangan gunakan kata "offer" |
| `[SYARAT — PLACEHOLDER]` | syarat pakai/refund/pembayaran | landing, 30s Kelas, carousel 3/4/5, FAQ | owner | Ya, bila syarat disebut |
| `[CTA_LINK — UTM]` | URL final + parameter | semua aset CTA (63 lokasi di 26 file md) | pemasaran/teknis | Ya, wajib — materi final tidak boleh berupa placeholder |
| `[NAMA_PENGUCARA]` | nama pembawa acara yang berhak | 00, storyboard hero, storyboard MATA 30s, SPEC-15s | owner | Ya, bila VO/end card memakai nama |
| `[TANGGAL]` | tanggal publikasi/evaluasi/keterangan data | 00, storyboard hero, storyboard Cuaca 30s, SPEC-15s | operasional | Ya, untuk keterangan data |
| `[BUKTI: SUMBER & TANGGAL]` | data/statistik yang perlu sumber | 00, storyboard hero, MATA/Cuaca 30s, SPEC-15s, carousel Cuaca | owner/teknis | Ya, bila angka/pola ditampilkan; jika tidak, hapus angka |
| `[STATUS_DEMO]` | status produk: demo/produk/eksperimen | 00, storyboard hero, Cuaca/Kelas 30s, carousel Cuaca/FAQ/Kelas/steps | owner | Ya, untuk label status |
| `[STATUS SERTIFIKAT — VERIFIKASI]` | status sertifikat program | landing, storyboard Kelas 30s, SPEC-15s, hook #3, carousel Kelas | owner/teknis | Ya, bila sertifikat disebut; jika tidak, jangan sebut |
| `[BIAYA — PLACEHOLDER]` | biaya pilot/konsultasi | landing | owner | Ya, bila pilot berbiaya; jika gratis, nyatakan gratis |
| `[HALAMAN_PRIVASI]` | URL halaman privasi | landing | owner/teknis | Ya, bila FAQ menyebut kebijakan data |
| `[TARGET — SET BY OWNER]` | target metrik setelah baseline | 09 | owner | Bukan untuk publikasi; untuk perencanaan ukur |
| `[AMBANG — SET BY OWNER]` | ambang lanjutan/stop | 09 | owner | Bukan untuk publikasi; untuk keputusan fase |
| `[PLACEHOLDER]` (generik) | tempatkan token spesifik | 04-carousel-5-set (caption Set 5), carousel FAQ | pemasaran/teknis | Ya, ganti dengan token spesifik atau hapus |
| `[HARGA/OFFER — PLACEHOLDER]` (varian) | gabungan harga + offer | 03-video-15, SPEC-15s, hook #4, carousel FAQ | owner | Ya, bila kedua hal disebut; jika tidak, pilih satu token |

Catatan: tabel ini mencantumkan pemakaian di file konten (`00`–`10` dan `assets/`). Dokumen
`05-placeholders-and-decisions.md` sendiri, `README.md`, `design-tokens.md`, dan `manifest.yaml`
menyebut token sebagai dokumentasi/inventaris, bukan sebagai teks konten.
`[HARGA/OFFER — PLACEHOLDER]` adalah varian gabungan, bukan token ke-15; daftar resmi tetap 14
(13 spesifik + 1 generik). Token tidak boleh diisi tanpa keputusan owner (`00` §4, `05` aturan).

---

## 2. Keputusan owner (dari `00-baca-dulu-kerangka.md`, bagian 6)

| # | Keputusan | Status | Dampak jika belum |
|---|---|---|---|
| 1 | Apakah Kitab Surgawi boleh memuat sponsor/promosi | **DISETUJUI dengan syarat** (D-2026-1217-03) | Semua Lane B dibatalkan/dipindah channel |
| 2 | Nama pemasok/sponsor dan siapa berhak bicara | **TERBUKA** | Label sponsor dan VO tidak boleh final |
| 3 | Produk mana yang resmi "unggulan" dan status demo/produk | **TERBUKA** | Klaim "unggulan" dan status demo berisiko |
| 4 | Harga/offer/term/pembayaran/refund/dukungan | **TERBUKA** | Semua harga/offer tetap placeholder; jangan terbit |
| 5 | Izin pengambilan layar dan penampilan orang/klien | **TERBUKA** | Screen capture dan b-roll tidak boleh dipakai |
| 6 | Akun/penanggung jawab lead dan kebijakan data | **TERBUKA** | Form minat dan pilot tidak boleh live |
| 7 | Iklan berbayar atau organic dulu; label platform | **TERBUKA** | Rencana distribusi dan label "Paid promotion"/"Paid partnership" belum bisa dipakai |

Catatan: keputusan 1 sudah ada. Tanpa 2–7, paket ini boleh untuk review internal, bukan publikasi.

---

## 3. Keputusan teknis/kampanye (perlu konfirmasi)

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

## 4. Yang belum ada (bukan pelanggaran, tapi batas paket)

- File video/audio, SRT, thumbnail raster final, dan template Figma/Canva.
- URL final yang sudah diuji dan bukti tes UTM.
- Lisensi musik/gambar/font dan daftar aset bernama.
- Keputusan owner pada bagian 2.
- Publikasi/iklan berbayar/edit situs — tidak dilakukan.

---

## 5. Urutan penutupan sebelum GO

1. Owner menutup keputusan 2–7 dan menandatangani/mencatat keputusan.
2. Teknisi memasukkan URL final + UTM dan menguji di HP/desktop.
3. Owner/pemasok mengisi atau menghapus semua placeholder.
4. Verifikator QC klaim, label sponsor, kontras, subtitle, dan lisensi.
5. Produksi membuat master video/varian dan carousel final.
6. QC ulang (label di awal/tengah/akhir, batas klaim, tanpa PII) lalu baru publikasi.

Jika satu tahap belum: tunda, jangan "mungkin oke" (sesuai `10-checklist-produksi.md`).

---

## 6. Tanda tangan

| Peran | Nama | Tanggal | Catatan |
|---|---|---|---|
| Owner (lane/harga/izin) | | | |
| Pemasaran/teknis (UTM/link) | | | |
| Verifikator QC (klaim/lisensi) | | | |
