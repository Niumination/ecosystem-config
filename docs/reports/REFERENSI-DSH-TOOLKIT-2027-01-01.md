# REFERENSI TAMBAHAN: DeepSeek Harness Toolkit + 99 Styles (file owner, 1 Jan 2027)

**Sumber:** dua file dari owner via Telegram (1 Jan 2027):
1. `99 Styles Short Films Toolkit with DeepSeek.pdf` — oleh **Azou** (toolkit gratis copy-paste)
2. `DeepSeek Harness Toolkit (Beginner to Pro).zip` — oleh **Azou**, berisi:
   - `DeepSeek Harness Toolkit (Beginner to Pro).pdf`
   - `create-desktop-pet.zip` (skill pack: SKILL.md + kit Cordis + 4 sample clips webm)
   Ekstrak kerja: `~/.hermes/cache/scratch/dsh-toolkit/`

**Status:** referensi pasif — belum diadopsi. Melengkapi
`REFERENSI-LEMO-OPUSCAR-2027-01-01.md` (satu keluarga: toolkit film untuk agent).

---

## File 1 — 99 Styles Short Films Toolkit with DeepSeek (PDF)
Panduan cepat memakai Lemo-Opuscar dari agent mana pun:
- **Tool**: lemo-opuscar (99 gaya/15 kategori) — gallery: lemomo-ai.github.io/lemo-opuscar
- **Install DSH (plugin)**: `github.com/baike9527/dsh-plugin-lemo-opuscar`
  → Add Plugin → paste link → restart → `@` di chat → pilih Lemo-Opuscar.
- **Install agent lain (skill)**: lempar link repo ke agent + bilang "Install the skill for me".
- **Rekomendasi model**: DeepSeek Flash terbaru, thinking effort **high/low** sesuai kompleksitas.
- **Pola prompt seragam**:
  `@[skill] Make a film in the [STYLE] style about [topic], use this script @[script] and this voiceover @[voiceover]`
- **Dua contoh**: Film #1 Tablet Sketch Explainer (DSH), Film #2 Vintage Engraving Collage (OpenCode — kuota DeepSeek Flash gratis harian).
- **Make a Style Yours**: tukar warna/logo/karakter → simpan → film berikutnya pakai gaya itu tanpa penjelasan ulang.

## File 2 — DeepSeek Harness Toolkit, Beginner to Pro (PDF)
Toolkitlvl demi lvl untuk **DSH** (DeepSeek Harness):
1. **Install & setup**: app desktop (deepseek.com/en/harness) atau web `npx @deepseek-ai/dsh web`; API key platform.deepseek.com; rekomendasi: model **DeepSeek V4.1 Flash**, thinking **High**, provider alternatif OpenRouter.
2. **Run gratis**: FreeLLMAPI (freellmapi.co) = satu key untuk model gratis Google/OpenRouter/Groq/NVIDIA; routing default Balanced = reliability 50% / speed 25% / intelligence 25%.
3. **Plugin & Creator mode**: `dsh-market` (plugin store), `dsh-context` (token/cost/cache/heatmap), `dsh-better-sidebar` (files/terminal/SCM/tasks/browser).
4. **Desktop Pet** (skill pack `create-desktop-pet`): input = 1 idle clip + 1 locomotion clip (+1 action opsional), wajib **transparan ber-alpha** (.webm VP9 / .mov HEVC); paket ships 4 sample clips (idle/walk/run/action.webm); hasil: pet di sudut layar, idle/walk/run, one-shot action, tidak memblokir klik. Pre-flight: ffmpeg+ffprobe, node, mint-auth-cookie.mjs (bukti app DSH jalan).
5. **Cinematic 3D Website**: portfolio "3D scroll" satu prompt (contoh gaya Lando Norris: typography besar, scroll-scrub hero, THREE PILLARS, WORK cards, finale CTA; ink-black + emerald accent + Lenis smooth scroll).
6. **Motion graphics**: install lemo-opuscar plugin (link baike9527) → prompt pola Film#1/#2.
7. **Clone Anything**: **REA** (`npx rea-agents@latest setup`, rea.tools) = reverse-engineer agent (inspect target → explain → rebuild lokal); **Craft Anything** (`github.com/Fanqi89/dsh-craft-anything` v0.7.1) = clone app dari screenshots jadi native desktop app.
8. **Auto video editing**: CreatorMotion (skillry.dev/zh/skills/bs-creatormotion) + **video-talkcraft** (`github.com/Vincentwei1021/video-talkcraft`) — dua-duanya sudah dikenal di ekosistem (video-talkcraft = upstream motion-cards kita).

## Kecocokan dengan ekosistem (Niumination)
- **Pelengkap langsung** dokumen Lemo-Opuscar: toolkit ini memberi **pola prompt siap pakai** + jalur instalasi untuk agent non-Claude (OpenCode dsb) — berguna saat Hermes/Mac/VPS baru jadi host film.
- **create-desktop-pet**: pola "skill + sample clips + verifikasi visual" sejalan dengan cara kita pasang skill; bisa jadi template untuk skill Hermes "desktop companion" kalau suatu saat perlu.
- **RE + Craft Anything**: cocok untuk alur `cleanroom-app-rebuild` kita (inspect → teardown → rebuild).
- Catatan lisensi: toolkit Azou = "Free Toolkit" copy-paste; tidak menyebut lisensi eksplisit di PDF — pakai sebagai referensi ide/prompt, bukan aset yang perlu credit (berbeda dengan lemo-opuscar yang lisensinya eksplisit non-komersial).
