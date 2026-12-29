---
name: voice-agent-gateway-integration
description: Use when wiring a voice agent gateway pipeline.
version: 1.0.0
author: Hermes
license: MIT
metadata:
  hermes:
    tags: [voice, tts, asr, gateway, android, agent-adapter]
    related_skills: [ecosystem-zb-vela, integration-verification, measure-before-write]
---

# Voice-agent gateway integration

## When to Use

- Menambah atau memindah "otak" agent pada gateway suara (opencode, bot chat lewat
  webhook, model cloud).
- Memilih/memasang backend TTS atau ASR, atau memperbaiki backend yang 500.
- Mengintegrasikan API pihak ketiga ke endpoint `/ask-audio`-sejenis.
- Auth perangkat Android/iOS ke gateway, atau pipeline audio yang berubah-ubah ID
  device setelah reinstall.
- Memverifikasi rantai mic -> ASR -> agent -> TTS -> WAV ujung-ke-ujung.

Rantai yang jadi sasaran: perangkat merekam suara -> kirim audio ke gateway HTTP ->
ASR -> agent AI menjawab -> TTS -> WAV dikembalikan ke perangkat.
Kelas tugas: menambah/memindah agent, memilih backend ASR/TTS, mengintegrasikan
API pihak ketiga (opencode, bot chat lewat webhook), auth perangkat, dan memverifikasi
seluruh rantai.

## Prosedur

1. **Verifikasi tumpukan berjalan sebelum mendelegasikan.** Jalankan health check,
   selftest, dan satu panggilan nyata dengan body audio asli. Jangan menerima laporan
   "sudah jalan" dari pelaksana atau subagent sebagai fakta.
2. **Uji kontrak API pihak ketiga dari mesin lokal sebelum menulis adapter.**
   Start server sungguhan (versi yang sama bila bisa), lalu tembak dengan curl:
   method, path, header auth, isi body, field jawaban. Tuliskan hasil status code
   apa adanya. Kalau versi lokal beda dari produksi, kirim skrip diagnosa ringan
   (`scripts/probe-agent-api.sh`) untuk dijalankan di target, jangan menebak jalur.
3. **Pilih backend TTS, bukan backend default.** Lihat
   `references/tts-backend-selection.md` untuk peta kelayakan + riset model +
   batasan wheel Python. Uji synth lokal dulu sebelum commit.
4. **Cek jangkauan jaringan container -> host SEBELUM menyetting env agent.** Agent
   sering berjalan di host sementara gateway di container; URL `127.0.0.1` di env
   akan menunjuk ke dalam container dan gagal. Tembak dari *dalam* container
   (`docker exec ... curl`), bukan dari host. Kalau butuh listener tambahan di IP
   bridge Docker, tambahkan — jangan memindahkan listener utama (tunnel eksternal
   yang menyambung ke sana putus).
5. **Adapter gagal tak boleh menjatuhkan request.** Bungkus build adapter, stream,
   ASR, dan TTS masing-masing try/except; fallback aman (echo / nada pengganti /
   transkrip tetap terkirim) supaya perangkat tetap dapat respons. Endpoint yang
   mengembalikan 500 karena satu komponen mati menghancurkan seluruh demonstrasi
   jalur audio.
6. **Auth perangkat harus stabil lintas reinstall.** Turunkan ID dari ANDROID_ID,
   bukan UUID acak — ID acak berubah tiap reinstall APK dan membuat perangkat
   "tidak dikenal" di server. Rakam ID aktual + secret length (jangan nilai).
7. **Verifikasi ujung-ke-ujung sendiri dari Mac.** Tembak endpoint publik dengan
   kredensial perangkat asli lewat curl, ukur latensi, cek `x-transcript-in` dan
   `x-transcript-out`, validasi WAV dengan ffmpeg. Ini satu-satunya bukti yang
   layak dilaporkan.
8. **Catat hasil di docs repo proyek**, bukan hanya di chat: tabel tahap/status/bukti
   plus cuplikan jawaban nyata.

## Pitfalls

- **Jangan pakai `pip install --target`/install ke interpreter sistem** untuk riset
  dependensi; interpreter Hermes seringkali tanpa pip dan install sistem mencemari
  lingkungan. Buat venv terpisah dengan `uv venv --python 3.12` lalu
  `uv pip install --python <venv>/bin/python ...`. Venv dibuat per-proyek dan bisa
  hilang (prune) — kalau file hilang, buat ulang, jangan asumsikan masih ada.
