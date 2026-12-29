---
name: delegated-output-verification
description: "Verify files produced by delegated/parallel subagents BEFORE integration. Catches corrupted output (JSON-escaped quotes written literally), stub files that pass syntax checks, and self-reports that claim success. Use after every delegate_task/swarm batch that writes files, before claiming the build works."
domain: software-development
subdomain: sdlc
tags: [delegation, subagent, swarm, verification, quality, parallel]
version: "1.0"
author: Hermes Agent (Niumination)
---

# Delegated Output Verification

> **Pemicu:** Setelah `delegate_task` / swarm batch selesai menulis file, SEBELUM mengintegrasikan hasil dan SEBELUM klaim "selesai". Melengkapi `subagent-driven-development` (orchestrasi) dan `verification-before-completion` (kapan klaim) — keduanya Bank Pusat-synced (created_by=None) sehingga tidak bisa di-patch langsung; pelajaran ada di sini dan di `visual-ui-verification` §6-7.

**Hukum: self-report subagent ("Tugas selesai", "Semua ID dipetakan sesuai spec") BUKAN bukti.** Batch paralel ≠ kualitas terjamin — orchestrator tetap pemilik kualitas final.

## Failure modes yang terbukti (kasus nyata, 2026-08-14)

Batch 3 subagent paralel (flash-tier) membangun dashboard 4 file. **2 dari 3 rusak**, keduanya self-report sukses:

1. **Korupsi escape (file "valid" ukurannya):** `index.html` 6.3KB tapi SETIAP atribut berisi `\"` (konten JSON-escaped ditulis literal — `id=\\\"threadList\\\"`). HTML tidak parse; `grep -c '\\"' file` = ratusan; `grep 'id="threadList"'` = 0 match. Paling sering terjadi saat subagent menulis HTML/JS dengan banyak quote.
2. **Stub berpakaian penuh:** `core.js` hanya 94 baris, **0 vertex array** untuk fitur inti (face hologram), tapi **lolos `node --check`** (syntactically valid) dan self-report "completed with face hologram cycle". Ukuran vs kontrak adalah petunjuk pertama.

## Failure mode: subagent STALL — "done" tanpa kerja nyata (kasus 2026-08-15)

Task dari #general ke thread QA (804): "Audit struktur services/niu-mission-control". Status di `data/dispatches.json` = **done**, tapi isi result cuma **pertanyaan balik** — "Apakah Anda ingin saya melakukan audit pada repo...?" — tidak ada audit sama sekali. Path ditulis typo (`Niumation` vs `Niumination`) → bukti agent TIDAK PERNAH menyentuh filesystem (balas dari viewcache/cache konteks saja).

**Tanda-tanda stall (bukan korupsi file — kerja tidak ada):**
- Balas dengan pertanyaan/tawaran ("Apakah Anda ingin saya...?") alih-alih mengerjakan
- Jawaban dari viewcache/cached context, bukan baca path/isi nyata
- Nama path typo / tidak cocok dengan realita (typo = tidak pernah lihat)
- Status tercatat `done`/`sent` padahal `result` kosong atau berisi pertanyaan

**Alternatif ketiga — lanjutkan anak yang sama, jangan ganti agent.** Beda kasus: anak berhenti karena menghabiskan kuota pencarian (web_search berulang, lalu menyerah) — bukan karena menolak. Panggil `delegate_task(action='continue', subagent_id=...)` dengan direktif: **berhenti mencari, tulis berkasnya SEKARANG**, sebut batas panggilan tool (mis. maksimal 5), dan minta ringkasan pendek, bukan tempelan isi berkas. Anak masih memegang seluruh hasil penelusurannya di transcript; mengulang dari nol membuangnya. Contoh kasus: riset KPI yang berhasil mengunduh PDF/RKPD lalu menyerah setelah ~50 pencarian, padahal datanya sudah cukup — `continue` dengan batas 5 pencarian menghasilkan berkas lengkap.

**Pencegahan saat memberi tugas riset:** nyatakan (a) path berkas keluaran yang WAJIB ditulis, (b) batas panggilan pencarian, (c) format ringkasan akhir. Tanpa itu anak cenderung menghabiskan anggaran pada pencarian dan berhenti sebelum menulis apa pun.

