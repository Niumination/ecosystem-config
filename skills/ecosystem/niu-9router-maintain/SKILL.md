---
name: niu-9router-maintain
description: Maintenance router model lokal 9router (localhost:20128) untuk ekosistem Niumination — health check, tes akses semua model, disable provider/model yang gagal, restart daemon otomatis. Gunakan saat user tambah provider/model manual ke 9router atau minta "cek/rawat 9router".
version: 1.1.0
author: Hermes Agent
license: MIT
platforms: [macos, linux]
metadata:
  hermes:
    tags: [9router, model-router, localhost, niumination, maintenance, telegram-routing]
    related_skills: [ecosystem-snapshot, hermes-agent]
---

# Niu 9Router Maintenance

Router model lokal **9router** jalan di `localhost:20128` (Next.js app di `/usr/local/lib/node_modules/9router/app`). Semua channel Telegram Hermes (1/802/803/804/1172) mengarah ke sini via `channel_overrides` di `~/.hermes/config.yaml`. Kalau 9router mati → Telegram lumpuh.

Daemon dikelola launchctl: `com.zbvela.9router` (server, PTY wrapper) + `com.zbvela.9router-scrub-proxy` (proxy lokal) + `com.niumination.9router-sync` (watcher katalog, non-kritis — plist `com.niumination.9router-watch` sudah **dihapus**, dua poller balapan di file hash yang sama). `com.9router.autostart` adalah job lama; jangan dipakai sebagai server utama — bisa berebut port dan membuat crash-loop. Sudah di-set **auto-restart** — kalau server mati akan hidup sendiri.


## When to Use
- User: "cek 9router", "rawat 9router", "tambah model ke 9router", "model di Telegram error"
- Setelah user tambah provider/api-key manual di UI 9router
- Verifikasi routing Telegram pasca perubahan

## Quick Health Check (read-only)
```bash
curl -s -o /dev/null -w "%{http_code}" -m 8 http://localhost:20128/v1/models
# 200 = hidup. Selain itu → cek state dulu, lalu restart:
launchctl print gui/$(id -u)/com.zbvela.9router | grep -E 'state|pid|runs'
launchctl kickstart -k gui/$(id -u)/com.zbvela.9router
```

## Full Model Accessibility Audit (pakai script — DRY-RUN default)
```bash
python3 ~/.hermes/skills/ecosystem/niu-9router-maintain/scripts/audit_models.py            # probe + laporan, DB TIDAK disentuh
python3 ~/.hermes/skills/ecosystem/niu-9router-maintain/scripts/audit_models.py --apply    # baru boleh ubah DB
```
Script ini: fetch `/v1/models` → probe chat tiap model (3 percobaan, 4 worker) → klasifikasi
**ok / transient / permanent** → tulis JSON → (hanya dengan `--apply`) disable provider yang
`ok=0` **dan** `transient=0`.

**Aturan yang tidak boleh dilanggar: satu probe jaringan TIDAK PERNAH cukup untuk mematikan provider.**
Provider yang sedang 429/timeout akan terbaca "0 model OK" dan tampak mati, padahal ia baru saja
melayani trafik produksi. Sebelum men-disable, buktikan dengan `usageHistory`:
```sql
SELECT timestamp, provider, model, status FROM usageHistory
WHERE provider='<nama>' ORDER BY id DESC LIMIT 5;
```
Baris `status='ok'` yang lebih baru dari probe = provider HIDUP; kegagalan probe itu transient.
Nonaktifkan provider hanya kalau `usageHistory` juga menunjukkan kegagalan.

**Kode di balik wrapper 503.** 9router menyarungkan kode upstream asli ke dalam body, jadi 503 luar
sering membawa `[401]` / `[404]` / `[403]` dari provider sebenarnya. Klasifikasikan dari kode
**dalam** — kalau tidak, model yang benar-benar mati dilaporkan sebagai "sedang sibuk" (dan
sebaliknya). Contoh nyata: 50 model `pixz/*` tampak "transient" padahal semuanya `[401]` = kredensial mati.

## Provider Gratis vs Berbayar
9router **tidak punya flag paid/free**. Kriteria: tes akses langsung. Tapi **"0 model OK" ≠ "disable"** —
lihat aturan `usageHistory` di bagian audit di atas.

**Jangan simpan daftar provider hidup/mati di skill ini.** Daftar seperti itu basi dalam hitungan hari
(katalog bergerak 48→77→135→168 model dalam beberapa pekan) dan langsung menyesatkan sesi berikutnya.
Yang durable adalah **kriterianya**: probe chat 3× dengan `max_tokens >= 64`, cek `usageHistory`,
baru putuskan. Kalau butuh angka terkini, jalankan audit dan baca JSON-nya — jangan percaya tabel di
dokumen mana pun, termasuk ini.

→ Disable provider HANYA lewat `audit_models.py --apply` (yang sudah punya guard `ok=0` **dan**
  `transient=0`), lalu restart server. Jangan tulis `UPDATE ... isActive=0` manual tanpa bukti
  `usageHistory`.
