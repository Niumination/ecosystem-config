# Kontrak adapter agent

Setiap adapter punya bentuk berbeda. **Selalu uji kontrak dari server nyata sebelum
menulis kode** — jangan menyalin jalur dari dokumentasi lama atau adapter lain.

## Cara memprobe (usaha minimal, hasil maksimal)

```bash
# method matrix: kalau POST 405 tapi GET 200, route ada dengan method lain
for m in GET POST PUT PATCH DELETE; do
  printf "%-6s %s -> " "$m" "$PATH"; \
    curl -s -o /dev/null -w "%{http_code}\n" -X $m "$BASE$PATH"
done

# auth: baca www-authenticate dari respons 401
curl -s -D - -o /dev/null "$BASE/api/session" | grep -i www-authenticate

# cari prefix API: root balas HTML = web UI; /api/* balas JSON 401 = API
for p in / /api/session /session; do
  printf "%-16s -> " "$p"; curl -s -o /dev/null -w "%{http_code} %{content_type}\n" "$BASE$p"
done
```

## OpenCode HTTP API (catatan kegagalan)

Adapter yang lama menargetkan `POST /session` -> **`HTTP 405`** pada OpenCode v2.
Versi v2 memindahkan API ke prefix **`/api/`** dan menuntut **HTTP Basic**
(header `www-authenticate: Basic realm="Secure Area"`), bukan Bearer token.
Akibatnya adapter berbasis `POST /session` + `/session/{id}/message` tidak akan
pernah berhasil di versi modern. Karena jalur/method persisnya berubah antar versi,
jangan menulis ulang adapter buta: jalankan probe di target produksi terlebih dahulu.
Bila server memang OpenCode dan auth/internal routing rumit, pertimbangkan memindah
"otak" ke bot/relay yang kontraknya stabil (lihat bawah).

## Relay-bridge / bot-chat webhook (pola yang terbukti)

Pola yang sama dipakai layanan chat -> bot di ekosistem ini, dan cocok untuk
mengisi slot agent pada gateway suara:

```
POST {bridge}/hooks/{endpoint_id}
Headers: content-type: application/json
         authorization: Bearer <token>
Body:    {"message": "<teks user>", "state": "idle"}
Balas:  200 -> {"reply": "<jawaban>", "runId": ..., "threadId": ...}
        202 -> masih diproses (timeout menunggu bot)
        4xx -> {"error": "..."}
```

Aturan penulisan adapter:

- Field jawaban **`reply`**, bukan `answer`/`text` — adapter generik yang membaca
  `answer` akan selalu menerima string kosong.
- Body kunci **`message`**, bukan `text`/`prompt`.
- `setPeerPkgName` di sisi jam harus sama persis dengan package app Android; tanpa
  itu P2P diam-diam gagal dan jam tetap menampilkan status "tidak tersambung".
- Angkat `202` sebagai kasus sah: balas frasa "sedang disusun" agar perangkat
  tidak diam, jangan diperlakukan sebagai error.
- Bridge yang bind `127.0.0.1` butuh **dua listener**, bukan satu listener yang
  dipindah: default `BRIDGE_HOST` (untuk tunnel/cloudflared yang sudah menyambung)
  + `BRIDGE_EXTRA_HOST` = IP bridge Docker (untuk container). Memindahkan listener
  utama memutus koneksi eksternal yang hidup.
- Baca env terpisah: `*_BRIDGE_URL`, `*_WEBHOOK_ID`, `*_WEBHOOK_TOKEN`.
  Token hanya di env/file mode 600; jangan masuk repo.
- Timeout klien >= 90 s (rantai chat bisa >30 s).

## Jangkauan jaringan container

Service host yang bind `127.0.0.1` **tak terjangkau dari dalam container**
(`127.0.0.1` = container itu sendiri). Pilihan:

1. Tambah listener kedua di IP bridge docker lewat env (default tetap `127.0.0.1`
   agar koneksi eksternal/tunnel yang ada tidak putus) — paling kecil risikonya.
2. `network_mode: host` — bersih, tapi mengubah semua `expose`/`networks` service.
3. `host.docker.internal` — resolve-nya tidak konsisten di Linux.

Jangan memindahkan listener utama dari `127.0.0.1`: tunnel/cloudflared yang menyambung
ke sana akan putus.

## Verifikasi adapter sebelum commit

Uji terhadap mock yang meniru kontrak di atas (bukan mock yang meniru *implementasi*
adapter): kirim teks, pastikan adapter membaca `reply`, dan pastikan adapter
mengirim `message` + header bearer yang benar. Lalu uji end-to-end dari luar
(macam klien sungguhan) — lihat SKILL.md langkah 6.

Catatan: mock bridge hanya membuktikan *adapter* cocok kontrak; ia tidak membuktikan
kontrak itu ada di server produksi. Bila ada akses ke server nyata (termasuk dari mesin
yang sama), tembak endpointnya sekali — kalau Versi beda, jalankan probe method matrix
di target, jangan menyimpulkan dari mock.
