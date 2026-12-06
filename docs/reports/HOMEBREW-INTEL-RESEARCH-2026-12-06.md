# Riset: Homebrew Intel x86_64 — Solusi & Opsi
Dibuat: 2026-12-06 · Mesin: macOS 26.7.1 Tahoe, x86_64 (Hackintosh)

## 1. Apa yang Terjadi

**Sep 2026:** Homebrew memindahkan Intel x86_64 ke **Tier 3**:
- Tidak ada lagi CI/build untuk bottle Intel
- `brew install`/`brew upgrade` fallback ke build from source (lambat, sering gagal)
- Install script `.pkg` hanya Apple Silicon sejak 7.0.0
- **Sep 2027:** Homebrew akan menghapus support Intel sepenuhnya (tidak bisa jalan lagi)

**Aug 28, 2026:** Intel CI runners Homebrew di-disable lebih awal dari rencana karena "catastrophic performance issues" — build 10x lebih lama, backlog besar.

**Dampak langsung untuk kita:**
- `mole` tidak bisa upgrade (butuh build Go from source)
- Setiap `brew upgrade` untuk formula yang berubah versi = compile
- 5,253 dari 8,662 formula homebrew-core masih punya bottle Intel (61%) — tapi hanya `sonoma` dan `:all`, bukan `tahoe`
- **Untuk macOS 26 Tahoe: 0 bottle x86_64 di homebrew-core**

## 2. Opsi Tersedia

### Opsi A: Intelbrew (REKOMENDASI UTAMA)
**Repo:** `d4rkwyng/intelbrew` · **Stars:** 8 · **Aktif sejak:** 19 Okt 2026

```bash
curl -fsSL https://intelbrew.sh | bash
```

| Aspek | Detail |
|---|---|
| Bagaimana | Fork `homebrew-core` + `brew` dengan bottle blocks x86_64 `sonoma` di GitHub Releases |
| Coverage | **656 bottle** per 4 Des 2026, ~30 formula baru/hari |
| Build pipeline | GitHub Actions di self-hosted Intel Sonoma VM (privat) |
| CPU requirement | Westmere (2010) ke atas — Hackintosh kita OK |
| Cara kerja | Set `HOMEBREW_CORE_GIT_REMOTE` ke fork intelbrew-core, `brew` biasa pakai bottle mereka |
| Cask | Opsional, ~620 MB download |
| Risk | Independent project, tidak afiliasi Homebrew. Bergantung 1 maintainer + VM builder |

**Kelebihan:**
- `brew install` dan `brew upgrade` kembali normal (pour bottle, bukan compile)
- 1 perintah install, tidak ubah workflow
- Coverage terus bertambah
- Test di 2019 Mac Pro + 2013 Mac Pro (SIP off) — cocok dengan profil kita

**Kekurangan:**
- Bottle tag `sonoma` bukan `tahoe` — bisa ada masalah ABI minor di macOS 26
- Project kecil, 1 maintainer
- Tidak menjamin semua formula yang kita pakai

---

### Opsi B: Bemly/tahoe (Lengkap untuk Tahoe)
**Repo:** `Bemly/homebrew-tahoe` · **Stars:** 5 · **Spesifik macOS 26 Tahoe**

```bash
brew tap bemly/tahoe
brew install bemly/tahoe/gh
brew install bemly/tahoe/node
brew install bemly/tahoe/opencode
```

| Aspek | Detail |
|---|---|
| Bagaimana | Prioritaskan upstream prebuilt amd64; compile sekali di `macos-26-intel` CI runner; distribute via GHCR |
| Formulae | `gh`, `node`, `opencode`, `ripgrep`, `fastfetch`, dll |
| Bottle tag | `tahoe` — match persis macOS 26 |
| Cask | Desktop app + input method via GitHub Releases |
| Requirement | `arch: :x86_64` + `macos: :tahoe` — menolak install di Apple Silicon |

**Kelebihan:**
- Bottle tag `tahoe` = persis sesuai OS kita
- Sudah ada `opencode` prebuilt (yang kita pakai)
- Cask untuk desktop app

**Kekurangan:**
- Coverage sempit (hanya beberapa formula)
- Bergantung `macos-26-intel` GitHub runner yang berakhir **Agustus 2027**
- 5 stars, 1 contributor utama
- Tidak cover `mole` atau `go` (yang kita butuhkan)

---

### Opsi C: MacPorts (Rekomendasi Resmi Homebrew)
**Website:** macports.org

```bash
sudo port install mole
sudo port selfupdate
```