→ Nonaktifkan provider TIDAK menghapus data — model tetap ada di catalog tapi tidak di-return ke Telegram.
→ **Provider mati tapi modelnya masih muncul = bug katalog.** Setelah `isActive=0`, restart server dan
  verifikasi `/v1/models` sudah tidak memuat prefix provider itu lagi.

**Kredensial mati vs model mati.** Kalau SEMUA model satu provider gagal dengan kode yang sama
(401/403), itu kredensial, bukan modelnya. Uji langsung ke endpoint provider (bukan lewat 9router)
untuk memisahkan keduanya — kalau endpoint provider sendiri membalas 200, flapping/error ada di
lapisan agregasi 9router, bukan di provider. Kredensial mati tidak bisa dipulihkan dari sisi Hermes:
laporkan prefix+4 akhir+panjang key (jangan nilai utuh), sebutkan di mana key disimpan, dan nyatakan
bahwa penggantinya butuh tindakan pemilik. **Sebutkan juga thread/channel mana yang bergantung pada
provider itu** — provider yang dipakai `channel_overrides` berarti ada thread yang kehilangan model.

## Manual Provider Disable (sqlite)
```python
import sqlite3
con=sqlite3.connect('/Users/zaryu/.9router/db/data.sqlite')
con.execute("UPDATE providerConnections SET isActive=0 WHERE provider=?", ('kimi',))
con.commit()
# lalu restart server
```

## Node vs Connection — dua level config, dua tabel

`baseUrl`/`type` seorang provider ada di `providerNodes.data`, sedangkan `providerSpecificData.baseUrl`, `apiType`, `prefix`, dan kondisi runtime (`testStatus`, `errorCode`, `lastErrorAt`, `modelLock_<model>`) ada di `providerConnections.data`. **Request dilayani dari data KONEKSI, bukan dari node** — mengubah node saja tidak menulisi koneksi, dan sebaliknya. Memverifikasi klaim "config sudah diubah" berarti membaca keduanya.

Inspector read-only (stdlib, kredensial diredaksi jadi `<redacted:Nchars>`):
```bash
python3 ~/.hermes/skills/ecosystem/niu-9router-maintain/scripts/inspect_provider_config.py            # DB saja
python3 ~/.hermes/skills/ecosystem/niu-9router-maintain/scripts/inspect_provider_config.py --provider strata
python3 ~/.hermes/skills/ecosystem/niu-9router-maintain/scripts/inspect_provider_config.py --api     # cross-check live /api/*
```
`--api` menarik `/api/providers` dan `/api/provider-nodes` pakai token CLI yang diturunkan: `sha256(machine-id + '9r-cli-auth' + auth/cli-secret)[:16]`, header `x-9r-cli-token`. Bentuk response berturut-turut `{"connections":[...]}` dan `{"nodes":[...]}`.

## Job Sinkronisasi Bisa Menghapus Pembersihan Anda dalam 30 Menit

Pola kegagalan yang sunyi: Anda membuang model `oc/*` dari `config.yaml`, verifikasi bersih, lalu
**kembali sendiri**. Penyebabnya job `Sync 9router models to config` — ia membaca katalog 9router
dan **menulis ulang** `providers.<nama>.models` dari katalog, tanpa tahu model itu mau dilarang.

**Gejala:** `config.yaml` berubah padahal tidak ada yang menyentuhnya; cek `stat -f '%Sm'` untuk
melihat waktu perubahan, lalu cocokkan dengan `last_run_at` job sync di `cron/jobs.json`.

**Urutan yang benar:** pause job sync **lebih dulu**, baru bersihkan config. Kalau dibersihkan dulu,
hasilnya terhapus di tick berikutnya.
```bash
hermes cron pause <job-id-sync>     # bukan `disable` — perintah itu tidak ada
hermes cron resume <job-id>         # untuk mengembalikan
```
Setelah pause, verifikasi `enabled: false` dan `paused_at` terisi di `jobs.json`.

**Katalog ≠ jalur trafik.** Menghapus entri dari `kv`/`model-catalog.json` bukan cara menghentikan
permintaan; yang menghentikan adalah (a) tidak ada combo yang memakai model itu, dan (b) tidak ada
`model:` di config/job yang merujuknya. Biarkan entri katalog apa adanya.

## Combo yang Isinya 100% Model Mati Harus DITANDAI, Bukan Dibiarkan Kosong

Membuang anggota mati dari combo bisa membuat combo **kosong** — dan combo kosong tetap terdaftar,
sehingga config yang merujuknya menjadi rusak diam-diam. Dua langkah:

1. **Baca dulu, tulis belakangan.** Jangan `UPDATE` di dalam loop yang membaca dari cursor yang sama —
   snapshot di memori dulu, baru tulis:
   ```python
   rows = list(cur.execute('select name, models from combos'))   # baca SEMUA dulu
   plan = [(n, [m for m in json.loads(md) if not m.startswith('oc/')]) for n, md in rows]
   plan = [(n, k) for n, k in plan if len(k) != len(json.loads(dict(rows)[n]))]
   for n, k in plan:
       cur.execute('update combos set models=?, updatedAt=datetime("now") where name=?', (json.dumps(k), n))
   con.commit()
   ```
   Verifikasi dengan **koneksi baru** (`mode=ro`), bukan cursor lama — cursor lama masih memegang
   snapshot pra-tulis dan akan melaporkan "sudah bersih" padahal belum.

