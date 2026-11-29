# Rencana — sambung model Strata uncensored (Kaggle) ke Hermes via 9router

Dibuat: 24 Nov 2026 · Status: **SELESAI DIVERIFIKASI 25 Nov** · Owner: Afrizal Munthe
Ranah: bukan `strata-kaggle` (itu milik ekosistem zb-vela); yang disentuh di sini =
konfigurasi 9router/Hermes di Mac.

## 1. Tujuan

Model `Qwen3.8-Flash-Next-Gyro-S-abliterated` (GGUF 58 GB) berjalan di Kaggle lewat
Strata, terekspos sebagai API OpenAI-compatible di
`https://arbitrage-model.abstract.biz.id/v1` (Cloudflare Tunnel `kaggle-arb`).
Tujuannya: model itu bisa dipakai Hermes hari ini, dan idealnya lewat 9router
supaya semua thread/persona bisa memakainya.

## 2. Kondisi terukur sekarang

| Probe | Hasil | Arti |
|---|---|---|
| `GET https://arbitrage-model.abstract.biz.id/health` | **530 Cloudflare error 1033** | tunnel mati / origin tak tersambung |
| `GET .../v1/models` | **530 (sama)** | belum bisa dinilai |

530 + kode 1033 = Cloudflare tidak menemukan konektor tunnel. Penyebab normal:
kernel Kaggle belum jalan / sesi GPU selesai / `cloudflared` di container mati.
**Bukan** bug config. Notebook memang masih dalam uji coba.

Catatan dari notebook (`strata-kaggle-launcher-uncensored.FIXED.ipynb`, sel 11):
origin mengecek `/health` dan menerima 401/403 sebagai tanda tunnel hidup,
jadi setelah tunnel naik, `/v1/models` **mungkin balas 401, bukan 200** — itu
normal karena Strata mengunci API dengan API key.

## 3. Prasyarat sebelum integration

1. Kernel Kaggle selesai `Loaded` dan sel 13 cetak **"End-to-end authenticated API test: PASS"**.
2. Di terminal Kaggle, catat rahasia (jangan dikirim ke chat/repo):
   - `MODEL_ID` (dari sel 13)
   - API key: `strata launch --show-key`
3. Kuota Kaggle (sumber publik per Nov 2026): **±12 jam per sesi**, auto-shutdown
   mesin free-tier **6 jam** bila tak aktif, total **30 jam GPU per minggu**.
   Ini batas keras operasional (lihat §7).

## 4. Gate penentu (probe read-only, jalankan sebelum menulis config)

```bash
BASE=https://arbitrage-model.abstract.biz.id/v1
KEY=<api key strata>

# A. tunnel hidup? 530 = belum siap, BERHENTI dan tunggu kernel.
curl -s -o /dev/null -w 'health=%{http_code}\n' -m 20 https://arbitrage-model.abstract.biz.id/health

# B. katalog model (tanpa key)
curl -s -o /dev/null -w 'models=%{http_code}\n' -m 20 "$BASE/models"

# C. katalog model (dengan key) — ini penentu jalur
curl -s -o /tmp/m.json -w 'models_keyed=%{http_code}\n' -m 20 -H "Authorization: Bearer $KEY" "$BASE/models"
head -c 400 /tmp/m.json

# D. chat completion dengan MODEL_ID asli
curl -s -m 60 -X POST "$BASE/chat/completions" -H 'Content-Type: application/json' \
     -H "Authorization: Bearer $KEY" \
     -d "{\"model\":\"$MODEL_ID\",\"messages\":[{\"role\":\"user\",\"content\":\"ping\"}],\"max_tokens\":32}" \
     | head -c 400
```

Baca hasil:

- **C = 200 JSON daftar model** + D = 200 → jalur **node 9router** layak.
- **C = 401/403 atau body kosong** → tak ada katalog → **jalur Hermes native**
  (daftarkan model satu per satu; node 9router tak berguna).
- **C = 200 tapi D = 401/403** → key salah/model salah, bukan soal katalog.
- **A = 530** → jangan lanjut; tunggu kernel (push = run = bakar kuota).