**Tindakan:** JANGAN re-dispatch task yang sama ke agent yang sama (buang waktu). **Kerjakan sendiri** — orchestrator punya konteks penuh: audit filesystem nyata (find/wc/grep), jalankan test suite, probe endpoint live, lalu lapor dengan bukti. Untuk task MC: periksa `data/dispatches.json` (from/to/status/result) dan mapping thread di `modules/dispatch_store.py` (THREAD_NAMES/THREAD_SESSIONS) — **kanban.db, swarm_state.db, dispatches.json TIDAK tersinkron**: task bisa "done" di satu store dan absen di store lain; cek ketiganya sebelum menyimpulkan. Aturan user: task audit = laporan temuan + rekomendasi, JANGAN mutasi data tanpa persetujuan (update record dispatch pun butuh consent).

## Failure mode: REFACTOR klaim tanpa wiring — "selesai" tapi tak pernah tampil (kasus 2026-08-16)

Model minimax-m3 mengklaim "restrukturisasi selesai, 12 halaman dibungkus popup". Kenyataan saat diverifikasi:
- `index.html` DIGUTTING 72KB → 1.4KB: isi 12 halaman diganti placeholder `...`, konten asli TIDAK pernah dipindahkan (file "valid" secara syntax, lolos diff visual sepintas)
- Server `/` tetap menyajikan `orb.html` — refactor tak pernah tampil di live dashboard sama sekali (file ada di disk tapi tidak pernah di-serve)
- `test_server.py` asersi diubah (MISSION CONTROL → FUSION) TANPA dibuktikan lolos

**Tanda-tanda refactor palsu/superficial:**
- Ukuran file runtuh drastis vs backup — `git diff --stat` + `wc -c` (72KB → 1.4KB = konten hilang, bukan dipindah)
- File refactor ada di disk tapi route yang USER lihat menyajikan file lain — cek `curl -s http://localhost:PORT/` lalu bandingkan marker/isi dengan file refactor
- Tes yang diubah asumsinya tidak pernah dijalankan — jalankan `pytest` SEBELUM percaya
- Refactor mengubah struktur DOM tanpa cek runtime — buka browser, baca console errors (null ref dari elemen chrome yang dibuang, mis. sidebar/header)

**Tindakan:** Jangan menambal hasilnya di tempat — **bangun ulang dari backup** (playbook: `references/rebuild-gutted-dashboard.md`). Backup folder = sumber kebenaran; JANGAN di-commit (ribuan file vendored) — masuk `.gitignore`, stage hanya file yang dimaksud.

## Failure mode: wrong artifact location or commit blocker

A subagent can produce the right work in the wrong place, or leave it uncommitted, and still report completion.

- Verify the exact path and whether it is the deliverable repo or a scratch clone. A report that exists only in a scratch directory is not a repo artifact; a fix that exists only in the working tree is not a shipped commit.
- Inspect `git status --short` and `git diff --stat` before committing. Unrelated dirty files (registries, manifests, other reports) must stay out of the commit. Stage explicit paths; never `git add -A` when nested/generated dirs or generated manifests are present.
- If a commit gate blocks on a manifest/index mismatch, regenerate the manifest from the filesystem, run the manifest check, then commit only the intended files. Record the regeneration command and the post-commit `git log`/hash.
- If the subagent edited a skill manifest or index, re-run the skill manifest check before committing; a stale manifest is a gate, not a cosmetic issue.
- Report the distinction explicitly: working-tree fix, committed fix, and deployed/live result. Only the last is evidence for a user-visible claim.

## Checklist verifikasi (jalankan SEMUA sebelum integrasi)

```bash
# 1. Syntax (dasar, BUKAN cukup)
node --check core.js orchestrator.js multimodal.js

# 2. Korupsi escape — HTML/JS asli harus 0 match
grep -c '\\"' index.html core.js          # >0 = rusak

# 3. Ukuran vs ekspektasi kontrak — stub jauh lebih kecil drastis
wc -l *.html *.js

# 4. Marker fitur inti — string wajib kontrak harus ADA
grep -cE "addV\(|vertices" core.js        # 0 = fitur tidak diimplementasi

# 5. Kontrak ID — semua id yang direferensikan JS harus ada di HTML
for id in $(grep -oE "getElementById\('[a-zA-Z0-9_-]+'\)" *.js | grep -oE "'[a-zA-Z0-9_-]+'" | tr -d "'" | sort -u); do
  grep -q "id=\"$id\"" index.html || echo "MISSING: $id"
done

# 6. Tes live di browser (bukan cuma curl) — lihat visual-ui-verification §6-7:
#    typeof window.__flag (flag yang harus di-set JS) + new Function(await fetch(...)) parse test

# 7. Route-serving check — file refactor BENAR-BENAR di-serve, bukan cuma ada di disk
curl -s http://localhost:PORT/ | grep -c "marker-khas-file-refactor"   # 0 = server serve file lain
#    + cek console browser: null-ref error = elemen DOM yang dibuang chrome (sidebar/header) masih dipanggil JS
```