- **Jangan hardcode port host ke compose upstream.** Caddy/proxy biasanya menghubungi
  service lewat nama di network internal; compose me-*merge* `ports:` milik deployer,
  bukan menggantinya. Menaruh port spesifik lokasi di upstream berisiko memutus tunnel.
  Baca `Caddyfile`/`reverse_proxy` dulu sebelum menyarankan perubahan port.
- **`import logging` di dalam `except` membayangi modul global** dan melempar
  `UnboundLocalError` saat handler itu dipanggil. Import modul di top-level, atau
  hapus import lokal itu.
- **Env baru yang belum ada tidak ditambahkan oleh `re.sub(r'^KEY=.*$', ...)`** —
  pola itu hanya mengganti baris yang sudah ada. Untuk menambah, gunakan append/
  guard `if not re.search(r'^KEY=', ...)`, dan verifikasi dengan membaca daftar key
  setelah tulis (tanpa mencetak nilai secret).
- **`edge_tts` diblokir Microsoft (WSS 403)** di banyak jaringan; jangan pilihnya
  sebagai backend utama. **`audioop` dihapus di Python 3.13+** — konversi PCM/resampling
  harus stdlib (`array`/`wave`) atau dependency modern. Detail di references TTS.
- **Latensi rantai penuh realistis ±8–15 detik** (capture -> gateway -> OMB/agent ->
  bridge balik -> TTS). Sebutkan angka terukur, jangan janji "respons instan".
- **Reusing webhook produksi yang sudah dipakai layanan lain** berarti traffic baru
  ikut masuk ke bot/layanan itu. Sebutkan konsekuensinya; buat webhook baru bila
  routing harus terpisah.
- **Bentuk prompt khusus untuk jalur suara.** Model coding/bot menjawab dengan
  markdown dan kalimat panjang; lewat speaker jam itu tak terbaca. Tambahkan instruksi
  tegas di adapter (mis. "maksimal 3 kalimat, tanpa markdown/blok kode") sebelum
  teks dikirim ke agent, dan batasi jawaban yang dikembalikan ke perangkat.
- **`/health` hijau tidak membuktikan agent bisa dipakai.** Health check gateway
  biasanya hanya membaca kondisi proses/container; agent di ujung lain bisa mati
  dan health tetap `{"ok":true}`. Bukti sah = panggilan dengan body audio asli yang
  transkrip masuk DAN keluarnya terisi jawaban sungguhan, bukan respons fallback.
- **Laporan agen di ujung lain bisa memuat angka yang keliru — ukur ulang.** Agen VPS
  melaporkan ukuran WAV 95 KB sementara ukuran terverifikasi 450 KB, dan menuliskan
  "file config ditimpa" padahal repo sudah benar. Angka artefak (byte WAV, durasi,
  latensi) hanya sah bila kamu mengukurnya sendiri dari luar; ambil bukti laporan jarak
  jauh sebagai petunjuk, lalu tembak endpoint-nya langsung.
- **Jangan menandai bantuan/perangkat lunak sebagai selesai bila belum pernah jalan.**
  Helper refleksi penuh (nama method dicari saat runtime) terlihat lengkap di kode tapi
  tak pernah terbukti cocok dengan SDK terpasang. Tulis "UNCHECKED + alasan", jangan
  "siap" atau "PASS".

## Menyerahkan audio ke perangkat (setelah WAV jadi)

Setelah rantai mic -> ASR -> agent -> TTS terbukti, sisa pekerjaan fisik adalah
mengantar WAV ke speaker perangkat. Untuk jam lite-wearable (Huawei), satu-satunya
jalur nyata adalah **P2P Wear Engine: kirim file, jam putar** — bukan streaming.

Aturan yang berlaku:

- Kontrak terima file (diverifikasi dari contoh resmi HMS `hms-wear-engine-demo`):
  receiver menerima objek dengan `isFileType` dan `name` berisi jalur internal
  (`internal://app/<file>`). Ambil jalur itu, jangan membangun jalur sendiri.
- Elemen pemutar: `<audio id="..." src="{{audioSrc}}">` di HML, lalu `play()`;
  penanganan kegagalan lewat event `onerror`/`onended`, bukan try/catch (error audio
  asinkron tidak tertangkap `try`).
- `@system.audio` **tidak dijamin**: layanan musik wearable mensyaratkan bundle app
  masuk *control list* Huawei, dan mekanisme pendaftarannya tidak terdokumentasi publik.
  Kalau `play()` langsung `onerror`, itu batas platform — laporkan sebagai UNCHECKED,
  jangan ulangi perbaikan kode yang sama.
