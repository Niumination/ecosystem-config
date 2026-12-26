# Rencana Integrasi Sesi Composio zbmaus OMB (VPS zb-vela) ke Hermes Mac

> Dibuat 2026-12-11 · Sumber: `~/.composio` (Mac), `~/.composio` (VPS zb-vela `agentuser@100.77.18.39`), `hermes mcp list`.
> **Tujuan:** sesi/account Composio dari OMB zbmaus di VPS zb-vela bisa diintegrasikan ke Hermes Mac — toolkits apps (Gmail, GitHub, Slack, Notion, Calendar, Linear, Cloudflare, dst) dari sesi VPS bisa digunakan oleh Hermes Mac, atau account Mac disesuaikan dengan sesi OMB.

## 1. State Baseline Terverifikasi (read-only)

### Mac (Hermes gateway)
- **MCP Composio aktif:** `hermes mcp list` = `composio https://backend.composio.... ✓ enabled`.
- **Credential Mac:** `COMPOSIO_API_KEY=***` (env) — identi. Komposio skill `ecosystem/composio` sedang aktif.
- **`~/.composio` Mac:** kosong (hanya dir + timestamp) — Mac belum punya account session lokal.

### VPS zb-vela (zbmaus OMB)
- **Composio lengkap:** `~/.composio/` aktif:
  - `config.json` (developer/experimental/security auto) ✅
  - `user_data.json`: `api_key` (`uak_...`), `base_url https://backend.composio.dev`, `org_id ok_MH4mVMRDoCGA`, `test_user_id pg-test-...`
  - `analytics.json`: install_id, apollo_user_id, api_key fingerprint ✅
  - `tool-permissions-cache.json`: session cache `ok_MH4mVMRDoCGA:pr_BSyJaXniUiz1:consumer-...` (consumer-project-org session) ✅
  - `toolkits.json`, `known-toolkit-slugs.json`, `tool_definitions/` (full toolkit register) ✅
  - 2 proses `composio-bridge.js` berjalan (Dec 16 23:49 — dari taildrop OMB) ✅
  - MCP enabled: `hermes mcp list` = `composio /home/agentuser/.local/bi... ✓ enabled` ✅
- **Account OMB zbmaus:** teridentifikasi sebagai `ok_MH4mVMRDoCGA` (zbmaus OMB) — session cache yang ada di VPS adalah sesi OMB.

## 2. Tujuan Integrasi

Tujuan A: Sesi Composio OMB zbmaus (VPS) bisa dipakai oleh Hermes Mac — toolkit apps dari session OMB bisa di-invoke di Mac (ke VPS backend backend.composio.dev), tanpa Mac perlu akun Composio terpisah.

Tujuan B (alternatif/plau): Mac Hermes bisa `hermes mcp test composio` dan pakai toolkits session yang sama, atau Mac bisa pusat session jadi admin/org.

## 3. Kapasitas Komposio (baca skill `ecosystem/composio`)

- Composio buat MCP/SDK tool router: Mac Hermes ada MCP composio enabled → sudah punya antarmuka MCP.
- Platform session: `Composio().create(user_id=...)` mint session → `s.mcp.url` + `s.mcp.headers`. `s.mcp.headers` adalah session key (jangan kirim ke chat).
- Mac identitas API key `COMPOSIO_API_KEY` → akan dijadikan sesi/account Mac.

## 4. Langkah

### Langkah 1 — Klarifikasi kemampuan (read-only)
- Cek apakah MCP composio di Mac bisa akses session yang sama dari VPS: coba mint session di Mac API `backend.composio.dev` dengan identitas Mac, atau cek apakah MCP Mac dan VPS bisa berbagi session (session id bukan terikat akun per mesin; session id berlaku di mana saja yang punya kebenaran account).
- Verifikasi: `hermes mcp test composio` di Mac — tool `COMPOSIO_MANAGE_CONNECTIONS` / `COMPOSIO_MULTI_EXECUTE_TOOL` dapat dipakai.

