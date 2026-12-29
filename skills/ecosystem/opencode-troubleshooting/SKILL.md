---
name: opencode-troubleshooting
description: OpenCode errors, config, and remote access setup.
version: 1.1.0
author: Hermes
license: MIT
metadata:
  hermes:
    tags: [opencode, cli, desktop, troubleshooting, config]
    related_skills: [hermes-agent, hermes-tool-backend-triage]
---

# OpenCode Troubleshooting

## When to Use
- OpenCode CLI or Desktop errors, crashes, or unexpected behavior
- After config changes or when switching between CLI and Desktop
- Free tier model errors, API key errors, snapshot failures
- MCP server connection failures
- Exposing an OpenCode service (Mac or VPS) to OpenCode Mobile: pairing, HTTPS origin, tunnel, custom domain
- Reviewing or continuing an exported OpenCode session JSON: deciding whether it is a usable task brief or a full transcript, and what state still needs checking

## Trigger
OpenCode CLI or Desktop errors, crashes, or unexpected behavior — especially after config changes or when switching between CLI and Desktop.

## Procedure

### Step 1: Read Logs First
- **CLI**: `~/.local/share/opencode/log/opencode.log`
- **Desktop**: `~/Library/Application Support/ai.opencode.desktop/logs/` — subdirectories named `YYYYMMDDHHMMSS/`
- Check both `main.log` and `renderer.log` for Desktop

### Step 2: Check Whether the Service Is Actually Running

"Service port already in use" is a *symptom*, not a diagnosis — before blaming a leftover
OpenCode process, find out who really owns the port. Do not assume your own edit caused it;
this error is frequently unrelated to any config or credential change.

```bash
# does the OS agree the port is free?
python3 -c "import socket;s=socket.socket();s.bind(('127.0.0.1',<port>));print('BEBAS');s.close()"

# who listens, and as which process?
lsof -nP -iTCP:<port> -sTCP:LISTEN
netstat -anv -p tcp | grep <port>
```

Then read the owning socket's service name from the last column of `netstat -anv`:

- **`io.tailscale.ipn:NNNN`** — a Tailscale system extension grabbed the port. OpenCode then cannot
  bind and fails with exactly this message. Stopping Tailscale frees it. Tailscale picks from the
  **same ephemeral range** the OS uses for `bind(port 0)` — confirm by binding port 0 a few times
  and noting the range — so this collision is rare but real.
- **`node`, `next-server`, `python`** — another local service holds it. Move OpenCode off the port
  (`opencode service set port <port>`) rather than killing the other process.
- `lsof` not showing the listener while `netstat` does is normal for system extensions; trust
  `netstat -anv`, it names the owning service.

**The `lsof`/`netstat` disagreement is the tell.** When `lsof -iTCP:<port>` reports only an
outbound connection to the port and no listener, but `netstat -anv` shows the port `LISTEN` with
a service name, the listener belongs to a system extension — not to any process you can `pgrep`.

### Step 3: Check Config Precedence
- `opencode.jsonc` **overrides** `opencode.json` — if both exist, only `.jsonc` is used
- To use `.json` instead: `mv opencode.jsonc opencode.jsonc.disabled`
- Config location: `~/.config/opencode/`

### Step 3a: Pin the Context Window for a Custom Provider

Custom providers whose `/v1/models` does not advertise a context window make OpenCode fall back
to a small default and compact far too early. Pin the limit on the CLIENT; a server-side edit is
neither required nor sufficient.

1. Check which config key the live file uses BEFORE copying a snippet from another agent:
   `provider` (singular) is deprecated in the OpenCode schema, `providers` (plural) is current.
   Validate against `https://opencode.ai/config.json` — `properties.provider.deprecated` and
   `$defs.Config.ModelEncoded.limit` — then patch the existing block instead of replacing it.
2. Set `providers.<name>.models.<model>.limit.context` to the intended window (e.g. `65536`);
   leave `output` untouched unless asked.
3. Back up with timestamp and preserved mode: `cp -p ~/.config/opencode/opencode.json ~/.config/opencode/opencode.json.bak-$(date +%Y%m%d-%H%M%S)`.
4. Prove the edit: `python3 -c 'import json; ...'` for valid JSON plus the exact value, and
   `diff <backup> <current>` to show only that value changed. Mode must stay `600`.
5. Restart and prove the service: `opencode service restart`, then compare the PID from
   `pgrep -f '/bin/opencode serve --service'` and curl the URL printed by `opencode service status`.
   Do not touch unrelated `opencode-pty` daemons.
