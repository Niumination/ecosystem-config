# Stitch Skills — Provenance

- **Upstream:** https://github.com/google-labs-code/stitch-skills (Google Labs)
- **Commit vendored:** `7a82e1b` (clone dangkal, 9 Des 2026)
- **License:** Apache-2.0 — salinan lengkap di `LICENSE` folder ini.
- **Isi:** 16 skill dari 3 plugin upstream — `stitch-design` (6), `stitch-build` (5), `stitch-utilities` (5), diratakan ke domain bank `stitch/`.
- **Modifikasi lokal:** hanya frontmatter dinormalisasi ke konvensi bank (`name` = nama folder; `version`, `author`, `source`, `tags`, `platforms` ditambah; nama upstream `stitch::*` dipertahankan sebagai `upstream_name`). Isi SKILL.md, scripts/, resources/, dan examples/ tidak diubah.

## Prasyarat (dari upstream)

Sebagian besar skill butuh **Stitch MCP server** (`https://stitch.googleapis.com/mcp`) + API key dari stitch.withgoogle.com (Settings → API Keys). Di mesin ini saat vendoring (9 Des 2026): MCP belum terdaftar di `~/.config/opencode/opencode.json` dan `STITCH_API_KEY` belum di-set — skill berbasis MCP baru berfungsi setelah keduanya dikonfigurasi. Skill `extract-design-md`, `design-md`, `taste-design`, `enhance-prompt`, dan `site-md` sebagian besar bekerja dari kode lokal.

## Audit script (9 Des 2026)

- `fetch-stitch.sh`: hanya HTTPS, menolak redirect untuk URL download Stitch agar API key tidak diteruskan lintas-host. Memakai `STITCH_API_KEY` dari environment.
- `upload_to_stitch.py`: mengirim berkas ke API Stitch lewat HTTPS dengan key dari arg/env.
- Scan pola berbahaya (`rm -rf`, `curl | sh`, `eval`, `exec`, `sudo`) pada semua script: bersih.
