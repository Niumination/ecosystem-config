---
name: zb-vela-ui
description: Adopsi prinsip "Ban the AI Look" (Griffin Wooldridge) + kurasi library Emil Kowalski untuk SEMUA frontend ekosistem zb-vela (9Drive/niudrive, PiPatung, dashboard). Gunakan saat membangun atau mengubah UI di ekosistem ini.
---

# UI Ekosistem zb-vela — Aturan Desain & Library

## Skill pendukung (terpasang)
Skill Emil Kowalski di `~/.hermes/skills/`: `pick-ui-library` (kurasi library per task — panggil dulu sebelum memilih library UI), `animate`, `choreograph`, `gestures`, `animation-performance`, `review-animations`, `improve-animations`, `learn-taste`, `break-ui`, `apple-design`, `prototype`, dll. (20 skill).

## Stack aktual ekosistem (cek `package.json` dulu, prinsip dari pick-ui-library)
- **9Drive (niudrive frontend)**: React + Vite + Tailwind v4 (`@tailwindcss/postcss`), components/ui sendiri (button/card/input), ikon `lucide-react` inline (jangan `api.iconify.design` — 403 di tunnel). Tailwind-merge ada.
- **PiPatung**: Express + static (bukan SPA React).
- UI 9Drive: graphite/lime, Bahasa Indonesia penuh, ikon duotone.

## Prinsip "Ban the AI Look" (WAJIB saat frontend task)
1. **Jangan bangun komponen dari nol** — pakai library: toast=Sonner, drawer/bottom-sheet=Vaul, command menu ⌘K=cmdk, primitives accessible=base-ui, animasi=motion (Framer Motion), angka beranimasi=NumberFlow. Konsultasikan `pick-ui-library` bila ragu.
2. **Cek package.json dulu**: kalau library setara sudah ada (mis. react-window vs Virtuoso), pakai yang ada — jangan churn dependency tanpa diminta.
3. **shadcn/standar = AI look baru**: setelah pakai foundation, WAJIB kustomisasi **radius, warna brand, font** (tiga pembawa personalitas). 9Drive: graphite/lime sudah jadi brand — jangan pakai default gray shadcn.
4. **One-Standout Rule**: satu elemen standout per halaman; sisanya restrained.
5. **Berikan brand colors + fonts di awal** setiap sesi frontend baru (tulis di konteks, bukan biarkan AI memilih default).
6. Detail yang bikin "finished" dan sering di-skip AI: toast yang benar menumpuk & tak hilang terlalu cepat (Sonner), drawer yang bisa di-drag (Vaul), command menu yang keyboard-friendly (cmdk), angka yang beranimasi saat berubah (NumberFlow).
7. Ikon: inline SVG/lucide — jangan fetch API eksternal (tunnel CF memblokir).

## Batasan ekosistem
- Jangan tambah dependency tanpa persetujuan eksplisit user.
- Backend jangan disentuh saat task UI kecuali diminta.
- Deploy frontend = Vercel (lihat skill static-frontend-deploy); CF Bot Fight Mode harus OFF.
