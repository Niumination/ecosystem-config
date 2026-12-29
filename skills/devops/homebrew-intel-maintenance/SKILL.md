---
name: homebrew-intel-maintenance
description: Use when Homebrew on Intel Mac builds from source or fails.
tags: [homebrew, macos, intel, intelbrew, packages]
version: 1.0.0
author: Hermes Agent (Niumination)
license: MIT
metadata:
  hermes:
    tags: [homebrew, macos, intel, intelbrew, packages]
    related_skills: [dotfiles-maintenance]
---

# Homebrew on Intel — Maintenance

Upstream Homebrew no longer publishes bottles for Intel x86_64, so
`brew install`/`brew upgrade` silently falls back to building from source
(slow, often failing). Intelbrew (`d4rkwyng/intelbrew`) is a community
fork that publishes prebuilt `sonoma` bottles for Intel. Setup +
verification procedure and its known gaps below.

## When to Use

- `brew install`/`brew upgrade` builds from source, hangs, or fails on this Mac
- `mo update` / `brew upgrade` for a tool (mole, go) fails on missing bottles
- Homebrew 7 "untrusted tap" warnings on every brew command
- After any Intelbrew change: verifying a formula actually has a bottle

## Diagnose first

```bash
uname -m                            # x86_64 = Intel
brew --version
brew info <formula> 2>&1 | head -3  # look for "(bottled)"
```

No `(bottled)` + Intel machine = source build ahead. Coverage is
per-formula — never assume the whole of brew is broken or fixed.

## Install Intelbrew

```bash
curl -fsSL https://intelbrew.sh | bash --yes
```

- `--yes` is REQUIRED in non-TTY agent shells; without it the installer
  dies asking for confirmation on a terminal that cannot answer.
- It clones intelbrew-core (~1.3 GB of objects, 5-15 min) — run in
  background with notify. Check free disk first; a near-full disk makes
  the checkout crawl.
- It writes three env vars into the shell startup files:
  `HOMEBREW_NO_INSTALL_FROM_API=1`,
  `HOMEBREW_CORE_GIT_REMOTE=https://github.com/d4rkwyng/intelbrew-core`,
  `HOMEBREW_BREW_GIT_REMOTE=https://github.com/d4rkwyng/brew`.
- Already-open terminals keep the OLD env. Verify in a fresh shell
  (`exec /bin/zsh -l` in a user terminal; export manually in agent
  shells) — judging from the installer's shell gives false readings.

## Verify

```bash
brew config 2>/dev/null | grep -E "GIT_REMOTE|NO_INSTALL_FROM_API"
brew info git gh mole 2>&1 | head -3    # expect "(bottled)"
```

Probe with a shortlist, not the whole Cellar: a single `brew info <formula>` can hang for a minute-plus on this setup, which stalls batch checks. Verify coverage with two or three canaries (`git`, `gh`, `mole`) and give each probe its own timeout; never let one hanging formula block the verdict.

After `brew upgrade <x>` succeeds but the binary still runs the old
version or is not found, a stale symlink in `/usr/local/bin` is
shadowing the new keg — fix with `brew unlink <x> && brew link <x>`
(observed with mole's `mo`/`mole` links).

## Homebrew 7 tap trust

Third-party taps are untrusted by default; their formulae are ignored
with a warning on every brew command.

- Still used → `brew trust --formula <user>/<tap>/<formula>` (or
  `--command`, or whole-tap `brew trust <user>/<tap>`).
- Not installed → `brew untap <user>/<tap>` to silence the warning.
- A tap with installed formulae refuses to untap — trust the specific
  formulae instead.
- On brew 7.x, `brew taps` may print help text instead of a tap list
  (observed on 7.0.19). List taps via
  `ls /usr/local/Homebrew/Library/Taps/` instead of fighting the
  subcommand.

## Coverage gaps (verify per-formula, never claim globally)

The project is small and coverage grows nightly; gaps found in practice:

- Some formulae have no Intelbrew bottle at all → source build or
  manual download from the project's own releases.
- A fork formula can fail to load against the current brew DSL
  (observed: `undefined method 'manifest_sha256'` on `node`).
  Fallback: manual binary from upstream releases (nodejs.org, go.dev).
- A locally installed version can be NEWER than the fork's
  (observed: `openssl@3`) — brew will not downgrade; the next upstream
  bump may still source-build until the fork catches up.

Report status per formula ("bottled" / "source-only" / "fork bug"),
never a blanket "Homebrew is fixed".

## Context

- Bottles are tagged `sonoma` though the OS may be newer — minor ABI
  risk, accepted in practice.
- Upstream Intel support ends on Homebrew's published schedule
  (docs.brew.sh/Support-Tiers) and Intelbrew is one-maintainer
  community infrastructure. Re-run the diagnose step periodically;
  if bottles stop appearing, fall back to manual downloads or MacPorts.
