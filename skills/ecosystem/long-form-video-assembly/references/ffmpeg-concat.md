# FFmpeg concat: demuxer vs filter

Pilih metode concat berdasarkan identitas input, bukan selera.

| Kondisi | Metode | Re-encode | Catatan |
|---|---|---|---|
| Semua klip identik: codec, resolusi, fps, pix_fmt, timebase (audio diganti total) | concat demuxer | tidak | cepat; satu parameter beda bisa menyebabkan frame hilang/doble |
| Ada perbedaan resolusi/fps/pix_fmt | filter concat (`concat`) | ya | fleksibel, lebih lambat; satu render final |

## Cek identitas

```bash
for f in work/clips/*.mp4; do
  echo "== $f"
  ffprobe -v error \
    -show_entries stream=codec_type,codec_name,width,height,r_frame_rate,pix_fmt,time_base,sample_rate,channels \
    -of csv=p=0 "$f"
done
```

Baris video harus sama; baris audio tidak perlu dicocokkan karena audio klip diganti.

## Demuxer

`work/timeline.txt`:

```
file 'work/clips/c01.mp4'
file 'work/clips/c02.mp4'
```

```bash
ffmpeg -f concat -safe 0 -i work/timeline.txt -i music.wav \
  -map 0:v -map 1:a -c:v libx264 -crf 18 -preset slow -pix_fmt yuv420p \
  -c:a aac -b:a 192k -shortest out.mp4
```

- `-safe 0` wajib untuk path absolut atau ber-spasi.
- Kalau demuxer gagal atau ada gap/doble di transisi, pindah ke filter concat (re-encode) — jangan memperbaiki dengan trim manual.

## Filter concat

Dipakai bila klip belum seragam: scale/pad/setsar/fps dulu, baru `concat` filter. Audio: satu input musik saja, `-map` eksplisit; jangan concat audio klip.

## Pitfalls

- Demuxer pada klip beda timebase/params: error tidak selalu jelas, hasilnya frame hilang atau dobel.
- `-c copy` pada klip beda codec: stream/playback tidak konsisten.
- Lupa `-shortest`: musik lebih panjang menambah frame hitam di akhir, atau lebih pendek memotong video.
