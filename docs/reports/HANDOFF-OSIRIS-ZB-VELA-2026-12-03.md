# Handoff — Self-Hosting OSIRIS di zb-velva

**Tanggal:** 2026-12-03  
**Dari:** Hermes Agent (Mac)  
**Untuk:** Admin zb-velva (SSH access required)  
**Status:** Siap eksekusi

---

## 1. Ringkasan Keputusan

| Item | Nilai |
|---|---|
| Aplikasi | OSIRIS (simplifaisoul/osiris, MIT License) |
| Tujuan | Situasional-awareness dashboard + OSINT API untuk ekosistem Niumination |
| Host | zb-velva (tailnet `100.77.18.39`) |
| Port internal | `3000` (bebas, belum terpakai) |
| Ekspose via | Cloudflare Tunnel `zb-velva` → `osint.abstract.biz.id` |
| Metode deploy | Docker Compose (build lokal dari source) |
| Kunci API pihak ketiga | **Tidak diperlukan** untuk fitur inti |
| Kunci model AI (OI Forecast) | Opsional, dibawa header oleh pengguna, tidak disimpan server |

### Mengapa zb-velva?
- Sudah menjalankan cloudflared, systemd services, dan 9router — infrastruktur siap.
- Tidak ada layanan lain di port 3000.
- Tailscale aktif, accessible dari Mac (`ping 100.77.18.39` OK, RTT ~84ms).
- Zona domain `abstract.biz.id` sudah terpasang di tunnel yang sama.

### Mengapa TIDAK pakai instance publik `osirisai.live`?
- Rate limit 5 req/menit per IP untuk endpoint AI (`/api/ai/*`).
- OI Forecast membutuhkan model key sendiri; prediksi mahal (~$0.10–$2/run).
- Self-host memberi kontrol penuh atas data, frequency polling, dan channel Telegram kustom.
- Bisa dipakai offline/internal jika internet putus (feeds tetap cache).

---

## 2. Pra-Syarat di zb-velva

Pastikan hal berikut sudah ada sebelum mulai:

```bash
# Cek ketersediaan
docker --version          # harus ada
docker compose version    # harus ada (v2.x)
git --version             # untuk clone repo
df -h /                   # minimal 2 GB free space
```

Jika belum ada Docker:
```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo usermod -aG docker $USER
```

---

## 3. Langkah Deploy

### Step 1 — Clone & masuk direktori

```bash
cd ~
git clone https://github.com/simplifaisoul/osiris.git
cd osiris
git checkout master
```

### Step 2 — Buat `.env` dari template

```bash
cp .env.example .env
# Edit .env hanya jika perlu (lihat Section 4 untuk panduan)
# Default kosong sudah cukup untuk semua fitur inti.
```

### Step 3 — Build & jalankan

```bash
docker compose up -d --build
```

Tunggu build selesai (estimasi 3–5 menit pertama kali, tergantung koneksi).

### Step 4 — Verifikasi lokal di VPS

```bash
# Health check
curl -s http://localhost:3000/api/stats | python3 -m json.tool

# Harusnya return:
# {
#   "stats": {
#     "flights": <N>,
#     "sats": <N>,
#     "cctv": <N>,
#     "weather": <N>,
#     "nuclear": <N>,
#     "incidents": <N>
#   },
#   "timestamp": "..."
# }

# Cek container status
docker ps --filter name=osiris

# Cek log (first 20 lines)
docker logs osiris --tail 20
```

### Step 5 — Buat systemd user service (auto-restart, survive reboot)

```bash
# Buat unit file
cat > ~/.config/systemd/user/osiris.service << 'EOF'
[Unit]
Description=OSIRIS OSINT Dashboard
After=network.target

[Service]
Type=simple
WorkingDirectory=/home/ombnew/osiris
ExecStart=/usr/bin/docker compose -f /home/ombnew/osiris/docker-compose.yml up --build
ExecStop=/usr/bin/docker compose -f /home/ombnew/osiris/docker-compose.yml down
Restart=on-failure
RestartSec=10
Environment=HOME=/home/ombnew
Environment=USER=ombnew

[Install]
WantedBy=default.target
EOF

# Enable & start
systemctl --user daemon-reload
systemctl --user enable osiris
systemctl --user start osiris

# Verifikasi
systemctl --user is-active osiris
# Harus return: active
```

> **Catatan:** Ganti `/home/ombnew/` dengan username aktual di zb-velva jika berbeda.

### Step 6 — Daftarkan ke Cloudflare Tunnel

Ini bagian paling penting agar layanan bisa diakses publik.

```bash
# Cek konfigurasi tunnel yang ada
cloudflared tunnel list
# Atau lihat config:
cat ~/.cloudflared/config.yml 2>/dev/null || cat /etc/cloudflared/config.yml 2>/dev/null
```

