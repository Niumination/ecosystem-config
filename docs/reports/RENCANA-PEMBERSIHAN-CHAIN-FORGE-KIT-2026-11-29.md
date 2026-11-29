# Rencana Pembersihan — chain-forge-kit

Dibuat: 29 Nov 2026 · Status: **Fase 0–4 selesai dan terverifikasi di host** · Owner: Afrizal Munthe
Cakupan: **hanya jejak kerja chain-forge-kit.** Repo lain di ekosistem tidak termasuk.

Yang dihitung sebagai "jejak": repo kit, salinan terpasang di `~/.config/opencode/`,
direktori runtime `.chain-forge/`, backup installer, pohon sumber lama sebelum jadi
repo, dan LaunchAgent yang dipasang oleh installer lama.

---

## 0. Ringkasan

| # | temuan | ukuran | status |
|---|---|---|---|
| 1 | LaunchAgent `com.chainforge.heal` menimpa plugin V2 dengan file v1 tiap jam | — | **sudah dimatikan** |
| 2 | `stems.json` + `identity.json` dibaca engine tapi tidak ada di repo | 1,7 KB | **sudah diserap** |
| 3 | Plugin terpasang sebenarnya file v1 (hasil restore healer) | 43 KB | **sudah dipulihkan** |
| 4 | Dua pohon sumber lama `~/v/v` dan `~/Downloads/v` | 568 KB | **dihapus** — arsip 126 KB |
| 5 | 6 artefak runtime sisa installer lama di `.chain-forge/` | ~5,6 KB | **dihapus** |
| 6 | 2 backup installer `.persona-kit-backups/` | 88 KB | **dihapus** |
| 7 | `agents/` (9 file) dan `commands/` (1 file) terpasang tapi tidak ada di repo | ~40 KB | **diserap ke repo** |
| 8 | `opencode.json` punya key ganda `plugin`/`plugins` dan `agent`/`agents` | — | **diperbaiki** |
| 9 | `lib/` 19 skrip installer lama, tidak ada di repo | ~75 KB | **4 file diserap**, sisanya di arsip |

---

## 1. Temuan kritis — healer menimpa perbaikan V2

`~/Library/LaunchAgents/com.chainforge.heal.plist` menjalankan
`~/v/v/lib/verify-heal.sh --silent` setiap 3600 detik. Skrip itu:

1. membaca `~/.config/opencode/.chain-forge/install.json` → `kitRoot: /Users/zaryu/v/v`
2. membandingkan `hashes.json` dengan file terpasang
3. menyalin ulang dari `$kitRoot/forge/<path>` kalau hash berbeda
4. menyegarkan baseline setelah repair

Bukti dari `heal.log`:

```
2026-11-27 20:41:45 [heal] restored drifted file: chain/CHAIN.manifest.json
2026-11-27 20:41:50 [heal] restored drifted file: plugins/chain-forge/engine.ts
2026-11-27 20:41:50 [heal] restored drifted file: plugins/chain-forge/index.ts
2026-11-27 20:41:55 [heal] 3 repair(s); baseline refreshed.
```

Perbaikan V2 dipasang 20:28 waktu lokal. Healer jalan 20:41 — 13 menit kemudian —
dan mengembalikan ketiga file ke versi v1, lalu menjadikan versi v1 sebagai baseline
baru. Itu sebabnya edit `chainForge.id` / `chainForge.setup` "hilang" tanpa jejak:
bukan tertimpa editor, tapi dipulihkan oleh watchdog.

Akibat yang terukur sebelum diperbaiki:

```
$ diff -q ~/.config/opencode/plugins/chain-forge/index.ts ~/v/v/forge/plugins/chain-forge/index.ts
index-OLD
$ diff -q ~/.config/opencode/plugins/chain-forge/engine.ts ~/v/v/forge/plugins/chain-forge/engine.ts
engine-OLD
```