2. **Tandai combo hantu dengan prefix `off-`** supaya tidak ada yang merujuknya, lalu **ganti semua
   rujukan di config** ke combo/model hidup. Meninggalkan combo kosong tanpa memperbaiki rujukan
   berarti `model.default`, `delegation.model`, dan `x_search.model` menunjuk ke tempat yang tidak
   menyediakan apa pun.

**Koreksi rujukan harus menyeluruh.** `grep` untuk setiap nama combo mati di config **dan**
`jobs.json`; ganti ke model hidup yang sudah diuji (probe dulu — jangan menebak). Lalu restart 9router
(`launchctl kickstart -k gui/$(id -u)/com.zbvela.9router`) dan verifikasi `/v1/models` balas 200.
Catatan: setelah kickstart, port butuh ~15–20 detik sebelum `200`; jangan menyimpulkan crash dari
beberapa `000` pertama.

## Blokir "Abuse Traffic" itu per-IP, BUKAN per-Kredensial

Kesalahan diagnosa yang mahal: saat model gratis `oc/*` balas 403, mudah disimpulkan "kredensial
salah/habis" lalu menghapus key. **Salah.** Pesan aslinya:

> *"OpenCode's free models aren't available from your current network because we've detected abusive
> traffic from this IP address. This isn't related to your account."*

**Uji penentu — probe dengan dan tanpa kredensial:**
```bash
# keduanya 403 = blokir IP (hapus key tidak menolong)
curl -s -o /dev/null -w '%{http_code}\n' https://opencode.ai/zen/v1/models
curl -s -o /dev/null -w '%{http_code}\n' -H "Authorization: Bearer $KEY" https://opencode.ai/zen/v1/models
```
Kode `403 error code: 1010` dari Cloudflare = edge block, sebelum request menyentuh akun.

**Cek skala lalu lintas sebelum menyalahkan kredensial:**
```sql
SELECT min(timestamp), max(timestamp), count(*) FROM usageHistory WHERE provider='opencode';
```
Pada 18 Okt 2026: **6.386 request** dalam ~26 hari (22 Sep → 18 Okt). Itu volume tier gratis yang
mudah memicu abuse detection. IP publik keluar bisa dicek dengan `curl -s https://api.ipify.org`.

**Yang benar:** hentikan jalur trafik `oc/*` (matikan combo/job yang merujuknya), bukan menghapus key.
Blokir dicabut berdasarkan waktu tanpa trafik, bukan berdasarkan kredensial baru.

## Membersihkan Kredensial OpenCode (CLI + Desktop) tanpa Merusak yang Lain

Kredensial OpenCode hidup di **empat** tempat, dan hanya satu yang terlihat di UI:

| Lokasi | Isi |
|---|---|
| `~/.hermes/.env` | `OPENCODE_API_KEY`, `OPENCODE_GO_API_KEY`, `OPENCODE_ZEN_API_KEY`, `OPENCODE_ZEN_BASE_URL` |
| `~/.local/share/opencode/auth.json` | `{"opencode": {"type":"api","key":...}}` — `zenmux` adalah layanan BEDA, jangan dihapus |
| `~/.config/opencode/opencode.json` | `provider.<nama>.options.apiKey` |
| `~/.local/share/opencode/opencode.db` → tabel `credential` | baris `integration_id='opencode'`, `label='Personal'` = **OAuth Desktop** |

**Cek dulu, jangan asumsikan:** `opencode auth list` menampilkan `OpenCode Console  Personal  stored`
(itu baris `credential` di db) plus entri `environment` (dari env). Setelah menghapus baris db,
`Personal` hilang dari daftar — itu konfirmasi yang benar.

**Jangan matikan `opencode serve`.** Ia sering bukan unit launchd (`launchctl list` kosong) sehingga
restart harus manual; dan bisa ada pekerjaan yang sedang jalan. Cek dulu `pgrep -fl 'opencode serve'`.

**Proses yang sudah berjalan tetap memegang env lama di RAM.** Setelah menghapus key dari `.env`,
`ps eww <pid>` masih menampilkan `OPENCODE_API_KEY=…`. Verifikasi dengan **hash, bukan nilai**:
```python
import hashlib, re, subprocess
pk = re.search(r'OPENCODE_API_KEY=(\S+)', subprocess.run(['ps','eww',pid],capture_output=True,text=True).stdout).group(1)
print(hashlib.sha256(pk.encode()).hexdigest()[:10])
```
Bandingkan dengan hash key di backup — kalau **berbeda**, itu key lain dari sesi interaktif, bukan
yang dihapus. Lalu cari di file: `pk.encode() in open(p,'rb').read()`; kalau nol kecocokan, key itu
hanya ada di memori dan butuh restart proses untuk lepas.

