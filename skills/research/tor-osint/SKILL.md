---
name: tor-osint
description: "Tor research: daemon setup, circuit proof, onion search"
version: "1.1.0"
author: Afrizal Munthe
license: MIT
tags: [tor, onion, osint, research, opsec]
metadata:
  hermes:
    tags: [tor, onion, osint, research, opsec]
    related_skills: []
---

# Tor OSINT — Read-Only Research via the Tor Network

## When to Use
- "cari data X di deepweb", "uji akses Tor", "riset .onion"
- Verifying breach/exposure claims through Tor-accessible sources

Host-side Tor daemon + curl; no device root or Orbot required. Every access is read-only: no logins, no dump downloads, no PII handling, no closed-forum accounts.

## Procedure

1. **Start the daemon per session** (no launchd, no cron — laptop is not a server): `tor --SocksPort 127.0.0.1:9050 --DataDirectory ~/.tor`; wait for `Bootstrapped 100% (done)` in the log.
2. **Prove the circuit before any research:** `curl --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip` must return `IsTor:true` with an IP different from the direct connection. A `200` with `IsTor:false` means the request bypassed Tor — stop and fix the proxy flags (`--socks5-hostname`, not `--socks5`, so `.onion` names resolve through the proxy).
3. **Search via the DuckDuckGo onion service with GET query params** (`/html/?q=...`); parse result titles/snippets from the returned HTML. POSTing to the same endpoint returns 200 with an empty result page — use GET only.
4. **Expect clearnet 403s.** Large sites block Tor exit nodes with anti-bot 403s. That is exit policy, not a dead circuit — re-verify the circuit (step 2) and move to another source instead of retrying the same URL.
5. **Prefer sources that serve Tor.** Tracker pages/APIs that return 200 through the SOCKS proxy often embed their datasets as JSON in the page — extract counts and names from the embedded blobs; no JS rendering needed for those.
6. **Prefer a tracker's API country endpoint over its page-embedded counts.** A tracker's front-page dataset can be partial (a visible country count far below the full set) — the API's per-country endpoint returns the complete victim list. Discover endpoints from the API docs page (a bare `/v2/...` path may 302 to `/apidocs/`; the docs list the free no-auth endpoints), respect the stated rate limit (e.g. one request per minute per endpoint — sleep between calls), and record code + bytes per call. Concrete endpoint map and field keys: `references/ransomware-live-api.md`.
7. **Source genuine .onion targets from a public catalog, don't guess addresses.** A maintained list (e.g. Ransomware-Intel `data/onions.csv`: address, operator, last-probed reachability) gives the enumeration; probe each candidate through the SOCKS proxy and record code + bytes. Distinguish reachability (HTTP 200 + body means the hidden service is up) from the content finding (named victims or not) — an up site with no hit is a negative result, not a dead end.
8. **Record per source:** URL, HTTP code, byte size, exit code. A claim of Tor access is valid only with a 200 + real content body through the proxy.
Embed data in static dashboards; never fetch at view time. A `file://`-opened page blocks `fetch()` to sibling JSON (CORS) and renders empty with no error — embed the dataset as a JS literal at build time so the page works from disk and over HTTP alike. Charts (e.g. per-year counts on `<canvas>`) compute from the embedded literal — no external library or runtime fetch.
10. **Opening sensitive tracker fields needs explicit owner approval.** Victim descriptions, per-victim `.onion` claim URLs, ransom terms, and deadlines are one step from stolen material — presenting them turns a dashboard into an index of it. Default to name/group/sector/date only; escalate with a graded choice (descriptions only vs full links) and record whose approval lifted the boundary.

## Boundaries (always on)

- Read-only: no account creation, no authenticated sessions, no dump downloads, no searching for named individuals' PII.
- Closed forums requiring accounts are out of scope for unauthenticated probes — record as unreachable-without-auth, not as empty.
- Keep the daemon lifecycle per-session and manual; no persistence beyond the session.

## Repo/status audit

When the work is a research repo rather than a single query, audit it before reporting status:

1. Clone read-only to scratch; compare local and remote:

```bash
git -C <repo> status --short --branch
git -C <repo> rev-parse HEAD
git ls-remote origin HEAD
```

Treat dirty/uncommitted/behind as workflow state, not as a finding. If remote is unavailable, report `UNCHECKED` plus the reason; do not infer remote state from local history.

