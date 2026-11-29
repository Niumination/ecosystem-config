# Rencana Pembersihan Lokal — Desktop/Niumination

Dibuat: 29 Nov 2026 · Status: **rencana, belum dieksekusi** · Owner: Afrizal Munthe
Cakupan: `~/Desktop/Niumination` (11 GB, 46 repo git) — sampah kerja, duplikat, dan
penghapusan clone lokal setelah isinya terbukti aman di GitHub.

> Aturan tunggal dokumen ini: **tidak ada yang dihapus sebelum terbukti ada di remote.**
> Setiap fase punya gerbang verifikasi. Kalau gerbang gagal, fase berhenti.

---

## 0. Ringkasan eksekutif

| kategori | ukuran | risiko hapus | aksi |
|---|---|---|---|
| Artefak build (`node_modules`, `venv`, `.next`) | ~3,7 GB | nol — bisa di-install ulang dari lockfile | hapus langsung |
| Backup duplikat (`.git-backup-*`, `*.bak`) | ~52 MB | rendah — salinan dari file yang masih ada | hapus setelah diff |
| Repo lokal yang sudah ter-push | ~5 GB | nol — GitHub adalah salinan otoritatif | hapus clone |
| Kerja belum ter-push | 5 repo | **tinggi** — ini satu-satunya salinan | push dulu |
| Data lokal tanpa remote (`archive/`, `.local-assets/`) | ~1,25 GB | **tinggi** — tidak ada di mana pun | arsipkan dulu |
| `vault/` (PII, gitignored) | 254 MB | **tinggi** — sengaja tidak di repo | jangan disentuh |

Target akhir: ~11 GB → **~1,5–2 GB** ruang kerja aktif, sisanya aman di GitHub atau
di arsip eksternal.

---

## 1. Inventaris terukur (29 Nov 2026)

```
11G   total
1.8G  apps/          1.7G  sites/        1.7G  services/
1.1G  labs/          1.0G  archive/      979M  presensi_rekon/
825M  sandbox/       764M  inactive-2026-10/   254M  vault/
224M  .local-assets/ 127M  mirai/         91M  dinas/
 55M  desktop/        52M  .git-backup-20260823-175257/
 51M  .git/           35M  brain/         33M  agents/
 30M  dotfiles/       17M  skills/       5.7M  docs/
```

46 repo git terdeteksi. Semua punya `origin` di GitHub **kecuali** yang disebut di §2.E.

---

## 2. Kategori temuan

### A. Artefak build — bisa dibuang, nol risiko

| path | ukuran |
|---|---|
| `sandbox/remotion-studio/node_modules` | 691 MB |
| `inactive-2026-10/niu-mission-control/apex-ui/node_modules` | 681 MB |
| `sites/niu-oss-dashboard/node_modules` | 650 MB |
| `services/sapa-ai/node_modules` | 510 MB |
| `sites/kelas/node_modules` | 489 MB |
| `apps/abstract-studio/project/reels-003-.../motion/node_modules` | 358 MB |
| `sandbox/ui-sdk/node_modules` | 83 MB |
| `inactive-2026-10/.../apex-ui/.next/standalone/node_modules` | 53 MB (duplikat install) |
| `services/niu-cast/venv` | 150 MB |
| `dinas/asn-admin/.venv` | 41 MB |
| `labs/mata-aihackfest-2026/mata/.venv` | 32 MB |
| **total** | **≈ 3,74 GB** |

Semua bisa dipulihkan dengan `npm ci` / `pnpm i` / `python -m venv` dari lockfile
yang sudah ada di repo. Kalau ada yang tidak punya lockfile, itu temuan tersendiri —
catat, jangan hapus dulu.

### B. Backup duplikat

| path | ukuran | isi |
|---|---|---|
| `.git-backup-20260823-175257/` | 52 MB | salinan `.git` root dari 23 Agu |
| `AGENTS.md.bak-20261014-141147` | 24 KB | versi lama AGENTS.md |
| `.gitleaks.toml.bak-20261014-142907` | — | versi lama gitleaks |
| `*.bak*`, `*.orig`, `*~` tersebar | 34 file | sisanya |

Aturan: hapus hanya kalau `diff` terhadap file hidup menunjukkan tidak ada informasi
yang hilang. Untuk `.git-backup`, cukup cek `git log --all` di backup vs repo hidup —
kalau commit di backup adalah subset, aman dihapus.

### C. Duplikat silang