**Backup sebelum menghapus.** Simpan salinan `.env`, `auth.json`, `opencode.json`, plus snapshot tabel
`credential` ke satu direktori berstempel — pemulihan harus mungkin tanpa menebak.

## Combo Bisa Mati TOTAL — dan Kronologinya Menipu

Sebuah combo (`combos.models`) bisa berisi **hampir semua anggota mati** dan tetap terlihat
"normal" di dashboard. Gejalanya muncul jauh dari penyebabnya: job cron gagal dengan pesan
menyebut **satu** model (`ModelDeprecated: muse-spark-1.3-contributor-free`), sehingga mudah
disalahkan ke "job menunjuk model mati" — padahal job itu **tidak punya field `model`** dan
memakai default `cron.model`.

**Urutan diagnosis yang benar (probe, jangan baca config):**
1. Baca `cron.model` di `~/.hermes/config.yaml` (mis. `opencode-combo`) — itu default untuk
   SEMUA job agen tanpa field `model`.
2. Cek isi combo di `~/.9router/db/data.sqlite` → `SELECT models FROM combos WHERE name=?`.
3. **Probe tiap anggota** langsung, jangan percaya katalog:
   ```bash
   curl -s -o /dev/null -w '%{http_code}' -X POST http://127.0.0.1:20128/v1/chat/completions \
     -H 'Content-Type: application/json' -H "Authorization: Bearer $NINE_ROUTER_API_KEY" \
     -d '{"model":"oc/<nama>","messages":[{"role":"user","content":"hi"}],"max_tokens":64}'
   ```
4. Baca **kode di dalam body**, bukan kode luar (503 bisa membungkus 403/410):
   `410 ModelDeprecated` = mati permanen · `403 FreeTierError` = kuota gateway habis (bukan mati) ·
   `400 ... Model is unavailable` = combo tidak punya anggota yang bisa melayani.

**Penting:** `403 FreeTierError` (kuota habis) bisa membuat **seluruh combo** gagal walau sebagian
anggota hidup — combo berputar antar anggota dan akhirnya menyerah. Jadi "combo balas 410" tidak
berarti semua anggotanya mati; periksa per anggota.

**Beda nature dari 410/403/400 pada gateway `oc/*`:** 410 = upstream menarik model (permanen, ganti model),
403 = kuota akun habis (menunggu reset bisa pulih), 400 = upstream menolak bentuk permintaan.

## Cara Memperbaiki Default Cron

Ganti `cron.model` ke **model tunggal yang terbukti hidup**, bukan combo (model tunggal tidak punya
anggota mati yang bisa meracuni seluruh job):
```bash
python3 -c "
from pathlib import Path
p=Path('$HOME/.hermes/config.yaml')
s=p.read_text()
old='cron:\n  model: opencode-combo\n'
new='cron:\n  model: kr/deepseek-3.2\n'
assert s.count(old)==1, 'MATCH %d' % s.count(old)
p.write_text(s.replace(old,new))
"
```
Jalur `python3 exact-string replace` — **bukan** `hermes config set` (lossy: membuang blok komentar).
Setelah itu **jalankan ulang job** dan baca statusnya, jangan hanya memeriksa config:
`hermes cron run <id>` lalu `last_status` + `failure_streak` di `cron/jobs.json`.
Job agen butuh 1–3 menit; jangan vonis "belum bekerja" dari satu percobaan singkat.

**Kombinasi dengan `enabled: false` tanpa `paused_reason`:** job seperti ini tidak akan pernah jalan
lagi, dan `hermes cron run` balas `Job is paused/disabled; resume it before running.` — artinya
kegagalannya bukan soal model. Cek `enabled` sebelum menyalahkan model.

## Restart Setelah Perubahan
```bash
launchctl kickstart -k gui/$(id -u)/com.zbvela.9router
sleep 4
curl -s -o /dev/null -w "%{http_code}" -m 8 http://localhost:20128/v1/models
```

## Verify Telegram Routing (Hermes)
```bash
hermes fallback list          # primary + chain
hermes config get platforms.telegram.channel_overrides   # 5 channel → 9router
```

## Crash-Loop Fix (dari insiden 27-Agu-2026 — diperbarui 29-Agu)

**Preflight dulu: bedakan flapping dari supervisor berebut port.** Sebelum mengubah plist, hitung semua job yang bisa memegang `20128` dan proses yang mendengarkannya:
```bash
launchctl list | grep -iE '9router|zbvela'
lsof -iTCP:20128 -sTCP:LISTEN -P -n
```
Kalau dua label terdaftar atau dua PID mendengar port, matikan/bootout yang lama dulu, pastikan satu PID, baru muat ulang. Crash-loop yang tampak seperti bug aplikasi sering adalah dua supervisor berebut port atau job lama dengan `KeepAlive:false`. Jangan memperbaiki plist yang baru sementara job lain masih memegang port.