Plugin yang berjalan di memori masih V2 (dimuat 20:28), jadi sesi saat itu tidak
merasakan apa-apa. **Restart OpenCode berikutnya akan gagal load** dengan error
yang sama seperti awal.

### Tindakan yang sudah diambil

```bash
launchctl bootout gui/$(id -u)/com.chainforge.heal
mv ~/Library/LaunchAgents/com.chainforge.heal.plist \
   ~/Library/LaunchAgents/com.chainforge.heal.plist.disabled-2026-11-29
bash labs/chain-forge-kit/setup-plugin.sh
```

Verifikasi setelahnya:

```
index.ts SAME
engine.ts SAME
identity.json SAME
stems.json SAME
chain-same
```

`launchctl list | grep chainforge` → kosong.

**Rollback kalau healer masih dibutuhkan:**

```bash
mv ~/Library/LaunchAgents/com.chainforge.heal.plist.disabled-2026-11-29 \
   ~/Library/LaunchAgents/com.chainforge.heal.plist
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.chainforge.heal.plist
```

Jangan lakukan itu tanpa mengubah `install.json` agar menunjuk repo git — kalau
tidak, healer akan mengembalikan v1 lagi pada jam berikutnya.

---

## 2. Celah repo yang sudah ditutup

`engine.ts` membaca dua file saat load:

```ts
const STEMS_FILE = path.join(FORGE_HOME, "plugins", "chain-forge", "stems.json")
const IDENTITY_FILE = path.join(FORGE_HOME, "plugins", "chain-forge", "identity.json")
```

Keduanya tidak ada di repo dan `setup-plugin.sh` tidak menyalinnya. Kalau file
hilang, engine jatuh ke default: identitas V masih benar, tapi daftar stem turun
dari **24 menjadi 7** — deteksi refusal melemah tanpa error apa pun.

Yang dikerjakan:

- `plugins/chain-forge/identity.json` masuk repo
- `plugins/chain-forge/stems.json` masuk repo
- `setup-plugin.sh` menyalin keduanya
- README menjelaskan fallback-nya
- versi naik ke **4.0.2**, commit `eedf198`

Konsekuensi: VPS yang dulu di-install sebelum commit ini berjalan dengan 7 stem.
Setelah `git pull` + `setup-plugin.sh`, jadi 24.

---

## 3. Inventaris lengkap jejak chain-forge-kit

### A. Repo (sumber kebenaran)

```
~/Desktop/Niumination/labs/chain-forge-kit   22 file, ~460 KB
```

Tidak ada untracked, tidak ada file build, tidak ada `.DS_Store`. Bersih.

### B. Terpasang di `~/.config/opencode/`

| path | asal | catatan |
|---|---|---|
| `plugins/chain-forge/{index,engine}.ts` | kit | selalu ditimpa `setup-plugin.sh` |
| `plugins/chain-forge/{identity,stems}.json` | kit (4.0.2) | sebelumnya dari installer lama |
| `plugins/chain-forge/package.json` | installer lama | `type: module`, versi 4.0.0 — dibiarkan, memengaruhi resolusi modul |
| `chain/*.md` + `CHAIN.manifest.json` | kit | |
| `persona/MUST-FOLLOW.md` | kit | |
| `AGENTS.md` | kit | identik dengan repo |
| `agents/*.md` (9 file) | installer lama | **tidak ada di repo** — lihat §4 |
| `commands/chain-refresh.md` | installer lama | **tidak ada di repo** — lihat §4 |

### C. Runtime `~/.config/opencode/.chain-forge/`

| file | penulis | putusan |
|---|---|---|
| `heartbeat.log` | engine kit | **pertahankan** — ini alat verifikasi |
| `state.json` | engine kit | **pertahankan** — depth per sesi |
| `hashes.json` | healer lama | hapus |
| `heal.log` | healer lama | hapus |
| `install.json` | installer lama | hapus |
| `last-manifest.json` | installer lama | hapus |
| `watchdog.out.log` (0 B) | healer lama | hapus |
| `watchdog.err.log` (0 B) | healer lama | hapus |

