# DAO Playables — Total Direction Audit

**Date:** 2026-12-17 (WIB)
**Scope:** `https://dao-playables.vercel.app/` and public repo `Niumination/dao-playables`
**Mode:** read-only audit. No live-site edit, no deploy, no commit/push, no code changes.
**Author note:** technical audit in English; project docs are otherwise Indonesian.

---

## 0. Verdict

The site is a live, static collection of **five single-page audio-visual experiments**, but it is not yet a coherent product. The root URL is CIRCUIT; there is no hub, no cross-app navigation, no onboarding, and the README promises interactions (drag in CIRCUIT, keyboard in CHAOS) that the shipped builds do not implement.

The repo is a TypeScript/Vite monorepo of five apps. It is buildable, but it is not healthy as a source repository: ~5,673 tracked files and ~300 MB working tree are driven mostly by committed `node_modules`, there is no LICENSE/NOTICE, no tests/CI, and the lockfile is Linux-pinned (only `@rollup/rollup-linux-x64-gnu`). A clean `npm ci && npm run build` on macOS fails on a missing `@rollup/rollup-darwin-x64`; all five apps build once that optional binary is present.

The largest risk is not UI. It is the **premise**: the project publicly reconstructs five experiences from a source that is marked *All Rights Reserved* and explicitly prohibits copying/re-hosting/redistribution, with WAKE additionally Patreon-gated. A clean-room mechanism rewrite reduces copying risk, but it does not by itself remove derivative-work, adaptation, or terms-of-service risk. This must be resolved — written permission or an original-content pivot — before the direction fix is promoted.

**Recommended direction:** DAO playables are **participatory audio-visual instruments for DAO communities**, not games and not a generic toolbox. Keep the playable core, replace the presentation with a real collection shell, make one flagship (CIRCUIT) excellent, and use education as annotation. Community should be community-lite (shareable presets/links) before real-time multiplayer.

---

## 1. What is live (observed)

All five routes return HTTP 200 as static HTML. The stack is client-side only: no backend, no accounts, no analytics observed. GATHER uploads the image through `FileReader` in the browser (no server upload observed).

| Route | Title / role | HTML | JS bundle | gzip |
|---|---|---|---:|---:|
| `/` → `/circuit` | CIRCUIT circuit instrument | 4,375 B | 8,674 B | 3.66 kB |
| `/circuit` | same | 4,375 B | 8,674 B | 3.66 kB |
| `/chaos` | CHAOS attractor synth | 4,533 B | 5,648 B | 2.54 kB |
| `/gather` | GATHER image → point cloud | 3,961 B | 4,000 B | 1.83 kB |
| `/pandora` | PANDORA 2×2 puzzle | 3,456 B | 479,022 B | 121.92 kB |
| `/wake` | WAKE point-cloud forest + sequencer | 3,583 B | 491,666 B | 124.94 kB |

### Observed UX

- **No hub.** `/` serves CIRCUIT directly. There is no index, no collection page, and no way to discover the other four.
- **No internal navigation.** Each app's HTML contains one outbound link (`https://be-of-dao.com`) and no links between the five apps.
- **Minimal text.** PANDORA has the only in-app hint ("klik muka di peta → putar · drag kubus = orbit"). CIRCUIT labels are bare ("PART (klik slot di papan)", "EFFECTS", "LFO"); CHAOS/GATHER/WAKE expose controls without instructions.
- **CIRCUIT:** 4 slot chips, 8 sliders (effects/LFO), canvas oscilloscope, 16 generated keys. The static HTML has no `<button>`, no `aria-*`, no `tabindex`; the keys are generated in JS. Build has click + keydown listeners only.
- **CHAOS:** canvas attractor, sliders, one audio button. Build has resize + click + `AudioContext`, but **no keydown listener**.
- **GATHER:** file upload + presets; client-side processing.
- **PANDORA:** 16 glass tiles, 2×2 rotation, undo/solve/shuffle, drag orbit (pointer events).
- **WAKE:** point-cloud forest, click objects for sound, 8-step sequencer, WASD/drag orbit (pointer events).
- **Mobile:** media queries at 720/640 px; CIRCUIT has on-screen keys; others stack panels. Touch/pointer behavior and low-end devices were not runtime-tested.
- **No onboarding/help modals, no shareable state, no persistence, no error/loading states beyond WebGL context loss in PANDORA/WAKE.**

### Repo / stack

