---
name: long-form-video-assembly
description: "Susun video panjang dari footage mentah: dedup, cut, QC."
version: 1.2.0
author: Hermes (Niumination)
license: MIT
metadata:
  hermes:
    tags: [Video, FFmpeg, Assembly, QC]
    related_skills: [content-produce, short-form-video-production, content/remotion-video]
---

# Long-form Video Assembly

Menggabung footage mentah (bukan naskah) menjadi video panjang — recap laporan, dokumenter komunitas, montage — dengan FFmpeg.

Bukan untuk: naskah + voice over (`content-produce`), video 9:16 pendek via Remotion (`content/remotion-video`), atau reel siap tayang (`short-form-video-production`).

## When to Use

- "buat video akhir dari klip", "montage dari folder video", "susun video laporan/recap".
- Brief atau referensi menyebut rasio target, durasi, resolusi, musik, atau teks/grafis.
- Ada beberapa klip mentah yang harus disatukan menjadi satu file.

## Prinsip

1. Satu master; turunan (landscape/portrait lain) dibuat dari master, bukan dari sumber.
2. Verifikasi file akhir dengan ffprobe/blackdetect/volumedetect — jangan percaya log render.
3. Satu file FINAL per rasio; nyatakan mana yang kanonik di laporan.
4. Sumber tidak pernah ditulis; kerja di salinan.
5. Aset pihak ketiga: lisensi dicatat dan dikreditkan sebelum publish.
6. Atribut kerja oleh bukti — log eksekusi, waktu file, tag encoder, hash — bukan dari nama tool atau lokasi file.

## Procedure

### 1. Inventaris & dedup

```bash
mkdir -p work/raw work/clips work/overlays work/out
md5sum work/raw/*.mp4 | sort > work/md5.txt
ffprobe -v error -show_entries format=duration,size -show_entries stream=width,height,codec_name,r_frame_rate -of csv=p=0 work/raw/*.mp4
```

- Duplikat ditandai baris md5 yang sama; buang yang kedua dan catat pasangannya.
- Jangan membuang klip hanya karena pendek atau ter-exposure bila brief meminta "seluruh"/"keseluruhan" klip. Klip 1–2 dtk tetap boleh dipakai sebagai potongan pendek; bila memang tidak bisa dipakai, tandai pengecualian dan minta persetujuan user, jangan drop diam-diam.
- Simpan daftar ini di `work/inventory.txt` — jadi acuan saat review.

### 1b. Selaraskan nama file dengan rencana/script

Rencana, skrip render, dan timeline sering lebih tua daripada aset yang asli direname. Sebelum memakai apa pun yang sudah ditulis, cocokkan setiap nama di dalamnya dengan daftar file folder sumber:

```bash
ls -1 work/raw
rg -o '[0-9]{2}-[A-Za-z0-9._-]+\.mp4' RENCANA*.md BPKK_*.ps1 work/timeline.txt 2>/dev/null | sort -u
```

Setiap nama yang tidak muncul di `ls` = rencana kedaluwarsa, bukan klip yang hilang. Bangun ulang daftar dari filesystem; jangan biarkan skrip melewati klip karena pemeriksaan file gagal lalu melanjutkan.

### 2. Target dari bukti, bukan asumsi

- File FINAL yang sudah ada adalah titik awal, bukan pilihan netral. Brief yang meminta rebuild/memperluas menentukan arah; jangan tawarkan "pakai yang lama" sebagai pilihan yang setara.
- Cari acuan/referensi (mis. file `acuan.mp4`) atau brief. Ukur dulu:
  `ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0 acuan.mp4`
- Tetapkan target dari orientasi dominan. Kalau klip bercampur, outlier ditangani di langkah 3, bukan diubah seluruh timeline.
- Tentukan fps (30/60), codec (`libx264`), `pix_fmt=yuv420p`, dan CRF master (18–20) sebelum render.

### 3. Normalisasi klip

- Klip sudah vertikal: `scale=1080:1920:force_original_aspect_ratio=decrease,pad=1080:1920:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30`
- Klip landscape: jangan crop ke 9:16 — subjek/wajah keluar frame. Pakai background blur:

```bash
ffmpeg -i in.mp4 -filter_complex \
"[0:v]split=2[bg][fg];[bg]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=20:8[bgb];[fg]scale=1080:-2[fgsc];[bgb][fgsc]overlay=(W-w)/2:(H-h)/2" \
-c:v libx264 -crf 18 -pix_fmt yuv420p -an out.mp4
```

- Potong dengan `-ss`/`-t` atau `trim`; jangan memotong di frame hitam/flash.
- Samakan codec, resolusi, fps, dan pix_fmt semua klip sebelum concat (lihat `references/ffmpeg-concat.md`).

### 4. Susun cut

- Tulis timeline (`work/timeline.txt`) berisi urutan bab/judul + durasi tiap klip.
- Cut di beat musik bila ada latar; jangan biarkan cut mengambang.
- Durasi total wajib sesuai brief. Bila raw kurang dari target, tambah struktur (kartu pembuka/penutup, kartu bab, transisi), jangan percepat, slow-motion, atau duplikasi klip. Kalau tetap tidak mencapainya tanpa padding buatan, laporkan celahnya; kalau kebanyakan, potong klip pendukung.

### 5. Audio

- Matikan audio klip asli (`-an`) sebelum mengganti bed; audio asli sering bising/berlapis.
- Musik: lisensi jelas (CC BY/royalty-free), `loudnorm` sesuai target platform, fade in/out.
- Kredit di kartu penutup dan di `ASSETS_LICENSE.csv`.

### 6. Grafis/overlay