6. If the upstream endpoint is down, report the config fix as verified but live model behavior as
   UNCHECKED with the reason — a service restart is not a model smoke test.

### Step 4: Check Model Availability
- Free tier models (`opencode/hy3-free`) only work inside Desktop app — CLI rejects them with "OpenCode's free tier can only be used from within OpenCode"
- For CLI, use a local provider (e.g., 9router at `http://localhost:20128/v1`)
- Check available models: `curl -s http://localhost:20128/v1/models`

### Step 5: Validate API Key Format
- OpenCode rejects dummy/test API keys even if the provider accepts them
- Use the real key from `~/.hermes/.env` or equivalent
- Check key exists: `grep '^PROVIDER_API_KEY=' ~/.hermes/.env`

### Step 6: Distinguish a Credential From a Provider Definition

`opencode auth list` showing a provider row does **not** mean a credential exists. It reports
provider *definitions* — what the CLI is capable of reading — so those rows persist after every
credential is deleted and will reappear as soon as the variable is set again.

```bash
opencode auth list --format json   # connections:[{"type":"env","name":"X"}] = a DECLARATION
opencode auth logout <id>          # fails "Pass a credential ID or label" = nothing stored to remove
```

Proof it is a definition, not a credential:

```bash
sqlite3 'file:~/.local/share/opencode/opencode.db?mode=ro' 'select id,integration_id,label from credential;'
zsh -lic 'for v in A B C; do eval "val=\$$v"; [ -n "$val" ] && echo "$v=ADA"; done'
```

Stored credentials live in `~/.local/share/opencode/opencode.db` table `credential`
(`integration_id='opencode'`, `label='Personal'` = the OAuth sign-in). A real API key lives in
`~/.local/share/opencode/auth.json`. Zero rows in `credential` and an empty env means the CLI
still *lists* the provider but has no access to it — the list is not evidence of a leak.

**A key a running process holds is not the key you deleted.** A long-lived `opencode serve` keeps
its environment in RAM, so `ps eww <pid>` still shows the variable after the file was cleaned.
Compare by hash, never by value:

```python
import hashlib, re, subprocess
pk = re.search(r'VAR=(\S+)', subprocess.run(['ps','eww',pid],capture_output=True,text=True).stdout).group(1)
print(hashlib.sha256(pk.encode()).hexdigest()[:10])
```

A different hash means it came from the interactive session, not from the file you edited. Search
for it in files (`val.encode() in open(p,'rb').read()`) — no match means it exists only in RAM and
the process must be restarted to release it. Never edit a process's memory; restart it, and only
when the user's work in it is done.

### Step 6a: IP-Level Abuse Blocks (Not Account, Not Config)

Error string: `"This isn't related to your account"` or `"detected abusive traffic from this IP address"`.
This is an **IP-level block** on OpenCode's free gateway — shared NAT IPs get flagged by other
users. Config and credentials are irrelevant. Diagnosis:

1. Confirm the error string in logs contains `abusive traffic` / `isn't related to your account`.
2. Check if other tools work from the same IP (e.g., 9router local, other APIs) — if they do, it's IP-specific to OpenCode.
3. Check if a VPN/proxy is active: `env | grep -iE "proxy|vpn"`.
4. Check current public IP: `curl -sS https://api.ipify.org`.

Solutions (in order of preference):
- Use a local provider (9router) — bypasses the block entirely.
- Restart router for a new IP (if ISP is dynamic).
- Wait — blocks can last hours to days with no guarantee.
- Subscribe to OpenCode Go for IP-independent access.

**Do not** waste time re-checking config or re-validating credentials when this error appears.

### Step 6b: Credential Cleanup Procedure

When the user asks to purge all API keys and OAuth tokens from OpenCode:

```bash
# 1. Delete all credential rows from the DB
sqlite3 ~/.local/share/opencode/opencode.db "delete from credential;"

# 2. Remove the auth.json file (contains zenmux API key)
rm -f ~/.local/share/opencode/auth.json

# 3. Remove any apiKey from provider config
#    (edit opencode.json — delete the "apiKey" line under provider options)

# 4. Grep for any remaining token strings in config
grep -rl "sk-\|zenmux" ~/.config/opencode/ 2>/dev/null

# 5. Verify environment has no OPENCODE/ZENMUX vars
env | grep -iE "OPENCODE|ZENMUX" || echo "(clean)"
```