2. Inspect artifacts without dumping sensitive content: count only (`incidents`, `victims_id`, groups, sources), list top-level keys, and report aggregate counts plus generation/date fields. Do not print victim IDs, `.onion` URLs, descriptions, or ransom terms into chat/logs; if provenance matters, use counts or file hashes.
3. For a static dashboard, compare the embedded `generated`/data version with the dataset file before calling it current. A stale embedded literal is a dashboard defect even when the repo is clean; update the embedded data, not only the JSON.
4. Report environment state separately from findings: a stopped Tor daemon, closed 9050, or no `adb devices` means access is unavailable now; it is not evidence that a hidden service is dead. Re-check before retrying.

### Handoff to another host (target cannot pull the private remote)

Use when continuing the repo on another machine/host and the target has no valid credential for the private remote. Check `git ls-remote` first; if it fails, do not claim clone/push is available. Hand off a snapshot plus a handoff note instead.

1. Snapshot: `tar --exclude='./.git' -czf <bundle>.tar.gz -C <parent> <repo>`; include the working tree, data, docs, and scripts; exclude `.git`, caches, and secrets. Record size, SHA-256, and entry count. If the remote is unreachable, keep the snapshot as the only copy.
2. Deliver with stdin redirection: `ssh <host> "cat > <dst>" < <bundle>`; then verify remote `sha256sum`, size, owner/mode, and `tar -tzf | wc -l` before extraction. Never use `ssh ... "cat > <dst>"` without the local `<` redirect — the remote file can be empty or mismatched.
3. Handoff note: state repo HEAD/branch/status, data counts and generation timestamp, dashboard embedded version vs dataset, environment availability (Tor/9050, ADB devices, listeners), scope/boundaries, next steps, acceptance criteria, and owner decisions. Do not paste victim IDs, `.onion` URLs, descriptions, or ransom terms; use counts/hashes.
4. If the target must commit/push/deploy, mark that as an owner decision plus required credential/approval; do not imply keys or rights are present. Keep private/repo access out of the bundle.

## Static dashboard lifecycle

- Serve from the dashboard directory with a fixed loopback port and a recorded PID:
  `python3 -m http.server 8000 --bind 127.0.0.1 --directory <dashboard>`
- Before calling it live, confirm both server and content: `curl -I http://127.0.0.1:8000/`, parse the `<title>` from the HTML, and compare the embedded `generated`/data version with the source dataset. A 200 only proves the file is served, not that the dashboard is current.
- Report the URL, PID, port, and the exact stop/restart command (`kill <pid>`; restart the same command). Do not leave an undocumented background server; if the port is already used, choose a free port and verify it with `lsof -nP -iTCP:<port> -sTCP:LISTEN`.
- A static server is not a daemon. If the session ends or the machine reboots, the dashboard is gone; say that instead of implying it will stay up.

## Pitfalls

- A clean repo can still be stale: `git status` only proves no local changes, not that data or the dashboard are current. Check generation timestamps/artifact versions separately.
- When the user names a dashboard/app, find the listener/process that serves it and match its working directory; do not open the only localhost port by default. If the named app is down, start its static server or report UNREACHABLE — do not substitute an unrelated service.
- Do not claim a clone/push worked from an auth-failing or empty remote. Verify `git ls-remote` and use a snapshot plus checksum when it fails; an empty remote file is not delivery.
- Do not infer Tor/ADB availability from an installed browser/app; check the daemon/port and device list before reporting access.

- A phone's Tor Browser is not a proxy path: it exposes no SOCKS port over ADB and its app data dir is unreadable without root — a live browser PID proves nothing about proxy availability. Proxy access needs Orbot on the device or a host-side daemon; verify with a SOCKS curl returning 200 before claiming Tor access.
- A 403 through Tor is usually the site's exit-node policy, not a failing circuit — confirm with check.torproject.org before diagnosing further.
- An onion search yielding zero results may be a method problem, not an absent topic — the same query over GET returns results where POST returned an empty page. Switch method before concluding absence.
- Leak-site front pages show only current victims — old incidents age off, so a no-hit on the front page proves nothing about historical victims. Cross-check the site's archive/API or a tracker (ransomware.live) before concluding absence.
- When image review refuses a screenshot (content filter on leak descriptions or .onion links), verify render from dumped DOM text instead — headless `--dump-dom` with `--virtual-time-budget=8000` so page JS finishes rendering first, then parse the rendered table rows and link counts from the dumped markup. The filter blocks pixels, not markup.