Jika 9router mati / `curl 127.0.0.1:20128` terus `000`:
- **Symptom A (TUI loop):** launchd restart 130+ kali, tiap instance print `Exiting...` lalu mati. Root cause: 9router CLI tampilkan **TUI menu interaktif** (web/terminal/tray/exit) saat jalan tanpa TTY → menu baca EOF → pilih "exit" → cleanup kill server child → loop.
- **Symptom B (KeepAlive false):** process ada di `launchctl list` tapi **tidak listen** (lsof kosong). Penyebab nyata 29-Agu: plist punya `KeepAlive: false` → kalau server child exit, launchd **tidak restart**. Tray jalan tapi HTTP server mati diam-diam.
- **Symptom C (race condition startup):** setelah launch, `curl` balikin `000` selama ~10 detik pertama meskipun nanti `200`. Ini BUKAN crash — server belum bind. Tunggu / retry.
- **Symptom D (dyld library hilang — insiden 8-Des-2026):** launchd me-retry ratusan kali (`OS_REASON_DYLD`, exit -6), `StandardOutPath` kosong, `/tmp/9router.error.log` penuh `Library not loaded: /usr/local/opt/ada-url/lib/libada.4.dylib` dari biner node keg lama yang di-hardcode di plist. Proses lama tetap sehat selama library-nya sudah ter-load di memori — kerusakan baru meledak saat restart pertama (reboot). Akar: plist menunjuk keg Cellar versi-spesifik (`26.7.0`) yang dependencynya dibersihkan brew cleanup/upgrade, sementara keg `26.10.0_1` juga bangkai kosong. **Fix permanen:** arahkan plist ke node standalone yang stabil (`/usr/local/bin/node`, v24.21.0 — dipakai juga camofox & MCP server). Jangan pin path keg Cellar di plist mana pun.

**Fix wajib (plist `com.zbvela.9router`, bukan job lama `com.9router.autostart`):**
9router v0.5.131 masuk mode tray saat stdin bukan TTY, lalu exit/restart berulang. Jangan pakai `--tray` tanpa PTY. `/usr/bin/script` dapat menjadi PTY supervisor yang stabil bila dijalankan dengan `CI=1`, `--skip-update`, `--no-browser`, dan PATH yang memuat biner node; verifikasi `runs` tetap datar pada probe pendek berulang dan reload berulang sebelum mempercayainya. Kalau masih crash-loop, pakai wrapper tmux yang menyediakan PTY permanen dan loop restart, lalu plist memanggil wrapper itu, bukan `cli.js` langsung:
```bash
# ~/bin/zb-9router-run.sh (mode 700)
#!/bin/zsh
while true; do
  tmux new-session -d -s 9router \
    "/usr/local/bin/node /usr/local/lib/node_modules/9router/cli.js --skip-update --no-browser --host 127.0.0.1 --port 20128 >> /tmp/9router.log 2>&1"
  sleep 5
done
```
```xml
<key>ProgramArguments</key>
<array>
  <string>/bin/zsh</string>
  <string>/Users/zaryu/bin/zb-9router-run.sh</string>
</array>
<key>KeepAlive</key>
<dict>
  <key>Crashed</key><true/>
  <key>SuccessfulExit</key><false/>
</dict>
```
Kenapa tmux: launchd tidak punya TTY, dan `script` hanya menambah PTY pada proses yang dijalankannya; saat proses CLI exit/restart, `script` tidak menjadi supervisor yang persistent. Tmux memberi PTY yang tetap hidup dan wrapper yang merestart CLI; `KeepAlive Crashed` menutup crash wrapper. Uji `runs` tetap stabil: kalau naik, CLI masih exit berulang dan wrapper hanya menutupi gejalanya — baca `/tmp/9router.log` sebelum mengubah key lagi. Jangan set `SuccessfulExit=true` pada loop wrapper; itu bisa menghentikan auto-restart saat wrapper keluar sukses.
```xml
<key>ProgramArguments</key>
<array>
  <string>/usr/bin/script</string>
  <string>-q</string>
  <string>/tmp/9router.typescript</string>
  <string>/usr/local/bin/node</string>
  <string>/usr/local/lib/node_modules/9router/cli.js</string>
  <string>--skip-update</string>
  <string>--no-browser</string>
  <string>--host</string><string>127.0.0.1</string>
  <string>--port</string><string>20128</string>
</array>
<key>EnvironmentVariables</key>
<dict>
  <key>PATH</key><string>/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  <key>CI</key><string>1</string>
</dict>
<key>RunAtLoad</key><true/>
<key>KeepAlive</key><true/>
```
```bash
launchctl bootout gui/$(id -u)/com.9router.autostart 2>/dev/null || true
launchctl bootout gui/$(id -u)/com.zbvela.9router 2>/dev/null || true
launchctl load -w ~/Library/LaunchAgents/com.zbvela.9router.plist
```

**Verify (retry 000 awal normal, tapi `runs` harus stabil — kalau naik, plist masih mode tray):**
```bash
launchctl print gui/$(id -u)/com.zbvela.9router | grep -E 'state|pid|runs'
lsof -iTCP:20128 -sTCP:LISTEN -P -n
curl -s -o /dev/null -w '%{http_code}\n' -m 8 http://127.0.0.1:20128/v1/models
# expect: running, runs=1 (tidak naik), LISTEN, 200
```
Model catalog + resep verifikasi Gemini/Antigravity: lihat `references/9router-models-and-connectivity.md`.

