# Riset: Ekosistem Terpusat lintas Perangkat — 10 Des 2026

**Status:** RISET + USULAN KEPUTUSAN — belum dieksekusi, menunggu keputusan pemilik.
**Sumber:** laporan Biome/Biosfer 26 Nov 2026 (+ audit mendalam), `D-2026-1210-01`, `infrastructure-topology.md`, kondisi live (A2A, cron, repo), skill `hermes-ecosystem-migration`.
**Batas:** dokumen ini tidak memuat kredensial; hanya nama host/port dan status.

## 1. Kebutuhan & definisi

Yang diminta: satu ekosistem yang terkelola dari pusat, menggabungkan hasil kerja dari
perangkat lain (zb-vela, lightvela, Cloudbaik, dan perangkat Mac lain), mengikuti prinsip
Biome/Biosfer dengan penyesuaian lanjutan, dan mengumpulkan seluruh hasil kerja ke
`ecosystem-config`.

Definisi operasional yang saya pakai:
- **Tersentral** = satu sumber kebenaran (SSOT) untuk *definisi* (skill, konfigurasi,
  kebijakan, registrasi, keputusan) dan satu titik kendali untuk *koordinasi* — bukan berarti
  satu mesin menjalankan semuanya.
- **Noda mandiri** = perangkat tetap punya runtime & kredensial lokal, tapi conform ke SSOT
  dan terpantau.
- **Dikelola** = ada manifest per perangkat, tabel routing, lifecycle tugas, dan deteksi
  drift — bukan sekadar salin file.