- `inactive-2026-10/niu-mission-control/apex-ui/.next/standalone/node_modules` — install
  kedua di dalam artefak build. Hapus bersama `.next`.
- `sites/kelas/.next/node_modules`, `sites/kelas/.next/dev/node_modules` — 0 B, sisa
  install. Hapus.
- `docs/audit-2026-10-13/` adalah repo penuh di dalam root repo, terdaftar sebagai
  gitlink tapi **tidak ada di `.gitmodules`** → `git submodule status` fatal.
- `presensi_rekon/` (979 MB) adalah repo sendiri, tapi tidak masuk `.gitignore` root →
  muncul sebagai untracked di repo publik.

### D. Repo lokal yang sudah aman di GitHub — kandidat hapus

Semua baris di bawah ini `dirty:0` dan `ahead:0` terhadap upstream (dicek 29 Nov):

```
agents/profile          apps/abstract-studio    apps/ai-first-os
apps/kopi-aceh-app-android   apps/niu-dash      apps/niu-vermilion
apps/niumination-restore     apps/pi-app-studio-mata
desktop/didong-code     desktop/joy-connect-for-mac   desktop/x-downloader
docs/audit-2026-10-13   dotfiles/zaryu-terminal-dotfiles
labs/chain-forge-kit    labs/deepweb-ops        labs/edu-content
labs/eKinerja-AfrizalMunthe   labs/hermes-showreel-engine
labs/hypr-rust          labs/mata-aihackfest-2026    labs/maze-3d
labs/strata-kaggle      labs/watch-fit-ai       mirai
sandbox/aistudio-google sandbox/arena.ai        sandbox/niude
sandbox/niutui          sandbox/remotion-studio services/latticesend
services/niu-cast       services/sapa-ai        services/uacc
sites/audit-ti-at       sites/kelas             sites/landing-web-id
sites/niu-oss-dashboard sites/spatial-vision    sites/tedeo-kanban
tools/pdf-inspector
```

`inactive-2026-10/niu-mission-control` juga `ahead:0`, tapi masih dipakai sebagai
submodule root — hapus hanya kalau root repo juga pindah ke clone dangkal.

### E. Kerja belum ter-push — **BLOCKER**