## Model Count Is Not Health — Measure Both

`/v1/models` can be fast with a small catalog and slow with a full one: on this stack a 200 in ~2–6 s with ~95 models and a 7–12 s response with ~560 models are both healthy endpoints, just different enabled-provider sets. Treat a fast response as a symptom, not a success.

Before and after any provider enable/disable, record:
- enabled connection count and `usageHistory` for every production channel;
- unique model count from `/v1/models` and 10 samples of latency (p50/p95), not one request;
- one chat probe through the actual channel that uses the model.
If a fix makes the endpoint fast by excluding models, name the tradeoff and verify the users/threads that depended on those models still have a working path. Back up `~/.9router/db/data.sqlite` before changing `isActive`; a smaller catalog is not an improvement unless the owner accepted it and the channels still route.

Do not present "faster `/v1/models`" as the only verification. A 200 with 95 models is a different product from 200 with 560; the operator must see the count and the tradeoff.

## Model Change Notifications (Realtime) — `com.niumination.9router-sync`
User suka dapat notifikasi macOS tiap ada perubahan model di 9router. Mechanism + cara (re)pasang:

**Cara kerja (realtime, dua lapis):**
1. **9router fetch LIVE** — `/v1/models` **tidak di-cache** (tidak ada tabel `modelCache` di sqlite, tidak ada TTL). Tiap request → 9router tanya langsung ke provider (Gemini/AG/Antigravity API). Model baru dari provider otomatis kelihatan besok tanpa restart.
2. **Notifikasi** — `scripts/9router-sync.sh` (hybrid watcher): fetch `/v1/models` → hash sorted IDs → bandingkan dgn `~/.cache/niumination/9router-models.hash`. Kalau hash beda → `osascript display notification` + tulis `~/.9router-state.json`. Kalau sama → silent (exit 0).

**Plist launchd (`com.niumination.9router-sync.plist`):** ada di `scripts/com.niumination.9router-sync.plist` (backup version-controlled). Trigger ganda:
- `StartInterval: 300` (poll 5 menit)
- `WatchPaths: ~/.9router/db/data.sqlite` (trigger instan kalau provider di-enable/disable di dashboard)

```bash
# (re)pasang:
cp ~/Desktop/Niumination/scripts/com.niumination.9router-sync.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.niumination.9router-sync.plist
# test manual (harusnya notify kalau ada delta):
bash ~/Desktop/Niumination/scripts/9router-sync.sh
```

**Pitfall:** notifikasi hanya muncul kalau ada DELTA model. Hash sama = silent. Jangan kira script mati kalau tidak ada notif — cek `tail ~/.cache/niumination/9router-sync.log` & `.9router-state.json`.

### Otomasi bisa mati DIAM-DIAM — cara mendeteksinya
Script watcher ini pernah berhenti bekerja 5 hari tanpa satu pun error terlihat. Gejalanya: log cuma
`fetch failed` / `change pending` selamanya, `~/.cache/niumination/9router-models.hash` kosong atau
berisi hash kosong, dan `.9router-state.json` membeku di tanggal lama.

**Deteksi cepat — umur state file vs sekarang:**
```bash
stat -f "%Sm %N" ~/Desktop/Niumination/.9router-state.json   # >1 jam saat katalog berubah = curiga
wc -c ~/.cache/niumination/9router-models.hash               # 0 atau 1 byte = hash tak pernah terisi
grep "change:" ~/.cache/niumination/9router-sync.log | tail  # "hash " kosong = commit cacat
```

**Klasik penyebabnya: `sha256sum` tidak ada di PATH launchd.** Di macOS `sha256sum` hidup di `/sbin`,
sedangkan PATH plist tidak memuat `/sbin`. Dan fallback `cmd_a || cmd_b` **tidak menyelamatkan** kalau
keduanya dirantai dalam pipeline: exit code pipeline diambil dari perintah TERAKHIR (`cut` = 0), jadi
`||` tak pernah jalan. Hasilnya `HASH` kosong → sama dengan `PREV_HASH` kosong → script selalu memilih
cabang "tidak ada perubahan" dan keluar diam, tanpa pernah menulis hash (self-perpetuating).

**Pola benar — cek keberadaan binary, jangan andalkan `||` di dalam pipeline:**
```bash
_hash_ids() {
  if command -v sha256sum >/dev/null 2>&1; then printf '%s' "$IDS" | sha256sum | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then printf '%s' "$IDS" | shasum -a 256 | cut -d' ' -f1
  else printf '%s' "$IDS" | openssl dgst -sha256 | awk '{print $NF}'; fi
}
HASH=$(_hash_ids)
[ -z "$HASH" ] && { echo "$(date -Iseconds) FATAL: no sha256 tool" >> "$LOG_FILE"; exit 1; }
```
Guard `exit 1` itu penting: gagal **keras** jauh lebih baik daripada sukses palsu yang menyembunyikan
kerusakan berhari-hari.

