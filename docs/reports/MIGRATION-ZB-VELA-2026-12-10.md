# MIGRATION-ZB-VELA-2026-12-10

**Tipe:** Migrasi ekosistem · **Sumber:** VPS zb-vela (`100.77.18.39`, tailnet `tailec8707`) · **Target:** Mac `zhalls-macbook-pro` (`100.120.57.37`) · **Keputusan:** `D-2026-1210-01` (override sekali pakai freeze `D-1013-05`)
**Deadline sumber:** VPS zb-vela berakhir 17 Des 2026.

## Ringkasan
Seluruh ekosistem zb-vela (OMB, 9Router, Hermes composition, niudrive, DSH lama, voice gateway, yt-oauth helper, peta domain `*.abstract.biz.id`) dimigrasikan ke ekosistem Niumination di Mac sebelum VPS dimatikan. `dsh.niumination.id` (VPS terpisah) **tidak tersentuh**. Kaggle GPU tidak dipulihkan (akun banned 2 Des 2026). Netra/noVNC runtime sengaja tidak di-restorasi (kompetisi selesai).

## Status fase

| Fase | Isi | Status |
|---|---|---|
| F0 | Final-backup → niudrive (`zb-vela-final-backup`, system/MySQL/var/vault/manifests, checksum OK); cleanup repo tersinkron GitHub dihapus dari VPS | ✅ 9 Des 2026 |
| F1 | Snapshot paket P3–P7 → tar.gz GPG (`migration-pack-20261210.tar.gz.gpg`, 190 MB, sha256 `d41abbe6…ef dab`) → Taildrop ke Mac → **3 file diterima pemilik** | ✅ 10 Des 2026 |
| F2 | Dokumentasi & registry (DECISIONS, topology §4/§8, project-catalog, deployment-status, BACKLOG, ECOSYSTEM-STATUS) | ✅ 10 Des 2026 (commit `a20d33e`) |
| F3 | Restore runtime di Mac: OMB (STOP→tulis→START), 9Router DB + base_url localhost + context pin, Hermes merge config (jaga skill bank Mac, promosi via `promote-skills.py`), systemd→launchd, DSH lama, yt-oauth re-auth manual | 🟢 step 0–3 selesai 10 Des: kunci+ekstraksi (6 staging), 40 skill promosi (2 ditahan: `break-ui`/`website-builder` karena kebijakan glif), plugin 4 digabung, config Mac tidak ditimpa. **Step 2 OMB ARCHIVED/CONSOLIDATED**: `omb-consolidation.tar.gz` 189.095.311 B, sha256 `2312dac4b544c46b638af0a3746478722b38659d23ee4611bb7ec54cbe067a1c` (VPS & Mac cocok), gzip OK; isi omb-glue/omb-data-core/README; cache regenerable sengaja tidak diarsipkan; duplikat `p3-omb` 275 MB di Mac. Aplikasi OMB belum ada di Mac (data aman). **Step 3 9Router**: DB Mac lebih lengkap (30 vs 8 koneksi) sehingga tidak ditimpa; backup `.bak-20261210-step3` (10.772.480 B); 4 koneksi unik p5 dilampirkan (llm7 + 3 openai-compatible); Strata dinonaktifkan (domain Kaggle mati); OVH/Kilo base localhost:20271; `/v1/models` 200, 608 model unik, 34 koneksi (22 aktif). **Step 4 kredensial**: vault restore test 44 file/43 entri, 43/43 sha256 OK; p6 secrets dipasang di `~/zbmaus-vela-secrets` (34 file, 600) dan `~/.openmausbot-ombnew` (18 file, 600; bots/config dari p3-omb yang lebih baru, souls/env/credentials dari p6); `NINEROUTER_API_KEY` dipasang di `~/.hermes/.env` (1 baris, 600; backup `.bak-20261210-step4`); publik keyring p6 hanya kunci vault 549F yang sudah ada, kunci privat 5A841889 tidak diimpor; temp plaintext dihapus; `creds-tmp-copy` tidak dipasang. **Step 5 9Router**: launchd `com.zbvela.9router` aktif dan stabil (runs=1, tidak crash-loop) dengan wrapper `/usr/bin/script` (PTY) + `CI=1` agar 9router v0.5.131 tidak masuk mode tray mati; `/v1/models` 200, 608 model unik; scrub proxy 20271 tetap jalan (root 404 wajar). Chat completion butuh API key (401 wajar). **Voice gateway**: source diarsipkan 10 Des 2026 (58,4 MB; sha256 `fa8a1e1d…8985df`), tidak dijalankan; `.env` tidak ikut; restore di `ARCHIVED.md` |
| F4 | Cloudflare tunnel Mac: ingress replace-style + CNAME baru per hostname (jangan pinjam hostname hidup); Bot Fight Mode OFF | 🟡 partial 10 Des: tunnel `zb-mac`, OMB (8798) dan yt (8099) hidup, DNS `zbmaus`/`yt` dipindah; lihat `reports/ZB-VELA-F4-2026-12-10.md`. Niudrive/domain lain belum; F5 ⬜ |
| F5 | Go-live & dekomisi: dry-run restore (aturan besi #7), verifikasi endpoint 200/401, laporan GO-LIVE, VPS hidup sampai 15 Des (cron backup tetap), mati 17 Des | ⬜ |

## Isi paket F1 (staging 763 MB → arsip 190 MB)
- `p3-omb` 263M — `~/.openmausbot-ombnew`: JSON state (bots/config/routines 14 routine/webhooks/team-memory), `messages.db`, `runtime.db`, `bots/`
- `p4-hermes` 439M — `~/.hermes`: config.yaml, skills/, plugins/, cron/, memories/, profiles/, state.db, SOUL.md
- `p5-9router` 60M — `~/.9router`: db/ (data.sqlite + backup freemodels), runtime/, model-catalog*.json, auth/
- `p6-creds` 1,2M — creds-tmp-copy, zbmaus-vela-secrets, .gnupg (publik keyring)
- `p7-ytoauth` 120K — `/opt/yt-oauth` helper scripts
- `p1p2-docs` — inventaris sumber, MIGRATION-PLAN, ECOSYSTEM-STATUS VPS, GITHUB-REPOS, unit systemd (user + system)

## Gotcha tercatat (dari inventaris sumber)
- 9Router DB harus bind **localhost** di Mac (jangan Tailscale-bind); provider butuh base_url `localhost` + context_length pin.
- 8 YouTube refresh token invalid_grant sejak 2 Des — re-auth manual, jangan diskrip.
- Update tunnel = replace-style (kirim ingress lengkap + catch-all 404); noVNC WS butuh HTTP/1.1; wildcard cert CF hanya 1 level DNS.
- Voice gateway compose patch port + `DEFAULT_AGENT=omb` harus di-apply ulang.
- Bot Fight Mode harus OFF saat membuat record baru.

## Bukti verifikasi F0–F1
- Backup: `/tmp/zb-final-backup-report.txt` di VPS (arsip; checksum terverifikasi saat pembuatan).
- Paket: `sha256sum -c migration-pack-20261210.sha256` → OK di sumber; penerimaan di Mac dikonfirmasi pemilik (3 file di Downloads).
- Gate storage pra-F1: 4,9 GB bebas vs kebutuhan <1 GB → lolos.
- Taildrop probe: `tailscale file cp` test file sukses sebelum transfer utama.

## Langkah berikutnya
1. Pemilik menerapkan fase-2 pack manual di Mac (lihat README-URUTAN dalam pack).
2. Fase 3 restore di Mac (butuh SSH/terminal Mac; paket ekstrak: `gpg -d migration-pack-20261210.tar.gz.gpg | tar -xz -C ~/Migration`).
3. Fase 4 tunnel, Fase 5 go-live + dekomisi 17 Des.