- Buang teks/gambar ke PNG (browser headless/HTML, atau `drawtext`), tempel dengan `enable='between(t,a,b)'`.
- Tes satu frame saat overlay aktif sebelum render penuh.
- Jaga margin aman platform — aturannya di `content-produce` (caption/overlay di tali).

### 7. Render master & turunan

```bash
ffmpeg -f concat -safe 0 -i work/timeline.txt -i music.wav \
  -map 0:v -map 1:a -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart work/out/MASTER_1080x1920.mp4
```

Turunan (landscape/square) dibuat dari master dengan `scale`+`pad`, bukan dari sumber ulang.

### 8. QC wajib

```bash
ffprobe -v error -show_entries format=duration,size,bit_rate \
  -show_entries stream=codec_name,width,height,r_frame_rate -of default=noprint_wrappers=1 OUT.mp4

ffmpeg -hide_banner -i OUT.mp4 -vf blackdetect=d=0.1:pic_th=0.98 -an -f null - 2>&1 | grep black_start
ffmpeg -hide_banner -i OUT.mp4 -af volumedetect -vn -f null - 2>&1 | grep -E "mean_volume|max_volume"
```

- `black_start` harus kosong; ada stream audio; `max_volume` < 0 dB (tidak clipping); durasi = timeline.
- Ambil 6–8 frame acak (awal, 10%, 50%, 90%) dan periksa: teks terbaca, tidak ada potongan, warna konsisten.
- Perbaiki di langkah penyebabnya; jangan ulang dari nol tanpa alasan.

### 9. Laporan

`out/HASIL.md`: path final per rasio, spesifikasi terukur (ffprobe), `sha256sum`, klip dipakai/dibuang + alasan, kredit aset, dan satu kalimat mana yang kanonik.

### 10. Provenance & file kanonik

Kalau lebih dari satu agen/tool menyentuh workspace (mis. opencode di Windows, agen desktop di Mac, agent chat ini), jangan menebak siapa yang merender. Bukti, berurutan:

1. **Log eksekusi**: cari task/log yang menyebut path output (`task-*.log`, `transcript*.jsonl`, log opencode). Catat perintah, exit code, durasi, ukuran.
2. **Waktu file**: `stat` birth vs mtime. Birth = tulisan pertama; mtime bisa berubah karena copy/re-encode. Jangan pakai salah satu sebagai bukti tunggal.
3. **Metadata encoder**: `ffprobe -show_entries format_tags=encoder` → cocokkan dengan `ffmpeg -version` di mesin pembuat. Tag `Lavf*`/`Lavc*` menandai build libavformat/libavcodec, bukan nama pengguna.
4. **Isi**: `sha256sum` setiap kandidat. Nama sama di folder beda bisa file berbeda (rasio, durasi, ffmpeg beda).
5. **Tulis di HASIL.md**: per final — tool/versi, log, sha256, alasan kanonik. Kandidat lain tidak dihapus; pindah ke arsip bila perlu.

Detail perintah dan cara membaca log: `references/provenance-and-canonical.md`.

## Pitfalls

- Dedup belakangan: duplikat ikut concat → adegan dobel dan durasi meleset. Dedup di langkah 1.
- Mengasumsikan orientasi: klip dari perangkat berbeda bisa campuran; ukur acuan dulu.
- Crop landscape ke 9:16: subjek keluar frame. Pakai background blur.
- Lupa `-an`: audio asli menempel/menimpa musik; target loudness gagal.
- "Selesai" dari log render: audio hilang, black head/tail, atau durasi meleset hanya muncul saat decode. Selalu ffprobe + blackdetect + volumedetect.
- Dua file "FINAL" dengan spesifikasi berbeda: orang mengirim yang salah. Satu kanonik per rasio, tertulis.
- Re-encode berulang dari turunan: kualitas turun. Master sekali, turunan dari master.
- Caption/overlay di tali: tertutup UI platform. Cek margin.
- Musik tanpa lisensi/kredit: risiko hak citra. Catat sebelum publish.
- Render panjang jalan sebagai background task: file bisa masih ditulis saat chat sudah balas. Tunggu log task selesai (exit 0), lalu ukuran/durasi stabil sebelum melaporkan.
- Nama "FINAL" sama di dua folder bukan bukti file sama: bedakan sha256 + spesifikasi + waktu, pilih satu kanonik, sebutkan yang lain.
- Atribusi "kamu/opencode/antigravity" dari lokasi file: itu tebakan. Pakai log task + tag encoder + sha256.
- Waktu log sering UTC sementara pengguna WIB: konversi sebelum melaporkan, jangan cetak epoch/UTC mentah.
- Plan/script lebih tua dari aset: nama di rencana tidak ada di folder, skrip melompat dan melanjutkan. Cocokkan nama dengan daftar file folder dulu sebelum render.
- Menimpa FINAL yang sudah diterima: user kehilangan fallback dan versi yang sudah dia setujui. Tulis `_REBUILD`/`_v2`, pertahankan lama sampai QC lulus.
- Drop klip pendek demi "kebersihan": melanggar permintaan "seluruh klip". Pengecualian butuh persetujuan user.

## Verification

- `out/HASIL.md` ada; setiap final punya spesifikasi dari ffprobe.
- Tidak ada `black_start`; `max_volume` < 0; ada stream audio.
- `sha256sum` tercatat untuk setiap final.
- Daftar klip dibuang lengkap dengan alasan; tidak ada klip unik yang hilang tanpa pengecualian tercatat.
- Nama di rencana/script cocok dengan aset yang ada (tidak ada entri yang akan terlewat).
- Setiap final punya baris provenance (tool/versi/log/sha256) dan satu path kanonik yang eksplisit.
- Tidak ada kandidat "FINAL" tanpa status kanonik/non-kanonik.