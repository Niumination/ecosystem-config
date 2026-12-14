# AUDIT-PASCA-PENYATUAN-2026-12-14 (Lightvela)

Audit teliti pasca-penyatuan oleh Hermes Lightvela (read-only; tanpa perubahan live).
Fokus: kekurangan yang harus cepat ditindaklanjuti.

## TEMUAN KRITIS (tindak lanjut segera)

### K1 — Timer peringatan agroclimate 30-menit MATI ⚠️ PALING PENTING
- `agroclimate-alerts.timer` (siklus peringatan multi-bahaya tiap 30 menit, Telegram topik cron):
  `UnitFileState=disabled`, `Trigger: n/a`, **LastTrigger 13 Des 01:13** (>40 jam lalu).
  Timer "active (elapsed)" — ini keadaan tidak sehat: enabled=false sehingga tidak
  terjadwal, hanya fast-timer (gempa/vulkanik tiap 5 menit, 18:21 tadi sukses) yang hidup.
- **Dampak:** peringatan banjir/longsor/kebakaran/karat dst. TIDAK terkirim sejak 13 Des 01:13.
- **Fix (butuh gas):** `systemctl --user enable --now agroclimate-alerts.timer`
  lalu verifikasi `list-timers` menampilkan next trigger ~30 menit dan journal sukses.
- Kemungkinan penyebab: timer dibuat dengan `systemctl --user start` (tanpa enable)
  saat H-7 aktivasi, lalu host reboot 14 Des 01:22 membuat start-hilang.

### K2 — Backup SatuData tidak rutin
- DB satudata (postgres 16, 46,7 MB) hanya punya arsip migrasi 11 Des. Tidak ada
  pg_dump berkala (tidak di cron Hermes, tidak di timer). Kontrak SatuData memuat
  data warga (TW I SAPA/sadakah) — kehilangan DB = insiden berat.
- **Fix:** job pg_dump harian (mis. `pg_dump satudata | gzip` → `satudata-acehtengah/backups/`
  + ikut backup harian GitHub) — butuh gas, satu perubahan per sesi.

## TEMUAN SEDANG

### S1 — Backup harian LightVela→GitHub cakupan tidak eksplisit
- Job berjalan sukses (output terbaru 14 Des 06:06, push `91c17eb`), tapi payload
  default `hermes backup --quick` (~8 MB) — tidak mencakup OMB data, satudata,
  niu-gayo runtime, mata. Inventaris "critical state" ada di skill, belum dipetakan
  ke job otomatis. Perlu keputusan cakupan backup (owner).

### S2 — zb-vela: 3 unit backup FAILED ( Drive error / ENOSPC / 802 upload gagal )
- Sudah tercatat di drift 14 Des. zb-vela kini hub SSOT — backup-nya tetap harus
  sehat meski bukan host produksi. Perlu satu sesi perbaikan khusus (owner gas).

### S3 — Registry services belum mencakup hermes-gateway & mata-loop
- `config/services/` tidak punya `hermes-lightvela.yaml` / `mata-loop` (loop dicatat
  sebagai pendukung mata-web — ok, tapi gateway = layanan inti, sebaiknya punya entry).
- Validator tetap OK (index tidak mewajibkan), tapi coverage SSOT lebih rendah.

### S4 — Perbedaan kecil manifest vs live Lightvela
- NodeManifest: uptime 51 hari (live kini 52), disk 14G→13G bebas. Wajar (drift waktu),
  tapi `last_verified` perlu diperbarui berkala — belum ada mekanisme refresh otomatis.

## TEMUAN RINGAN

### R1 — cloudflared 2026.10.0 usang (2026.12.0 tersedia) — upgrade lain waktu.
### R2 — `agroclimate-alerts.timer` + fast-timer keduanya `UnitFileState=disabled`
   (fast-timer jalan karena di-start manual; sama rapuh terhadap reboot — kunci
   enable keduanya bersamaan saat fix K1).
### R3 — Mac drift report lama menyebut gap manifest Lightvela — sudah tertutup 5a1f15f;
   arsip saja agar tidak membingungkan pembaca baru.

## REKOMENDASI URUTAN
1. **Hari ini (gas):** fix K1 (enable 2 timer alerts + verifikasi Telegram topik cron).
2. **Besok:** K2 (pg_dump harian SatuData + masuk payload backup GitHub).
3. **Sesudahnya:** S1 keputusan cakupan backup; S2 perbaikan backup zb-vela;
   S3 tambah entry services hermes-gateway; R1 upgrade cloudflared.