Probe User-Agent (hanya bila B/C gagal dengan 401):

```bash
for UA in "curl/8" "hermes-agent/0.19.0" "opencode/1.0"; do
  printf '%s -> ' "$UA"
  curl -s -o /dev/null -w '%{http_code}\n' -m 20 -H "User-Agent: $UA" -H "Authorization: Bearer $KEY" "$BASE/models"
done
```

## 5. Keputusan jalur

| Hasil gate | Jalur | Kenapa |
|---|---|---|
| `/v1/models` = 200 dengan key | node 9router (`type: openai-compatible`) | katalog live ter-list tiap request; model baru muncul tanpa restart |
| `/v1/models` = 401/403/404 | Hermes native `providers.strata` | tak ada katalog → harus daftar manual; andal |
| butuh header kustom per provider | Hermes native | node 9router tak punya opsi header per provider (catatan skill tercatat) |

Catatan: `providerNodes` di DB 9router saat ini **0 baris** — jalur node 9router
belum pernah dipakai di mesin ini; semua koneksi memakai provider bawaan
(`muse`, `openrouter`, `gemini`, `nvidia`, `agnes`, `nous`, dsb.). Jadi jalur native
juga bukan hal baru, dan risikonya lebih rendah.

## 6. Langkah eksekusi (setelah gate lolos)

Urutan dibuat agar **tak ada perubahan gantung**: kalau gagal di tengah,
Hermes tetap jalan seperti semula.

### 6a. Simpan kredensial (sekali)

- Tambahkan `STRATA_API_KEY=<key>` ke `~/.hermes/.env` (mode 600).
- **Jangan** taruh di `config.yaml`, repo, atau chat.
- Catat `MODEL_ID` (bukan rahasia) di catatan lokal.

### 6b. Daftarkan provider native (jalur paling kecil)

Tambahkan di `~/.hermes/config.yaml` pada blok `providers:`:

```yaml
  strata:
    base_url: https://arbitrage-model.abstract.biz.id/v1
    api_mode: chat_completions
    key_env: STRATA_API_KEY
    models:
      - <MODEL_ID>
```

Validasi tanpa menyentuh model aktif: jalankan `hermes models` /
probe chat direct, lalu baru pakai di thread lewat override model
(`hermes config set threads.<thread>.model strata/<MODEL_ID>` atau `/model`).

### 6c. (Opsional) node 9router — hanya bila gate C = 200

Ikuti `ecosystem/9router-custom-provider-integration`:

```bash
TOKEN=$(python3 -c "import hashlib;mid=open('$HOME/.9router/machine-id').read().strip();sec=open('$HOME/.9router/auth/cli-secret').read().strip();print(hashlib.sha256((mid+'9r-cli-auth'+sec).encode()).hexdigest()[:16])")
curl -s -X POST http://localhost:20128/api/provider-nodes -H "x-9r-cli-token: $TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"type":"openai-compatible","name":"strata","prefix":"strata","apiType":"chat","baseUrl":"https://arbitrage-model.abstract.biz.id/v1"}'
# lalu daftar connection dengan apiKey=STRATA_API_KEY, priority 1, isActive true
# lalu restart 9router + retry /v1/models sampai 200
```

Verifikasi wajib setelah setup (jangan percaya status `testStatus`): tembak
`/v1/chat/completions` lewat 9router dengan key 9router sendiri.

### 6d. Verifikasi akhir (bukti yang dilaporkan)

1. Chat completion direct → 200 + teks masuk akal.
2. Chat lewat 9router (bila dipasang) → 200.
3. Hermes memakai model di satu thread uji (persona non-produksi) → jawaban terisi.
4. Catat latensi & biaya/kuota terpakai.

## 7. Risiko & batas yang harus diingat

- **Umur tunnel terbatas kuota**: ±12 jam per sesi, auto-shutdown 6 jam bila idle,
  30 jam GPU/minggu. Endpoint bisa mati kapan saja; 530 lagi.
  Jangan jadikan model default `model.default` — biarkan sebagai pilihan per-thread
  dengan fallback ke model yang selalu hidup.
- **`/v1/models` mungkin tak ada** → itu bukan kegagalan; artinya model harus
  didaftar manual dan dicoba satu per satu.
