# Adapter bot-chat lewat bridge (pola webhook -> jawaban sinkron)

Kasus nyata: gateway suara butuh "otak" berupa bot chat yang sudah ada di
ekosistem (bukan model API). Bot semacam itu biasanya hanya punya **webhook async**,
sementara gateway butuh **jawaban sinkron** untuk dikirim ke TTS. Solusinya:
layer bridge lokal yang menahan request sampai bot selesai.

## Bentuk rantai

```
gateway --POST {message}--> bridge :PORT/hooks/{endpoint_id}
                                   |
                        teruskan ke layanan bot
                                   |
                     <-- {"reply": "<teks>", "runId", "threadId"}
```

## Kontrak yang biasa ada (verifikasi dulu, jangan asumsikan)

| Elemen | Nilai umum | Cara memastikan |
|---|---|---|
| Method/path | `POST {base}/hooks/{endpoint_id}` | baca kode bridge, bukan dokumen |
| Auth | header `authorization: Bearer <token>` | uji tanpa/ dengan token |
| Body | `{"message": "<teks>", "state": "idle"}` | **kunci `message`**, bukan `text`/`prompt` |
| Balasan sukses | `200 {"reply": "..."}` | field **`reply`**, bukan `answer` |
| Balasan belum siap | `202 {"runId": ...}` | jangan dianggap gagal; beri pesan tunggu |
| Kegagalan | `4xx {"error": "..."}` | — |

Token bridge biasanya tersimpan di file env mode 600 di sisi VPS;
jangan disalin ke repo.

## Langkah adapter

1. Pastikan tiga env dibaca (`<BRIDGE>_URL`, `<BRIDGE>_WEBHOOK_ID`, `<BRIDGE>_TOKEN`) dan
   **fallback aman** bila belum diset (jangan 500).
2. Prompt disaring untuk jalur suara: batasi panjang & larang markdown/blok kode
   (lihat pitfall "Bentuk prompt khusus untuk jalur suara" di SKILL.md).
3. Tangani `202` sebagai "sedang disusun", bukan error.
4. Daftarkan agent baru di registry + config agent (`type` khusus), dan **jangan**
   mengubah `default` agent produksi sebelum uji end-to-end.
5. Verifikasi dari Mac: tembak endpoint publik, ukur latensi, pastikan transkrip
   keluar berisi jawaban sungguhan.

## Pitfall: bridge bind host-local, container tak menjangkau

Bridge lokal sering `server.listen(PORT, "127.0.0.1")`. Dari dalam container,
`127.0.0.1` = container itu sendiri, jadi koneksi ditolak. **Jangan memindahkan
listener utama** (tunnel eksternal/cloudflared yang menyambung ke sana akan putus).
Tambahkan **listener tambahan** lewat env (mis. `BRIDGE_EXTRA_HOST=<ip-bridge-docker>`,
default tetap `127.0.0.1`), lalu arahkan env gateway ke IP bridge itu.
Konfirmasi IP bridge dari `docker inspect`/ `docker network inspect`, bukan tebakan
(`172.17.0.1` default bisa beda dari jaringan `agentnet` kustom).

## Pitfall: memakai ulang webhook produksi layanan lain

Webhook yang sudah dipakai layanan lain (web/humanoid/dsb) akan menerima traffic
gateway juga — pertanyaan perangkat bisa muncul di daftar chat layanan itu, dan
perubahan routing ikut mempengaruhi dua konsumen. Gunakan hanya bila pemilik
memang memilih itu; sebutkan konsekuensinya tertulis. Bila perlu isolasi, buat
webhook khusus per bot (biasanya lewat API layanan, `endpointId` digenerate).

## Catatan biaya/latensi

Bridge yang menunggu bot selesai menambahkan waktu di luar model: rantai penuh
realistis ±8–15 detik. Sebutkan angka terukur, jangan janji "instan".
