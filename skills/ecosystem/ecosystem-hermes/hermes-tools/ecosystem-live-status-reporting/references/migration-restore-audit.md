# Same-Device Restore / Repair Audit — Probe Matrix and Verdicts

Use when the owner says the old and new machines are actually one device with expanded storage and a clean install, and asks whether the old inventory was restored/applied. Do not search for a second device: resolve identity by model/serial/storage/OS build and treat old/new as install generations.

## Probe order

Probe in layers, deepest last. Later layers reinterpret earlier ones: data/system/binary tells you what bytes exist, application inventory tells you what the old Mac had, runtime/launchd tells you what is actually alive, and config keys tell you what is bound. A clean binary install is not config restore; a config key is not a working listener.

1. **Data/system/binary** — volumes, free space, APFS/disk health, backup destination, package manager state, exact interpreter/build versions.
2. **Application inventory** — GUI apps, Brewfile/cask/npm entries, installer locations, version strings. State the denominator: total old inventory and how many were checked by this method.
3. **Runtime/launchd** — every claimed service: plist, real command, PID, port, health endpoint, logs. An exit-1 historic or a PID is not a death proof.
4. **Config keys/bindings** — read the key, then probe the live address/listener/log. An old bind address with a healthy core gateway is still a broken optional platform.

## Per-item verdict labels

Use one label per inventory item, with the layer evidence that supports it:

- `restored` — the artifact is present and the layer needed for its use is verified (build/launch/health where applicable).
- `operator-GUI-only` — the item exists but only an operator action/installer can complete it; no command evidence yet.
- `not installed` — the old item was not present in the new inventory; do not confuse this with broken.
- `adjustment` — present but needs a config/version/path change; name the exact change.
- `broken` — present but fails an integrity/build/runtime/health check.
- `config-bound wrong` — a key or bind points at the old host/port/path and the live probe fails.
- `stopped-by-owner` — the owner asked to stop hung work; disabled/stopped is a valid final state, not a failure. Record it explicitly and do not restart it without permission.

A denominator is required. "77/97 restored" is not "restore complete" when 20 items need an action or a new source. Report the category totals and the lowest-scoring item, not only the happy path.

## Layer ladder

For any repaired item, verify every layer below; report the lowest green layer and the first gap.

1. **Source/presence** — file/app/archive exists at the intended path; version is the one expected.
2. **Integrity** — `node --check`, `codesign --verify --deep --strict`, `unzip -t`, SQLite `integrity_check`, or the app-specific format check. A valid header is not a readable archive; top-level codesign is not a deep/strict check.
3. **Build artifact** — `dist/`, `node_modules`, generated Prisma client, bundled assets. A build exit 0 without the artifact is not a service.
4. **Process/listener** — owning launchd label (`state`, `pid`, `last exit`), real command, `lsof -nP -iTCP:<port> -sTCP:LISTEN -P`. A PID is not a listener; a label can be running while a child holds the port.
5. **Health/endpoint** — the app's own health or a marker only the real app produces. A bare HTTP 200 can be a login wall, generic page, or stale build; a non-HTTP listener answers `000` to curl and is not down.
6. **Integration** — the client/UI/request path that actually uses the service, plus DNS/hostname where relevant. One public 200 may still be another origin.
7. **Lifecycle state** — running, disabled, stopped, crash-looping, or manual. A stopped job is valid if the owner asked to stop hung work; say so and do not restart silently.

## Repair-batch rules

- Build before start for frontend/backend services: run the real build (`npm ci && npm run build`) before a preview/server. A preview server serves `dist/`; without it a healthy-looking process returns 404.
- Stop/disable the old owner before replacing it if it holds the port: `bootout`/`disable`, kill the old PID, wait for `lsof` to clear. A stale listener makes the new job crash-loop even with a correct plist.
- If the build fails on missing source modules, leave the job stopped/disabled and report the exact missing modules. Do not let `KeepAlive` restart a build that cannot produce the artifact, and do not leave a crash loop.
- A repaired archive is not a replacement for a corrupt original. Keep the broken original unless the owner explicitly approves replacing it; the broken file may be the only evidence and the only copy of the old bytes. Prove the repaired copy with `unzip -t` plus a canary extraction, record both SHA-256 values, and never delete the broken original merely because a repaired copy exists.
- A partial repair is a gap, not a negative result. A child may have produced one layer while another remains missing. Re-probe the current state yourself; do not mix a stale child report with live probes.
- A stale mounted DMG, a busy resource, or an interactive repair tool waiting on a prompt can make a retry fail. Clean the stale mount/lock and stop the hung helper before retrying; do not run two repairs on the same app/bundle/service concurrently.

## Minimal verification set

```bash
plutil -lint <plist>
launchctl print gui/$(id -u)/<label> | grep -E 'state|pid|last exit'
lsof -nP -iTCP:<port> -sTCP:LISTEN -P
curl -fsS -m 8 <health-url> | grep -m1 '<app-specific-marker>'
codesign --verify --deep --strict --verbose=2 <app>
unzip -t <archive>
```

For a repaired archive, also extract one known file and compare its SHA-256 with the source when available. `unzip -t` proves the container is readable; it does not prove every extracted file is semantically correct.

## Do not claim

- "Build passed" as a service-up claim.
- "Job is running" from `launchctl list` without a PID, state, port, and health check.
- "Archive is repaired" from `zip -FF` alone; require `unzip -t` and a canary extraction.
- "Restore complete" from an inventory count, a build, or one endpoint.
- "Stopped because it was broken" when the owner asked to stop hung work; that is `stopped-by-owner`, and the reason must be recorded.
