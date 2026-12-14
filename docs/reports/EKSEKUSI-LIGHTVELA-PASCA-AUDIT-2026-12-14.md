# EKSEKUSI-BAGIAN-LIGHTVELA-2026-12-14 (pasca-audit)

Eksekusi item bagian Lightvela dari handoff 5b2d063, satu sesi: K1 + K2 + S3 + S4 (doc-only).
Tidak menyentuh zb-vela (disk/backup Z1/Z2 = sesi terpisah, wilayah VPS/Mac).

## K1 — Timer peringatan agroclimate ✅ FIXED
- `systemctl --user enable --now agroclimate-alerts.timer agroclimate-alerts-fast.timer` → exit 0, symlink dibuat.
- Paksa satu siklus 30-menit segera: `start agroclimate-alerts.service` → exit 0,
  journal: siklus multi-bahaya selesai sukses ("alarm sumber ditahan, masa tenang 6 jam" — anti-kebisingan bekerja).
- Verifikasi: `list-timers` → fast next 18:49 (5 menit), 30m next **19:14** (29 menit).
  Keduanya `UnitFileState=enabled` — tahan reboot.
- Telegram: siklus berjalan dengan jalur cron normal (topik 55); tidak ada alarm baru
  dikirim karena tanda tangan sama (masa tenang) — perilaku benar.

## K2 — pg_dump harian SatuData ✅ FIXED
- Script baru: `/home/agentuser/satudata-acehtengah/scripts/pgdump-daily.sh` (700):
  `pg_dump -U satudata -d satudata | gzip` + verifikasi gzip + sha256 + retensi 14 dump.
- Uji jalan langsung: **OK** — `pgdump-20261214T184442Z.sql.gz` (2 KB, 5 tabel:
  audit.access_log, canonical.{indicator,observation,region}, raw.ingest_log).
- Dijadwalkan systemd user: `satudata-pgdump.timer` (07:30 harian, Persistent=true),
  `enabled`, next **15 Des 07:30**. Verifikasi `list-timers` OK.

## S3 — Entry service hermes-gateway ✅
- `config/services/hermes-gateway-lightvela.yaml` baru (unit, listener 9119/9900,
  capabilities, cron 3/9, vault refs) + index `ecosystem.yaml`.
- Validator: **OK: 5 devices, 19 services, 9 domains, 1 backups**.

## S4 — Refresh manifest lightvela ✅
- `config/nodes/lightvela.yaml`: disk 14G→13G (73%), uptime 51→52 hari,
  last_verified diperbarui. jsonschema **VALID**.

## Commit
- `6740b2b` — ssot: entry hermes-gateway-lightvela (19 services) + refresh manifest lightvela.
- origin/main = `6740b2b`.

## Tersisa (bukan bagian Lightvela / butuh sesi terpisah)
- Z1/Z2 zb-vela: disk 91% + 3 unit backup gagal (VPS/Mac).
- Z3: NodeManifest mac/dsh/cloudbaik (Mac).
- S1: keputusan cakupan backup harian LightVela (owner).
- R1: upgrade cloudflared (owner gas, satu sesi).
- Catatan: dump satudata BELUM masuk payload backup GitHub harian — butuh keputusan
  S1 apakah dump ikut di-push (mereka berisi data warga; repositori publik →
  disarankan GPG-encrypt dulu atau simpan lokal saja + backup offline).
