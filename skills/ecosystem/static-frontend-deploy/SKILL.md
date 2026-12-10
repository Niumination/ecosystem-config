---
name: static-frontend-deploy
description: Use when a static site won't render or needs Vercel deploy.
---

# Static Frontend Build → Debug → Deploy (Vercel via Composio)

## Golden rules

- Before redeploying for a "site stuck on loading" report, reproduce in a real browser (browser_exec) and read the actual failure state — never fix from bundle-guessing alone. Static analysis of a minified bundle cannot see module-scoped ReferenceErrors; only execution can.
- Vite tree-shakes unused imports silently: after any import fix, verify the identifier actually appears in `dist/assets/*.js` (grep for it) before deploying. A fix present in `src/` but absent from `dist/` means the build didn't pick it up — clean rebuild (`rm -rf dist node_modules/.vite`) and check again.
- A `try/catch` around async init that calls `hideLoading` in the catch will still leave a blank canvas if the catch path disposes the initial scene objects first. An eternal loading overlay is NOT proof the loading code is broken — it's usually an exception thrown before hideLoading, swallowed by the catch, with the scene already destroyed.
- Deploy text files as raw UTF-8 content (`{file, data: <text>}`), never base64 — Vercel serves the data field verbatim and base64 payloads render as garbage. Read each file with utf-8 decoding and skip binary files; do not let one binary file (e.g. a .glb) crash the whole payload build.

## Build rules (Vite + Three.js)

- Every symbol used must be imported by name. Grep the source for identifiers used but never declared/imported before building — the common failure class is a function called in one file, defined in a util, with no import line. Build succeeds either way; the error only appears at runtime.
- Declare every module-level mutable (`let x = null`) the code assigns to inside async init. An assignment to an undeclared name throws only at runtime, inside the try block.
- Do not redeclare uniforms Three.js injects automatically into ShaderMaterial (`cameraPosition`, `projectionMatrix`, `modelViewMatrix`). A duplicate `uniform vec3 cameraPosition;` declaration breaks the shader program.
- Keep one entry chunk: avoid manualChunks splitting three into a separate chunk unless every consumer uses named imports — namespace-style `THREE.*` usage against a split chunk throws `THREE is not defined`.
- GLB/model assets >~4 MB exceed Vercel's per-file upload limits when deploying raw file arrays. Ship the app without the asset and ensure the loader's error path falls back to procedural generation; never let a missing asset block init.

## Debugging an invisible module error (the reliable sequence)

1. Open the live URL with browser_exec (`goto_url`, wait, then `js(...)`). Check the loading element's text and `classList.contains('hidden')`.
2. If the overlay never hides, inject visibility into the app itself: add an inline error-capture `<script>` BEFORE the module script in `dist/index.html` (`window.onerror` + `unhandledrejection` handlers writing to a fixed div), and a `<div id="debug-overlay">` — then redeploy and read what appears. This is the step that actually names the error; do not skip to code edits.
3. If the page's own debug logger writes to `#debug-overlay`, simply adding that div surfaces the caught error message (e.g. "error: morphTargets is not defined") without any code change.
4. Probe module health independently with a dynamic import from the page: `import('<bundle-url>').then(...).catch(e => ...)` and read the rejection message — this distinguishes load-time failure from runtime-try/catch failure.
5. Fix the named error, rebuild, grep dist to confirm, redeploy, and re-verify in the browser. Expect several rounds; each round's error message names the next missing piece.

Pitfall: console-patching via `js()` after `location.href` navigation loses the patch — the module runs before the next evaluate. Only page-embedded scripts (step 2) are guaranteed to run before the module.

Pitfall: a one-shot per-frame write defeats morphing — if an animation pipeline writes particle positions every frame (assembly, breathing, audio), any mood/expression system that writes positions once per state change is silently overwritten. Compute expressions per-frame as an additive layer over the base positions with a morphProgress 0→1, and have state-changers only set state + uniforms, never geometry.

Pitfall: performance presets that only change numbers do nothing — for a `low` preset to matter it must actually swap the render path (bloom composer off, pixelRatio lowered), not just record the mode in state. Wire the preset into a function that re-creates or bypasses the composer.

Pitfall: when the sandbox GPU cannot render the scene interactively (software GL stalls the daemon), verify logic statically in the built bundle instead: grep `dist/assets/*.js` for signature constants of the new code (e.g. the golden-angle formula `Math.PI*(3-Math.sqrt(5))`, noise constants like `43758.5453`, mode-name strings). Absent constants mean the build didn't pick the change — do not report the feature as shipped.

Pitfall: a heavy WebGL scene (300k+ particles) saturates the browser daemon; `js()` calls time out even for trivial expressions. Treat daemon unresponsiveness after "Ready" as a success signal (the scene is animating), not a failure — or re-check in a fresh named session.

Pitfall: skip `toDataURL` against a saturated scene — reading the canvas on a 300k-particle WebGL page stalls the daemon even when plain `js()` still works. Verify interactivity by grepping the built bundle for the new code's signature constants instead of trying to screenshot the scene.

Pitfall: re-disposing and recreating the particles geometry invalidates every consumer created against the old object — audio reactivity, capture, morph targets, and assembly all hold references to the disposed geometry and silently stop or write into freed buffers. Rebuild each consumer (or pass the new object) inside the same function that replaces the geometry; never assume they follow.

Pitfall: an expression/mood system that only applies the layer while `morphProgress < 1` snaps back to neutral the moment the morph completes — gate the layer on the mood being set (and non-neutral), not on morph progress; progress only controls the 0→1 intensity ramp.

## Deploying via Composio

- Deploy to the EXISTING project (`VERCEL_CREATE_NEW_DEPLOYMENT` with the known project id and `target: production`). Never let a deploy create a new project — the user treats stray projects/deployments as a serious failure.
- Build the payload by walking `dist/`, reading each file as utf-8 text, skipping binaries. Write the JSON to /tmp and pass with `composio execute VERCEL_CREATE_NEW_DEPLOYMENT --data @/tmp/payload.json`.
- After deploy, poll `VERCEL_GET_DEPLOYMENTS` (limit 1) for the new URL and `READY` state, then verify each asset returns HTTP 200 with the expected content-length, and that the served bundle hash matches local.
- Deep links to old deployment URLs keep serving old code — always test the NEW deployment URL, and expect the user to see stale output if they open an old link.
- Deployment protection (SSO) blocks anonymous access when set to all deployments; set `ssoProtection: {"deploymentType": "preview"}` so production is public.

## Scope discipline (user preference)

- Stay on the single agreed deployment path (Vercel only, unless told otherwise); do not wander into tunnels/domains/Cloudflare config — parallel tracks caused repeated user frustration. Fix the rendering bug first; infra comes after the site actually renders.
- Report concisely in Indonesian with a verdict first, then a short table/checklist of fixes and verification evidence.

See references/debug-invisible-errors.md for the decision table of error signatures → causes and the per-round verification checklist.