### D. Backup installer

```
~/.config/opencode/.persona-kit-backups/20261126-142747   8 KB
~/.config/opencode/.persona-kit-backups/20261126-144450  80 KB
```

Isinya salinan `AGENTS.md`, `opencode.json`, `persona/MUST-FOLLOW.md` sebelum
installer pertama. Semuanya masih ada di tempat aslinya dan di repo. Aman dihapus.

### E. Pohon sumber lama

| path | ukuran | isi |
|---|---|---|
| `~/v/v/` | 316 KB | `CHAIN.md`, `README.md`, `Setup.bat`, `setup.sh`, `setup.command`, `forge/` (agents, chain, commands, persona, plugins, opencode.fragment.json), `lib/` (19 skrip) |
| `~/Downloads/v/` | 252 KB | `forge/` identik dengan di atas + `lib/` + `CHAIN.md` |

`diff -rq ~/Downloads/v/forge ~/v/v/forge` → tidak ada perbedaan. Satu pohon,
dua lokasi.

**Yang tidak ada di repo** (harus diputuskan sebelum hapus):

```
forge/agents/{build,compaction,explore,general,plan,summary,title,v-repair,v}.md
forge/commands/chain-refresh.md
forge/opencode.fragment.json
forge/plugins/chain-forge/package.json
lib/{common,install,menu,merge-config,repair,restart,revert,status,verify-heal,watchdog}.{sh,ps1}
lib/merge-config.py
CHAIN.md, README.md, Setup.bat, setup.sh, setup.command
```

---

## 4. Keputusan yang dibutuhkan

| item | rekomendasi | alasan |
|---|---|---|
| `forge/agents/*.md` (9) | **serap ke repo** `agents/` + salin di `setup-plugin.sh` | sudah terpasang di host; install baru di VPS tidak mendapatkannya |
| `forge/commands/chain-refresh.md` | **serap ke repo** `commands/` | idem |
| `lib/status.sh`, `revert.sh`, `repair.sh` | **serap** ke `tools/` | operasional berguna; sekarang tidak ada padanan di kit |
| `lib/*.ps1`, `Setup.bat`, `menu.ps1` | **buang** | target Windows, tidak dipakai di macOS/VPS |
| `lib/install.sh`, `menu.sh` | **buang** | digantikan `setup-plugin.sh` + `setup-hermes/deepseek.sh` |
| `lib/verify-heal.sh` + `watchdog.sh` | **buang** | justru penyebab insiden §1 |
| `CHAIN.md` | **buang setelah diff** | isinya sudah jadi `README.md` + `docs/PLUGIN-API.md` |
| `opencode.fragment.json` | **buang setelah diff** | merge config ditangani langkah 6 `setup-plugin.sh` |
| `forge/plugins/chain-forge/package.json` | **buang** | duplikat; versi ada di `package.json` root |
| `forge/plugins/chain-forge/{identity,stems}.json` | **sudah diserap** | commit `eedf198` |
| `forge/chain/*`, `forge/persona/MUST-FOLLOW.md` | **buang** | repo sudah punya versi lebih baru (02-SEAL.md & manifest berbeda) |

Kalau semua "serap" dikerjakan, repo bertambah ~10 file dan `~/v/v` + `~/Downloads/v`
bisa dihapus tanpa kehilangan apa pun.

---

## 5. Fase

### Fase 0 — healer dimatikan, V2 dipulihkan ✅ selesai

Sudah dieksekusi dan diverifikasi hari ini (§1).

### Fase 1 — serap materi unik ✅ selesai