**Uji di bawah PATH launchd yang sebenarnya, bukan PATH shell Anda.** Script yang lolos dari shell
interaktif bisa tetap rusak di bawah launchd — dan sebaliknya (script ini dulu "kelihatan jalan"
justru karena `up-eco.sh` memanggilnya dari shell yang PATH-nya memuat `/sbin`):
```bash
env -i PATH=/usr/local/bin:/usr/bin:/bin HOME=$HOME /bin/bash ~/Desktop/Niumination/scripts/9router-sync.sh; echo "exit=$?"
```
Lihat skill `macos-launchd-services` → `references/launchd-env-not-shell-env.md` untuk pola lengkap
(PATH launchd, jebakan `||` di dalam pipeline, dan cara membaca `launchctl print`).

**Verify notifikasi jalan:** `osascript -e 'display notification "test" with title "9router sync"'` → harus muncul di Notification Center.

## Pitfalls
- **Tailscale SSH ke VPS: pakai system `ssh` dengan `-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o BatchMode=yes`; wrapper `tailscale ssh` menegakkan strict host key dan tidak terima `-o`. Tailscale policy boleh menolak user sebelum auth — cek status/policy via Tailscale sebelum klaim akses.
- **Jangan vonis config dari satu level.** Node dan connection sama-sama punya `baseUrl`; yang dipakai request adalah milik connection. Cek dua-duanya sebelum menerima/menolak klaim "sudah diperbaiki".
- **`modelLock_<model>` + `errorCode` = 9router pernah gagal ke upstream**, bukan bukti config salah. Kombinasi `530` dengan body `error code: 1033` = tunnel/origin mati di sisi hulu; perbaikannya di hulu, bukan di DB.
- **Field yang diklaim "tersimpan" harus ada di JSON.** Kalau laporan menyebut sebuah field (mis. `contextLength`) dan field itu tidak ada di `providerSpecificData`, klaim itu gagal — baca JSON-nya sendiri, jangan meneruskan laporan sebagai fakta.
- **`context_length` di katalog 9router bisa berasal dari tabel kapabilitas statis berbasis pola nama, bukan dari hulu.** Untuk node `openai-compatible`, bandingkan `context_length` upstream (`GET <baseUrl>/models` memakai key koneksi) terhadap `/v1/models` 9router. Mismatch membuat Hermes menghitung ambang kompresi jauh di atas batas nyata. Koreksi di sisi Hermes lewat `custom_providers` (aturan 9 di skill `9router-model-mapping`, resep di `9router-model-mapping/references/context-length-verification.md`), bukan dengan menulis `contextLength` ke DB koneksi.
- **Jangan matikan provider dari satu probe.** Probe paralel/ber-timeout menghasilkan false-negative;
  provider produksi yang baru saja melayani trafik bisa terbaca "0 OK". Wajib cross-check `usageHistory`
  sebelum `isActive=0`, dan pulihkan (`isActive=1` + restart) begitu ketahuan salah disable.
- **Jangan naikkan worker paralel untuk "mempercepat" audit.** Beban paralel justru menciptakan timeout
  yang terbaca sebagai kematian provider. 4 worker cukup.
- **Channel produksi bergantung pada provider tertentu — cek `channel_overrides` sebelum men-disable apa pun.**
  `hermes config get platforms.telegram.channel_overrides` menunjukkan model+provider tiap thread; mematikan
  provider yang dipakai channel = thread mati. Mematikan `gemini` pernah melumpuhkan channel 1.
- **`/v1/models` yang lebih panjang dari `/v1/models` yang baru dihapus.** Provider `isActive=0` bisa masih
  mengembalikan modelnya di katalog (mis. `muse`), jadi picker tetap menampilkan model yang tidak bisa dipakai.
  Katalog ≠ status provider.
- Jangan matikan `com.zbvela.9router` — itu server utama. `com.9router.autostart` adalah job lama; boleh dibootout setelah job baru stabil. `com.niumination.9router-watch` boleh mati (cuma cache).
- Model 400 di GitHub Copilot = model tidak ada di free tier, biarkan (provider masih berguna, ada yang OK).
- `big-pickle`/`hy3-free` **tidak ada di 9router** — lewat opencode-zen langsung (cron model).
- 9router pakai `NINE_ROUTER_API_KEY` (env passthrough di config Hermes).
- DB sqlite: `~/.9router/db/data.sqlite` (providerConnections, usageHistory).
- **Katalog 9router FLAPPING.** Diukur 11 Okt 2026: total bergerak `168 ↔ 126` dalam hitungan detik —
  satu provider (pixz, 83 model) keluar-masuk agregat saat upstream-nya error lalu pulih, padahal
  endpoint provider itu sendiri stabil (diuji langsung: 83 konsisten). **Jangan ambil keputusan dari satu
  sampel katalog.** Untuk skrip otomatis, baca 2-3x dengan jeda dan hanya bertindak kalau dua bacaan
  berturut-turut sama; kalau masih bergerak, lewati run itu. Tanpa ini, job periodik akan menulis ulang
  config dan mengirim notifikasi tiap kali katalog bergoyang.