| Aspek | Detail |
|---|---|
| Status | Masih support Intel x86_64, binary packages untuk semua macOS yang didukung |
| **Catatan kritis** | **Tahoe (macOS 26) builder BELUM ADA** — `brew doctor` sendiri mengakui ini |
| Migration tool | `bypazs/brew2port` — migrasi otomatis formula Homebrew → MacPorts |

**Kelebihan:**
- Resmi, maintainable, multi-maintainer
- 42,000+ port
- Tidak ada deadline removal

**Kekurangan:**
- **Tahoe x86_64 belum di-support** (build host tidak bisa jalan di Tahoe natively)
- Untuk macOS 26, tetap source build
- Workflow berbeda (`port install` bukan `brew install`)
- Migrasi penuh = kerja besar (seluruh `/usr/local/Cellar` → `/opt/local`)

---

### Opsi D: macos-intel/homebrew-tap (Komunitas)
```bash
brew tap macos-intel/tap
brew install macos-intel/tap/cmake
```
- 11 formula aktif per 24 Okt 2026 (cmake, gh, git, openssl@3, pkgconf + deps)
- Coverage masih sangat kecil
- Berguna sebagai pelengkap, bukan pengganti

---

### Opsi E: Manual Download (Quick Fix per-Tool)
Untuk tool spesifik yang tidak perlu upgrade rutin:
```bash
# Mole: unduh .dmg dari mole.fit / GitHub releases
# Node: unduh binary dari nodejs.org/dist/
# Go: unduh .pkg dari go.dev/dl/
```
- Tidak skalabel, tapi cepat untuk 1-2 tool
- Tidak ada depend chain management

---

### Opsi F: x86MacBrew (Lanjutan Independen)
**Repo:** `x86MacBrew/Homebrew-x86Mac`
- Komunitas fork, 1 maintainer
- Status: **beta source-build** — belum ada bottle
- Terlalu dini untuk produksi

## 3. Rekomendasi untuk Kasus Kita

**Kombinasi Intelbrew + Bemly/tahoe:**

```bash
# 1. Setup Intelbrew (foundation — bottle sonoma untuk 656 formula)
curl -fsSL https://intelbrew.sh | bash

# 2. Tambah Bemly/tahoe untuk Tahoe-specific (opencode, node, gh)
brew tap bemly/tahoe

# 3. Uninstall dari homebrew/core yang nama sama
# (hanya kalau bemly/tahoe sudah cover)

# 4. Verify
brew upgrade mole  # harus pour bottle, bukan build
```

**Untuk `mole` specifically:**
- Cek apakah intelbrew sudah cover `mole`: `brew info mole` setelah setup
- Kalau belum: unduh manual dari https://mole.fit atau GitHub releases
- Kalau tidak ada release terbaru: pakai 1.58.0 yang sudah jalan

**Untuk `jcode` tap:**
```bash
brew untap 1jehuang/jcode  # tidak terinstall, bersihin
```

## 4. Timeline Penting

| Tanggal | Event |
|---|---|
| 28 Aug 2026 | Intel CI runners Homebrew disabled |
| 13 Sep 2026 | Homebrew 7.0.0: Intel → Tier 3 resmi |
| Agu 2027 | GitHub `macos-26-intel` runner dihapus (Bemly/tahoe hilang) |
| **Sep 2027** | **Homebrew stop running di Intel** — harus sudah migrasi |

**Bottom line:** Kita punya ~9 bulan sebelum Homebrew mati di Intel. Setup Intelbrew sekarang = `brew upgrade` normal lagi. Setelah Sep 2027, pilihan hanya MacPorts (ketika Tahoe builder ready) atau Apple Silicon.

## 5. Bukti
- Homebrew release notes: https://brew.sh/2026/09/13/homebrew-7.0.0/
- Support Tiers: https://docs.brew.sh/Support-Tiers
- Discussion #7044 (Intel CI disabled): https://github.com/orgs/Homebrew/discussions/7044
- Intelbrew: https://github.com/d4rkwyng/intelbrew (656 bottles, 4 Des 2026)
- Bemly/tahoe: https://github.com/Bemly/homebrew-tahoe (Tahoe-specific, GHCR)
- Homebrew issue #301207 (bottles missing): https://github.com/homebrew/homebrew-core/issues/301207
- brew doctor `brew doctor` output: "macOS on Intel x86_64 — we do not provide support"
- Local: `brew --version` = 7.0.19, `uname -m` = x86_64, `sw_vers` = 26.7.1