- Kirim file HP -> jam harus punya callback sungguhan. Proxy no-op membuat sukses dan
  gagal tak terbedakan; tanam `onSuccess`/`onError`/`onProgress` dan tampilkan hasilnya.
- Ukuran file WAV ±450 KB; kalau transfer gagal pada ukuran itu, coba mono 8 kHz sebelum
  menyalahkan kode.

Aturan ini berlaku untuk **jam/aplikasi companion tertutup** umumnya, bukan hanya merek
tertentu: API media umumnya dijaga daftar izin vendor, helper refleksi penuh umumnya
belum terbukti cocok dengan SDK terpasang, dan kegagalan pemutaran selalu asinkron.
Untuk vendor lain, ganti langkah build/signing dengan yang setara.

### Membaca kontrak SDK tertutup lewat repo contoh resmi

Kontrak method/internal path jarang ada di halaman referensi (sering JS-rendered, tak
terekstrak). Sumber yang jauh lebih baik: **repo contoh resmi vendor**. Ambil kode contohnya,
jangan menebak nama method:
```bash
# daftar pohon repo tanpa clone penuh
curl -s --max-time 30 "https://api.github.com/repos/<vendor>/<demo>/git/trees/master?recursive=1" \
  | python3 -c "import json,sys;d=json.load(sys.stdin);[print(t['path']) for t in d.get('tree',[]) if t['path'].endswith(('.js','.kt','.java'))]"

# ambil satu file contoh yang relevan
curl -s --max-time 25 "https://raw.githubusercontent.com/<vendor>/<demo>/master/<path>" -o /tmp/vendor-sample.js
grep -nE "setPayload|registerReceiver|onReceive|isFileType|\.name" /tmp/vendor-sample.js
```

Baca contoh untuk **nama field yang dikirim dan diterima** (`data.isFileType`,
`data.name`), lalu catat sebagai kutipan sumber. Jangan memakai nama method dari ingatan:
helper refleksi yang salah nama gagal diam-diam saat runtime, jauh setelah kode tampak
beres di editor.

### Kalau halaman referensi tak cocok: probe prefix + method, lalu baca binary

Ketika dokumentasi tampak stale atau endpoint ditolak (`405 Method Not Allowed` pada
jalur yang dokumentasinya bilang `POST`), jangan menebak-nebak jalur baru satu per satu
sampai habis waktu. Urutan yang efisien:

1. **Cek method, bukan path.** `405` berarti route ADA tapi method salah; `404` berarti
   path salah. Uji grid `GET/POST/PUT/PATCH/DELETE` pada satu path kandidat — satu baris
   hasil langsung membedakan "prefix berubah" dari "method berubah".
2. **Cari prefix API dari pola kembalian.** Server dengan router API biasanya punya
   cabang `/api/*` yang mengembalikan JSON rapi (`{"_tag":"UnauthorizedError",...}`)
   sementara cabang lain mengembalikan HTML. Status 401 pada `/api/<x>` menandakan prefix
   itu nyata; `www-authenticate: Basic` di header menentukan skema auth-nya.
3. **Bila jalur masih tak ketemu, baca string di binary server** (bukan menebak).
   nama env credential dan identifikasi route internal sering masih ada sebagai string
   literal di binary; pola generik yang berguna:
   `strings -n 8 <binary> | grep -E '^[A-Z][A-Z0-9_]{4,}$'` (kandidat env), lalu
   `grep -oE '<segmen>\.[a-z_.]+'` pada output-nya (kandidat route/action id).
   Ini memberi kandidat konkret untuk diuji, bukan hipotesis.

Catat temuannya sebagai fakta terukur (status code + header), bukan sebagai interpretasi:
tulis "`POST /session` -> 405, `GET /api/session` -> 401 + Basic" dan simpan di docs.

## Referensi

- `references/tts-backend-selection.md` — peta backend TTS (piper/edge/openai/gemini),
  jalur unduh model suara Indonesia, batasan wheel Python, helper stdlib pengganti
  audioop.
- `references/agent-adapter-contracts.md` — kontrak nyata OpenCode HTTP API vs
  relay-bridge/bot-chat webhook, plus cara menulis adapter gateway yang cocok.
- `references/bot-webhook-adapter-pattern.md` — pola adapter bot-chat lewat bridge
  (kontrak body/balasan, listener tambahan agar container menjangkau host, risiko
  memakai ulang webhook produksi).
- `scripts/probe-agent-api.sh` — probe cepat method/path/auth server agent.