- **Push = run = bakar kuota.** Menyalakan ulang kernel untuk "sekadar tes"
  memakan kuota Kaggle. Utamakan probe HTTP dari Mac; baru minta kernel dinyalakan.
- **Tunnel token & API key** wajib tetap privat: di `~/.hermes/.env` / dataset,
  bukan di repo. `strata-kaggle` PRIVATE sudah benar.
- **Repo `strata-kaggle` bukan ranah kita** — jangan diperbaiki dari Mac;
  ketidakkonsistenan `code_file` di metadata dilaporkan ke zb-vela saja.

## 8. Rollback

- Hapus entri `providers.strata` (atau nonaktifkan koneksi 9router), restart.
- Tidak ada perubahan state lain; kredensial di `.env` boleh dibiarkan atau dihapus.
- Tunnel Kaggle bisa dimatikan dari sisi VPS/Kaggle tanpa efek ke Mac.

## 9. Pertanyaan terbuka (perlu keputusan pemilik)

1. Bolehkan model ini jadi pilihan per-thread, atau cukup "terdaftar" saja?
2. Kalau `/v1/models` tak ada (jalur native), setuju mendaftar manual dan menguji
   satu model dulu sebelum memperluas?
3. Apakah kuota 6 jam Kaggle ini mau dipantau berkala (cron) atau cukup dicek manual?

## 10. Hasil eksekusi (25 Nov 2026) — TERBUKTI

Gate §4 dijalankan; semua langkah lolos:

| Probe | Hasil |
|---|---|
| `/health` | **200** `{"status":"ok","loaded":true,"api_key":true,"model":"qwen3.8-flash-next-gyro-gyro-s","max_context":32768}` |
| `/v1/models` tanpa key | **401** `authentication_error` |
| `/v1/models` dengan key | **200**, 1 model: `qwen3.8-flash-next-gyro-gyro-s` (32.768 ctx) |
| chat direct | **200**, `content:"Merah"`, `finish_reason:stop` (±5,4 dtk) |

Temuan tambahan yang mengubah rencana:
- **WAF Cloudflare**: request tanpa header `User-Agent` → `403 error code 1010`;
  dengan UA apa pun → 200. Jadi klien wajib menyertakan UA.
- **Model `reasoning`**: `reasoning_content` terisi dan `content` bisa kosong bila
  `max_tokens` kecil. Pemakaian normal (token memadai) menghasilkan `content` utuh.

Yang didaftarkan:
- Node 9router `openai-compatible-chat-d635a221-…` (`type openai-compatible`,
  prefix `strata`, baseUrl `https://arbitrage-model.abstract.biz.id/v1`).
- Koneksi `9067a419-ee40-4d2b-b814-d536e7f05128` (`StrataGyroS`, apikey, aktif).
  Kunci disimpan di DB 9router (pola sama dengan koneksi lain), bukan di config/repo.
- Model `strata/qwen3.8-flash-next-gyro-gyro-s` dimasukkan ke
  `providers.9router.models` di `~/.hermes/config.yaml`.

Verifikasi akhir:
- `/v1/models` lewat 9router → model `strata/…` tampil.
- Chat lewat 9router → **"Merah"** (±13,9 dtk).
- `hermes -z … --provider 9router -m strata/qwen3.8-flash-next-gyro-gyro-s` → **"Merah"**.

Catatan: nama model yang dipanggil Hermes **harus lengkap berprefix**
(`strata/qwen3.8-flash-next-gyro-gyro-s`). Tanpa prefix → 404
`No active credentials for provider: openai` (pesan menyesatkan, lihat pitfall skill).

## 11. Bukti awal (sebelum eksekusi)

- `curl .../health` → `HTTP 530`, body `error code: 1033` (diukur 24 Nov 2026).
- `~/.9router/db/data.sqlite`: `providerNodes` = 0 baris; `providerConnections` = 24 baris.
- Notebook sel 11: origin menerima 401/403 sebagai tanda tunnel hidup.
- Skill `ecosystem/9router-custom-provider-integration` + referensi `node-vs-native-routing.md`.
