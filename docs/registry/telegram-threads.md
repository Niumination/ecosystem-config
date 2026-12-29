# Registry Thread Telegram — Niu-MissionControl

Group: `Niu-MissionControl` (`-1004204696417`) · platform: telegram · chat_type: group (forum topics)

Setiap thread = persona terisolasi. Sumber kebenaran: `~/.hermes/config.yaml` → `platforms.telegram` (`channel_overrides` + `extra.channel_prompts` + `extra.channel_skill_bindings`). Riwayat sesi di `~/.hermes/state.db` → tabel `sessions` (tabel `gateway_routing` tidak ada).

## Thread Topology — 2026-12-29 (live, 10 thread)

10 thread aktif via satu gateway Hermes. Model/provider diukur dari
`~/.hermes/config.yaml` → `platforms.telegram.channel_overrides`; jumlah pesan dari
`python3 scripts/telegram_threads.py`; skill binding dari
`platforms.telegram.extra.channel_skill_bindings` (thread tanpa binding tidak punya
entri). Jumlah pesan adalah snapshot 2026-12-29, bukan nilai tetap.

| Thread | Role | Model | Provider | MSgs | Skills Binding |
|--------|------|-------|----------|------|----------------|
| DM | Personal | — | — | — | — |
| `1` | General / Command Center | `muse/muse-spark-1.3` | 9router | 98 | — |
| `802` | Research | `muse/muse-spark-1.3` | 9router | 239 | — |
| `803` | Builder | `muse/muse-spark-1.3` | 9router | 13 | `ponytail`, `requesting-code-review`, `apk-reverse` |
| `804` | QA | `muse/muse-spark-1.3` | 9router | 21 | `code-audit` |
| `1172` | Kreator | `muse/muse-spark-1.3` | 9router | 146 | `ghost`, `humanizer`, `remotion-video`, `comfyui` |
| `7402` | Serbaguna | `muse/muse-spark-1.3` | 9router | 25 | — |
| `12595` | Cron & Otomasi | `muse/muse-spark-1.3` | 9router | 2 | — |
| `8853` | ASN | `muse/muse-ember-1.1` | 9router | 225 | `skp-e-kinerja`, `document-to-action-items`, `meeting-action-items`, `weekly-review-planning` |
| `12707` | Edu Content | `muse/muse-spark-1.3` | 9router | 0 | `document-content-pipeline`, `markitdown`, `remotion-video`, `ghost`, `humanizer` |
| `13902` | Orkestrator | `muse/muse-spark-1.3` | 9router | 458 | `subagent-driven-development`, `delegated-output-verification`, `kanban-ecosystem-management`, `telegram-router-orchestration` |

Kedua model pin di katalog 9router (125 model, ukuran 29 Des 2026). Tidak ada thread
yang memakai `nous`, `openrouter`, atau `huancheng`.

### Riwayat — snapshot 2026-10-05 (8 thread; tidak berlaku lagi)

| Thread | Role | Model | Provider | MSgs | Prompt | Skills Binding |
|--------|------|-------|----------|------|--------|----------------|
| DM | Personal | `opencode-combo` | 9router | ~100 | (default, none) | — |
| 1 | General / Command Center | `opencode-combo` | 9router | ~100 | ✅ Dispatch to 802/803/804/1172 | clarify, session_search, brainstorming, project-orientation |
| 802 | Research | `inclusionai/ling-3.0-flash-sante:free` | nous | ~240 | ✅ Research-focused | arxiv, blogwatcher, notebooklm, llm-wiki, youtube-content |
| 803 | Builder | `kr/deepseek-3.2` | 9router | ~15 | ✅ Coding-focused | ponytail, requesting-code-review, apk-reverse (10 Nov 2026) |
| 804 | QA | `nvidia/nemotron-3-super-120b-a12b:free` | openrouter | ~10 | ✅ Audit-focused | codebase-audit, verification, plan-compliance, redteam |
| 1172 | Kreator | `inclusionai/ling-3.0-flash-fin:free` | nous | ~146 | ✅ Content creation | ghost, humanizer, baoyu, claude-design, manim, hyperframes |
| 7402 | Serbaguna | `inclusionai/ling-3.0-flash-fin:free` | nous | ~3 | ✅ Flex-thread prompt (27 Sep 2026) | ❌ None |
| 12707 | Edu Content | `inclusionai/ling-3.0-flash-fin:free` | nous | 0 | ✅ Edu-content pipeline (4/4 bab) | document-content-pipeline, markitdown, remotion-video, ghost, humanizer |
| 8853 | ASN | `sensenova-6.8-flash-lite` | huancheng | ~357 | ✅ ASN/SPBE-focused | skp-e-kinerja + 3 builtin productivity (tanpa entri bank) |