| repo | kondisi | perbaikan |
|---|---|---|
| `wiki` | 3 commit di atas `origin/main` (`8a47544`, `2823219`, `426e2f1`) | `git push origin main` |
| `apps/kune-ya.com` | branch `main` ahead 1 (`5ed571c`); `pr-3` sudah sama dengan origin | `git push origin main` |
| `apps/pabrik-aplikasi-gas` | diverged 1/1: lokal `46022d6`, origin `4e46240` (PR #1 sudah merge) | `git fetch && git rebase origin/main` lalu push |
| `tools/ponytail` | 1 commit (`7c1b646`) di atas fork; remote `niumination` sudah ada | `git push niumination main` |
| `brain` | 1 file termodifikasi (`inbox/tab-stash-latest.md`) | commit atau discard, lalu push |
| `dinas/asn-admin` | untracked `output/surat-dinas/2026-11-25-permohonan-cuti/` — **berisi PII** | tambah ke `.gitignore` repo itu, jangan commit |
| `vault/_arsip-sensitif/cc-acehtengah-2026-09-21` | 5 branch; `hotfix/meeting-ready` ahead 1; 3 branch tidak ada di remote mana pun; remote `latest` menunjuk folder lokal, bukan GitHub | **jangan push ke GitHub** (PII). Arsipkan terenkripsi, atau push ke repo privat khusus arsip. |

Tanpa §2.E selesai, **jangan hapus clone apa pun**. Baris `vault/...` bukan blocker
untuk hapus-clone (foldernya memang tidak akan dihapus), tapi blocker untuk klaim
"semua branch aman".

### F. Data lokal tanpa remote — **jangan hapus**

| path | ukuran | catatan |
|---|---|---|
| `archive/` | 1,0 GB | tidak di-track root repo (`.gitignore` memblok subdirektorinya). Tiga repo di dalamnya **sudah** ter-push dan lolos gerbang: `archive/projects/niuterm`, `archive/projects/terax-ai`, `archive/backup/2026-06-27/JHermUSB-portable`. Sisanya (mayoritas 1 GB) tidak punya remote. |
| `.local-assets/` | 224 MB | aset pihak ketiga, lisensi belum diverifikasi — sengaja di-ignore |
| `vault/` | 254 MB | PII, sengaja di-ignore; berisi arsip repo sensitif dengan branch yang belum ada di remote |
| `.folder-icons/`, `logs/`, `.hermes/`, `.hermes-memory/` | <1 MB | runtime lokal |

`archive/` dan `.local-assets/` butuh keputusan pemilik: repo arsip privat baru,
atau disk eksternal. Sampai keputusan itu ada, keduanya tetap di tempat.

### G. Kebersihan repo

- `.gitmodules` punya 4 entri mati untuk `inactive-2026-09/*` — direktori sudah tidak ada,
  tidak ada di index. Hapus.
- Gitlink `docs/audit-2026-10-13` tidak punya mapping. Tambahkan.
- `.gitignore` root belum memuat `presensi_rekon/`.
- 1 `.DS_Store` di root; 34 file `*.bak*` tersebar.
- `.sync-log` (28 KB) dan `.9router-state.json` sudah di-ignore — biarkan.

---

## 3. Fase eksekusi

Urutannya tidak boleh dibalik: **push dulu, hapus belakangan.**

### Fase 0 — Amankan kerja yang belum ter-push (30 menit)

```bash
cd ~/Desktop/Niumination

# wiki
cd wiki && git push origin main && cd ..

# kune-ya.com
cd apps/kune-ya.com && git push origin main && cd ..

# pabrik-aplikasi-gas (diverged)
cd apps/pabrik-aplikasi-gas
git fetch origin && git rebase origin/main
git push origin main
cd ../..

# ponytail (fork — push ke remote sendiri)
cd tools/ponytail && git push niumination main && cd ../..

# brain
cd brain && git add -A && git commit -m "chore: sync inbox" && git push && cd ..

# asn-admin — jangan commit PII
cd dinas/asn-admin
printf '\n# output operasional berisi PII\noutput/\n' >> .gitignore
git add .gitignore && git commit -m "chore: ignore operational PII output" && git push
cd ../..
```

**Gerbang Fase 0:** `bash scripts/verify-repos-pushed.sh .` → semua `SAFE`.

### Fase 1 — Rapikan metadata repo (10 menit)

```bash
cd ~/Desktop/Niumination

# entri submodule mati
git config -f .gitmodules --remove-section submodule.inactive-Ultra
git config -f .gitmodules --remove-section submodule.inactive-niu-studio
git config -f .gitmodules --remove-section submodule.inactive-zen
git config -f .gitmodules --remove-section submodule.inactive-niumination-workspace

# mapping yang hilang
git submodule add --force https://github.com/Niumination/audit-2026-10-13.git docs/audit-2026-10-13

# presensi_rekon adalah repo sendiri
printf '\n# Repo sendiri (Niumination/presensi-rekon)\npresensi_rekon/\n' >> .gitignore

git add .gitmodules .gitignore
git commit -m "chore: fix submodule mapping, drop dead entries, ignore nested repo"
git push
```

Cek: `git submodule status` harus keluar tanpa `fatal`.

### Fase 2 — Buang artefak build (~3,7 GB, 5 menit)

```bash
cd ~/Desktop/Niumination

find . -name node_modules -type d -prune -not -path "./vault/*" -exec rm -rf {} +
find . -name .next -type d -prune -not -path "./vault/*" -exec rm -rf {} +
rm -rf services/niu-cast/venv dinas/asn-admin/.venv labs/mata-aihackfest-2026/mata/.venv
find . -name __pycache__ -type d -prune -exec rm -rf {} + 2>/dev/null
```

Sebelum eksekusi, pastikan tiap repo punya lockfile:

```bash
for d in $(find . -name package.json -maxdepth 4 -not -path "*/node_modules/*"); do
  dir=$(dirname "$d")
  ls "$dir"/{package-lock.json,pnpm-lock.yaml,yarn.lock} >/dev/null 2>&1 \
    || echo "TANPA LOCKFILE: $dir"
done
```

**Gerbang Fase 2:** tidak ada baris `TANPA LOCKFILE` untuk proyek yang masih aktif.

### Fase 3 — Putuskan nasib data lokal (butuh keputusan pemilik)

Pilihan untuk `archive/` (1,0 GB):

1. **Repo arsip privat baru** — `Niumination/archive-desk` (paling rapi, bisa di-clone
   ulang di mesin lain).
2. **Disk eksternal / NAS** — tidak menambah beban GitHub.
3. **Biarkan** — kalau masih sering dirujuk.

Pilihan untuk `.local-assets/` (224 MB): sama, tapi lisensi belum jelas → **jangan**
ke repo publik.

`vault/` tidak masuk fase ini. Backup terpisah, terenkripsi.

### Fase 4 — Hapus clone lokal yang sudah aman (~5 GB)

Hanya setelah Fase 0 lulus gerbang. Per repo:

```bash
# contoh satu repo
cd ~/Desktop/Niumination
git -C apps/abstract-studio bundle create /tmp/abstract-studio.bundle --all  # opsional
rm -rf apps/abstract-studio
```

Kalau ingin tetap bisa balik cepat tanpa clone dari GitHub, simpan bundle:

```bash
mkdir -p ~/Desktop/Niumination-backup/bundles
for d in $(cat /tmp/safe-repos.txt); do
  name=$(echo "$d" | tr '/' '-')
  git -C "$d" bundle create "$HOME/Desktop/Niumination-backup/bundles/$name.bundle" --all
done
```

Bundle berisi seluruh history dan branch — cukup untuk `git clone <file>.bundle`
kalau suatu saat repo GitHub hilang.

### Fase 5 — Verifikasi akhir dan catat

```bash
du -sh ~/Desktop/Niumination
bash scripts/verify-repos-pushed.sh .
git -C ~/Desktop/Niumination status --short
```

Catat hasilnya di `docs/reports/AKTIVITAS-EKOSISTEM-<tanggal>.md`.

---

## 4. Urutan aman — ringkas

```
Fase 0  push semua kerja          → gerbang: semua SAFE
Fase 1  rapikan .gitmodules/.gitignore → gerbang: submodule status bersih
Fase 2  hapus build artifacts      → gerbang: lockfile lengkap
Fase 3  putuskan archive/          → gerbang: keputusan pemilik
Fase 4  hapus clone lokal          → gerbang: bundle tersimpan (opsional)
Fase 5  verifikasi + catat
```

## 5. Rollback

| yang dihapus | cara pulih |
|---|---|
| `node_modules`, `venv`, `.next` | `npm ci` / `pnpm i` / `python -m venv` dari lockfile |
| clone repo | `git clone <origin>` — history penuh ada di GitHub |
| clone repo (kalau GitHub hilang) | `git clone ~/Desktop/Niumination-backup/bundles/<name>.bundle` |
| file `*.bak` | tidak perlu — isinya superset dari file hidup |
| `.git-backup-*` | `git log --all` di repo hidup sudah memuat commit-nya |

## 6. Yang tidak boleh disentuh

- `vault/` — PII, sengaja di luar git.
- `dinas/asn-admin/output/` — PII operasional.
- `~/.config/opencode/` — konfigurasi host, bukan bagian repo.
- `.local-assets/` sebelum lisensi diverifikasi.

## 7. Skrip gerbang

`scripts/verify-repos-pushed.sh` — mengiterasi setiap repo, memeriksa:

1. ada `origin`,
2. tidak ada perubahan tracked yang belum di-commit,
3. `HEAD` ada di salah satu remote branch,
4. setiap branch lokal punya upstream atau sudah ada di remote,
5. `origin` benar-benar merespons (satu pass paralel, 8 job).

Exit code 0 = semua aman untuk dihapus. Exit 1 = ada blocker, cetak daftarnya.

```bash
bash scripts/verify-repos-pushed.sh . --fix-hints   # ~35 detik, 48 repo
bash scripts/verify-repos-pushed.sh . --fast        # tanpa jaringan, cek lokal saja
```

### Hasil baseline 29 Nov 2026

```
safe: 49   blocked: 6
blocked: apps/kune-ya.com apps/pabrik-aplikasi-gas brain
         tools/ponytail vault/_arsip-sensitif/cc-acehtengah-2026-09-21 wiki
```

(48/7 sebelum root repo di-commit pada hari yang sama; root berubah SAFE setelah
`.gitignore`, `ecosystem.json`, dan dua laporan baru masuk commit `ef227f7`.)

`LOCAL-ONLY`: `archive` (campuran — 3 repo di dalamnya aman), `.local-assets`,
`logs`, `.folder-icons`, `.hermes`, `.hermes-memory`.

Setelah Fase 0 selesai, target: `safe: 54  blocked: 1` (sisanya hanya
`vault/_arsip-sensitif/...` yang memang tidak untuk GitHub).

Catatan teknis: skrip memakai `GIT_TERMINAL_PROMPT=0` dan
`ssh -o BatchMode=yes -o ConnectTimeout=8`, jadi repo SSH yang tidak punya key
gagal cepat alih-alih menggantung. Tanpa itu, satu host mati bisa menahan seluruh
gerbang.
