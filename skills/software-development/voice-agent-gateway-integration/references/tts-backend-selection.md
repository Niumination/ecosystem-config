# Pemilihan backend TTS untuk gateway suara

Aturan: pilih backend self-host dulu (offline, tak bergantung blokir pihak ketiga);
uji synth lokal sebelum commit. Jangan pernah melaporkan backend "siap" dari nama
paket di requirements.

## Peta backend

| Backend | Ketersediaan | Catatan |
|---|---|---|
| `piper` (self-host) | REKOMENDASI | Gratis, offline, latency rendah. Butuh model `.onnx` + file `.json` di sampingnya. |
| `openai` | Butuh `OPENAI_API_KEY` | Cepat, suara natural. |
| `gemini` | Butuh `GEMINI_API_KEY` | Model `gemini-*-preview-tts`. |
| `edge` (edge_tts) | DITOLAK | Microsoft menolak koneksi WSS (`speech.platform.bing.com` -> HTTP 403) di banyak jaringan; gagal total, bukan cuma konfigurasi. |
| `tone` / `null` | Uji saja | Nada pengganti; berguna sebagai bukti jalur audio, bukan produk. |

## Model suara Bahasa Indonesia (piper)

Model `id_ID` tersedia di namespace `rhasspy/piper-voices`, path varian TTS berita:

```
id/id_ID/news_tts/medium/id_ID-news_tts-medium.onnx
id/id_ID/news_tts/medium/id_ID-news_tts-medium.onnx.json
```

Unduh (cek path lewat HuggingFace API `.../tree/main/<variant>` bila "Entry not found"):

```bash
BASE=https://huggingface.co/rhasspy/piper-voices/resolve/main/id/id_ID/news_tts/medium
curl -fL -o models/id_ID-news.onnx      "$BASE/id_ID-news_tts-medium.onnx"
curl -fL -o models/id_ID-news.onnx.json "$BASE/id_ID-news_tts-medium.onnx.json"
```

Tambahkan `models/` ke `.gitignore` (model ~60 MB, jangan masuk repo).
Pakai mount read-only `/models` di compose dan set path model ke `/models/<nama>.onnx`.

## Batasan wheel Python

`piper-tts==1.2.0` bergantung pada `piper-phonemize`, yang **hanya punya wheel
cp39–cp312**. Pin base image ke `python:3.11-slim` (bukan 3.12+) bila piper dipakai
di container. Tanpa pin itu, `docker build` gagal di langkah pip.

Venv uji lokal: buat dengan `uv venv --python 3.12`; jangan pakai interpreter 3.13+
karena piper-phonemize tak punya wheel untuknya.

## API piper-tts (in-proses)

```python
from piper import PiperVoice
v = PiperVoice.load(model_path)
buf = io.BytesIO()
with wave.open(buf, "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(v.config.sample_rate)
    v.synthesize(text, w)          # menulis WAV ke w; bukan generator
```

`PiperVoice.synthesize(text, wav_file, ...)` — signature meminta objek `wave.Wave_write`.
Resolusi model umumnya 22050/24000 Hz; gateway me-resample ke 16 kHz untuk codec
perangkat.

## Pengganti `audioop` (dihapus di Python 3.13+)

`audioop` dipakai banyak skrip lama untuk mono/`lin2lin`/`ratecv`. Ganti dengan
stdlib: `array.array('h')` + `byteswap()` bila endianness beda, rata-rata pasangan
untuk downmix stereo, dan interpolasi linear untuk resampling. Wajib: konversi
sample width 1/2/4 byte -> s16le. Tanpa ini, parse WAV apa pun melempar ImportError.

## Verifikasi yang wajib

1. Uji synth lokal -> cetak byte count + sample rate + durasi.
2. Uji endpoint dengan TTS dimatakan -> pastikan fallback (nada/transkrip) dipakai
   dan request tetap 200, bukan 500.
3. Ukur WAV balik: byte > 50 KB dan durasi sesuai teks = TTS sungguhan; WAV ~11 KB
   satu nada = fallback.
