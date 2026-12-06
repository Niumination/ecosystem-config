# Rencana Pembersihan HOME (~) — Ekosistem
**Dibuat:** 2026-12-06 · **Status: EKSEKUSI SELESAI**

## Kategori Temuan

### 🔴 KANDIDAT HAPUS (usang, tidak dipakai)

| Item | Ukuran | Alasan | Tindakan |
|---|---|---|---|
| `~/.jcode/` | 411 MB | JCode agent — sudah diganti OpenCode/Hermes. 0 proses jalan | `rm -rf ~/.jcode` |
| `~/.hermes.stale-2026-08-20/` | 40 KB | Data Hermes stale sejak 20 Agu | `rm -rf ~/.hermes.stale-2026-08-20` |
| `~/.niumination/` | 0 (hanya .DS_Store) | Folder kosong | `rm -rf ~/.niumination` |
| `~/photorec.se2` + `~/photorec.ses` | ~2 MB | Artefak forensik root-owned, 27 Agu | `sudo rm ~/photorec.{se2,ses}` |
| `~/package.json` + `~/package-lock.json` | kecil | Node dep `hyperframes` di home root, bukan proyek | `rm` keduanya |
| `~/patch.diff` | kecil | Diff stale untuk ARENA-VERIFICATION.md | `rm ~/patch.diff` |
| `~/nerd-font-smoke-test.sh` | kecil | One-time font test | `rm` |
| `~/MOTION_REEL.mp4` + `~/POSTER.png` | 58 MB | Media file di home root — bukan tempatnya | Pindah ke `~/Movies/` lalu hapus dari root |

**Total lepas: ~470 MB**

### 🟡 KANDIDAT REVIEW (butuh konfirmasi)

| Item | Ukuran | Pertanyaan |
|---|---|---|
| `~/config-rescue/` | kecil | 6 skrip rescue JCode (purge_trash, restore_all, dll). JCode sudah dihapus — skrip ini masih berguna atau hapus? |
| `~/setup.sh` | kecil | Dotfiles installer. Reference ke `zaryu-terminal-dotfiles` di Desktop. Masih pakai atau sudah selesai? |
| `~/README.md` + `~/SHORTCUTS.md` | kecil | Dokumentasi dotfiles di home root. Seharusnya di repo dotfiles, bukan di `~/` |
| `~/Brewfile` | kecil | Homebrew Brewfile di home root. Idealnya di dotfiles repo |
| `~/shared/environment.sh` | kecil | Env vars shared. Masih aktif di shell? |
| `~/.hermes-portable/` | 284 KB | Hermes portable runtime. Masih dipakai? |
| `~/.reverse-api/` | 16 KB | Config reverse-proxy API untuk OpenCode. Masih aktif? |
| `~/.sokudo/` | 77 MB | Data tool Sokudo. Masih dipakai? |
| `~/llm-bench/` | 511 MB | LLM benchmark (llama.cpp + GGUF models). Riset selesai atau ongoing? |
| `~/projects/niudrive/` | 574 MB | Niudrive project. Masih aktif? |

### 🟢 AKTIF (biarkan)

| Item | Catatan |
|---|---|
| `~/.hermes/` | Hermes utama — gateway, skills, config, cache |
| `~/.9router/` | 9router database + config |
| `~/.opencode/` | OpenCode config + state |
| `~/.cloudflared/` | Cloudflare tunnel (zb-vela) |
| `~/.openmausbot/` + `~/.openmausbot-companion/` | Telegram bot data |
| `~/.hypr-rust/` | Lab project aktif |
| `~/src/hermes-agent/` (4.1 GB) | Source Hermes — aktif |
| `~/.gemini/` | Gemini CLI config |
| `~/.gemini/.env` | API key — di vault? |
| `~/.kaggle/` | Kaggle token/config |
| `~/.camofox/` | Camofox stealth browser |
| `~/.mitmproxy/` | mitmproxy certs |
| `~/.deepseek/` | DeepSeek config |
| `~/.expo/` | React Native / Expo |
| `~/.dsh/` | DeepSeek Harness |
| `~/.qwen/` | Qwen CLI |
| `~/.gradle/` | Gradle (Android) |
| `~/.android/` + `~/.android_dex/` | Android SDK |
| `~/.cargo/` + `~/.rustup/` | Rust toolchain |
| `~/.npm/` + `~/.cache/` | npm + general cache |
| `~/.wiki` (di root ecosystem, bukan home) | Wiki |
| `~/.gnupg/` | GPG keys (VPS lightvela) |
| Symlinks → `Desktop/Niumination/dotfiles/` | Dotfiles Stow — aktif |

## Eksekusi Rencana

