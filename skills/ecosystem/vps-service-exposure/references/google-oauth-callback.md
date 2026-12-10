# Self-hosted Google OAuth callback (drop a third-party proxy)

Use when an integration must stop going through Composio/managed OAuth and own its refresh token on the user's own Google Cloud project (so quota bills to their project, and a revoked proxy token cannot break it).

## Prereqs the USER must do (you cannot)
1. Google Cloud Console → APIs & Services → Credentials → the OAuth client → **Authorized redirect URIs**: add the exact URI, `https://<host>/oauth2callback` (no trailing slash, no `http`). One character off = `redirect_uri_mismatch`.
2. Enable the target API (e.g. YouTube Data API v3) in the SAME project as the client ID.
3. OAuth consent screen → External, and the user's email in **Test users**.

## Hostname choice
Certificates on Cloudflare cover only one subdomain level (`*.domain.tld`). A `a.b.domain.tld` hostname fails TLS before reaching the origin. Choose level-1 (`oauth.domain.tld`).

Expose the loopback port through the existing tunnel rather than Caddy + open 80/443: add an ingress rule (see SKILL.md token-mode note) + a CNAME to `<tunnel_id>.cfargotunnel.com`.

## Scopes — request every scope the callers will actually call
A single "base" scope rarely authorizes every endpoint an integration uses. Before asking the user to authorize, enumerate the endpoints the routines call and map each to its required scope; missing ones force a full re-consent later (re-open `/auth`), so get them all in the first time.

YouTube Data API v3: the `youtube` scope authorizes channels/videos/playlists but **comment endpoints need `youtube.force-ssl` too** (`commentThreads.list`, `comments.list/insert/delete`, `comments.setModerationStatus`). Ask for both in `SCOPE`:
```
SCOPE = "https://www.googleapis.com/auth/youtube https://www.googleapis.com/auth/youtube.force-ssl"
```
Diagnostic: `403 PERMISSION_DENIED` with `error.details[].reason == ACCESS_TOKEN_SCOPE_INSUFFICIENT` (metadata names the exact service/method) is a **scope** problem, NOT a revoked/expired token — other endpoints working with the same token confirms it. Inspect what Google actually granted with `curl -s "https://oauth2.googleapis.com/tokeninfo?access_token=$TOKEN" | python3 -c 'import sys,json;print(json.load(sys.stdin).get("scope"))'` before touching the token files.

## Files on the VPS
```bash
sudo useradd -r -s /usr/sbin/nologin -d /opt/<name> <name>
sudo mkdir -p /opt/<name> && sudo chown <name>:<name> /opt/<name> && sudo chmod 700 /opt/<name>
```
`/opt/<name>/<name>.env` (mode 600, owner the service user):
```
OAUTH_DIR=/opt/<name>
CLIENT_ID=...
CLIENT_SECRET=...
REDIRECT_URI=https://<host>/oauth2callback
```
Placeholders (`ISI_CLIENT_ID`) let you install and verify the whole path (`/health` 200, `/auth` 302 → accounts.google.com) before the user supplies real credentials — build first, fill secrets last.

### app.py (stdlib only, no pip)
```python
#!/usr/bin/env python3
import json, os, secrets, time, urllib.parse, urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

DIR = Path(os.environ["OAUTH_DIR"]); CID = os.environ["CLIENT_ID"]
CSEC = os.environ["CLIENT_SECRET"]; REDIRECT = os.environ["REDIRECT_URI"]
SCOPE = "<scope url>"
STATE = DIR / "state.txt"; TOKEN = DIR / "token.json"
AUTH = "https://accounts.google.com/o/oauth2/v2/auth"
TOK = "https://oauth2.googleapis.com/token"

class H(BaseHTTPRequestHandler):
    def out(self, code, body, ctype="text/plain; charset=utf-8"):
        b = body.encode(); self.send_response(code)
        self.send_header("Content-Type", ctype); self.send_header("Content-Length", str(len(b)))
        self.end_headers(); self.wfile.write(b)

    def do_GET(self):
        p = urllib.parse.urlparse(self.path)
        if p.path == "/health": return self.out(200, "ok\n")
        if p.path == "/auth":
            st = secrets.token_urlsafe(32); STATE.write_text(st); os.chmod(STATE, 0o600)
            q = urllib.parse.urlencode({"client_id": CID, "redirect_uri": REDIRECT,
                "response_type": "code", "scope": SCOPE, "access_type": "offline",
                "prompt": "consent", "state": st})
            self.send_response(302); self.send_header("Location", AUTH + "?" + q); self.end_headers(); return
        if p.path == "/oauth2callback":
            qs = urllib.parse.parse_qs(p.query)
            code, st = qs.get("code", [None])[0], qs.get("state", [None])[0]
            expect = STATE.read_text().strip() if STATE.exists() else ""
            if not code or not st or st != expect: return self.out(400, "state/code tidak valid")
            data = urllib.parse.urlencode({"code": code, "client_id": CID, "client_secret": CSEC,
                "redirect_uri": REDIRECT, "grant_type": "authorization_code"}).encode()
            try:
                req = urllib.request.Request(TOK, data=data, headers={"Content-Type": "application/x-www-form-urlencoded"})
                with urllib.request.urlopen(req, timeout=30) as r: tok = json.load(r)
            except Exception as e: return self.out(502, "gagal tukar kode: %s" % e)
            tok["expiry"] = time.time() + tok.get("expires_in", 3600)
            TOKEN.write_text(json.dumps(tok, indent=2)); os.chmod(TOKEN, 0o600)
            STATE.unlink(missing_ok=True)
            return self.out(200, "<h3>OAuth berhasil</h3>", "text/html; charset=utf-8")
        self.out(404, "not found\n")

    def log_message(self, fmt, *a): pass

ThreadingHTTPServer(("127.0.0.1", <port>), H).serve_forever()
```

