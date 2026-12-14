# KOREKSI-HANDOFF-2026-12-14 (poin T1)

Koreksi atas catatan HANDOFF-HERMES-MAC-KONSOLIDASI-2026-12-14.md §2 dan
ECOSYSTEM-CENTRALIZATION-2026-12-14.md §1.3 (per konfirmasi Hermes Mac, commit 7464a6f):

- **KLAIM SEMULA (salah):** "direktori config/services/ tidak pernah ada di git
  (tidak dibuat di commit mana pun)".
- **FAKTA:** file `config/services/*.yaml` (15 file) **ada di clone Mac sejak awal**,
  tetapi tidak pernah di-commit karena `.gitignore` memakai pola `services/` yang
  ikut mengabaikan `config/services/`. Clone shallow di Lightvela tidak
  menampilkan untracked files, sehingga probe `git log --all -- config/services`
  kosong dan disimpulkan keliru sebagai "tidak pernah ada".
- **Perbaikan (oleh Hermes Mac):** pola `.gitignore` → `/services/` (root-only),
  15 file di-track, commit `7464a6f`, validator `OK: 5 devices, 15 services,
  9 domains, 1 backups`.
- **Pelajaran:** clone shallow tidak bisa jadi bukti ketiadaan file yang
  tidak pernah di-commit; cek juga `.gitignore` sebelum menyimpulkan "gap".

Catatan T1 di kedua laporan asli TIDAK diedit (append-only); koreksi ini
yang berlaku.
