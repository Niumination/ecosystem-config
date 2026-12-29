---
name: asn-surat-dinas
description: Generate surat dinas. Use for Diskominfo Aceh Tengah.
---

# asn-surat-dinas

Generate surat dinas, nota dinas, dan telaahan staf sesuai Permendagri 1/2023 dan pola penomoran Aceh Tengah.

## Konteks
- Pemilik: Afrizal Munthe, Pranata Komputer Terampil, Diskominfo Aceh Tengah
- Regulasi: Permendagri 1/2023 (Format Naskah Dinas)
- Referensi: dinas/asn-admin/references/FORMAT-NASKAH-DINAS.md
- Identitas: dinas/asn-admin/references/IDENTITAS-PEGAWAI.md

## Jenis Surat
1. Surat Dinas — komunikasi resmi antar OPD/instansi
2. Nota Dinas — komunikasi internal dalam satu OPD
3. Telaahan Staf — analisis dan rekomendasi untuk pimpinan

## Struktur Surat Dinas (Permendagri 1/2023)
```
KOP SURAT (logo + nama instansi + alamat)

NOMOR    : [nomor surat]
LAMPIRAN : [lampiran]
HAL      : [perihal]

Yth. [penerima]
Di [tempat]

[isi surat]

Hormat kami,
[tanda tangan + nama + NIP + jabatan]

Tembusan: [daftar tembusan]
```

## Penomoran Aceh Tengah
Format: [nomor]/[kode OPD]/[bulan]/[tahun]
- Kode OPD Diskominfo: DISKOMINFO
- Contoh: 001/DISKOMINFO/05/2026

## Aturan
- Bahasa Indonesia baku dan formal
- Gunakan kop surat dari references/KOP-SURAT.md
- Tanda tangan manual (agent tidak menandatangani)
- Output ke output/surat-dinas/YYYY-MM-DD-<slug>/ berisi .md + .docx + .pdf + meta.json
- Jangan tulis ke repo publik — repo ini PRIVAT
- Jangan masukkan NIP di nama file (gunakan slug tanpa NIP)

## Prosedur surat final

- Bedakan draf dan final. Bila peminta meminta surat final, kumpulkan dulu detail yang belum ada (tanggal mulai/selesai, jumlah hari kerja, alasan, nomor surat) dengan `clarify`. Jangan mengirim draf berisi placeholder sebagai surat jadi.
- Sebelum menyebut surat final, hapus semua placeholder yang masih punya sumber lokal. NIP dibaca dari `references/IDENTITAS-PEGAWAI.md` dan ditulis langsung ke dokumen tanpa pernah dicetak di chat, log, atau nama berkas; NIP diperbolehkan di isi surat, hanya dilarang di nama file. Nomor surat diambil dari `data/surat-keluar.csv`; bila register kosong, pakai pola template, nyatakan sebagai asumsi, lalu catat entri baru dengan status `draft` sampai ditandatangani.
- Tulis sumber `.md` di `output/<jenis>/<tanggal>-<slug>/` dengan komentar `<!-- jenis: nota-dinas -->` agar ukuran kertas terdeteksi.
- Bangun paket dengan `python3 scripts/build-dokumen.py --ukuran f4 <file.md>`. RC=0 berarti `.md`, `.docx`, `.pdf`, dan `meta.json` lengkap serta lolos pemeriksaan format.
- Verifikasi isi dengan `pandoc <file.docx> -t plain`: pastikan tanggal, bagian I-V, tanda tangan, dan tembusan hadir. Pindai sumber dengan `secret-scan.py` dan pastikan tidak ada deretan 16 digit di nama berkas maupun isi.
- Kirim berkas ke peminta thread dengan `hermes send --to telegram:<chat>:<thread> --subject "..." "MEDIA:<path.docx>"`. `hermes send` bersifat outbound dan tidak memicu agent di thread tujuan; ambil ID thread dari `docs/registry/telegram-threads.md`.
- Mesin produksi belum selesai hanya karena DOCX terbentuk. Untuk surat final, commit+push sumber `.md`, `meta.json`, dan baris register ke repo privat agar hook pre-commit dan CI ikut jalan. `.docx`/`.pdf` sengaja di-gitignore sebagai artefak build — jangan `git add -f`.

## Pitfalls
- A formatted DOCX that still contains a placeholder for a value with a local source of truth is a draft, not a final letter. Privacy means never printing or committing that value to the wrong place, not refusing to fill the document.
- Private-repo identity values belong in the document, never in chat, filenames, logs, or public repos. Substitute through a script and print only a count or boolean.

## Template
Lihat dinas/asn-admin/templates/ untuk template surat dinas.

## Integrasi
- Identitas pegawai: references/IDENTITAS-PEGAWAI.md
- Format: references/FORMAT-NASKAH-DINAS.md
- Regulasi: references/REGULASI-KINERJA-ASN.md