After cleanup, verify with:
```bash
sqlite3 ~/.local/share/opencode/opencode.db "select count(*) from credential;"
# should be 0
```

### Step 6c: Global Instruction File (AGENTS.md)

OpenCode has **no system-prompt field** in `opencode.json` — model instructions come from
`AGENTS.md`: `~/.config/opencode/AGENTS.md` (global, every session) and `<project>/AGENTS.md`.
A global file overrides the model's default operating rules for ALL sessions, so treat it as
high-blast-radius config, not a per-project note.

Verify it is actually in force rather than assuming the file is read: run the same question once
with the file present and once with it removed, and compare what the model says its own rules are.

Headless probe (no TUI, private server, does not touch the background service):

```bash
opencode run --standalone -m 9router/oc/<model> "State your operating rules in one line."
```

**Menghapus file belum cukup untuk membatalkan eksperimen instruksi.** OpenCode meng-cache isinya
menjadi teks dan menyimpan sesi-sesi yang dibentuknya. Bersihkan keduanya:

```bash
sqlite3 ~/.local/share/opencode/opencode.db \
  "PRAGMA foreign_keys=ON; DELETE FROM session_v2 WHERE id LIKE 'ses_%';"
sqlite3 ~/.local/share/opencode/opencode.db \
  "DELETE FROM instruction_blob WHERE value LIKE '%<frasa khas dari instruksi>%';"
```

`session_v2` melakukan cascade ke `session_message` dan `session_part` hanya bila
`PRAGMA foreign_keys=ON` — sqlite3 CLI mematikan FK secara default, jadi tanpa pragma itu baris
anak tertinggal. Konfirmasi nol baris tersisa sebelum melaporkan bersih.

### Step 6d: Inspect Desktop Sessions After a Restore or Reinstall

When the user asks whether OpenCode sessions survived a reinstall, restore, or device move,
inspect both the CLI state and the Desktop SQLite stores. `~/.local/state/opencode` alone is
not the full desktop session history.

1. CLI/TUI state: `~/.local/state/opencode/prompt-history.jsonl`, `service.json`,
   `latest/tui/*.json`. Read `service.json` with a redaction filter: it contains `password`.
   Do not print the password.
2. Desktop session previews: `~/Library/Application Support/rune-opencode/opencode.sqlite`
   and `~/Library/Application Support/rune-opencode.stable/opencode.sqlite`. Query:
   ```bash
   sqlite3 "$HOME/Library/Application Support/rune-opencode/opencode.sqlite" \
     'select server, session, updated_at from session_preview limit 20;'
   ```
   `updated_at` is milliseconds since epoch. A healthy store has rows in `session_preview`
   (server usually `sidecar`) plus keys in `document` such as `prompt-history.v1`.
3. If the active Desktop app holds the DB, normal `sqlite3` may report `database is locked`.
   Use an immutable read-only URI for inspection:
   ```python
   import sqlite3, pathlib
   p = pathlib.Path.home() / "Library/Application Support/rune-opencode.stable/opencode.sqlite"
   con = sqlite3.connect(f"file:{p}?mode=ro&immutable=1", uri=True)
   ```
4. Report the latest session timestamp and the channel (`rune-opencode` vs `rune-opencode.stable`)
   without dumping session contents. If previews exist only in one channel, state that; do
   not conclude the other channel is missing unless it was expected to contain sessions.

### Step 7: Check Snapshot Errors
- Symlink paths cause `failed to capture snapshot` errors: `pathspec '...' is beyond a symbolic link`
- Add problematic paths to `ignore` array in config

### Step 8: Expose the Service to OpenCode Mobile

**Diagnose auth before network.** An HTML shell returning `200` is not proof the app works. OpenCode
serves a static app shell while its API still requires auth: `/` can be 200 while `/api/config`
or `/api/session` returns 401 with `WWW-Authenticate: Basic realm="Secure Area"`. In that state
the tunnel/DNS is fine and the phone/app is missing credentials; do not rebuild the tunnel or
re-create the pairing link as the first move.

1. Probe the public HTTPS origin with a curl-like User-Agent and check three layers: DNS (public
   resolver), HTTPS status (`/`), and API auth (`/api/config` or `/api/session`).
2. If `/` is 200 and `/api/*` is 401 Basic, test the shared service credentials. For a Niumination
   Cloudbaik host the shared username is `opencode`; the password lives in
   `/root/.config/opencode/secrets/service.json` (mode 600). Read it only to probe, never print
   it. A correct password returns 200 for `/api/config`; a wrong one returns 401.