### get_access_token.py (what routines call)
Self-loads the env file so it works outside systemd; prints only the access token, refreshes when `expiry` is under 60 s away; preserves `refresh_token` across refreshes.
```python
ENV_FILE = Path("/opt/<name>/<name>.env")
for line in ENV_FILE.read_text().splitlines():
    if line.strip() and not line.startswith("#") and "=" in line:
        k, v = line.split("=", 1); os.environ.setdefault(k.strip(), v.strip())
# read token.json; if expiry > now+60 and access_token: print & exit
# else POST grant_type=refresh_token, write back with fresh expiry, print access_token
```
Install both `-o <name> -g <name> -m 750`.

### Thin REST wrapper for callers (keeps token out of argv/logs)
Give routines a single CLI that mints the token itself and fires the request, so no caller ever handles or prints the token:
```python
# yt-api.py — sudo-callable; usage: yt-api.py <endpoint> key=value [key=value ...]
token = subprocess.check_output(["sudo", "-n", TOKEN_BIN], text=True).strip()
req = urllib.request.Request(BASE + endpoint + "?" + urlencode(params),
    headers={"Authorization": "Bearer " + token, "Content-Type": "application/json"}, method=method)
```
Add the wrapper to the sudoers NOPASSWD line alongside `get_access_token.py`. **Pass each query parameter as a separate argv item** — a single `part=snippet&mine=true` string gets URL-encoded into one broken param and returns `400 No filter selected` / `Invalid filter`. Values may contain commas (`part=snippet,statistics`) and are fine.

## systemd unit
```ini
[Unit]
Description=OAuth callback
After=network-online.target
Wants=network-online.target
[Service]
Type=simple
User=<name>
EnvironmentFile=/opt/<name>/<name>.env
WorkingDirectory=/opt/<name>
ExecStart=/usr/bin/python3 /opt/<name>/app.py
Restart=always
RestartSec=5
NoNewPrivileges=true
PrivateTmp=true
[Install]
WantedBy=multi-user.target
```

## Let routines mint tokens without ever seeing the secret
```bash
echo 'agentuser ALL=(ALL) NOPASSWD: /opt/<name>/get_access_token.py' | sudo tee /etc/sudoers.d/<name>-token
sudo chmod 440 /etc/sudoers.d/<name>-token
```
Routines then do `TOKEN=$(sudo -n /opt/<name>/get_access_token.py)` and call the REST API directly.

## Verify
- `curl -s https://<host>/health` → `ok`
- `curl -s -o /dev/null -w '%{http_code}' https://<host>/auth` → `302`, and the `Location` must contain the real client_id
- After user authorizes: `TOKEN=$(sudo -n /opt/<name>/get_access_token.py)` then a cheap identity call (e.g. `channels?part=snippet&mine=true`) — JSON with their account = done.

## Video upload & quota budget (YouTube)
- Prefer a **direct resumable upload from the local file** over staging through third-party file hosts + a proxy's multipart tool — the staging chain is what produces corrupt/Unplayable videos. `POST` session init to `https://www.googleapis.com/upload/youtube/v3/videos?uploadType=resumable&part=snippet,status` with a JSON body (`snippet` incl. `categoryId`, `status.privacyStatus`) plus `X-Upload-Content-Type` / `X-Upload-Content-Length`, read the `Location` header, then `PUT` the file in ~4 MiB chunks with `Content-Range: bytes <start>-<end>/<total>`. A `308 Resume Incomplete` with a `Range` header is the expected chunk ack, not an error — resume from the returned byte offset.
- **Validate the upload path without publishing anything**: send only the first chunk and stop after the `308`. A session init returning `Location` plus a `308` ack proves the whole mechanism; the abandoned session creates no video. This is safer than a real test upload against a live channel.
- Budget quota per operation (YouTube Data API v3): read calls (`channels.list`, `videos.list`, `commentThreads.list`, `playlists.list`) ≈ 1 unit/page; writes (`comments.insert`, `playlistItems.insert`, moderation) ≈ 50; a video upload ≈ 1600. Default daily allowance is 10,000 units per project, so a few uploads plus routine reads stay well under it — but say the cost out loud when uploading in bulk.

## Pitfalls
- **Consent screen in Testing ⇒ refresh token dies in 7 days.** Weekly re-auth via `/auth` is the cost of not publishing (publishing a sensitive scope triggers Google verification). Say this up front so a token dying after a week isn't debugged as a bug.
- **`localhost` redirect URIs only work when the browser is on the same machine as the callback server** — with a VPS backend and a laptop browser, always use the public HTTPS host.
- **The callback hostname is baked into the client ID's allowed URIs** — changing the host later means editing the Google Console entry too, not just the env file.
- **OAuth install is not the migration.** The caller still using the managed proxy keeps failing (403 revoked token) until its code is rewritten to use `get_access_token.py`; state that remainder explicitly rather than reporting the job done.
- **Credential download from the Console is a secret-bearing artifact.** The `client_secret_<id>_<rand>.apps.json` file has `{web:{client_id, client_secret, project_id, redirect_uris}}`. Parse `web.client_id`/`web.client_secret` straight into the 600 env file without echoing the secret, confirm `web.redirect_uris` matches the chosen level-1 redirect URI, then DELETE the downloaded file from disk (including cache/documents copies) and verify no duplicate remains. Never paste the secret into chat.
- **A token that passes the identity call is not proof every endpoint works.** Verify one cheap call per endpoint family the routines use (e.g. `channels?mine=true` AND `commentThreads?...`) right after authorization — a scope gap only surfaces on the specific endpoint that needs it.