## Flex-Thread Convention (NOT in channel_prompts)

**User treats threads as flexibly-assignable, not role-restricted.** When DM is busy, user works in any available thread on any repo. This is load balancing, not role-based routing. Thread `channel_prompts` document *primary* roles, but they are conventions, not enforcement.

This means:
- Working on `apps/PemdiAcehTengah` in DM main (#General) is valid — same as in thread 804 or 8853
- There is NO technical guard preventing cross-thread work — only documentation says "this is what thread 803 does"
- If enforcement becomes necessary in the future, it requires an external wrapper (`scripts/thread-scope-guard.sh`), not config.yaml

See skill `telegram-router-orchestration` → "Thread Topology" section for current issues and `up-eco` → "Phase 10: Thread Topology Audit" for automated detection.

## Cross-Thread Dispatch

MC OFF. Dispatch via `scripts/dispatch-to-thread.py`:

```bash
python3 scripts/dispatch-to-thread.py <thread_id> "<message>"
```

Token dari `~/.hermes/.env`. User baca hasil langsung dari thread atau forward ke DM. Bot API tidak bisa baca message bot sendiri di forum topic (terverifikasi: `getUpdates` 0, webhook kosong).

## Scripts

- `scripts/telegram_threads.py` — menampilkan status 10 thread dengan model, provider, message count, last activity
- `scripts/check-telegram-threads.sh` — ringkasan status untuk integrasi dengan `/up-eco`
- `scripts/dispatch-to-thread.py` — kirim pesan ke thread mana pun via Bot API (cross-thread dispatch)
- `scripts/rename-telegram-threads.py` — rename forum topics + set custom emoji icons via Bot API

## Thread aktif

| Thread | Persona | Model | Provider | Skill binding | Catatan |
|--------|---------|-------|----------|---------------|---------|
| `1` | General / Command Center | `muse/muse-spark-1.3` | 9router | — | pusat koordinasi; dispatch ke thread lain via `python3 scripts/dispatch-to-thread.py <thread_id> "<msg>"` |
| `802` | Research | `muse/muse-spark-1.3` | 9router | — | riset, sintesis, laporan. 5 Okt 2026: renamed + icon. 29 Des 2026: model dari `inclusionai/ling-3.0-flash-sante:free` (nous) → `muse/muse-spark-1.3` (9router) |
| `803` | Builder | `muse/muse-spark-1.3` | 9router | `ponytail`, `requesting-code-review`, `apk-reverse` | 3 Okt 2026: model diubah dari `meituan/longcat-2.0:free` (404) ke `kr/deepseek-3.2` via 9router. 5 Okt 2026: renamed + icon. 10 Nov 2026: + `apk-reverse`. 29 Des 2026: model → `muse/muse-spark-1.3` (9router) |
| `804` | QA | `muse/muse-spark-1.3` | 9router | `code-audit` | 3 Okt 2026: model diubah dari `deepseek/deepseek-v4-flash-0731:free` ke `nvidia/nemotron-3-super-120b-a12b:free`. 5 Okt 2026: renamed + icon. 29 Des 2026: model → `muse/muse-spark-1.3`; binding `codebase-audit` → `code-audit` (nama di config.yaml) |
| `1172` | Kreator | `muse/muse-spark-1.3` | 9router | `ghost`, `humanizer`, `remotion-video`, `comfyui` | 3 Okt 2026: model diubah dari `poolside/laguna-s-2.1:free` ke `inclusionai/ling-3.0-flash-fin:free`. 5 Okt 2026: renamed + icon. 29 Des 2026: model → `muse/muse-spark-1.3`; binding +`comfyui` |
| `7402` | Serbaguna | `muse/muse-spark-1.3` | 9router | — | 3 Okt 2026: model diubah dari `meituan/longcat-2.0:free` (404) ke `inclusionai/ling-3.0-flash-fin:free`; prompt flex-thread dipasang 27 Sep 2026. 5 Okt 2026: renamed + icon. 29 Des 2026: model → `muse/muse-spark-1.3` |
| **`12595`** | **Cron & Otomasi** | `muse/muse-spark-1.3` | **9router** | — | Thread khusus output cronjob. Dibuat 5 Okt 2026 untuk memisahkan cron output dari flex-thread 7402. Renamed + icon. 29 Des 2026: model → `muse/muse-spark-1.3` |
| `8853` | **ASN** | `muse/muse-ember-1.1` | 9router | `skp-e-kinerja`, `document-to-action-items`, `meeting-action-items`, `weekly-review-planning` | administrasi dinas, SKP/eKinerja, agenda rapat/tenggat. 11 Des 2026: model 9router `kr/deepseek-3.2`. 29 Des 2026: model → `muse/muse-ember-1.1` (9router); provider `huancheng` tidak dipakai thread mana pun |
| `12707` | **Edu Content** | `muse/muse-spark-1.3` | 9router | `document-content-pipeline`, `markitdown`, `remotion-video`, `ghost`, `humanizer` | Konten edukasi: PDF buku → web book interaktif bernarasi (adaptasi pipeline Papermorph). Dibuat 6 Okt 2026. Progress: 4/4 bab selesai (ch01-04, 1.5 MB site), deploy CF Pages pending. 29 Des 2026: model → `muse/muse-spark-1.3`; 0 pesan (belum pernah dipakai) |
| `13902` | **Orkestrator** | `muse/muse-spark-1.3` | 9router | `subagent-driven-development`, `delegated-output-verification`, `kanban-ecosystem-management`, `telegram-router-orchestration` | Koordinator ekosistem: pecah permintaan → pilih pelaksana → verifikasi hasil → lapor. Dibuat 7 Okt 2026. Prompt 2.403 char. 29 Des 2026: model → `muse/muse-spark-1.3`. **Catatan:** 4 skill binding-nya ambigu (lihat bagian Ambiguity di bawah) |

## Thread 13902 — Orkestrator

Dibuat 7 Okt 2026 atas permintaan pemilik untuk mengoordinasikan agent ekosistem.

- **Fokus:** memecah permintaan jadi penugasan, memilih pelaksana (subagent/thread), memverifikasi hasil (klaim pelaksana = self-report, bukan fakta), melaporkan dengan bukti. **Tidak** mengerjakan pekerjaan teknis sendiri.
- **Model:** `inclusionai/ling-3.0-flash-sante:free` (nous) — dipilih karena sudah terbukti produksi di thread 802. Probe 4/4 sukses dengan konten Bahasa Indonesia, isi respons berbeda-beda (449/1528/532/1902 byte), rata-rata 41-67 dtk/request. **Saat ini: `muse/muse-spark-1.3` @ 9router (29 Des 2026).**
- **Prompt:** 2.403 char, mengikuti pola rumah (persona + pelaksana tersedia + ATURAN VERIFIKASI + delegasi gagal diam-diam + disiplin model + ATURAN DOKUMEN + KREDENSIAL).
- **Verifikasi:** config parse ✅ · routing row ada ✅ · model jawab lewat gateway ✅ · persona aktif di thread ✅ (thread menjawab dengan mode operasi: turn-based, approval gate, bukti, delegasi).
- **Pemasangan:** `hermes config set` untuk model+provider (surgical, 2 baris), Python yaml round-trip untuk prompt+bindings (karena `channel_skill_bindings` = JSON string). Backup: `~/.hermes/config-backups/config.yaml.bak-orchestrator-20261008-013609`.

## ⚠️ Duplikat skill bank ↔ `~/.hermes` (snapshot 2026-10-05; angka diperbarui 29 Des 2026)

**Ditemukan 7 Okt 2026.** `skills.external_dirs` menunjuk `~/Desktop/Niumination/skills` (bank), tapi isi bank **juga** disalin ke `~/.hermes/skills`. Kedua salinan berada di **path relatif yang sama** → loader melihat 2 kandidat untuk setiap nama → menolak menebak.

```
bank skill    : 339 (manifest.json 2026-12-29T11:33Z; disk 340 termasuk .archive)
~/.hermes     : 554 (339 bank + 215 .archive)
nama sama     : 339 (md5 IDENTIK semua)
AMBIGU total  : 0 teramati — `hermes skills list` memuat 403 (18 hub + 52 builtin + 333 lokal), 0 disabled
```

**Status 29 Des 2026:** salinan ganda nama masih ada, tetapi loader tidak lagi gagal — 403 skill dimuat dan 0 disabled. Ambigusinya tidak lagi mengunci skill binding.

**Dampak ke skill binding thread — 12 dari 17 rusak** (situasi 7 Okt 2026; lihat catatan di bawah):

| Thread | Skill rusak |
|---|---|
| 1172 | `ghost`, `remotion-video` |
| 12707 | `document-content-pipeline`, `markitdown`, `remotion-video`, `ghost` |
| 13902 | `subagent-driven-development`, `delegated-output-verification`, `kanban-ecosystem-management`, `telegram-router-orchestration` |
| 803 | `requesting-code-review` (+ `ponytail` tidak ada — nama aslinya `ponytail-core`) |
| 804 | `codebase-audit` tidak ada |
| 8853 | `skp-e-kinerja` |

**Catatan 29 Des 2026:** binding thread diukur ulang dari `channel_skill_bindings` dan tidak lagi memakai nama yang rusak — 804 `code-audit`, 1172 +`comfyui`, 8853 `skp-e-kinerja`. Tabel di atas adalah snapshot 7 Okt 2026.

**Hint di error tidak bisa dipakai.** Pesan menyarankan "pass the full relative path" — tapi kedua salinan **sudah** berbagi path relatif yang sama, dan absolute path ditolak. Ini terdokumentasi di skill `skill-bank-mirror-integrity` (Rule 4) dengan 3 remedi, semua butuh approval pemilik karena menyentuh config.

**Konsekuensi tambahan:** `skill_manage` menolak patch skill yang ada dengan `read_before_write_required`, karena guard menuntut `skill_view` yang tidak bisa berhasil. Membuat skill baru tetap bisa.

## ⚠️ Dispatch lintas-thread TIDAK memicu turn

**Diverifikasi 7 Okt 2026.** `hermes send --to "telegram:<chat>:<thread>"` hanya menulis pesan **outbound** — gateway tidak memprosesnya sebagai inbound, jadi tidak ada turn yang berjalan di thread target.

Bukti: pesan bertambah 12→13, tapi yang tercatat adalah pesan kita sendiri dengan role `assistant`; `gateway.log` tidak mencatat inbound; tidak ada respons agent.

Ini konsisten dengan catatan registry: *"Bot API tidak bisa baca message bot sendiri di forum topic (terverifikasi: getUpdates 0, webhook kosong)."*

**Artinya untuk orkestrasi:** mengirim tugas ke thread lain **tidak** membuat thread itu bekerja. Yang benar-benar mengeksekusi: `delegate_task` (subagent, sinkron dalam sesi), `cronjob` (terjadwal), atau interaksi manual pemilik di thread target. Rancangan Orkestrator harus memakai `delegate_task` untuk pekerjaan yang harus benar-benar jalan.


## Thread 8853 — ASN / Admin Dinas

Dibuat 25 Sep 2026 atas permintaan pemilik untuk pekerjaan ASN (Pranata Komputer Diskominfo Aceh Tengah).

- **Fokus:** administrasi dinas harian (surat, dokumen, notulensi rapat), kinerja ASN (SKP/eKinerja: target, capaian, bukti), agenda dinas (rapat, tenggat, tugas), dukungan Pemdi/SPBE bila diminta
- **Model:** `huancheng/sensenova-6.8-flash-lite` — ditetapkan 27 Sep 2026 atas permintaan pemilik, **tanpa fallback** (fallback model di Hermes bersifat global, bukan per-thread, sehingga membangun fallback khusus untuk thread ini = modifikasi core framework). Sebelumnya `9router/opencode-combo` (teruji 8/8 stress test payload Bahasa Indonesia tema ASN, 25 Sep 2026) — note: runtime ternyata sudah lama berjalan di huancheng, jadi ini menambal drift config-vs-reality. **Saat ini: `muse/muse-ember-1.1` @ 9router (29 Des 2026); `huancheng` tidak dipakai thread mana pun.**
- **Prompt:** persona 3 blok mengikuti pola thread lain (persona + ATURAN DOKUMEN + KREDENSIAL), 2.019 char. **27 Sep 2026:** instruksi dispatch endpoint MC (`localhost:5200`) dihapus — MC bukan daemon persisten sehingga endpoint itu mati tiap sesi agent berakhir, menyebabkan delegasi lintas-thread mati diam-diam. Diganti cronjob dengan delivery `platform:chat_id` + verifikasi file output di `~/.hermes/cron/output/`, atau `delegate_task` untuk pengerjaan internal.
- **Pemasangan:** script `/tmp/pasang-thread-tls.py` (backup config otomatis + validasi parse + rollback). Konfig selesai 15:01 WIB, pesan konfirmasi terkirim ke thread (exit 0).

## Catatan

- **Model `:free` nous kadang dicabut tanpa peringatan.** Diverifikasi 25 Sep 2026: `meituan/longcat-2.0:free` → HTTP 404 ("no longer free"). **3 Okt 2026: thread 803 & 7402 sudah dimigrasi** — 803 → `kr/deepseek-3.2` (9router), 7402 → `inclusionai/ling-3.0-flash-fin:free` (nous). Tidak ada thread lagi yang memakai model 404.
- **Pembuatan topik forum** hanya bisa dari Telegram (`/newtopic`) — bot API butuh akses token yang tidak diberikan ke agent. Setelah topik ada, kirim 1 pesan agar gateway mendaftarkan routing-nya, baru config bisa dipasang.
- **`skp-e-kinerja` ada di skill bank Niumination + built-in Hermes** (MD5 identik, sinkron).
