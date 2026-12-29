# Uji kandidat skill pihak ketiga (read-only)

Fase antara studi dan adopsi. Berlaku saat owner meminta pengujian lanjutan sebelum keputusan pakai/tidak pakai. Keluaran adalah verdict per kandidat di dalam laporan RISET yang sama, bukan salinan skill di bank.

## Aturan fase uji

1. **Tetap read-only.** Clone di direktori sementara; jangan `npm install`, `pip install`, `hermes plugins install`, atau menulis ke `skills/`. Rekam `git status --short <clone>` sebelum dan sesudah; keduanya harus nol baris.
2. **Cek lisensi dua level.** Field `license` di manifest plugin bisa berbeda dengan `LICENSE.txt` di direktori skill; yang lebih spesifik (skill) mengikat. Tolak entri tanpa lisensi jelas sebelum menguji konten lebih jauh.
3. **Jalankan gate lokal yang benar-benar ada.** Bila `skill_lint.py` / `skill_scanner.py` / eval upstream tidak tersedia, pakai pengganti yang terpasang:
   - `python3 ~/Desktop/Niumination/scripts/skill-audit.py --bank <plugin>/skills --skill <nama> --count` (warning-only; untuk triade tambah `--json`).
   - Catat setiap finding beserta klasifikasinya; jangan menyamakan finding dengan pelanggaran.
4. **Ukur panjang description dan tautan relatif.** Bank membatasi `description` ≤60 karakter; hampir semua skill vendor melebihi itu dan wajib di-rewrite. Cek tautan dengan `os.path.exists` atas jalur relatif terhadap direktori skill.
5. **Uji helper secara fungsional dengan fixture sintetis.** Untuk skrip Python: `compile()` dulu, lalu jalankan jalur sukses dan jalur gagal, lalu periksa import untuk `requests|urllib|socket|subprocess|os.system`. Simpan fixture di direktori sementara, bukan di repo.
6. **Bila analyzer upstream tersedia sebagai skrip di clone, jalankan langsung dari checkout** (mis. `node scripts/<analyzer>.js analyze <path> --format markdown`) — tanpa link global atau install. Kalibrasi dengan menganalisis satu skill bank kita juga, dan catat bahwa skor memakai baseline vendor serta estimasi token statis: sinyal relatif, bukan audit definitif.
7. **Tulis verdict per kandidat** dengan kolom: lisensi, hasil gate, hasil uji fungsi, skor analyzer (jika ada), dan keputusan (pakai / adaptasi / skip). Append ke laporan RISET, commit hanya berkas laporan itu.

## Pola false-positive yang perlu diklasifikasi, bukan diikuti

- Gate `self-mod` pada tautan ke skill lain (mis. `../improve-skill/SKILL.md`) — itu navigasi dokumentasi, bukan instruksi memodifikasi file beku.
- Gate `url` pada referensi ke situs vendor di dalam file `references/` — wajar untuk daftar referensi, tetap warning-only.
- Pemeriksa tautan naive menandai perintah shell seperti `./gradlew` sebagai tautan rusak — itu perintah build, bukan path dokumen.
- Skor analyzer yang identik untuk dua skill berbeda sering berarti penilaian didominasi panjang teks; jangan dipakai sebagai satu-satunya dasar keputusan.

## Dari uji ke adopsi: vendor analyzer/helper

- **Salin seluruh aset yang diharapkan test suite hulu**, bukan hanya `src/`: `fixtures/`, `skills/`, dan manifest (`plugin.json` / `.codex-plugin/plugin.json`) harus ikut, lalu jalankan `node --test tests/*.test.js` sampai 0 fail — tanpa itu test gagal dengan `ENOENT` pada path fixture/manifest dan adopsi terlihat rusak padahal hanya salinan yang kurang.
- **Tandai `fixtures/` dan `skills/` hasil salinan sebagai aset uji vendor** di `ATTRIBUTION.md`; jangan dipromosikan ke `skills/` bank karena format frontmatter dan trigger-nya bukan standar kita.
- **Laporkan skor analisis sebelum dan sesudah adaptasi beserta penyebabnya.** Skor yang turun saat detail dipindah ke `references/` adalah biaya teks yang dihitung evaluator, bukan regresi fungsi — nyatakan demikian agar pembaca tidak membatalkan adopsi yang benar.
- **Pertahankan helper vendor apa adanya bila sudah lolos uji**, lalu tambahkan regression test lokal untuk helper itu — evaluator vendor menandai helper Python tanpa `test_*.py` sebagai kelemahan yang bisa dihilangkan tanpa mengubah kode hulu.

## Pengaman

- Jangan menyamakan evaluasi dengan adopsi: lebih berguna menjalankan analyzer vendor sebagai alat lokal sementara daripada menjadikannya skill bank.
- Temuan rusak pada skill bank sendiri yang muncul saat kalibrasi dilaporkan sebagai catatan samping; tidak diperbaiki dalam fase uji kandidat.
- Belum ada perubahan sampai owner memberikan persetujuan eksplisit untuk adopsi.
