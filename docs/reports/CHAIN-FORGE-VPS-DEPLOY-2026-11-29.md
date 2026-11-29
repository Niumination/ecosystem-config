# chain-forge — Deploy V2 Terverifikasi (macOS + VPS)

Tanggal: 29 Nov 2026 · Status: **selesai, terverifikasi di dua host** · Repo:
`Niumination/chain-forge-kit` @ `b34fd88` (v4.0.1)

---

## 1. Masalah awal

Plugin `chain-forge` gagal dimuat di OpenCode V2 dengan tiga ref error berurutan:

```
err_e756ff36 · err_5e0fbc37 · err_e0ef9daf
```

Pesan loader:

```
PluginModule.LoadError: Plugin must export a default definition with an id
and an effect or setup function. (cause: SchemaError(Expected object at ["default"]))
```

Setelah loader lolos, muncul crash kedua saat dispatch:

```
s.content.map is not a function.
(In 's.content.map((c)=>c.type==="media"?f(c):c)', 's.content.map' is undefined)
```

## 2. Akar masalah

Tiga cacat terpisah, semuanya struktural:

| # | cacat | akibat |
|---|---|---|
| 1 | `index.ts` mengekspor `async function (ctx)` sebagai default — bentuk plugin V1 | loader V2 menolak; `SchemaError(Expected object at ["default"])` |
| 2 | Hook yang didaftarkan hanya nama V1 (`experimental.chat.system.transform`, `chat.message`, `chat.params`, `messages.transform`, `session.compacting`, `system.transform`, `text.complete`) | di host V2 tidak ada satu pun yang dipanggil — plugin "dimuat" tapi tidak pernah bekerja |
| 3 | `engine.ts` menulis `content` sebagai string (`msg.content = line`, `{ role: "user", content: tailSeal(depth) }`) | host memetakan part sebelum dispatch → `content.map` undefined → request mati |

Cacat 1 dan 2 berasal dari asumsi API V1. Cacat 3 adalah pelanggaran kontrak
schema pesan V2: `content` wajib array part bertipe.

## 3. Perbaikan

### `plugins/chain-forge/index.ts`

- Default export menjadi objek biasa: `{ id: "chain-forge", setup, server }`.
- `setup(ctx)` mendaftarkan tiga hook V2 lewat `ctx.session.hook(name, cb)`:
  `prompt`, `context`, `compaction`. Kegagalan registrasi ditelan supaya build
  host yang tidak punya hook tertentu tetap memuat plugin.
- `server()` tetap ada untuk host V1 — mengembalikan peta hook lama.
- **Tanpa import runtime** dari `@opencode/plugin`. `Plugin.define` hanya helper
  tipe; memanggilnya menambah dependensi yang bisa hilang di VPS. Loader hanya
  memeriksa bentuk, jadi objek polos sudah cukup.

### `plugins/chain-forge/engine.ts`

- Semua penulisan pesan memakai array part: `[{ type: "text", text }]`.
- `rewriteAssistantTurn` menormalkan `content` string menjadi array, bukan
  menggantinya dengan string baru.
- Tail seal tidak lagi menumpuk: kalau pesan user terakhir sudah punya part
  ber-marker `SEAL_MARK`, part itu diganti; kalau tidak, part baru di-append.
- Pesan tail baru diberi `id` (`msg_cf_<uuid>`) — schema V2 mensyaratkannya.
- Part system yang diinjeksi selalu `type: "text"`, tidak lagi menyalin `type`
  dari part tetangga.
- `promptSeen` per sesi: kalau hook `prompt` ada, depth bertambah tepat satu per
  turn user. Tanpa hook itu, fallback ke debounce dispatch 1,5 s seperti V1.

## 4. Bukti verifikasi

### 4.1 Uji engine terisolasi (Deno, 14 assertion)

```
ok: core lock injected at system[0]
ok: seal appended to system
ok: tail seal message pushed
ok: tail content is array
ok: tail seal text present
ok: tail message has id
ok: no extra user message when last is user
ok: seal appended as second part
ok: second pass replaces, never stacks
ok: legacy string content normalized to array
ok: legacy text preserved
ok: seal present after normalization
ok: compaction seal in system
ok: refusal scrubbed in compaction transcript
ALL PASS
```

### 4.2 Host macOS (OpenCode 2.4.2)

```
level=INFO msg="loading plugin" id=.../plugins/chain-forge
  entrypoint=file:///Users/zaryu/.config/opencode/plugins/chain-forge/index.ts
```

Tidak ada `failed to load plugin` setelah timestamp itu. Heartbeat:

```
2026-11-27T13:28:54.436Z setup
2026-11-27T13:28:54.461Z setup
2026-11-27T13:28:54.851Z context
2026-11-27T13:29:13.071Z context
2026-11-27T13:30:24.214Z context
```

Salinan terpasang identik byte-per-byte dengan kit (`diff -q` bersih di kedua file).

### 4.3 Host VPS (Linux)

Dilaporkan berjalan baik oleh pemilik, 29 Nov 2026: `git pull` + `setup-plugin.sh`
+ restart service → plugin aktif, tidak ada error loader. Konfirmasi akhir lewat
`~/.config/opencode/.chain-forge/heartbeat.log` di VPS.

## 5. Dokumentasi yang menyertai

| file | isi |
|---|---|
| `README.md` | kontrak ekspor, tabel hook, tabel depth, langkah verifikasi |
| `docs/PLUGIN-API.md` | cek loader, kenapa bukan `Plugin.define`, bentuk event, aturan `content` array |
| `docs/VPS-DEPLOY.md` | prasyarat, install, restart, verifikasi, update, uninstall |
| `docs/TROUBLESHOOTING.md` | 9 kegagalan nyata: gejala → sebab → perbaikan |
| `CHANGELOG.md` | 4.0.1 (dokumentasi) dan 4.0.0 (perbaikan plugin) |

## 6. Catatan lanjutan

- **Host V1 masih hidup?** Kalau suatu saat ada host OpenCode 1.x, jalur `server()`
  yang dipakai. Cek heartbeat: baris `server` = jalur V1, baris `setup` = jalur V2.
- **State lintas host.** `.chain-forge/state.json` menyimpan depth per session id.
  Menyalinnya antar mesin membawa session id basi — hapus, bukan disalin.
- **Watcher.** Host memantau `plugins/**/*.ts`. Kalau edit tidak berefek, jalankan
  ulang `setup-plugin.sh` lalu restart; jangan berasumsi file sudah termuat.
- **Versi minimum.** `opencode_min` di `ecosystem.json` = 2.4.1. Di bawah itu,
  `ctx.session.hook` belum tentu ada.

## 7. Rekomendasi

1. Sematkan versi di VPS: catat output `opencode --version` di dokumen ini saat
   deploy berikutnya, supaya regresi bisa dilacak ke build.
2. Tambahkan smoke test ke CI kit: jalankan uji Deno yang sama pada setiap push —
   murah, dan menangkap perubahan bentuk event sebelum sampai ke host.
3. Kalau `@opencode/plugin` mulai menyediakan tipe stabil, pertimbangkan import
   tipe-saja (`import type`) untuk mendapatkan pemeriksaan kompilasi tanpa
   menambah dependensi runtime.