Tambahkan entry baru ke konfigurasi tunnel `zb-velva` yang sudah ada. Format umum:

```yaml
tunnels:
  - id: zb-velva          # UUID tunnel yang sudah terdaftar
    credentials-file: /path/to/creds.json
    ingress:
      - hostname: osint.abstract.biz.id
        service: http://localhost:3000
      # ... entry-entry lain sudah ada di sini
```

Setelah edit, refresh tunnel:

```bash
# Untuk user-level cloudflared
systemctl --user restart cloudflared
# Atau system-level
sudo systemctl restart cloudflared
```

Alternatif lebih aman — gunakan CLI command (jika supported):

```bash
cloudflared tunnel route dns zb-velva osint.abstract.biz.id
```

### Step 7 — Verifikasi eksternal

Dari Mac (tanpa SSH):

```bash
curl -s --max-time 10 https://osint.abstract.biz.id/api/stats | python3 -m json.tool
```

Harus return JSON valid dengan field `stats` dan `timestamp`.

---

## 4. Konfigurasi `.env` — Panduan Lengkap

```bash
# ─── WAJIB KOSONG (opsional, advanced) ───
SCANNER_URL=                # RECON scanner backend (active scanning)
SCANNER_KEY=                # Shared secret untuk scanner
SHODAN_API_KEY=             # Port scan enrichment (fallback keyless tersedia)
CLOUDFLARE_API_TOKEN=       # Layer "Internet Outages" & "Attack Origins"
BASEMAP_URL=                # Tile server pribadi (kosong = CARTO Dark Matter)
BASEMAP_TILESET=            # Nama tileset di server basemap

# ─── OPSIONAL — RATE LIMIT TINGGI ───
FIRMS_API_KEY=              # NASA FIRMS (5000 req/10min) — CSV keyless sudah cukup
OPENSKY_CLIENT_ID=          # OpenSky OAuth2 — higher rate limit penerbangan
OPENSKY_CLIENT_SECRET=
N2YO_API_KEY=               # N2YO satelit pass predictions
AIS_API_KEY=                # AIS maritime vessels

# ─── OPSIONAL — BLOCKCHAIN INTEL ───
ETHERSCAN_API_KEY=          # ETH internal txns, richer data
HELIUS_API_KEY=             # Parsed Solana transfers

# ─── OPSIONAL — FEATURE FLAGS ───
SDK_INGEST_KEY=             # /api/sdk/ingest (aktifkan jika mau push entity dari luar)
UMAMI_WEBSITE_ID=           # Analytics (kosong = tanpa analytics)
OSIRIS_TELEGRAM_CHANNELS=   # Override default 5 channel Telegram OSINT
# Contoh: OSIRIS_TELEGRAM_CHANNELS=insiderpaper,war_monitor,aljazeeraenglish

# ─── RUNTIME ───
OSIRIS_PORT=3000            # JANGAN UBAH — harus 3000 untuk konsistensi compose
```

> **Penting:** Jangan pernah commit `.env` ke git. File ini sudah ada di `.gitignore` repository OSIRIS.

---

## 5. Port & Resource Usage

| Resource | Kebutuhan |
|---|---|
| Port | `3000` (HTTP), `8080` (nginx cache proxy, opsional) |
| RAM | ~300–500 MB saat idle, puncak ~1 GB saat heavy feed refresh |
| CPU | Minimal 1 core; 2 core direkomendasikan untuk OI Forecast |
| Disk | ~1.5 GB untuk build, ~200 MB runtime (node_modules + .next) |
| Database | **Tidak ada** — stateless, semua data dari upstream public feeds |
| GPU | Tidak diperlukan — rendering WebGL dilakukan di browser client |

---

## 6. Setelah Deploy — Use Case Immediate

### 6.1 Healthcheck Monitoring Domain Niumination

Setup cron job harian di zb-velva:

```bash
# Tambahkan ke crontab (crontab -e)
0 8 * * * curl -sf https://osint.abstract.biz.id/api/osint/dns?domain=niumination.web.id \
  | python3 -c "import sys,json; d=json.load(sys.stdin); 
  ips=[r['data'] for r in d.get('records',{}).get('A',[])]; 
  print(','.join(ips))" > ~/osiris-state/dns-niumination-webid.txt
```

Bandingkan isi file tiap hari; alert jika berubah.

### 6.2 Earthquake Monitor Aceh

Query real-time gempa > M4.0 di sekitar Aceh:

```bash
curl -s "https://osint.abstract.biz.id/api/earthquakes" \
  | python3 -c "
import sys,json
d=json.load(sys.stdin)
events=d.get('events',[])
aceh=[e for e in events if 3.5<=e.get('lat',0)<=5.5 and 95.5<=e.get('lng',0)<=98.5 and e.get('mag',0)>=4.0]
for e in aceh[:5]:
    print(f\"M{e['mag']} | {e.get('time','?')} | {e['lat']:.2f},{e['lng']:.2f} | {e.get('place','?')}\")
"
```