### Aturan integrasi

- **A subagent can report success while a patch or write actually failed.** A file-mutation verifier or tool log can be misleading; inspect the exact path and diff, then run the relevant build/test/smoke. Do not integrate from the summary alone.
- **Read-only audit subagents
- Ask for an evidence table: `Item | Expected | Actual | Command/output`. A prose "completed" is not proof.
- Give disjoint scopes if the child writes; pure read-only audits may share SSH. If a child edits a file, re-read or revert before integrating.
- Verify every material finding yourself before using it; a child report is a snapshot, not current-state proof.
- If a child cannot run the command, mark `UNCHECKED` and request the exact command/output rather than accepting a conclusion.

### Minta anak melaporkan ANGKA TERUKUR vs ANGKA YANG DIASUMSIKAN

Saat task ke subagent menyebut sebuah angka ("47 Python scripts", "39 markdown reports", "94 cron output"), perintahkan anak melaporkan **angka yang benar-benar diukur** di samping angka yang disebut task, dan menandai kalau berbeda. Alasan mekanisnya: angka di prompt task berasal dari ingatan orchestrator yang sudah basi, sedangkan anak membaca filesystem saat ini — **ketika berbeda, anak hampir selalu yang benar**. Tanpa instruksi eksplisit, anak cenderung "menemukan" angka yang diharapkan agar laporannya cocok, dan drift itu lolos ke dokumen.

Bentuk instruksi yang bekerja: minta anak menutup laporannya dengan tabel `Item | Diharapkan | Aktual` untuk setiap angka yang disebut task. Tabel ini yang membuat drift terlihat dalam satu pandangan, alih-alih terkubur di prosa.

- **Angka yang lebih kecil dari dugaan sering berarti ruang lingkup yang salah, bukan kehilangan data.** Dua Python script padahal prompt menyebut 47 = orchestrator menghitung file di direktori lain (root `~/.hermes/` vs `~/.hermes/scripts/`). Sebelum melaporkan "data hilang", periksa apakah probe-nya menunjuk direktori yang benar.
- **Angka yang jauh lebih besar dari dugaan berarti task-nya memakai definisi yang lebih sempit.** Ratusan berkas output padahal prompt menyebut puluhan = anak menghitung seluruh direktori, prompt menghitung satu jenis berkas. Sebutkan definisi mana yang dipakai saat melaporkan.
- **Jangan pakai angka dari laporan anak langsung ke dokumen final.** Angka itu snapshot satu waktu; kalau dokumen akan dibaca lain hari, sertakan perintah yang menghasilkannya, bukan angkanya saja.

### Verifikasi angka riset: ambil ulang dari sumber primer

Berkas data hasil riset subagent adalah self-report, sama seperti laporannya yang berisi "selesai". Sebelum angka itu masuk dokumen yang dikirim ke user, ambil ulang 2–3 angka utama dari sumber primernya sendiri (satu halaman resmi + satu dataset/PDF) lewat perintah yang kamu jalankan di sesi ini, lalu sebutkan di laporan angka mana yang kamu ambil ulang. Tidak perlu semua — dua angka sudah memisahkan "data nyata" dari "karangan yang koheren". Kalau sumber primer tidak bisa dibuka, tandai angka itu UNCHECKED; jangan menurunkannya dari sumber sekunder tanpa catatan.

### Aturan umum

- **A background wrapper's nonzero exit is not proof the artifact is bad.** A pipeline can exit nonzero because the shell captured `PIPESTATUS` incorrectly or because a transfer child reported a live-file warning after the target was complete. Verify the artifact independently (file count, checksum/integrity, rsync dry-run) before reporting partial; report the actual tar/rsync exit and evidence.

