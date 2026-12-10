# Error signatures → root causes (bundled ES-module frontends)

Distilled from debugging a Vite+Three.js particle app deployed to Vercel. Each row: what you observe → what it actually is.

| Signature | Real cause | Fix class |
|---|---|---|
| Eternal "Loading...", no console error visible | Exception inside async init's try block; catch swallows it after scene disposal | Add #debug-overlay / error-capture script to read the message |
| `X is not defined` (module-scoped, at runtime) | Function/variable used but never imported or declared — Vite build still succeeds | Grep src for identifier declarations; add missing import or `let` |
| `CanvasTexture is not defined` | util uses a Three class without importing it | Named import from 'three' |
| `THREE is not defined` | Code uses `THREE.*` namespace but build splits three into a chunk exporting named symbols | Named imports everywhere; drop manualChunks split |
| Canvas blank (background color only), no JS errors | Shader program failed to compile (e.g. duplicate built-in uniform declaration) | Remove redeclarations of uniforms Three injects |
| Dynamic import rejects with a constructor/reference error | Load-time failure — module top-level code threw | Fix at top level, not in try/catch |
| Dynamic import resolves but page still stuck | Runtime failure inside an async function's try/catch | Surface via page-embedded error capture |
| Asset 404 hangs the flow | Loader promise rejects; catch path may dispose scene before fallback renders | Ensure fallback runs before disposal, or skip asset entirely |
| Procedural fallback looks crude/uniform | Fallback samples a rough ellipsoid with uniform random instead of structured geometry | Rebuild fallback as Fibonacci sphere (even coverage) + value-noise displacement + feature density weighting |
| Mood/expression switch has no visual effect | Per-frame pipeline (assembly/breathing/audio) overwrites the one-shot position write | Recompute expression per-frame over base positions via morphProgress; state change only sets state+uniforms |
| `low` performance mode doesn't reduce load | Preset only stores a mode string, doesn't change render path | Preset must swap render path: composer/bloom off, pixelRatio down |
| Screenshot/interaction frozen after "Ready" on software GL | Heavy scene saturates the browser daemon — page is fine | Treat as success signal; verify new logic statically by grepping dist for signature constants (formulas, mode names) |

## Verification checklist after each fix round

1. `grep` the new `dist/assets/*.js` for the fixed identifier (confirms the build picked it up).
2. Redeploy raw text files (skip binaries); poll for READY.
3. curl each asset path: HTTP 200 + expected content-length.
4. Open the NEW deployment URL in a real browser; read loading-text and debug overlay.
5. Success signals: overlay text "Ready", loading element hidden, browser daemon going CPU-busy (heavy render loop alive).
