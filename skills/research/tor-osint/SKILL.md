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

## Reporting

- Label transport and source separately: a verified Tor circuit fetching a clearnet page is a Tor-transported clearnet finding, not a deepweb finding. Only content served from a `.onion` address counts as genuine hidden-service evidence — state which each finding is.

## Pitfalls

- A phone's Tor Browser is not a proxy path: it exposes no SOCKS port over ADB and its app data dir is unreadable without root — a live browser PID proves nothing about proxy availability. Proxy access needs Orbot on the device or a host-side daemon; verify with a SOCKS curl returning 200 before claiming Tor access.
- A 403 through Tor is usually the site's exit-node policy, not a failing circuit — confirm with check.torproject.org before diagnosing further.
- An onion search yielding zero results may be a method problem, not an absent topic — the same query over GET returns results where POST returned an empty page. Switch method before concluding absence.
- Leak-site front pages show only current victims — old incidents age off, so a no-hit on the front page proves nothing about historical victims. Cross-check the site's archive/API or a tracker (ransomware.live) before concluding absence.
- When image review refuses a screenshot (content filter on leak descriptions or .onion links), verify render from dumped DOM text instead — headless `--dump-dom` with `--virtual-time-budget=8000` so page JS finishes rendering first, then parse the rendered table rows and link counts from the dumped markup. The filter blocks pixels, not markup.
