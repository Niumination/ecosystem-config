# REFERENSI: Lemo-Opuscar (lemomo-ai/lemo-opuscar)

**Tanggal pelajari:** 1 Januari 2027
**Sumber:** https://github.com/lemomo-ai/lemo-opuscar (33.755★, 4.460 forks, dibuat 2026-09-26)
**Status:** referensi pasif — BELUM diadopsi, menunggu keputusan owner.

## Apa ini
Toolbox **99 gaya film** (15 kategori) untuk coding agent. Setiap gaya = prompt gaya
(`STYLE.md`) + film demo yang dibuat **sepenuhnya dengan kode** (tanpa model video,
tanpa stock footage). Dibuat oleh Lemomo (@lemomo_ai), di-audit dengan Claude Fable 5.2.

Kategori: Edit & Documentary · Painting & Illustration · Sketch & Board ·
Traditional Crafts · Print & Printmaking · Graphic & Type · Line Diagrams ·
Cartoons · Games · Film & Tape · Screens & Interfaces · Light & Lines ·
3D & Miniature · Instruments & Evidence · Data & Maps.

## Arsitektur (3 dokumen inti yang dibaca agent)
- `DIRECTOR.md` — penyutradaraan: brief → benchmark → story (one subject/goal/turn,
  hook 3 detik) → treatment → prove the look → sound → rhythm → camera → performance
  → review loop → deliver (mp4, poster, srt, TREATMENT, CREDITS, build.sh).
- `TECHNIQUE.md` — pipeline: timeline tunggal → picture (headless Chrome render
  frame-by-frame via `render(t)` deterministik) + voice (TTS) + music (samples +
  sintesis) + sound (foley prosedural) + subtitles → mix loudnorm −14 LUFS.
- `styles/<slug>/STYLE.md` — identitas visual+soundscape tiap gaya.

## Pipeline teknis (ringkas)
```
timeline (single source of truth)
 ├─ picture: web page render(t) → headless Chrome → video.mp4 (24 fps default)
 ├─ voice:   TTS per line (Kokoro offline EN / edge-tts ZH) → ASR check → word timings
 ├─ music:   score dari timeline (sample library gratis + sintesis numpy) → stems
 ├─ sound:   foley prosedural di event times (window.EV)
 └─ subtitles: .srt + burned-in captions
mix → mux ffmpeg dua-pass loudnorm −14 LUFS → film.mp4
```
- **Deterministik**: tanpa `Date.now()`/`Math.random()` tanpa seed; frame bisa
  dirender acak. Ada `mulberry`/`hash` di `core/lib.js`.
- **Canvas 2D** untuk 2D, **three.js r170** untuk 3D (WebGL2, DOF+GTAO, render 2×
  downsample), shader post untuk efek (CRT, film damage, ink redraw).
- **Cue map dulu, animasi kemudian** (`timeline.js` → JSON → cuecheck 0 ms target).
- **Review loop**: contact sheet → frame strips 0.2s → loudness/blackdetect/whisper
  → nonton sekali full speed. Satu fix round, lalu deliver.

## Dependensi & biaya
- Node 20+, **ffmpeg 7+** (Ubuntu 24.04 bawaan 6.1 — perlu static build),
  Python 3.11+/uv. Install bertingkat: core ~350 MB, voice ~0.55 GB, music ~140 MB.
- 3 gaya butuh image generator eksternal (Codex CLI / tool image milik user):
  Manga Panels, Text Flash Cuts, Comic History Cartoon (ditandai ✦).
- Film 30–60 menit + token cukup per unit; >2–3 menit biaya naik berlipat.
- Lisensi: **non-komersial** (share/adapt OK, credit "Lemo-Opuscar by Lemomo (LemoLab)"
  + link repo + lisensi; film hasil karya user = milik user).

## Kecocokan dengan ekosistem (Niumination)
- **Sejalan** dengan pola "model proposes, deterministic code decides" (NOCA/ARTEX) —
  lemo-opuscar menerapkan prinsip yang sama ke produksi film.
- **Melengkapi** skill konten yang sudah ada: `content-produce`, `remotion-video`,
  `motion-cards`, `mg-styles` — 99 style preset siap pakai tinggal ganti cerita.
- **Jalur adopsi Hermes**: copy `plugin/skills/lemo-opuscar/` ke skills folder
  (README resmi mendukung "other agents"), atau pasung sebagai skill custom
  `film-code-style` di `~/.hermes/skills/content/`.
- Risiko: gaya dituning untuk Claude Opus 5.5 — model lain "may not reproduce
  styles well"; perlu uji coba sebelum janji ke klien.

## Keputusan yang ditunggu owner
1. Adopsi sebagai skill Hermes? (jalur: copy skill folder / clone repo ke
   `~/niumination/lemo-opuscar`)
2. Uji coba 1 film dulu (mis. gaya `caption-news` atau `watercolor` untuk konten
   aceh-tengah) sebelum adopsi penuh?
3. Untuk klien non-komersial: credit wajib — bagaimana penulisan creditnya?
