# Campaign Integration — Produk Demo, Iklan, DAO, Rust

Status: **/produk LIVE; kit creative local; review iklan NO-GO, review internal boleh; DAO draft siap kirim; Rust spike `layoutctl` CONDITIONAL GO.** Tidak ada iklan terbit dan DAO belum dikirim.
Tanggal: 2026-12-17

## 1. Rangkuman

Empat jalur dikerjakan paralel:

1. **Produk unggulan di `niumination.web.id`** — route `/produk` + section landing + kartu 3 kandidat (`MATA`, `Niu Gayo Agro-Climate`, `Kelas`).
2. **Kit iklan Kitab Surgawi/ZBMaus** — 11 file content kit: hero 90s, 3x 30s, 5x 15s, 5 carousel, landing/FAQ/offer, platform/placement, CTA/UTM, compliance, 30/60/90, checklist. Asset lokal 40 file; review **NO-GO publikasi**, review internal boleh.
3. **DAO Playables direction audit** — 192 baris; rekomendasi participatory audio-visual instruments, bukan game/toolbox; gate legal/permission.
4. **Rust roadmap** — 293 baris; 3 kandidat evaluasi, criteria, 0–30/30–90/90–180, batas web/JS/TS, dan alasan jangan force-migrate DAO. Spike `layoutctl` 52/52 test, cross-platform conditional, **CONDITIONAL GO 30 hari**.

## 2. Bukti / verifikasi

### Dashboard `niumination.web.id`

Repo lokal: `sites/niu-oss-dashboard`.

Perintah/hasil:
- `npm run typecheck` — clean.
- `npm test` — **12 files / 95 tests passed**.
- `SITE_URL= npm run build` — exit 0; **233 halaman**, `/produk` ter-prerender static.
- `npm start -p 3110` + `curl /produk` — **HTTP 200**, 140,885 bytes; `MATA Watchdog`, `Niu Gayo Agro-Climate`, `Kelas`, dan `Belum ada demo publik` ada; `sitemap.xml` memuat `/produk`.

Status: **LIVE** (`niumination.web.id/produk` HTTP 200). Push `dc9810f` dan auto-deploy Vercel; test/build sudah lulus.

## 3. File utama

### Website / dashboard
- `sites/niu-oss-dashboard/app/produk/page.tsx`
- `sites/niu-oss-dashboard/lib/produk.ts`
- `sites/niu-oss-dashboard/components/produk-ui.tsx`
- `sites/niu-oss-dashboard/app/page.tsx` (section Produk Unggulan)
- `sites/niu-oss-dashboard/components/NavBar.tsx` (nav `/produk`)
- `sites/niu-oss-dashboard/components/CommandMenu.tsx`
- `sites/niu-oss-dashboard/components/Footer.tsx`
- `sites/niu-oss-dashboard/lib/i18n.ts` (30 key pasangan id/en)
- `sites/niu-oss-dashboard/app/sitemap.ts`
- `sites/niu-oss-dashboard/tests/e2e/a11y.mjs` (route `/produk`)

### Konten iklan
- `docs/content/kitab-surgawi/00-baca-dulu-kerangka.md`
- `.../01-hero-90-detik.md`
- `.../02-video-30-detik.md`
- `.../03-video-15-detik.md`
- `.../04-carousel-5-set.md`
- `.../05-landing-faq-offer.md`
- `.../06-platform-placement.md`
- `.../07-cta-utm.md`
- `.../08-disclosure-kompliance.md`
- `.../09-pengukuran-30-60-90.md`
- `.../10-checklist-produksi.md`

### Audit / roadmap
- `docs/reports/DAO-PLAYABLES-DIRECTION-AUDIT-2026-12-17.md`
- `docs/reports/RUST-ROADMAP-2026-12-17.md`

## 4. Batas & keputusan owner

1. **Iklan Kitab Surgawi**: sponsorship **disetujui** dengan syarat label/pemisahan/tidak ada klaim palsu (D-2026-1217-03). Review lokal menetapkan **NO-GO publikasi**: 1/14 gate tertutup, 17/18 keputusan owner terbuka. Sponsor name/account dan harga/offer masih placeholder.
2. **Produk**: belum ada harga/offer/kontrak. `Kelas` punya demo publik; `Cuaca` punya demo; `MATA` demo di-pause dan hanya repo.
3. **DAO**: owner memilih jalur permission (D-2026-1217-04); kanal resmi `be.of.dao@gmail.com` terverifikasi, draft siap kirim, belum terkirim. Promosi tetap ditahan sampai izin tertulis.
4. **Rust**: spike `layoutctl` selesai di scratch (D-2026-1217-07); **52/52 test**, 7 fixture, clean build, binary 1,191,944 B, startup median 0.0089 s; **CONDITIONAL GO** (link Windows, eksekusi arm64, harness startup). `latticesend` spike terpisah.
5. **Deploy**: `/produk` live dan ter-push. Creative kit lokal 40 file; review iklan **NO-GO**, iklan belum dipublikasikan.

## 5. Langkah berikutnya

- Perbaiki iklan: aksesibilitas/safe area/konsistensi CTA/domain; jangan publikasi sebelum 14/14 gate.
- Lengkapi sponsor name/account dan harga/offer placeholder setelah keputusan owner.
- Kirim DAO permission request saat konfirmasi pengirim; catat respons; jangan promosikan sebelum izin.
- Tuntaskan 3 syarat Rust: link Windows via MinGW, eksekusi arm64, harness startup; gate 30 hari.
