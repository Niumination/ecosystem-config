---
name: vps-remote-access
description: Use when exposing a loopback VPS service over Tailscale.
version: 0.1.0
author: Hermes ZB
license: MIT
metadata:
  hermes:
    tags: [Tailscale, VPS, Remote-Access, Networking]
    related_skills: [staged-bundle-deployment]
---

# VPS Remote Access (Tailscale)

## When to Use

- "Give me access to the dashboard from anywhere."
- "Install Tailscale on the VPS."
- "I can't access <ts.net URL> from my phone."

Expose a loopback-bound service to the owner's devices without opening any public port, changing the firewall, or adding a reverse proxy. Tailscale = private overlay network; nothing is reachable outside the owner's tailnet.

## Procedure

1. **Install (needs sudo — ask the owner first if sudo is not a standing grant):**
   `curl -fsSL https://tailscale.com/install.sh | sh`
2. **Login:** `sudo tailscale up` blocks waiting for browser auth. Capture the login URL from `sudo tailscale status` (prints `Log in at: https://login.tailscale.com/a/<code>`) and give the owner the link. Do not poll for completion; wait for the owner to confirm, then verify with `sudo tailscale status` (device listed, `sudo tailscale ip -4` returns a 100.x.x.x address).
3. **Expose the service — keep it tailnet-only:**
   `sudo tailscale serve --bg <loopback-port>`
   This publishes `https://<hostname>.<tailnet>.ts.net/` proxying to 127.0.0.1:<port>. The service itself must keep binding 127.0.0.1 only — never rebind it to 0.0.0.0; serve does the bridging.
4. **Verify end-to-end from the VPS:** `curl -s https://<hostname>.<tailnet>.ts.net/<health-endpoint>` — must return the same JSON as the loopback URL, with security headers intact.
5. **Confirm the owner's device is in the tailnet:** `sudo tailscale status` lists it; `sudo tailscale ping <device-name>` proves reachability (via DERP relay is fine and normal across regions).

## Tailworm-class security audit (run when reviewing tailnet posture)

Exploitation requires a foothold on an authorized peer, so hardening is about removing the anchors: audit each node with `tailscale debug prefs | grep RunSSH` (must be `false` unless deliberately used — the built-in Tailscale SSH server was the Tailworm privilege-escalation vector, patched in v1.104.4; keep clients ≥ that), check `tailscale version` against latest stable (`apt-cache policy tailscale`), confirm no exit node/subnet router is on, and verify peers don't advertise SSH host keys (`tailscale status --json` → `SSH_HostKeys`).

Before enabling Funnel on anything, treat it as PUBLIC INTERNET exposure: curl the URL from outside and probe every API path it serves — a read-only dashboard still leaks log lines and session metadata. Default to `tailscale serve` (tailnet-only) and reserve Funnel for genuinely public endpoints. Rotate off with `tailscale funnel off` when the audience is only the owner's devices.

Tailworm remediation on this tailnet (validated sequence): upgrade the client (`sudo apt install tailscale`, keep ≥1.104.4 — the RunSSH fix), then `tailscale funnel off` for anything the owner's devices alone should reach. Verify by: funnel URL unreachable from outside (curl → 000), tailnet peer pings still succeed (`tailscale ping <ip>`), loopback service still 200. Tailnet Lock is a further hardening layer but needs coordinating every node's lock key — only enable with explicit owner approval.

## Pitfalls

- `sudo tailscale up` in the foreground looks hung — it is waiting for the login link to be opened. Read the URL from `tailscale status` instead of raising timeouts blindly.
- A single Tailscale Funnel slot serves one loopback port at a time. When multiple services need public access (e.g., dashboard + OMB), pick one for the funnel and route the others via Cloudflare Tunnel (or tailnet-only access). Repoint with `tailscale funnel off` then `tailscale funnel --bg <new-port>`; verify with `tailscale funnel status`.
- "Can't access from phone" diagnosis order: (1) Tailscale app toggled off by Android battery optimization (most common — have owner open the app and confirm Connected; recommend battery Unrestricted), (2) Private DNS / custom DNS on the device blocks MagicDNS names, (3) wrong URL scheme or a browser with built-in VPN/DoH. Server-side, verify the device shows `online` in `tailscale status --json` and `tailscale ping` succeeds before touching anything else.
- After VPS reboot `tailscaled` auto-starts but a past `serve` config should be re-checked: `sudo tailscale serve status`; re-run `--bg` if empty.
- Funnel repointing: `tailscale funnel off` then `tailscale funnel --bg <new-port>`. Verify with `tailscale funnel status`. Only one port can be funneled at a time — plan which service gets funnel access and route others via Cloudflare Tunnel or tailnet-only.
- Disable anytime with `sudo tailscale serve --https=443 off` — mention this in the report so the owner knows the rollback.