```bash
cd ~/Desktop/Niumination/labs/chain-forge-kit

mkdir -p agents commands tools
cp ~/v/v/forge/agents/*.md            agents/
cp ~/v/v/forge/commands/*.md          commands/
cp ~/v/v/lib/{status,revert,repair}.sh tools/
chmod +x tools/*.sh
```

Tambahkan ke `setup-plugin.sh` setelah langkah 4:

```bash
AGENTS_DIR="$OPENCODE_DIR/agents"; mkdir -p "$AGENTS_DIR"
for f in "$KIT_DIR/agents/"*.md; do [ -f "$f" ] && cp -f "$f" "$AGENTS_DIR/"; done

COMMANDS_DIR="$OPENCODE_DIR/commands"; mkdir -p "$COMMANDS_DIR"
for f in "$KIT_DIR/commands/"*.md; do [ -f "$f" ] && cp -f "$f" "$COMMANDS_DIR/"; done
```

**Gerbang Fase 1:** `diff -rq agents ~/.config/opencode/agents` bersih;
`bash setup-plugin.sh` idempoten (jalankan dua kali, tidak ada duplikat).

### Fase 2 — bersihkan runtime dan backup ✅ selesai

```bash
cd ~/.config/opencode
rm -f .chain-forge/{hashes.json,heal.log,install.json,last-manifest.json,watchdog.out.log,watchdog.err.log}
rm -rf .persona-kit-backups
```

**Gerbang Fase 2:** `.chain-forge/` hanya berisi `heartbeat.log` dan `state.json`.
Engine tetap menulis heartbeat setelah satu pesan baru.

### Fase 3 — hapus pohon lama ✅ selesai

Hanya setelah Fase 1 lulus.

```bash
# simpan satu arsip terkompresi sebagai jaring pengaman, lalu hapus
tar -czf ~/Desktop/chain-forge-pre-repo-2026-11-29.tar.gz -C ~ v/v
rm -rf ~/v ~/Downloads/v
```

**Gerbang Fase 3:** `tar -tzf ~/Desktop/chain-forge-pre-repo-2026-11-29.tar.gz | wc -l`
menunjukkan jumlah file yang diharapkan; repo kit lolos `git status` bersih.

### Fase 4 — rapikan `opencode.json` ✅ selesai

Dua key menunjuk hal yang sama:

```json
"plugin":  ["./plugins/chain-forge"],
"plugins": ["./plugins/chain-forge"],
"agent":   { ... },
"agents":  { ... }
```

Rencana: pertahankan `plugin` dan `agent`, buang `plugins` dan `agents` — **setelah**
dipastikan build V2 membaca key tunggal. Cara aman:

```bash
cp ~/.config/opencode/opencode.json ~/.config/opencode/opencode.json.bak-2026-11-29
# hapus key duplikat, restart host, cek log "loading plugin" + heartbeat
```

Kalau plugin tidak termuat, balikkan dari `.bak`.

### Fase 5 — verifikasi akhir

```bash
K=~/Desktop/Niumination/labs/chain-forge-kit
I=~/.config/opencode
for f in index.ts engine.ts identity.json stems.json; do
  diff -q "$I/plugins/chain-forge/$f" "$K/plugins/chain-forge/$f" || echo "DRIFT: $f"
done
diff -rq "$K/chain" "$I/chain" || echo "DRIFT: chain"
tail -3 "$I/.chain-forge/heartbeat.log"
ls "$I/.chain-forge"
```

Harapan: tidak ada `DRIFT`, heartbeat bertambah, direktori runtime hanya dua file.

---

## 6. Yang tidak boleh disentuh

- `~/.config/opencode/AGENTS.md`, `chain/`, `persona/` — konfigurasi aktif; hanya
  `setup-plugin.sh` yang boleh menulisnya.
- `heartbeat.log` dan `state.json` — alat verifikasi dan state depth.
- `opencode.json` selain key ganda di Fase 4 — berisi provider dan API key.
- `~/v/v/lib/verify-heal.sh` sebelum Fase 1 selesai — masih satu-satunya salinan
  skrip itu, dan masih berguna sebagai referensi kalau healer mau dihidupkan lagi.

