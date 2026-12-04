# Audit: qwen27b-kaggle Model — Kenapa Tidak Muncul di Hermes

**Tanggal:** 2026-12-03  
**Status:** Ditambahkan ke config, upstream sedang DOWN

## Ringkasan Temuan

Model `qwen27b-kaggle/*` **TIDAK muncul di picker Hermes** karena dua alasan:

1. **Tidak terdaftar di `providers.9router.models`** di `~/.hermes/config.yaml` — daftar model 9router yang dikenal Hermes hanya mencakup prefix `oc/`, `ag/`, `muse/`, `gemini/`, `nvidia/`, `openrouter/`, dan beberapa lainnya. `qwen27b-kaggle` tidak ada dalam daftar ini.

2. **Tidak ada di `model_catalog.json`** — catalog lokal Hermes (di-refresh tiap 20 menit dari URL remote) hanya berisi provider `openrouter` (46 model) dan `nous` (42 model). Catalog ini mengontrol tampilan picker, bukan routing.

## Apa yang Sudah Dilakukan

### ✅ Config `~/.hermes/config.yaml` diperbarui
Menambahkan 4 model qwen27b-kaggle ke `providers.9router.models`:
```
- qwen27b-kaggle/qwen3.6-35b-moe-niu
- qwen27b-kaggle/qwen3.6-35b-moe-uncensored
- qwen27b-kaggle/qwen3.8-27b-uncensored
- qwen27b-kaggle/flint-40b-uncensored
```

Model kelima (`inkling2-mini`) **dikecualikan** karena return HTTP 530 (upstream Cloudflare error).

Backup: `~/.hermes/config.yaml.bak-20261203-2353`

### 🔄 Model catalog tidak diubah permanen
File `~/.hermes/cache/model_catalog.json` di-revert ke original karena:
- Di-refresh otomatis tiap 20 menit dari remote URL
- Edit lokal akan hilang setelah refresh berikutnya
- Routing model bergantung pada `config.yaml`, bukan catalog file

## Kondisi Upstream Saat Ini

**SEMUA 5 model qwen27b-kaggle mengembalikan HTTP 503.**

Error detail:
```
Cloudflare Tunnel error 1033
Host: arbitrage-model.abstract.biz.id
Message: "Cloudflare is currently unable to resolve it"
```

Ini berarti backend yang men-host model qwen27b-kaggle (di `arbitrage-model.abstract.biz.id`) sedang **DOWN atau tidak terjangkau** via Cloudflare Tunnel.

### Probe 9router secara keseluruhan (92 model katalog)
- **19/92 working** (20.6%)
- `oc/`: 9/11 OK ✅
- `openrouter/`: 4/7 OK ✅
- `agnes/`: 2/2 OK ✅
- `gemini/`: 1/3 OK
- `nous/`: 1/9 OK
- `ag/`: 1/41 OK ❌ (hampir semua 503)
- `nvidia/`: 1/8 OK ❌
- `qwen27b-kaggle/`: **0/5 OK** ❌ (semua 503)

## Kenapa Sebelumnya Berhasil (23:31 WIB)?

Pada probe awal hari itu (~09:31 UTC / 16:31 WIB), keempat model qwen27b-kaggle berhasil merespons dengan HTTP 200 dan reasoning_content terisi. Dalam jangka waktu ~7 jam kemudian, upstream mengalami outage (Cloudflare Tunnel 1033).

Ini mengindikasikan:
- Model **secara teknis berfungsi** saat upstream alive
- Backend menggunakan Cloudflare Tunnel yang **tidak stabil** atau memiliki quota terbatas
- Kemungkinan besar ini adalah shared inference endpoint dengan rate limit ketat

## Rekomendasi

1. **Jangan pakai qwen27b-kaggle sementara** — upstream DOWN. Tunggu sampai `arbitrage-model.abstract.biz.id` reachable kembali.

2. **Config sudah siap** — ketika upstream kembali normal, model akan langsung bisa dipakai tanpa konfigurasi tambahan. Gateway membaca config pada setiap turn (tidak perlu restart).

3. **Monitor uptime** — bisa dijadwalkan cron job untuk probe berkala:
   ```bash
   curl -sf http://localhost:20128/v1/chat/completions \
     -H "Authorization: Bearer $NINE_ROUTER_API_KEY" \
     -d '{"model":"qwen27b-kaggle/qwen3.8-27b-uncensored","messages":[{"role":"user","content":"hi"}],"max_tokens":3}' \
     >/dev/null && echo "qwen27b-kaggle: UP" || echo "qwen27b-kaggle: DOWN"
   ```

4. **Alternatif serupa tersedia** — model `strata/qwen3.6-35b-moe-niu` (berbeda namespace, sudah ada di config) mungkin menjalankan model yang sama dari backend berbeda. Perlu dicek apakah upstream-nya sehat.

5. **Catalog remote perlu update** — issue utama kenapa model tidak muncul adalah `model_catalog.json` remote tidak memuat provider `qwen27b-kaggle`. Ini adalah keterbatasan platform Hermes, bukan kesalahan konfigurasi lokal. Solusi jangka panjang: usulkan penambahan provider custom ke Hermes core, atau tunggu Hermes update yang mendukung dynamic provider discovery dari 9router.

## Bukti
- 9router `/v1/models`: 92 models, qwen27b-kaggle: 5 entries (verified)
- Chat completion qwen27b-kaggle: HTTP 503, Cloudflare error 1033 (verified × 5 models)
- Config backup: `~/.hermes/config.yaml.bak-20261203-2353`
- Catalog backup: `~/.hermes/cache/model_catalog.json.bak-20261203-235301`
- Full 9router probe: 19/92 working, output tersimpan di log sesi