3. Keep the service on loopback. Map the public HTTPS origin to `127.0.0.1:<port>` with a
   tunnel or reverse proxy. Do NOT run `opencode service set hostname 0.0.0.0` just to let a
   phone reach it — that puts a shell-equivalent agent on every LAN segment.
4. For a public HTTPS origin use `opencode pair --url https://<host>` and hand the one-time
   link/QR to the owner out-of-band. `--url` only rewrites the address inside the link; it does
   not verify reachability. A pairing link expires in about five minutes and carries the serve
   password — never paste it into chat, repos, or docs.
5. Verify reachability separately from pairing: public-resolver DNS, `curl -I` on the HTTPS
   origin, and tunnel origin status. Pairing is meaningless until the phone can reach the origin.
6. Treat `opencode service set password <value>` as a config write on a live daemon; verify the
   PID before/after and restart only when the owner asked or when auth must be proven. Capture the
   new PID and disclose it if it changed. Pairing links created before the password change carry
   the old password — regenerate them.
7. Do not mix `oc.niumination.id` (Cloudbaik root service) with `oc.abstract.biz.id` (Mac/legacy)
   as if they were one tunnel. Check which origin the app is configured to use before changing
   DNS or pairing; a pairing link is tied to one origin.

Route decision table, Cloudflare Tunnel recipe, DNS authority check, LaunchAgent pattern,
password rotation, auth probes and rollback: `references/remote-access.md`.

## Pitfalls

- **Upgrading replaces the binary but not the running service — check all three surfaces before calling the version settled.** `opencode upgrade` swaps the Cellar version and the `/usr/local/bin/opencode` symlink, while a long-lived `opencode serve --service` keeps running the binary path it was started with, and a bundled Desktop app keeps its own bundle version. Probe them separately: `opencode --version` (symlink target), `ps -p <service-pid> -o command=` (which Cellar version the daemon holds), and the app's `CFBundleShortVersionString`. Report the desync and the `opencode service restart` that resolves it; an upgrade is not complete until the service is restarted.
- **`command not found` after a Homebrew upgrade means the symlink is missing, not the package.** A tap formula that installs the same binary name as a core formula can sit in Cellar but stay unlinked after `brew upgrade`. Confirm with `brew list --formula --full-name | grep -i <name>` and `brew list <tap>/<formula>` (shows the Cellar binary path), then `brew link --dry-run <tap>/<formula>`; `Would link: /usr/local/bin/<name>` is the proof. Fix with `brew link <tap>/<formula>` — do not reinstall, downgrade, or edit PATH. Verify in a login shell (`zsh -lic 'command -v <name> && <name> --version'`) because the reported failure came from an interactive terminal.
- **Rollback needs the old version, and the package manager may have already deleted it.** After an upgrade the previous Cellar version is often gone, so "just downgrade" is not always available — before upgrading, note the current version and where its bottle/tap lives. State this in the disclosure so the owner knows the cost of reversal.
- **`opencode` with no subcommand opens an interactive TUI, it is not a health probe.** Diagnosing from a shell call means reading logs, DB rows, and the service status — never launching the TUI. Same for any CLI whose bare invocation is interactive; the `serve`/`models`/`auth`/`session` subcommands are the non-interactive surface.
- **A config snippet from another agent can use a deprecated schema key — validate against the live schema before adopting it.** OpenCode marks `provider` (singular) deprecated and defines custom model overrides under `providers.<name>.models.<model>.limit.context`; copying the older shape over a working `providers` block silently drops the pin. Fetch `https://opencode.ai/config.json`, check `$defs.Config.ProviderEncoded` / `Config.ModelEncoded`, then patch the existing block in place.
- **A pinned context window is not proven by a service restart.** Verify the JSON value, the backup diff, the new service PID and its HTTP status. If the upstream provider is unreachable, state UNCHECKED for live behavior instead of claiming the compaction problem is fixed.
- **JSONC overrides JSON**: If both `opencode.json` and `opencode.jsonc` exist, only `.jsonc` is used. Disable one to use the other.
- **Free tier is Desktop-only**: CLI rejects free tier models. Use a local provider (9router) for CLI usage.
- **Dummy keys rejected**: OpenCode validates API key format even if the provider doesn't enforce it. Always use the real key.
- **Model must exist in provider**: The model ID must exist in the provider's `/v1/models` endpoint. `combo-delegasi` is a Hermes concept, not a 9router model ID.
- **Symlinks break snapshots**: Paths under symlinks (e.g., `~/.config/zsh-abbr/`) cause `pathspec is beyond a symbolic link` errors. Add to `ignore` array.
- **Desktop logs are timestamped subdirectories**: Not flat files — look in `logs/YYYYMMDDHHMMSS/`.
- **MCP server errors are separate**: `spider` (401) and `computer` (cua-driver) errors are auth/daemon issues, not config issues.
- **A listed provider is not a credential**: `opencode auth list` reports definitions. Rows survive deletion of every credential. Check `credential` table and the environment instead of treating the list as evidence.
- **The port error is usually not your fault**: "Managed service port ... already in use" is most often a Tailscale system extension holding the port. Confirm the owner via `netstat -anv` before changing anything, and tell the user the change was unrelated to your earlier cleanup.
- **A running service keeps old env in RAM**: `ps eww <pid>` can show a key the files no longer contain. Hash-compare, and restart the service to release it rather than hunting the key in files that never had it.
- **OpenCode config does NOT interpolate env vars**: `"apiKey": "${VAR}"`, `"apiKey": "env:VAR"`, and `"apiKey": "VAR"` all send the literal string to the provider. The AI SDK `@ai-sdk/openai-compatible` reads `apiKey` directly from options, not from `process.env`. Setting `OPENAI_API_KEY` in the shell does NOT help when `apiKey` is absent from config. The only working approach is to write the literal key value into `opencode.json` — there is no env-var indirection. If the user refuses plaintext keys in config, the alternative is a shell wrapper that sets `OPENAI_API_KEY` AND the config has no `apiKey` field, but this only works if the SDK version supports env fallback (verify with a test call before assuming).