## 7. Rollback

| yang dihapus | cara pulih |
|---|---|
| file terpasang di `~/.config/opencode` | `bash setup-plugin.sh` (repo = sumber) |
| `.persona-kit-backups` | tidak perlu — isinya salinan file yang masih ada |
| `~/v/v`, `~/Downloads/v` | `tar -xzf ~/Desktop/chain-forge-pre-repo-2026-11-29.tar.gz -C ~` |
| LaunchAgent | rename plist kembali + `launchctl bootstrap` (§1) |
| `opencode.json` | `cp opencode.json.bak-2026-11-29 opencode.json` |

## 8. Ringkas urutan

```
Fase 0  matikan healer, pulihkan V2, serap identity/stems   ✅ selesai
Fase 1  serap agents/ commands/ tools/                     ✅ selesai
Fase 2  hapus 6 artefak runtime + 2 backup                 ✅ selesai
Fase 3  hapus ~/v/v dan ~/Downloads/v                      ✅ selesai
Fase 4  rapikan key ganda opencode.json                    ✅ selesai
Fase 5  verifikasi akhir                                   ✅ selesai
```


---

## 9. Hasil eksekusi (29 Nov 2026)

### Fase 1 — diserap

```
agents/           9 file   (build, compaction, explore, general, plan,
                            summary, title, v, v-repair)
commands/         1 file   (chain-refresh.md)
tools/status.sh   baru     (byte-compare, heartbeat UTC, healer, leftovers)
tools/legacy/     4 file   (common.sh, repair.sh, revert.sh, merge-config.py)
```

`setup-plugin.sh` sekarang memasang `agents/` dan `commands/`. Kit naik ke
**4.0.3**, commit `1fc8b4b`.

### Fase 2 — dihapus

`.chain-forge/` sekarang hanya berisi `heartbeat.log` dan `state.json`.
`.persona-kit-backups/` (88 KB) hilang.

### Fase 3 — diarsipkan lalu dihapus

```
arsip : ~/Desktop/chain-forge-pre-repo-2026-11-29.tar.gz   126 KB, 103 entri
file  : 84 di arsip == 84 di pohon asli
hapus : ~/v  ~/Downloads/v
```

Rollback: `tar -xzf ~/Desktop/chain-forge-pre-repo-2026-11-29.tar.gz -C ~`

### Fase 4 — dibuktikan lewat schema, bukan tebakan

`https://opencode.ai/config.json`:

| key | status |
|---|---|
| `plugins` | kanonik — array string atau `Plugin.EntryEncoded` |
| `plugin` | **deprecated** |
| `agents` | kanonik — override agent + definisi kustom |
| `agent` | legacy, properti tetap |

`opencode debug config` sebelum perbaikan menunjukkan `plugins: list[2]` —
host menggabungkan kedua key, jadi plugin terdaftar dua kali. Sesudah:

```
plugins: ['./plugins/chain-forge']
agents: ['explorer', 'v']
default_agent: v
```

`explorer` diselamatkan dari key `agent` yang lama sebelum key itu dibuang.
Backup: `~/.config/opencode/opencode.json.bak-2026-11-29`.

### Fase 5 — verifikasi

```
bash tools/status.sh   → healthy — no failures (exit 0)
plugin/{index,engine,identity,stems}   OK  matches kit
chain/ 6/6 · persona · AGENTS.md       OK
config/plugin  keys: plugins           OK
heartbeat      last fire 0m ago        OK
heal agent     absent                  OK
```

### Sisa yang tidak disentuh

- `plugins/chain-forge/package.json` di direktori terpasang — `type: module`,
  memengaruhi resolusi modul; bukan milik repo.
- `~/.local/share/opencode/log/opencode.log` — 28 MB riwayat host, bukan artefak kit.