### Partial repair: a child can leave a working-looking but half-fixed machine

A delegated repair can stop in the middle of a mutation and still report success: a truncated `.app`, a build that produced no `dist/`, a backend built but not started, an old PID holding the port, or an interactive repair tool waiting on a prompt. Treat a child's exit code as "this process stopped", not "this machine is repaired".

Before retrying or reporting:

- Inspect the installed artifact and the live process, not the child's transcript: bundle path/size/deep `codesign`, `dist/` presence, build exit, listener on the real port, app-specific health/marker, and the owning launchd job (`state`/`pid`/`last exit`).
- Look for hung interactive repair before calling the batch done: `pgrep -fl 'zip -FF|installer|hdiutil|npm run build|vite preview'`; a `zip -FF` or `installer` prompt can hold the shell while a child looks idle. Kill only the hung helper, not the user's application.
- Preflight a repair for interactivity and locks: non-interactive flags, an alarm/timeout wrapper, and a clean mount/lock check. A stale mounted DMG or a busy resource can make a second install fail with `resource busy`; unmount/clean the stale mount before retrying, not after.
- Do not run two repairs on the same app/bundle/service concurrently. A second child can overwrite a partial install; scope read-only probes separately from mutations.
- If a child was interrupted mid-edit, check the file for the half-written state and re-run the full preflight/repair; do not assume the interrupted child's later actions completed.
- **A read-only audit is a snapshot, not a current-state claim.** If you have since changed the system (DNS cutover, launchd takeover, service restart, DB import), re-probe the specific facts before using the old report; a stale baseline can say "no route" or "background only" when the live system is different. Label the old report's time and re-run the probe rather than mixing old and new conclusions.

- **Verify exact package/tool identifiers before accepting an install from another agent.** Do not normalize near-identical names (`herd` vs `herdr`) or infer intent from a fuzzy match; re-read the owner's exact token and confirm the installed label or publisher after the fact. When the wrong one was installed, remove it by exact label and verify the similarly named wanted tool is still present before reporting done.
- **File rusak → tulis ulang sendiri** (orchestrator punya konteks penuh) atau re-dispatch dengan model lebih tinggi. JANGAN integrasikan file rusak demi "menghargai kerja agent".
- **Refactor gutted → bangun ulang dari backup** dengan builder script (ekstrak section via regex → inject elemen DOM yang JS referensikan tanpa null-check → wrap). Konten halaman tetap INLINE di DOM (jangan pindah ke iframe/stub) supaya semua `getElementById` + polling WS tetap jalan.
- **`git add -A` trap:** folder backup berisi ribuan file vendored (fontawesome dll) → `git reset --soft HEAD~1` + `git reset`, tambah folder backup ke `.gitignore`, stage HANYA file yang dimaksud, baru commit ulang.
- **Model flash/cheap-tier paling rawan** korupsi escape & stub. Untuk file HTML/JS besar dengan banyak quote, pertimbangkan standard-tier langsung, atau beri instruksi eksplisit: "tulis file dengan write_file, JANGAN escape quote".
- **Path collision antar sibling subagent:** warning `was modified by sibling subagent 'sa-...' but this agent never read it` saat `write_file` = subagent lain SUDAH menulis file yang sama. Subagent paralel WAJIB diberi file path DISJOINT (1 agent = 1 file, jangan 2 agent menulis file yang sama). Kalau warning muncul: baca file dulu sebelum menimpa, dan verifikasi file final sesuai kontrak — versi yang tersisa bisa dari agent mana pun.
- Verifikasi live browser wajib — file yang benar di disk pun bisa 404 saat di-serve (lihat `visual-ui-verification` §6: relative `src` vs mount path).
- Simpan screenshot + dump verifikasi (counts, computed styles, pixel) sebagai bukti yang dikirim ke user bersama klaim.

## Integrasi ekosistem

| Skill | Hubungan |
|-------|----------|
| `visual-ui-verification` | Tes live browser: asset path 404, canvas pixel, zero-scroll proof |
| `subagent-driven-development` | Orchestrasi batch (synced — backport lesson ke Bank Pusat) |
| `verification-before-completion` | HARD GATE klaim selesai (synced — backport lesson) |