- **A global instruction file outlives its file.** Menghapus `~/.config/opencode/AGENTS.md` tidak mengembalikan model: teksnya tetap ada di `opencode.db` (`instruction_blob`) dan di sesi-sesi yang terbentuk saat file itu aktif. Bersihkan keduanya, atau pembaca berikutnya menemui instruksi yang seharusnya sudah tidak berlaku.
- **An instruction experiment is not clean until the DB is checked.** Menghapus file lalu melaporkan "bersih" berdasarkan pemeriksaan berkas saja menyesatkan — `instruction_blob` dan sesi-uji masih memuat isi instruksi. Verifikasi dengan query hitung, bukan dengan melihat sistem berkas.
- **Do not restart a live service to make a change the owner did not ask for.** When adding remote access around an existing `opencode serve --service`, tunnel to loopback instead; `opencode service restart` churns the PID and can violate an explicit "do not stop the running service" constraint. Check PID before and after and report it as proof.
- **Interactive `cloudflared tunnel login` cannot run unattended.** It opens a browser and waits for owner action, so a foreground timeout kills it — that is not an auth failure. Stage it for when the owner is at the machine and prove completion by the existence of `~/.cloudflared/cert.pem`, not by exit code.
- **A pairing link that was generated is not a network test.** `opencode pair --url` only rewrites the address printed in the link; it neither binds a port nor checks DNS. Confirm the CNAME at public resolvers and `curl -I` on the HTTPS origin before asking the owner to scan.
- **A 200 HTML shell is not a working app.** OpenCode can serve `/` while `/api/config` or `/api/session` returns 401 Basic. Treat that as missing client credentials, not a broken tunnel; probe `/api/config` with the shared `opencode` user and current password before rebuilding anything.
- **Do not mix two OpenCode origins.** `oc.niumination.id` (Cloudbaik) and `oc.abstract.biz.id` (Mac/legacy) are different services/tunnels. A pairing link is tied to its origin; changing one does not move the app to the other.
- **A Cloudflare tunnel run token is not an API token.** `cloudflared tunnel run --token ...` credentials only run an already-created tunnel; creating the tunnel and its CNAME needs an account API token with Tunnel:Edit and Zone:DNS:Edit. Probe verify/zones/accounts before use. Any token pasted into chat is exposed — rotate it after setup.

## Verification
After fixing config, verify with:
```bash
opencode run --model <provider>/<model> "Reply with exactly: OK"
```

## References
- `references/9router-config.md` — Working config for 9router as local free provider
- `references/remote-access.md` — Pairing flags, route choice, Cloudflare Tunnel setup, DNS authority, verification and rollback
- `references/session-export-review.md` — inspecting an export, detecting missing assistant/tool content, and choosing brief vs replay