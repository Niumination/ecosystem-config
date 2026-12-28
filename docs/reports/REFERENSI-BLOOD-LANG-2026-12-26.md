# REFERENSI: Blood — bahasa pemrograman sistem (Anomaly)

> Disimpan 2026-12-26. Sumber awal: reel IG @codepolitan (25 Des 2026, share ENwIXTwqx) + verifikasi independen (repo, review pihak ketiga).

## Identitas
- Repo: `github.com/anomalyco/blood` — MIT, dibuat 2026-12-12, branch `dev`, website blood-lang.org
- Pencipta: Kit Langton (Anomaly, tim di balik OpenCode); diumumkan X 7 Nov 2026
- Status: **early pre-alpha** (v0.0.22 per 24 Des 2026; rilis 0.0.19-0.0.22 hanya 3 hari)
- Stars: 8,5K (24 Des) → 11,8K (26 Des) — #1 star-growth; PR luar belum diterima (bug report saja)

## Klaim teknis (SERTA-MERTA klaim vendor, belum benchmark netral)
- Memory-safe saat compile: ownership check, tanpa GC, tanpa anotasi lifetime, tanpa blok unsafe
- `bgrep` diklaim 2,37x lebih cepat dari ripgrep 14; WASM 25-27% lebih kecil dari Rust
- Compile inkremental: cek 1 baris di 3,6 juta LOC ~0,2 detik
- Effects terketik (fungsi deklarasi layanan & error), verifikasi bug otomatis bawaan, property-based + model checking
- Toolchain satu CLI: blood new/check/test/build/run/lint/bench + LSP
- Target: macOS 15+ arm64, Linux x64/arm64, Windows x64 (eksperimental), WASM, iOS/Android
- Native UI library (macOS/Linux/browser)

## Peringatan
- Kriptografi & TLS BELUM DIAUDIT — dilarang untuk sistem produksi/keamanan
- Benchmark 2,37x/0,2s/25-27% = angka server resmi, belum tereplikasi independen
- Target "rewrite software Anomaly ke Blood dalam 6 bulan" = aspirasi, bukan fakta

## Relevansi ekosistem
- Kandidat pantauan 2-3 bulan; uji sandbox VPS boleh (pre-alpha, bukan produksi)
- Relevan jika: kebutuhan CLI tooling cepat, eksperimen bahasa, atau tool anak-anaknya (bgrep dkk) matang
- Tidak relevan untuk: infra produksi (Agroclimate, satudata), kripto apa pun

## Tautan
- Repo: https://github.com/anomalyco/blood
- Situs: https://blood-lang.org
- Review hands-on: https://www.bitdoze.com/blood-programming-language
- HN: https://news.ycombinator.com/item?id=51013015