- **Jangan verifikasi dengan fetch ulang katalog setelah menulis.** Pada endpoint yang flapping, bacaan
  kedua bisa berbeda dari yang dipakai menulis dan menggagalkan job yang sebenarnya sehat
  (`config holds 126, expected 168`). Verifikasi byte di disk terhadap snapshot yang **sama**.
- **`--no-agent` memakai interpreter Hermes, tanpa PyYAML.** Skrip cron di `~/.hermes/scripts/` yang
  `import yaml` gagal dengan `ModuleNotFoundError` — bukan terlihat saat diuji manual dengan python3
  sistem. Pakai stdlib saja (`re`, `json`, `urllib`).
- **`models:` di config punya kerabat yang mirip:** ada dua `9router:` di `~/.hermes/config.yaml`
  (`providers.9router` dan `model_catalog.9router`). Parser yang mencari kemunculan pertama bisa menulis
  ke ruang yang salah — verifikasi parent key sebelum replace.
- Probe SSE: model yang balas `data: {...}` bukan "parse error". Parser yang tidak menangani SSE akan
  melaporkan model hidup sebagai gagal — baca respons mentah sebelum memvonis model mati.
- **`max_tokens` terlalu kecil → vonis mati yang salah.** Di bawah 16 sebagian model membalas 400 palsu;
  pada model reasoning angka 64 bisa habis seluruhnya untuk `reasoning_content` sehingga `content`
  kosong walau HTTP 200. Pakai `max_tokens >= 512` untuk model reasoning, lalu baca `reasoning_content`
  dan `finish_reason` sebelum memutuskan — `content` kosong bukan bukti model gagal.
- **Plist `com.niumination.9router-sync` PATH-nya TIDAK memuat `/sbin`** — lihat bagian "Otomasi bisa
  mati DIAM-DIAM" di atas untuk mekanisme lengkap dan pola `_hash_ids()` yang benar.
- **Cache katalog Hermes menunda efek disable provider.** `~/.hermes/provider_models_cache.json` (TTL 1 jam)
  didahulukan daripada `models:` di config, jadi picker masih menyajikan model provider yang baru dimatikan.
  Hapus entry `custom:http://localhost:20128/v1*` agar picker langsung bersih.
- **`models:` di `providers.<nama>` adalah FALLBACK, bukan pin.** Diverifikasi: saat cache hangat, picker
  tetap memakai hasil cache (141 model, termasuk 50 `pixz/*` yang sudah dimatikan) meski `models:` hanya
  berisi 85. `models:` dipakai saat cache dingin/kosong. Karena itu, setelah mengubah katalog, **invalidate
  cache** — jangan hanya mengedit `models:`.
- **Sinkronisasi models: → config bisa diotomatisasi** dengan `scripts/sync-models-to-config.py` (cron `--no-agent`). Script ini rewrite `models:` dengan parser string murni (tanpa PyYAML), invalidate cache katalog, dan verifikasi ulang dari disk. Uji dulu pada salinan /tmp sebelum deploy — config asli jangan pernah menjadi target uji.
- **Jangan menandai model mati lewat entry `{"id": {"disabled": true}}` di opencode.json.** Entry dengan hanya `disabled: true` menyembunyikan id dari `opencode models`; entry yang ingin aktif memakai shape standar (mirip backup `opencode.json.bak-9rsync-*`): `{"name": id, "modalities": {...}}`. Cek dengan hitungan entry disabled — harus 0 bila semua model live.
- **Cross-check daftar dead (`~/.hermes/9router-dead-models.json`) dengan live `/v1/models` sebelum menandai model dead.** File dead boleh basi (583/658 id di sana masih live). Setelah live ter-settled (dua bacaan sama), rebuild dead = live − dead.
- **Sumber script = repo, deployment = `~/.hermes/scripts/`.** Edit di `~/Desktop/Niumination/scripts/`
  (version-controlled), lalu `cp` ke `~/.hermes/scripts/` dan `diff -q` keduanya — cron mengeksekusi
  salinan di `~/.hermes/scripts/`, jadi mengedit yang di repo saja tidak mengubah perilaku job.
  Setelah patch, jalankan job sekali (`hermes cron run <id>`) dan baca artefaknya di
  `~/.hermes/cron/output/<id>/`.
- **Crash-loop setelah plist diperbaiki:** `launchctl unload/load` belum tentu menghentikan loop lama. Kalau `/tmp/9router.log` masih tumbuh atau `runs` naik, `launchctl bootout gui/$(id -u)/com.zbvela.9router`, bootout job lama `com.9router.autostart` jika masih terdaftar, lalu `launchctl load -w ~/Library/LaunchAgents/com.zbvela.9router.plist`. Jangan jalankan manual dengan `--tray` tanpa PTY; itu mengembalikan crash-loop. Reload dari dalam proses lain (gateway) sering diblokir — pakai Terminal terpisah.