Yang **tidak** boleh dikorbankan: keamanan kredensial, ketahanan saat satu perangkat mati,
dan aturan besi (#1 approval, #5 freeze, #7 backup restore-tested, #9 satu perubahan per sesi).

## 2. Kondisi aktual (ukur 10 Des 2026)

| Lokasi | Peran | Layanan utama | Catatan |
|---|---|---|---|
| Mac `zhalls-macbook-pro` | pusat/kendali | Hermes gateway, OpenCode, 9router :20128, MIRAI :8800, A2A :9900 (butuh tailscale), Camofox :9377 | `~/Desktop/Niumination` = repo induk; skill bank & vault lokal |
| Lightvela `100.65.20.34` | node ringan/OMB | Hermes, OMB `maus.abstract.biz.id` (LIVE 200) | IP publik mati; akses via tailnet/tunnel |
| zb-vela `100.77.18.39` | node otomasi/DSH/OMB | Hermes, OMB, DSH, 9router, voice gateway, niudrive | **Dekomisi 17 Des 2026** — pindah ke Mac (F3–F5) |
| Cloudbaik `103.30.146.23` | node coding/DSH | OpenCode `oc.niumination.id`, DSH `dsh.niumination.id`, cloudflared | **tanpa Hermes** |

- Repos org `Niumination`: **189**.
- Cron Hermes: **25 job, semuanya paused** (jalur keluar `[SILENT]` belum aktif).
- A2A: kartu agen lightvela terjangkau (`https://lightvela.ai/`); kegagalan lama adalah kredensial
  model (403/404), bukan jaringan — jadi A2A *belum* terbukti untuk tugas nyata dengan token.
- Skill bank: manifest **326 skill / 1.540 file, 0 mismatch**.
- Artefak penyangga: `niumination-restore` (privat), `eco-guard`, vault (enkripsi),
  `brain`/`wiki`, thread orkestrator Telegram 13902.
- Freezeg D-1013-05: tidak menambah proyek/repo/cron baru tanpa menutup yang lama.

## 3. Pelajaran Biome/Biosfer (dan bagian yang harus diubah)

Riset 26 Nov menyarankan 7 lapis (L0 Core … L7 Surface), 3 repo kontrol, routing statis
(heavy→Mac, medium→CloudBaik, automation→zb-vela, notifikasi→lightvela, lightvela = light only),
lifecycle tugas, budget storage, dan field `blocker`/`cleanup`.

Yang **benar** dan dipakai: stratifikasi L0–L7 sebagai peta konsep; kelas beban node dengan
aturan hard; budget per node; lifecycle tugas; denylist sanitasi; kontrak agent sebagai manifest.

Yang **harus diubah** (bukti duplikat/usang):
1. **Tiga repo kontrol baru duplikat** `ecosystem-config` (registry/policy), `docs/` (notes/ADR),
   dan `niumination-restore` (backup). Jangan dibuat; petakan ke yang ada.
2. **Routing statis** berbasis angka lama berbahaya → ganti manifest + pengukuran hidup.
3. `lightvela = light only` tetap sah; `zb-vela` sudah tidak relevan setelah 17 Des.
4. CloudBaik **tanpa Hermes** → jangan dijadikan target jalur Hermes; target OpenCode/DSH saja.
5. A2A perlu uji tugas nyata dengan token sebelum jadi jalur routing resmi.
6. Lifecycle tugas memakai `BACKLOG.md` + thread 13902, bukan sistem baru.

## 4. Model alternatif

| Model | Isi | Konsistensi | Ketahanan | Keamanan | Beban ops | Cocok? |
|---|---|---|---|---|---|---|
| A. Monorepo total | semua proyek masuk `ecosystem-config` | tinggi | rendah (repo raksasa, biner/PII) | risiko tinggi | sangat tinggi | ❌ |
| B. SSOT + noda mandiri | definisi di repo pusat; perangkat conform & dipantau | tinggi | sedang–tinggi | baik (kredensial lokal) | sedang | ✅ |
| C. Mesh A2A peer | tanpa pusat; perangkat saling meminta | sedang | tinggi | sedang (auth antar-peer) | tinggi | ⚠️ |
| D. Hybrid hub + mesh | pusat untuk definisi/koordinasi, A2A untuk eksekusi | tinggi | tinggi | baik | sedang–tinggi | ✅ (rekomendasi) |
| E. Status quo | tiap perangkat sendiri | rendah | rendah | campur | rendah saat ini | ❌ (yang diinginkan) |

## 5. Rekomendasi: Model D — "SSOT pusat + noda mandiri + dispatch A2A"

**Inti:** `ecosystem-config` menjadi SSOT definisi; Mac menjadi *command center* (bukan satu-satunya
runtime); setiap perangkat punya manifest konform; tugas didispatch berdasarkan kebutuhan &
keadaan nyata; eksekusi lewat A2A bila tersedia, lewat SSH/CLI bila tidak; kredensial tetap lokal.

Prinsip:
1. SSOT untuk definisi; noda untuk praktik/kredensial/state.
2. Satu penulis per sumber daya (repo pemilik); tidak ada dua penulis.
3. Konform = pull declaratif (allowlist file), never overwrite rahasia lokal.
4. Routing berdasarkan manifest + kesehatan terukur, bukan teks lama.
5. Tugas punya ID, lifecycle, `blocker`, `cleanup` wajib untuk tugas penting.
6. Backup sah hanya setelah restore-test (aturan besi #7).
7. Tidak ada daemon baru tanpa jalur keluar `[SILENT]` (aturan #8).
8. Satu perubahan per sesi (#9).
9. Zero kredensial di repo publik/chat/dokumen.
10. Freeze tetap berlaku; repo baru hanya dengan override eksplisit.

Penyesuaian lanjutan dari Biome:
- Petakan L0–L7 ke aset yang ada (Core=AGENTS/DECISIONS; Genome=repo+niumination-restore;
  Control=registry/up-eco/BACKLOG; Organism=kontrak hermes/opencode/dsh/openmausbot;
  Habitat=manifest perangkat; Circulation=thread/A2A/webhook; Immune=vault/gate/restore;
  Surface=MIRAI/laporan).
- Tambah `docs/registry/devices.yaml` (manifest perangkat) dan `routing.yaml` (tabel routing
  berbasis kelas beban + fallback + aturan hard).
- Tambah template tugas dengan wajib `blocker`/`cleanup` dan lifecycle di BACKLOG/thread.
- Tambah kontrak agent (manifest) untuk `hermes`, `opencode`, `dsh`, `openmausbot`: kapabilitas,
  batas, auth, ketersediaan.
- Ukur budget/kesehatan sebelum routing (preflight), bukan dari dokumen.
- Gabungkan "hasil kerja" = laporan, keputusan, registry, skill, script, manifest → pusat;
  kode proyek tetap di repo masing-masing, saja terindeks (visibility, last work, status).

## 6. Skema data (usulan)

`devices.yaml`: `id, role, capabilities[hermes|opencode|dsh|omb|router], models, endpoints
(tailnet/pub/tunnel), resources{disk_free, ram}, hard_rules, blockers, cleanup, last_verified,
backup{status, restore_tested}, owner`.

`routing.yaml`: `task_class → device_class` + fallback + `max_concurrent` + `budget` + `hard_rules`.
Contoh: coding-medium → CloudBaik (OpenCode); otomasi/ringan → Lightvela; heavy/agentic → Mac;
notifikasi/relay → Lightvela. Setiap entri wajib `verified` dan `fallback`.

Tugas (BACKLOG): `id, sumbu, klasifikasi, target, status, blocker, cleanup, deadline, verifikasi`.
Lifecycle: `intake → routed → running → blocked → review → done → archived`.

Keamanan: vault + Keychain per perangkat; restore-test; deny-list sanitasi; pre-commit/CI gate.

## 7. Rencana fase (bila disetujui)

| Fase | Isi | Verifikasi | Rollback |
|---|---|---|---|
| P0 | Verifikasi kondis: A2A tugas nyata, cron, manifest awal, disk | probe + `last_verified` | tanpa perubahan |
| P1 | Skema `devices.yaml`/`routing.yaml` + template tugas + kontrak agent | review pemilik, validasi skema | file baru |
| P2 | Mekanisme sinkron pull + drift check (up-eco/eco-guard); jalur `[SILENT]` | dry-run per perangkat | non-destructive |
| P3 | Pilot routing 1 kelas tugas (mis. coding→CloudBaik) | latensi/keberhasilan, log | balik ke manual |
| P4 | Konsolidasi: laporan/keputusan/registry/skill/script ke pusat; indeks proyek; arsip stale | `up-eco`, hitungan, manifest | commit balik |
| P5 | Drill restore + uji A2A end-to-end + audit kredensial | laporan drill | backup |
| P6 | Operasi rutin + dekomisi zb-vela (17 Des) + keputusan fate lightvela | up-eco bulanan | — |

Integrasi: F3/F4/F5 migrasi zb-vela tetap jalan; fase ini menyusul/setelah zb-vela matang.
Tidak ada repo baru tanpa override; tidak ada cron baru tanpa jalur keluar.

## 8. Risiko & mitigasi

| Risiko | Mitigasi |
|---|---|
| Mac = titik balik tunggal | runbook manual + noda cadangan (Lightvela Hermes) + drill |
| Sebaran kredensial | vault terenkripsi + Keychain per perangkat; restore-test |
| Cron mati (25 paused) | nyalakan setelah ada jalur `[SILENT]`; atau on-demand |
| A2A auth belum teruji | uji tugas nyata sebelum routing resmi; fallback SSH/CLI |
| Kompleksitas/burnout | satu perubahan per sesi; fase kecil; review tiap fase |
| Freeze/duplikat repo | petakan ke aset existing; override eksplisit bila perlu |
| Biner/PII di repo | deny-list; tar+enkripsi untuk state; jangan di git |

## 9. Keputusan yang perlu Anda ambil

1. **Mac sebagai command center/SSOT consumer?** (usulan: ya)
2. **Fate lightvela:** pertahankan sebagai node ringan/OMB, atau diintegrasikan/dihentikan?
3. **Kode proyek:** per repo + terindeks (usulan) atau monopung ke satu repo?
4. **Kredensial/data:** apa boleh di vault pusat vs harus tetap per perangkat?

## 10. Bukti & sumber

- `docs/reports/RISET-BIOME-BIOSPHERE-2026-11-26.md`, `AUDIT-MENDALAM-BIOME-BIOSPHERE-2026-11-26.md`
- `docs/registry/infrastructure-topology.md` (4 lokasi, temuan, akses)
- `docs/DECISIONS.md` (D-1013-05, D-2026-1210-01); `AGENTS.md` (sembilan larangan)
- Probe 10 Des: A2A kartu agen `lightvela.ai`; cron 25 paused; org 189 repo; manifest 326/1.540 0 mismatch
- Skill `hermes-ecosystem-migration` (prosedur migrasi + gotchas)
