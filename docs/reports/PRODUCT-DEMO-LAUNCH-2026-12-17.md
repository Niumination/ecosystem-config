# Produk Demo & Kampen Komersil — Niumination / Kitab Surgawi

Status: **PLAN / DRAFT — belum ada live-site edit, deploy, atau iklan terbit.**
Tanggal: 2026-12-17

## 1. Tujuan

1. Membuat satu “peta produk” dari surface yang hidup: demo kandidat, alat kerja, dan layanan VPS.
2. Menandai produk kandidat yang layak dipromosikan dari `niumination.web.id`.
3. Menyiapkan kebutuhan iklan komersil untuk konten channel Kitab Surgawi (`zbmaus.abstract.biz.id` / OMB).
4. Menetapkan arah Rust tanpa melakukan rewrite massal.
5. Menjaga batas: tidak mengedit situs live, tidak deploy, tidak menjual, tanpa sign-off owner.

## 2. Peta produk / surface

| Kelas | Surface | Bacaan | Boleh promosikan? |
|---|---|---|---|
| Demo kandidat | `townhall-scribe-ember.vercel.app` | alat rapat/scribir workflow | Ya, setelah offer/terms |
| Demo kandidat | `tedeo-web.vercel.app` | Tedeo | Ya, setelah verifikasi fungsi |
| Demo kandidat | `sapa-smart-ai.vercel.app` | AI assistant/Sapa | Ya, setelah verifikasi |
| Demo kandidat | `kelas-hazel.vercel.app` | platform kelas | Ya, setelah verifikasi |
| Demo kandidat | `mata.abstract.biz.id` | MATA watchdog | Ya, sebagai demo publik |
| Demo kandidat | `cuaca.abstract.biz.id` | Cuaca/agroclimate | Ya, sebagai demo publik |
| Demo kandidat | `edu.niumination.web.id` | education site | Ya, setelah verifikasi |
| Demo kandidat | `kelas.niumination.web.id` | class platform | Ya, setelah verifikasi |
| Demo kandidat | `niumination.github.io/SPBE-DevOps-Academy/` | SPBE DevOps Academy | Ya, sebagai demo pelatihan |
| Alat kerja | `oc.niumination.id`, `elmaus`, `grid`, `oc`, `zbmaus-mac`, `zbmaus`, `niudrive/login` | internal/work surfaces | Tidak untuk klien; jangan dipromosikan |
| Ekperimen | `dao-playables.vercel.app` | DAO playables | Belum; arah total harus diperbaiki dulu |
| Layanan | `lightvela.ai` | LightVela VPS service | Layanan/ops, bukan demo produk |

Catatan: `tedeo-web` dan `sapa-smart-ai` perlu dicek fungsinya sebelum klaim produk. `mata`/`cuaca` punya nilai publik yang jelas, tapi tetap perlu offer/compliance. `niudrive/login` dan `zbmaus` auth-gated; jangan dianggap kampanye publik.

## 3. Menjadikan `niumination.web.id` pusat produk unggulan

Rekomendasi halaman (belum di-edit/deploy):

- Section **“Produk Unggulan Niumination”** dengan 3 kartu utama dulu, bukan 9 sekaligus:
  1. `mata` — monitoring/watchdog publik.
  2. `cuaca` — layanan cuaca/agro.
  3. `kelas`/`kelas-hazel` — platform kelas/education.
- Kartu lengkap untuk demo kandidat lain setelah verifikasi.
- Setiap kartu butuh: nama, satu kalimat manfaat, siapa pemakai, demo/cta, status “demo”/“produk”, dan catatan privacy.
- Jangan tampilkan “jual” jika belum ada harga, term, pembayaran, dan dukungan.
- Tambah halaman `Produk` + `Demo` + `FAQ` + `Kontak/Consent` di `niumination.web.id`.

### Kerangka kartu produk

- Nama:
- Kategori:
- Untuk siapa:
- Masalah yang dipecahkan:
- Yang bisa dicoba:
- Bukti/verifikasi:
- Status: demo/produk/eksperimen.
- CTA: “Coba demo” / “Minta pilot” / “Lihat dokumen”.
- Catatan: data/privacy.

## 4. Kebutuhan iklan komersil — Kitab Surgawi / ZBMaus

Batas penting: Kitab Surgawi adalah konten channel/agama. Iklan komersil harus terpisah, transparan, dan tidak menyesatkan. Jangan campur iklan langsung ke bagian materi religius tanpa label sponsor/promosi.

### 4.1 Positioning

- Pos: “alat kerja Niumination untuk kebutuhan publik/education/operasional”, bukan klaim agama.
- Audiens: admin sekolah/kelas, organisasi, komunitas, pemilik usaha kecil, pengelola data/publik.
- Promise: “lihat dulu”, “coba demo”, “minta pilot” — jangan janji hasil/uang/penjualan yang belum terverifikasi.
- CTA: demo, pilot, kontak, atau daftar minat.

### 4.2 Asset minimum

1. Hero video 60–90 detik: masalah → solusi → demo → CTA.
2. 3 video pendek 30 detik: satu fungsi per video.
3. 5 video 15 detik: hook + bukti + CTA.
4. 5 carousel/citra statis: fitur, cara pakai, bukti, FAQ, CTA.
5. Landing page `Produk` + `Demo` + `FAQ`.
6. Demo script 5 menit (jalan, bukan pengganti produk).
7. FAQ: gratis/bayar, data, privasi, akun, pemakaian.
8. Offer/pricing placeholder: belum diisi tanpa keputusan owner.
9. CTA/lead capture: form atau tautan Telegram/WhatsApp dengan consent.
10. UTM/measurement plan: sumber, kampanye, klik, demo request, signup.