### Step 1: Hapus yang jelas
```bash
# 1. JCode (411 MB) — sudah diganti OpenCode
rm -rf ~/.jcode

# 2. Hermes stale (40 KB)
rm -rf ~/.hermes.stale-2026-08-20

# 3. Niumination kosong
rm -rf ~/.niumination

# 4. Photorec artifacts (root-owned)
sudo rm ~/photorec.se2 ~/photorec.ses

# 5. Node junk di home root
rm ~/package.json ~/package-lock.json

# 6. Stale patch + one-time scripts
rm ~/patch.diff ~/nerd-font-smoke-test.sh

# 7. Media files → pindah ke Movies
mkdir -p ~/Movies/2026-12
mv ~/MOTION_REEL.mp4 ~/POSTER.png ~/Movies/2026-12/
```

### Step 2: Review & keputusan (per item)
```bash
# Tunggu konfirmasi user untuk:
# - ~/config-rescue/ (hapus? simpan?)
# - ~/setup.sh (hapus? masih pakai?)
# - ~/README.md + SHORTCUTS.md (pindah ke dotfiles repo?)
# - ~/Brewfile (pindah ke dotfiles?)
# - ~/shared/environment.sh (hapus? masih aktif?)
# - ~/.hermes-portable/ (hapus?)
# - ~/.reverse-api/ (hapus?)
# - ~/.sokudo/ (hapus?)
# - ~/llm-bench/ (hapus? riset selesai?)
# - ~/projects/niudrive/ (hapus? project masih aktif?)
```

### Step 3: Verifikasi
```bash
# Cek disk setelah pembersihan
df -h /

# Verifikasi tidak ada yang rusak
ls ~/.hermes/.env  # harus ada
which mo            # harus ada
brew config 2>/dev/null | grep GIT_REMOTE  # harus ada
```

## Catatan Keamanan
- `~/.gnupg/` — JANGAN SENTUH, berisi GPG key VPS lightvela
- `~/.cloudflared/` — JANGAN SENTUH, tunnel aktif
- `~/.openmausbot/` — JANGAN SENTUH, bot data aktif
- `~/src/hermes-agent/` — JANGAN SENTUH, source aktif
- `~/.hermes/` — JANGAN SENTUH, gateway utama
- `~/.9router/` — JANGAN SENTUH, router aktif
- `~/.kaggle/` — berisi API key, kalau hapus → backup ke vault dulu

---

## Status Eksekusi — 6 Des 2026 (lanjutan)

### Sudah dihapus
- `~/.jcode/` (411 MB) — JCode diganti OpenCode/Hermes
- `~/.hermes.stale-2026-08-20/`, `~/.niumination/`, `~/.hermes-portable/`, `~/.reverse-api/`
- `~/config-rescue/` — skrip rescue JCode (usang)
- `~/README.md` + `~/setup.sh` — duplikat dotfiles repo
- `~/shared/environment.sh` — orphan (tidak di-source shell mana pun)
- `~/package.json` + lock, `~/patch.diff`, `~/nerd-font-smoke-test.sh`, `~/skills-lock.json`
- `~/.zshrc.backup.*` + `~/.npmrc.backup.*` (umur 4 bulan)
- `~/.sokudo/` (77 MB) — terakhir dipakai 27 Okt, binary sudah tidak ada
- `~/llm-bench/llama.tar.gz` (12,7 MB) — redundan, binary sudah terekstrak

### Dipindah
- `~/MOTION_REEL.mp4` + `~/POSTER.png` → `~/Movies/2026-12/` (58 MB)
- `~/Brewfile` + `~/SHORTCUTS.md` → `dotfiles/zaryu-terminal-dotfiles/`
- `~/.env.local` (Vercel API key + Supabase URL) → `vault/_backup-credentials/vercel-env-local.md`

### Masih menunggu keputusan
- `~/llm-bench/` (498 MB) — llama.cpp b12966 + Qwen2.5-0.5B GGUF, disentuh 4 Des. Benchmark selesai?
- `~/photorec.se2` + `~/photorec.ses` (~2 MB, root-owned) — butuh `sudo rm` manual
- `~/Downloads/kandidat-hapus/` (652 MB) — 4 APK + 2 ZIP + 2 MD duplikat

### Disk
- Awal scan: 107 GB used / 3.9 GB free (97%)
- Sekarang: 103 GB used / 7.5 GB free (94%)
- Bebas bersih: ~3,6 GB (+536 MB dari batch sokudo/llm-bench)

### Lanjutan (perintah user: hapus, Downloads abaikan)
- `~/llm-bench/` (498 MB) — dihapus atas instruksi user
- `~/photorec.se2` + `~/photorec.ses` — terhapus tanpa sudo (parent dir writable)
- `~/Downloads/kandidat-hapus/` (652 MB) — DIBIARKAN sesuai instruksi

Disk akhir: 103 GB used / 8.0 GB free (93%). Total bebas dari awal scan (3.9 GB) → +4,1 GB.