- npm workspaces: `dao-circuit`, `dao-chaos`, `dao-gather`, `dao-pandora`, `dao-wake`. TypeScript + Vite 5.4; Three.js r170 for PANDORA/WAKE. No React/framework/router/state library.
- Build: root `npm run build` → all workspaces; each app is `tsc -b && vite build`. Root has no `dev`, `preview`, `test`, or lint script.
- Deploy: Vercel project `dao-playables`, legacy v2 `builds` + `routes` config; root route maps to CIRCUIT. Static output.
- Repo size: 5,673 tracked files; working tree ~300 MB. 2,335 wake + 2,326 pandora entries are mostly `node_modules` (TypeScript/esbuild); five Linux `esbuild` binaries of ~9–10 MB each are tracked. `.gitignore` contains only `.vercel` and `.env*`.
- No LICENSE/NOTICE for the repo, no git tags, no CI. Last commit: `2026-11-18 dao-051: PANDORA debug csv` (a debug artifact was committed). Root version is `0.1.0`; README claims v0.2.
- Build verification: fresh clone + `npm ci` (67 packages) + `npm run build` fails on macOS with `Cannot find module '@rollup/rollup-darwin-x64'`. The lockfile contains only the Linux rollup optional binary. Installing `@rollup/rollup-darwin-x64@4.68.5` (scratch, `--no-save`) makes all five build: CIRCUIT 8.67 kB, CHAOS 5.64 kB, GATHER 3.99 kB, PANDORA 479.01 kB (121.92 kB gzip), WAKE 491.66 kB (124.94 kB gzip). Source is sound; the lockfile is platform-pinned and local macOS builds break. Vercel (Linux) likely builds, but local development does not.

### Documentation vs implementation (verified in built output)

- **CIRCUIT:** README says drag values to change them. The build contains no `mousedown`/`mousemove`/`pointerdown`/`touchstart`/drag listeners — only click and keydown. Either implement drag or remove the claim.
- **CHAOS:** README says a 16-note keyboard. The build has no keydown listener. Either implement it or remove the claim.
- GATHER/PANDORA/WAKE descriptions broadly match the code (client-side `FileReader`; pointer drag; keydown in WAKE).

### License / positioning posture

`AUDIT-LISENSI.md` records the source statements: CIRCUIT "Free to play; please don't copy, re-host or sell the app"; CHAOS "Personal use only; no redistribution or republishing"; PANDORA "Please do not copy, rehost or redistribute this app"; WAKE is Patreon-gated; the parent site has no LICENSE file. The repo attributes inspiration to be-of-dao but does not secure permission and has no own LICENSE/NOTICE. Public hosting of reconstructions is the exposure.

---

## 2. Key gaps (ranked)

1. **Legal/positioning premise (high).** Public re-hosting of reconstructions of All Rights Reserved content, with Patreon gating on the full version. Clean-room reduces verbatim copying but does not automatically resolve derivative/adaptation or contract risk. Highest-priority item; not legal advice.
2. **No product shell / navigation (high).** Root is one toy; no hub, no cross-links, no shared identity, no return path. Discovery and retention fail at the first step.
3. **Onboarding/legibility (high).** No instructions; only PANDORA hints. A first-time user must infer what to do, and audio/keyboard behavior is inconsistent.
4. **Documentation vs implementation (medium-high).** CIRCUIT drag and CHAOS keyboard are not in the shipped builds. This undermines README trust and demo quality.
5. **Mobile/accessibility (medium-high).** Keyboard-centric CIRCUIT, generated div keys with no ARIA, no a11y testing, unverified touch/panel behavior. Canvas experiences are poor for screen readers without text alternatives.
6. **Repo/build health (medium-high).** 300 MB/5,673 tracked files, committed platform binaries, Linux-only lockfile, no CI/tests, debug CSV, version mismatch. Slows clones/CI and creates "works on Linux, not Mac" confusion.
7. **Product/retention (medium).** Five toys with no progression, sharing, or community loop suggest one-session play. There is no traffic/retention data to confirm (UNCHECKED).
8. **Performance/robustness (low-medium).** 3D bundles are ~480 kB each (gzip ~122–125 kB) — acceptable but not code-split. iOS audio requires a gesture; low-end mobile untested.

---

## 3. Recommended target direction

**Thesis: DAO playables are participatory instruments, not games.**

