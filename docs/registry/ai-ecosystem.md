## AI Ecosystem

| # | Agent | Role | Provider/Model | Status |
|:-:|-------|------|----------------|:------:|
| 1 | **Hermes Agent** | Main orchestrator — single gateway, 10 Telegram threads, cron, A2A, cross-thread dispatch, health monitoring | Semua thread di 9router (`muse/muse-spark-1.3`, `8853` = `muse/muse-ember-1.1`); 8 cron @ `oc/flint-40b-free` 9router + 3 @ `tencent/hy4-flash:free` nous; huancheng terkonfigurasi tapi tak dipakai | ✅ **Live** — macOS 26.7.1, launchd `ai.hermes.gateway` PID 590, gateway port 9900 (Tailscale 100.100.97.63), 9router 125 model (ukuran 29 Des 2026), huancheng terkonfigurasi (11 model, tidak dipakai thread/cron), MCP 4 (filesystem, github, context7, composio), skill bank 339 skill/1583 file (manifest.json 29 Des 2026), Hermes 403 skill (18 hub + 52 builtin + 333 lokal; 403 enabled/0 disabled), 27 cron entri — 1 aktif / 26 paused |
| 2 | **Claude Code CLI** | Side coding agent | Anthropic — `claude-sonnet-4` | ✅ **Live** — `claude -p "..."` |
| 4 | **Codex CLI** | OpenAI coding agent | OpenAI — Codex CLI | ✅ **Live** — goals DB, logs |
| 5 | **OpenCode CLI** | Standalone coding agent | OpenCode config — 146 skills | ✅ **Live** — ACP headless |
| 6 | **GitHub Copilot** | IDE assistant | GitHub Copilot | ✅ **Live** — VS Code |
| 7 | **Composio** | Tool-integration platform (CLI + Python SDK) | Composio | ⚠️ **MCP only** — MCP terpasang; CLI & Python SDK tidak terdeteksi |
| 8 | **Arena.ai** | AI evaluation sandbox | Arena.ai | 📌 **Backlog** — `sandbox/arena.ai` ada, belum diaktifkan |

### Hermes Orkestrasi (5 Fase — 5 Okt 2026)

| Fase | Nama | Status |
|------|------|--------|
| 1 | Stabilize — cleanup dead components (orchestrator, characters, observer, MC) | ✅ Done — commit `41f5026` |
| 2 | Optimize cron routing — thread khusus 12595 untuk cron output | ✅ Done — commit `3a59b9e` |
| 3 | Cross-thread dispatch manual — `dispatch-to-thread.py` via Bot API | ✅ Done — commit `e810fc1` |
| 4 | Monitoring — `ecosystem-health.py` cron tiap 2 jam | ✅ Done — commit `2bbb330` + `7bdf4e0` |
| 5 | Future — multi-agent orchestration (optional, belum dibutuhkan) | 📌 Deferred |

**Live components:** Hermes gateway (PID 91477), 10 Telegram threads (1 · 802 · 803 · 804 · 1172 · 7402 · 8853 · 12595 · 12707 · 13902), A2A Mac↔Cloud, mac-relay, 9router 125 model (ukuran 29 Des 2026), skill bank 339 skill/1583 file, Hermes 403 skill, 27 cron entri (1 aktif / 26 paused).

**Archived:** Mission Control (off), `agents/orchestrator/`, `agents/characters/`, Observer AI (not installed), Munder Difflin, model selection drafts.

### 🧠 AI-Memory-Collection

**Lokasi:** `~/Desktop/AI-Memory-Collection/` (~1.73 GB)
**Status:** ⚪ **BELUM DIVERIFIKASI** — Hermes tidak kenal folder ini. Referensi di `docs/ai-memory-collection.md` dan DOX chain butuh verifikasi langsung.
**Sumber (klaim):** Snapshot 12 AI tools dari seluruh sistem macOS (16 Jul 2026)

| Tool | Ukuran | Isi Penting |
|------|--------|-------------|
| 01 — Claude Code CLI | 1.8 MB | History, project sessions |
| 02 — Claude Desktop | 7.8 MB | Konfigurasi desktop agent |
| 04 — Codex | 3.0 MB | Goals DB, logs, memories |
| 05 — OpenCode | 17 MB | Config, **146 skills**, plugins |
| 06 — GitHub Copilot | 8 KB | Apps & versions |
| 07 — Continue.dev | 8 KB | Config (OpenCode Zen provider) |
| 08 — AionUI | 24 KB | Skills, assistants, cron |
| 09 — Niu-Odysseus Models | **1.4 GB** | GGUF: LFM2-350M, Qwen3.5-2B |
| 10 — Orca Hooks | 52 KB | 12 hook scripts ✅ dicopy ke `scripts/hooks/` |
| 11 — Cursor | 8 KB | hooks.json, herdr-agent-state |
| 12 — DuetExpertCenter | 235 MB | macOS system AI |

**Dokumen kunci:** `memory.md` (510 baris) — unified knowledge dari seluruh 12 tools.
**Referensi di ekosistem:** `docs/ai-memory-collection.md`, `scripts/hooks/` (12 hooks di-copy).

---
