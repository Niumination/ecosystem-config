# Provenance & file kanonik

Dipakai saat lebih dari satu agen/tool menyentuh workspace, atau saat ada dua kandidat "FINAL" dengan nama sama.

## Tabel bukti

| Pertanyaan | Bukti utama | Cara |
|---|---|---|
| Siapa yang merender? | log task/terminal + perintah | cari path output di log; baca exit code, durasi, ukuran |
| Kapan mulai/selesai? | birth vs mtime file | `stat -f "%B %m"`; konversi zona |
| Tool/versi apa? | tag encoder vs `ffmpeg -version` | `ffprobe -show_entries format_tags=encoder` |
| File A sama B? | sha256 + spesifikasi | `sha256sum`, `ffprobe` |
| Mana yang kanonik? | spesifikasi brief + render terakhir valid | bandingkan rasio/durasi/bitrate; pilih yang sesuai target, sebut yang lain |

## Perintah

```bash
# waktu file (birth dan mtime, detik UTC)
stat -f "%B %m" file.mp4

# encoder/tool yang menulis file
ffprobe -v error -show_entries format_tags=encoder -of default=noprint_wrappers=1 file.mp4

# pembanding versi di mesin yang diyakini memrender
ffmpeg -version | head -1

# identitas file
sha256sum fileA.mp4 fileB.mp4

# cari log yang menyebut path output
grep -rl "nama/file/output.mp4" /path/to/logs 2>/dev/null | head
```

## Cara membaca log

- Log task agen desktop biasanya punya baris `Task ... finished` dengan `Command exited with code 0` dan output ringkas (path, durasi, ukuran). Itu bukti render selesai, bukan sekadar file ada.
- Log sesi agent berisi pesan model/tool dengan timestamp; perhatikan timezone (sering UTC). Konversi ke timezone pengguna sebelum melaporkan.
- Kalau hanya ada file tanpa log: turunkan klaimnya menjadi "file ada, pembuat tidak terverifikasi", jangan menebak tool.

## Pitfalls

- Memakai mtime sebagai waktu render: copy/re-encode mengubahnya tanpa perubahan isi.
- Mengandalkan nama file: dua "FINAL" bisa beda rasio/durasi.
- Melaporkan epoch/UTC mentah ke pengguna: terkira salah jam.
- Menghapus kandidat non-kanonik sebelum bukti kanonik: kehilangan fallback jika kanonik salah.