A DAO playable should be a short, legible, shareable audio-visual experience that a person can start alone in under a minute, share with a crew, and return to. "DAO" here means shared participation and collective outputs — not on-chain transactions. Wallets/token integration is a separate product decision and is not needed to test whether people play.

**Why not games.** The current assets have no goal, progression, or social loop. Turning five toys into games is a new product (art, content, balance, retention), not a direction fix. Add a goal only where it strengthens the instrument — e.g., PANDORA "solve in N moves" as a challenge — not as a category.

**Why not pure tooling.** CIRCUIT and GATHER are experiences/playgrounds, not workflows. Users come to play or see something, not to integrate. Tooling belongs in separate surfaces.

**Why not education alone.** Education is the annotation layer: a short "why it works" card, one equation for CIRCUIT, a workshop prompt. Education can be the distribution hook, but it should not be the product category.

**Community, phased.** v1 community-lite: no accounts, no wallets, no real-time rooms. Shareable presets/links, crew challenges, optional embed. Add live rooms only when a concrete use case justifies cost and UX.

**Audience.** DAO contributors/curators, creative-curious community members, workshop/education facilitators. Mobile-first, because community chat is mostly mobile.

**Draft positioning:** "Five playable instruments for DAO crews: make a sound, shape a shape, gather a picture — in under a minute, on a phone."

**Identity.** One original collection with a shared visual/audio system, consistent names, and one-line promises. Public marketing should not use "reconstruction" language unless permission is documented.

### Decision gate before building

- **Option A — permission:** ask be-of-dao for written permission to host the five reconstructions publicly, with attribution and no sale. If granted, keep the five, fix the shell, ship.
- **Option B — pivot:** rebuild as original instruments. Reuse only generic mechanics (Lorenz, 2×2 puzzle, point clouds, sequencer) and create a new identity; remove reconstruction claims/be-of-dao links from the public site after legal review. This is a rebrand, not a patch.
- **Default if permission is not immediate:** Option B for anything public; keep the current work as a private lab.

---

## 4. Minimal first version (v1)

**In scope**

- New hub at `/` (replace CIRCUIT root) with five cards: name, one-line promise, "Play" CTA, status (playable/beta), back link.
- Shared chrome: header, footer (attribution/license/contact), consistent layout.
- Flagship: **CIRCUIT**. Three-step onboarding ("click a part → hear the response → try the keyboard"), working controls, URL state for slot types/values, ARIA labels, visible focus, reduced-motion support, audio unlock on first gesture. Implement drag or remove the claim.
- Mobile pass for hub + CIRCUIT; the other four remain beta with a note; fix only blockers.
- Lazy-load PANDORA/WAKE; keep initial bundles small.
- Share/preset link for CIRCUIT; no backend.
- Lightweight privacy-friendly metrics: start, interact, audio-on, share, return. No PII, no cookies.

**Out of scope for v1:** accounts, wallets, real-time multiplayer, backend/CMS, payments, native apps, new games, a five-app overhaul, Rust/WASM rewrite.

**Repo hygiene in scope:** `.gitignore` `node_modules`/`dist`; remove tracked binaries/builds; regenerate a cross-platform lockfile; add LICENSE/NOTICE; version 0.2.0; remove the debug CSV; add build/test/CI scripts; correct README claims.

---

## 5. Risks

| Risk | Likelihood | Impact | Mitigation | Owner |
|---|---|---|---|---|
| Legal/permission exposure | High | High | Written permission or original pivot; legal review; no promotion until resolved | Owner/legal |
| Reputational/identity confusion | Medium | High | Clear "original vs inspired" language; rebrand if pivoting | Owner |
| Build/CI reproducibility | High | Medium | Cross-platform lockfile; drop committed deps/builds; CI on macOS + Linux | Eng |
| Product/retention weak | Medium | High | One flagship + shareable state + measured return; do not build five apps at once | Product |
| Mobile/audio failures | Medium | Medium | Gesture unlock, pointer events, fallback; test iOS/Android low-end | Eng |
| Scope creep | High | Medium | Freeze the five apps; one flagship + shell; change control | Owner |

---

## 6. Acceptance criteria (v1)