Bisa dijadikan job cron atau skill Hermes (`osint-aceh-seismic`).

### 6.3 Integrasi MCP ke Hermes (opsional, butuh keputusan user)

Tambahkan ke `~/.hermes/config.yaml` di Mac:

```yaml
mcp_servers:
  osiris-selfhost:
    url: "https://osint.abstract.biz.id/api/mcp"
    headers:
      X-OI-Provider: "anthropic"    # atau provider pilihan
      X-OI-Key: "${ANTHROPIC_API_KEY}"  # dari env Mac, bukan hardcoded
      X-OI-Model: "claude-haiku-4-5-20251001"
    timeout: 300
```

> **Perhatian:** Ini memerlukan model API key dari user.Jangan menambahkan tanpa persetujuan eksplisit.

---

## 7. Security Notes

1. **Tidak ada autentikasi default** — semua endpoint terbuka. Jika zb-velva sudah punya firewall rules (ufw), pertimbangkan membatasi akses ke IP internal saja jika hanya untuk uso internal.
2. **RECON scanner aktif DISABLED** secara default (`SCANNER_URL=` kosong). Jangan aktifkan tanpa authorization tertulis terhadap target scan.
3. **CI/CD deploy.sh upstream** mengarah ke server berbeda (`root@100.89.48.10`). Jangan salin script tersebut ke zb-velva tanpa modifikasi — itu akan overwrite deployment resmi OSIRIS.
4. **Backup `.env`** ke vault atau penyimpanan terenkripsi jika diisi dengan kunci API pribadi.

---

## 8. Rollback Plan

Jika deploy gagal atau perlu rollback:

```bash
# Stop service
systemctl --user stop osiris
systemctl --user disable osiris

# Hapus container & image
docker compose -f ~/osiris/docker-compose.yml down
docker rmi ghcr.io/simplifaisoul/osiris:latest 2>/dev/null

# Hapus tunnel entry (jika sudah didaftarkan)
cloudflared tunnel unregister osint.abstract.biz.id 2>/dev/null

# Clean up
rm -rf ~/osiris
```

Kembali ke kondisi semula (tanpa OSIRIS) dalam < 5 menit.

---

## 9. Troubleshooting Cepat

| Gejala | Penyebab | Solusi |
|---|---|---|
| `curl localhost:3000/api/stats` timeout | Container belum ready | `docker logs osiris`; tunggu build selesai |
| API stats return `{}` kosong | Upstream feed delay ( Cold start) | Tunggu 2–5 menit setelah startup, feeds di-refresh berkala |
| Peta kosong di browser | Basemap/CORS issue | Check console browser; pastikan `BASEMAP_URL` kosong (default) |
| `docker compose up` fail `umami_default` network not found | Network external reference | Remove `networks.umami_default` dari compose jika Umami tidak dipakai |
| 502 dari Cloudflare | Origin port salah atau service mati | Verifikasi `docker ps` + `curl localhost:3000` dari VPS |
| RECON toolkit return 503 | SCANNER_URL tidak diset | Default behavior — RECON memang disabled tanpa scanner backend |

---

## 10. Checklist Pre-Deploy

Sebelum memulai, konfirmasi:

- [ ] SSH ke zb-velva berfungsi (tailnet `100.77.18.39`)
- [ ] Docker + Docker Compose terinstal
- [ ] Disk bebas ≥ 3 GB di `/`
- [ ] Port 3000 tidak dipakai service lain (`ss -tlnp \| grep :3000`)
- [ ] Cloudflare Tunnel `zb-velva` sudah berjalan
- [ ] DNS subdomain `osint.abstract.biz.id` belum terdaftar (akali conflict)
- [ ] Kredensial API pihak ketiga ditentukan (opsional)

---

## Bukti

- Source of truth: github.com/simplifaisoul/osiris (MIT, 14 MB, aktif update terakhir 2026-12-03)
- Dockerfile: `FROM node:22-alpine`, standalone Next.js output, UV_THREADPOOL_SIZE=64
- docker-compose.yml: 3 service (osiris, osiris-cache/nginx, osiris-intel), optional external network
- `.env.example`: 60+ variabel, hanya SCANNER_URL/KEY yang dibaca kode saat ini
- Probe publik `osirisai.live/api/stats`: verified 2026-12-03 09:31 WIB, RC=0
- Port 3000 di zb-velva: tidak terdeteksi listening (scan 2026-12-03)
- Tailscale Mac: UP (verifikasi 2026-12-03), ping 100.77.18.39 OK
- Cloudflare Tunnel zb-velva: verified reachable (`zbmaus.abstract.biz.id` → 200)