### Langkah 2 — Pilih model integrasi (pilih 1)
- **A (recommended): MCP Mac + session Mac sendiri.** Mac tetap punya identitas API key Mac (`COMPOSIO_API_KEY`). Tidak perlu session OMB khusus. Session VPS OMB bisa dipakai manual/scheduler jika komposisi Mac belum punya session aktif.
- **B: Pakai sesi OMB VPS dari Mac.** Mint session dengan identitas Mac, atau masukkan Mac ke account `ok_MH4mVMRDoCGA` sebagai consumer/org member. Kondisi: Mac harus punya otorisasi ke account OMB — bisa lewat Connect Link `COMPOSIO_MANAGE_CONNECTIONS` di MCP (komposisi).
- **C: Share/forward session VPS ke Mac.** Session key/mcp url dari VPS diekspor ke Mac; Mac pakai session id yang sama. **Catatan:** `s.mcp.headers` embed session key live — jangan print/simpan ke repo/chat.

### Langkah 3 — Implementasi (pilih model setelah klarifikasi)
- Langkah A: tambah session Mac via SDK/CLI composio jika belum ada: `Composio().create(user_id=...)` → simpan `s.mcp.url` + `s.mcp.headers` ke `~/.composio/` (konfigurasi local, bukan repo). Restart `hermes` gateway. `hermes mcp test composio` lolos.
- Langkah B: masukkan Mac ke account `ok_MH4mVMRDoCGA` via MCP `COMPOSIO_MANAGE_CONNECTIONS` → Connect Link dikirim, Mac kirim otorisasi (pilih account OMB).
- Langkah C: hapus env `COMPOSIO_API_KEY` Mac (atau reset ke identitas OMB) jika mau pakai sesi VPS — jangan hapus tanpa konfirmasi user, biar Mac jadi bagian account OMB.

### Langkah 4 — Verifikasi
- `hermes mcp test composio` di Mac → test tool call (`COMPOSIO_MULTI_EXECUTE_TOOL` atau tool apps) → pastikan tool dari session aktif bisa jalan.
- Cek session state: `COMPOSIO_GET_TOOL_SCHEMAS`/toolkit slug dari VPS ada di Mac.
- Perintah: untuk pastikan session id yang dipakai kebenaran account: `COMPOSIO_MANAGE_CONNECTIONS` status + `has_active_connection`/`connected_account_id`.

### Langkah 5 — Register + laporan
- Catat pilihan model (A/B/C) + session id + state verified ke `docs/reports/`.

## 5. Catatan Penting (sesuai skill composio)

- `s.mcp.headers` / session key live — jangan print ke chat, jangan simpan di repo, jangan kirim ke third party.
- Rotasi/refresh session anti-gateway-cache: daemon MCP di Mac mungkin caching key proses start; kalau muncul fail keepalive → refresh via rotation order (skill `ecosystem/composio`).
- Otorisasi Connect Link expiring dalam menit — kalau user bilang "sudah selesai", mint status fresh, jangan pakai link stale.
- `hermes mcp test` lolos tidak = connection hidup; queri `COMPOSIO_MANAGE_CONNECTIONS` status + tool call nyata verifikasi.

## 6. Status

- Baseline: Mac MCP composio aktif (step 1 ready). VPS zb-vela sesi OMB aktif (step 1 ready).
- Langkah 2 (pilih integrasi) tidak bisa selesai tanpa klarifikasi user pilihan A/B/C — kirim, saya jalankan sesuai pilihan.

## Bukti

- Mac: `hermes mcp list` → `composio https://backend.composio.... ✓ enabled`.
- VPS: `~/.composio/user_data.json` org_id `ok_MH4mVMRDoCGA`; `tool-permissions-cache.json` session consumer-project; 2 `composio-bridge.js` berjalan; MCP enabled.