- **Hub:** `/` returns 200, lists all five, every app reachable in one tap, back works, LCP < 2.5 s, CLS < 0.1, no horizontal scroll at 360 px.
- **CIRCUIT:** playable keyboard-only; every control focusable and labeled; drag works or the claim is removed; audio starts after a gesture; no console errors.
- **Accessibility:** axe-core 0 critical/serious; text contrast ≥ 4.5:1; visible focus; reduced motion honored; canvas experiences have a text alternative/description.
- **Build:** `npm ci && npm run build` green on macOS and Linux in CI; no committed `node_modules`/`dist`; repo < 100 MB; no debug artifacts.
- **Performance:** hub/CIRCUIT/CHAOS/GATHER initial JS < 150 kB; PANDORA/WAKE lazy-loaded; 3D first meaningful load < 3 s on throttled 4G.
- **Docs:** README matches shipped behavior; version/changelog present; NOTICE/attribution correct.
- **Legal:** written permission on file **or** rebrand/original-content sign-off; no sale; public claim reviewed.
- **Metrics:** baseline captured; no PII.

---

## 7. Two-week next-step plan (10 working days)

| Days | Work | Exit criteria |
|---|---|---|
| 1–2 | **Gate & scope.** Owner decision: permission request vs original pivot. Legal review. Lock CIRCUIT + hub. Define metrics. Freeze the other four. | Decision memo + signed scope |
| 3–4 | **Shell.** New hub, shared layout, back links, footers. Keep app code intact. Preview deploy only with owner approval. | Hub lists five; all routes 200; back works |
| 5–6 | **CIRCUIT flagship.** Onboarding, controls (implement drag or fix claim), URL state, ARIA, mobile pass. | Keyboard-only play; axe clean; 360–1440 pass |
| 7 | **Performance/a11y pass.** Lazy-load 3D, bundle check, contrast/focus, reduced motion, audio gesture. | Perf budget met |
| 8 | **QA matrix.** Chrome/Safari desktop, iOS/Android, 360/768/1440; audio/WebGL; console errors; screen-reader smoke. | Issue list + fixes or explicit deferrals |
| 9 | **Repo hygiene/docs.** `.gitignore`, remove binaries/builds, lockfile, LICENSE/NOTICE, version/changelog, README fixes, CI draft. | Clean CI build; repo size target |
| 10 | **Owner review.** Go/no-go for hub + CIRCUIT vs pivot. No deploy without sign-off. | Decision + next two-week plan |

This audit made no deploy and no live edit. Any deployment requires owner sign-off.

---

## 8. What I did / did not do; UNCHECKED

**Did:** HTTP probes for all routes (all 200); read README, `AUDIT-LISENSI.md`, `docs/re/*.md`, `package.json`, `vercel.json`; cloned the repo read-only into scratch; inspected built HTML/JS (event listeners, controls, ARIA, links); fresh `npm ci` + build; installed the missing darwin rollup binary in scratch and built all five; measured bundle sizes.

**Did not:** deploy or change the live site/repo; commit/push; edit code; contact be-of-dao; run audio/WebGL on real devices; run a screen-reader audit; analyze traffic; provide a legal opinion.

**Status after owner decision (D-2026-1217-04):** owner chose Option A permission. A request draft is prepared at `docs/reports/DAO-PERMISSION-REQUEST-2026-12-17.md`; it has **not been sent** because no verified official contact channel was found. Promotion remains blocked until written permission is on file; otherwise pivot to original content.

**UNCHECKED:**

- Real-device/browser runtime: audio output, WebGL performance, iOS/Android touch, low-end memory.
- Full screen-reader/accessibility audit (static inspection only).
- Vercel build-from-source reproducibility (local macOS failure is lockfile-related; live returns 200).
- Traffic/retention/share data.
- Permission status from be-of-dao and any legal interpretation.
- PANDORA/WAKE runtime behavior beyond successful build/asset inspection (not visually tested here).

---

## 9. Sources

- `https://dao-playables.vercel.app/` and `/circuit`, `/chaos`, `/gather`, `/pandora`, `/wake` (HTTP 200; HTML inspected).
- `https://github.com/Niumination/dao-playables` — README, `AUDIT-LISENSI.md`, `docs/re/*.md`, `package.json`, `vercel.json`, built `dist` assets.
- `https://be-of-dao.com` — original catalogue/claims (context only).
- Local context: `docs/reports/PRODUCT-DEMO-LAUNCH-2026-12-17.md`, `BACKLOG.md`, `docs/registry/deployment-status.md`.
- Method: read-only clone and builds in `/Users/zaryu/.hermes/cache/scratch/dao-playables-audit`; no live changes.