### 4.3 Format konten Kitab Surgawi

- Segment 1: edukasi/manfaat alat (bukan iklan langsung).
- Segment 2: demo layar/utasan (screen capture).
- Segment 3: testimoni/user story (hanya bila ada izin dan fakta).
- Segment 4: sponsor/promosi eksplisit dengan label.
- Wawancara/pedoman: penyiar menyampaikan “ini promosi” secara jelas.
- Hindari: klaim medis/keagamaan/keuangan yang tidak terverifikasi; sensasi; manipulasi; data pribadi tanpa izin.

### 4.4 Jadwal 30/60/90

- 0–7 hari: validasi 3 produk utama, siapkan landing/FAQ, minta izin pengambilan layar.
- 8–30 hari: 1 hero + 3 pendek + 5 carousel; ukur klik/demo request.
- 31–60: uji 2 angle, perpanjang yang lebih baik, tambah testimoni/FAQ.
- 61–90: tunjukkan hasil, siapkan offer/pilot, keputusan produk mana yang naik ke “produk unggulan”.
- Setiap siklus: review claims, kompliance, dan data.

### 4.5 Kompliance

- Label sponsor/promosi jelas.
- Tidak ada harga/klaim tanpa owner approval.
- Data pengguna: privacy, consent, retensi.
- Hak cipta/suara/gambar.
- Konten agama: sensitif; jangan jadikan produk sebagai “pengganti” nilai keagamaan.
- If channel/brand owner different: get approval before posting.

### 4.6 Metrik

- Impressions/views, retention/3s, clicks, demo requests, signups, pilot requests.
- Jangan hanya “like”; utamakan konversi demo/pilot.
- Track per produk dan per angle.

## 5. Arah Rust

Prinsip: Rust untuk yang butuh performance/orrectness/kontrol memori, bukan rewrite semua web.

- 0–30 hari: pilih 3 kandidat: CLI/tooling, service high-frequency, dan satu prototipe WASM/native kalau `dao-playables` memang butuh.
- 30–90: prototipe kecil dengan benchmark; bandingkan dengan solusi existing.
- 90–180: adopsi hanya jika metrik jelas: latency, CPU/RAM, build/deploy, maintenance.
- Untuk produk web/content: tetap JavaScript/TypeScript/stack existing; Rust WASM hanya jika interaktif/performance-critical.
- `dao-playables`: audit dulu goal/stack; “perbaikan arah total” adalah proyek terpisah, bukan bagian kampanye iklan.
- Jangan jadikan Rust sebagai pemasaran; jadikan alasan teknis setelah terukur.

## 6. Sumber relevan

- `brain/docs/lightvela-cloud-ekosistem.md` — inventaris LightVela/OMB/dashboard/tunnel.
- `brain/inbox/tab-stash-latest.md` — daftar URL/proyek lama; bukan bukti status live.
- `brain/docs/ecosystem-changelog.md` — changelog ekosistem.
- `docs/ECOSYSTEM-STATUS.md`, `docs/registry/deployment-status.md` — status deploy/layanan.
- `docs/reports/RISET-BIOME-BIOSPHERE-2026-11-26.md` — konsep biome, tapi belum implementasi.
- `docs/references/cadence-content-machine-all-prompts.md` — pola mesin konten.
- `docs/reports/ZB-VELA-F4-2026-12-10.md` — migrasi zb-vela/Mac.

Batas: “seluruh brain” bukan berarti semua file adalah bukti status. Hanya referensi relevan yang dipakai; status live tetap harus di-probe.

## 7. Deliverables terpasang (2026-12-17)

- Website draft `niumination.web.id`: `/produk` + section landing + 3 kandidat. Lokal: `sites/niu-oss-dashboard`; `npm run typecheck`, `npm test` (95), `npm run build` (233 halaman), smoke `curl /produk` 200 lulus. Push `dc9810f` dan auto-deploy; domain HTTP 200.
- Kit iklan Kitab Surgawi: `docs/content/kitab-surgawi/` (11 file: hero 90s, 3x 30s, 5x 15s, 5 carousel, landing/FAQ/offer, placement, CTA/UTM, compliance, 30/60/90, checklist).
- DAO Playables: `docs/reports/DAO-PLAYABLES-DIRECTION-AUDIT-2026-12-17.md` (audit, gate legal, rencana 2 minggu).
- Rust: `docs/reports/RUST-ROADMAP-2026-12-17.md` (3 kandidat evaluasi, criteria, jadwal, batas web/JS/TS).
- Integrasi: `docs/reports/ECOSYSTEM-CAMPAIGN-2026-12-17.md`.

## 8. Batas & tindakan berikutnya

- Tidak ada edit live site, deploy, DNS/tunnel, atau publikasi iklan di dokumen ini.
- Perlu keputusan owner: produk mana yang masuk “unggulan”, harga/offer, siapa yang berhak promo, dan apakah konten Kitab Surgawi boleh memuat sponsor.
- `dao-playables` butuh audit arah terpisah.
- `buka-produksi` hanya membuka URL; tidak memverifikasi ketersediaan atau kewajiban komersial.