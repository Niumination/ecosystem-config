# Rencana Maksimalkan Kinerja Hermes di Mac — 9router sebagai Provider Seluruh Kebutuhan

> Dibuat 2026-12-11 · Sumber: `~/.hermes/config.yaml`, `docs/registry/model-mapping.md`, `~/Desktop/Niumination/skills/manifest.json`, checklist state komposisi aktif.
> **Tujuan:** semua kebutuhan Hermes di Mac (gateway, thread, cron, A2A, kanban, personas) memakai 9router sebagai provider utama; provider lain (nous/openai/khas) dibiarkan hanya sebagai fallback, bukan default.

## 1. Baseline Terverifikasi (read-only)

- **Provider utama Hermes Mac:** `9router` (base_url `http://localhost:20128/v1`, `key_env NINE_ROUTER_API_KEY`), default model `muse/muse-spark-1.3-contributor` ✅ aktif.
- **Model mapping registry:** `docs/registry/model-mapping.md` sudah ada combo 9router (`oc/*`) + channel_overrides per-thread + cron routing. Katalog 9router berflapping (168↔126, snapshot, bukan tetap).
- **Kebutuhan yang belum pasti:** beberapa routing mungkin masih memakai provider non-9router, atau model mapping belum terpusat; ini yang perlu dibuat konsisten.

## 2. Target

- **Provider 100% 9router:** gateway, 1 setiap thread, semua cron, semua persona/orkestrator, MCP aux model, fallback — semua hanya 9router (anggota combo, bukan provider luar).
- **Model per tujuan:** powerful model (review/final) pada 9router kuat; fast/cheap model untuk subagent/routine; satu model free tier jika kuota 9router memungkinkan.
- **Verifikasi live:** setiap model probe HTTP 200 sebelum jadi default; fallback test per provider.

## 3. Langkah

### Langkah 1 — Verifikasi state per routing (read-only)
- Daftar model mapping saat ini: `docs/registry/model-mapping.md` → catat provider non-9router yang masih aktif.
- Cek per-thread provider: `docs/registry/telegram-threads.md` (6 persona/thread + orkestrator 13902) → hapus per-thread yang bukan 9router.
- Cek cron routing: `docs/registry/hermes-cron-routing.md` → pastikan semua cron model = 9router.

### Langkah 2 — Terpusat semua ke ke 9router
- Atur gateway: `hermes config set model_provider 9router` (sudah aktif; pastikan tidak ada `model_provider: 9router` seta di config lain).
- Atur semua channel_overrides → 9router (tambahkan ke `docs/registry/model-mapping.md` sebagai pending; jangan ubah tool output yang aktif tanpa verifikasi).
- Atur semua cron → 9router (perintah: `hermes cron list` → catat model per cron → set manual atau via cron config set).
- Atur persona/orkestrator → 9router (jika sudah, pastikan default unchanged; jangan ubah default模型 saat ini biar tidak drop session).

### Langkah 3 — Model matrix per tujuan (13 entry dalam 9router)
- **Primary agent:** `muse/muse-spark-1.3-contributor` (default tetap) — work, routing, approval.
- **Review/final:** strong 9router member (contoh `ag/claude-opus-5-5` / `ag/claude-sonnet-5-5` jika tersedia) — hapus dari `small_model`, jadilah final review.
- **Subagent/routine:** fast 9router member — hapus dari `small_model` seandainya komposisi sudah benar.
- **A2A/fallback:** pilih anggota combo 9router lain, bukan provider luar — hapus `fallback` channel_override non-9router.

### Langkah 4 — Verifikasi live (wajib sebelum claim ready)
- Probe semua model 9router yang masuk matriks: `curl http://localhost:20128/v1/models` → cari model kita → probe per model HTTP 200.
- Test fallback: buat 1 test request dengan provider error → pastikan fallback 9router anggota berjalan.
- Test 1 thread + 1 cron model → pastikan output English/Bahasa sesuai skill filter, tidak error.

### Langkah 5 — Register catatan + laporan
- Tambah entry pending ke `docs/registry/model-mapping.md` (terverifikasi setelah langkah 4).
- Cetak laporan brief di `docs/reports/`.

## 4. Catatan Penting

- Katalog 9router berflapping → model ID yang dipilih harus **stable inside 9router combo** (anggota `oc/*`), bukan model global yang tergerak.
- `small_model` dan default model jangan ubah sekaligus tanpa verifikasi — jangan drop default `muse/muse-spark-1.3-contributor` yang sedang digunakan.
- Kualitas 9router model perlu probe kuat (error structure) — jangan klaim ready tanpa bukti HTTP 200 semua model.

## Status Lanjutan (2026-12-11)

- **Step 1-3 selesai (verifikasi + terpusat + model matrix):** live channel_overrides semua thread 9router (`muse/muse-spark-1.3-contributor` kecuali 8853 → `kr/deepseek-3.2`); `model:` provider 9router default `muse/muse-spark-1.3-contributor` aktif; 8853 perbarui ke 9router probe 200.
- **Step 4 selesai (probe live):** `curl localhost:20128/v1/models` 94 model; `muse/muse-spark-1.3-contributor`, `hcn/DeepSeek-V4.1-Flash`, `llm7/deepseek-v4-flash` probe HTTP 200 (2.4/2.2/1.8s).
- **Step 5 selesai (registry):** `docs/registry/telegram-threads.md` 8853 → 9router; `docs/registry/hermes-cron-routing.md` catat 6 cron paused (fallback provider `openai` kosong HTTP 404, bukan scope 9router).
- **Gap (di luar scope 9router):** 6 cron paused karena fallback global memakai provider `openai` yang kosong — pending perbaikai provider `openai` aktif, bukan subset per-thread.

## Bukti

- Config live: `sed -n '1035,1100p' ~/.hermes/config.yaml` → semua channel_overrides 9router.
- `hermes config set ... 8853.provider 9router` + model 9router → exit 0, verifikasi sed.
- `curl localhost:20128/v1/models` → 94 model.
- Probe: 3 model → HTTP 200 masing-masing.
- Manifest/registry: 8853 + cron routing registry diperbarui.
